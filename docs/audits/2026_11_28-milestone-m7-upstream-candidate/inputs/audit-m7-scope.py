#!/usr/bin/env python3
"""Phase 0 of the M7 upstream-candidate audit: measure both scopes at the final
heads and cut reviewer packets (#555, release-candidates.md step 4).

Full scope (D-QA-048): everything going upstream -- the distribution's
upstream-bound paths against upstream/next, and the ES fork against ROCKNIX's
master. Narrow scope: the paths of the full scope that changed since the
October audit's heads, as the change since those heads.

Writes packets and manifest.json under OUT; prints a summary. Reads git only.
"""
import hashlib
import json
import subprocess
import sys
from pathlib import Path

DIST = Path("/workspace/repos/rocknix")
ES = Path.home() / "Development/emulationstation-next"
HEAD = "6169621a4b93630c20dc6cd642b7983a2f3a2c44"
UP = "0f4806b59bfd1d3e6b17e3a632e95ced82a28719"      # merge-base with upstream/next
OCT = "fac608ff89"                                    # October audit's distribution head
ES_HEAD = "e67f28e1841579a401c2b4de9fe5f498ffa2b420"  # the round's ES pin
ES_UP = "1e0e53678"                                   # ROCKNIX's master, merged in the pin
ES_OCT = "3178b832b"                                  # October audit's ES head
CAP = 450_000                                         # bytes per packet (the GPT seat fails much over 500 KB)
OUT = Path(sys.argv[1] if len(sys.argv) > 1 else "/workspace/tmp/rocknix-session/audit-m7")


def git(repo, *args):
    return subprocess.run(["git", "-C", str(repo), *args], check=True, capture_output=True).stdout


def full(repo, ref):
    return git(repo, "rev-parse", ref + "^{commit}").decode().strip()


def personal_patterns():
    text = (DIST / ".githooks/pre-push").read_text().splitlines()
    start = text.index("PERSONAL_PATTERNS=(")
    pats = []
    for line in text[start + 1:]:
        if line.strip() == ")":
            break
        line = line.split("#", 1)[0].strip()
        if line:
            pats.append(line.strip("'\""))
    if len(pats) < 50:
        raise SystemExit(f"read only {len(pats)} personal patterns; refusing")
    return pats


def changed(repo, a, b):
    out = git(repo, "diff", "--name-only", "--no-renames", "-z", a, b).decode()
    return [p for p in out.split("\0") if p]


def file_diff(repo, a, b, path):
    return git(repo, "diff", "--no-renames", "--no-color", a, b, "--", path)


def cut(side, items):
    """items: [(path, bytes)] -> packets of whole files, or hunk-split parts of one big file."""
    packets, cur, size = [], [], 0
    def flush():
        nonlocal cur, size
        if cur:
            packets.append(cur)
        cur, size = [], 0
    for path, data in items:
        if len(data) > CAP:
            flush()
            lines = data.splitlines(keepends=True)
            head = []
            while lines and not lines[0].startswith(b"@@"):
                head.append(lines.pop(0))
            parts, part = [], list(head)
            for ln in lines:
                if ln.startswith(b"@@") and sum(map(len, part)) > CAP * 0.9:
                    parts.append(b"".join(part))
                    part = list(head)
                part.append(ln)
            parts.append(b"".join(part))
            for i, p in enumerate(parts, 1):
                packets.append([(f"{path} (part {i} of {len(parts)})", p)])
            continue
        if size + len(data) > CAP:
            flush()
        cur.append((path, data))
        size += len(data)
    flush()
    return packets


def write(size, side, packets, meta):
    rows = []
    d = OUT / size
    d.mkdir(parents=True, exist_ok=True)
    for n, pk in enumerate(packets, 1):
        name = f"{side}-{n:02d}.diff"
        body = (f"# {size} scope, {side} packet {n} of {len(packets)}: {meta}\n").encode()
        body += b"".join(data for _, data in pk)
        (d / name).write_bytes(body)
        rows.append({"file": f"{size}/{name}", "bytes": len(body),
                     "sha256": hashlib.sha256(body).hexdigest(), "paths": [p for p, _ in pk]})
    return rows


def main():
    pats = personal_patterns()
    up_bound = lambda p: not any(p == q or p.startswith(q) for q in pats)
    heads = {"dist_head": full(DIST, HEAD), "dist_upstream_base": full(DIST, UP), "dist_october": full(DIST, OCT),
             "es_head": full(ES, ES_HEAD), "es_rocknix_base": full(ES, ES_UP), "es_october": full(ES, ES_OCT)}
    dist_full = sorted(p for p in changed(DIST, UP, HEAD) if up_bound(p))
    # The ES fork's own agent context and hooks never go upstream (fork-workflow.md).
    es_personal = (".githooks/", ".claude/", ".agents/", "AGENTS.md", "CLAUDE.md")
    es_full = sorted(p for p in changed(ES, ES_UP, ES_HEAD) if not p.startswith(es_personal))
    dist_oct = set(changed(DIST, OCT, HEAD))
    es_oct = set(changed(ES, ES_OCT, ES_HEAD))
    scopes = {
        "full": {"dist": [(p, file_diff(DIST, UP, HEAD, p)) for p in dist_full],
                 "es": [(p, file_diff(ES, ES_UP, ES_HEAD, p)) for p in es_full]},
        "narrow": {"dist": [(p, file_diff(DIST, OCT, HEAD, p)) for p in dist_full if p in dist_oct],
                   "es": [(p, file_diff(ES, ES_OCT, ES_HEAD, p)) for p in es_full if p in es_oct]},
    }
    manifest = {"heads": heads, "cap_bytes": CAP, "personal_patterns": len(pats),
                "definition": {"full": "upstream-bound paths, diff upstream base..head (distribution) and ROCKNIX master..pin (ES)",
                               "narrow": "the full scope's paths that changed since the October audit's heads, as the diff October head..head"},
                "scopes": {}}
    for size, sides in scopes.items():
        manifest["scopes"][size] = {}
        for side, items in sides.items():
            items = [(p, d) for p, d in items if d]
            base = {"full": {"dist": UP, "es": ES_UP}, "narrow": {"dist": OCT, "es": ES_OCT}}[size][side]
            meta = f"{side} {base[:10]}..{(HEAD if side == 'dist' else ES_HEAD)[:10]}"
            packets = cut(side, items)
            rows = write(size, side, packets, meta)
            manifest["scopes"][size][side] = {"files": len(items), "diff_bytes": sum(len(d) for _, d in items),
                                              "packets": rows}
            print(f"{size:6} {side:4} files {len(items):4}  diff {sum(len(d) for _, d in items):>9,} B  packets {len(rows)}")
    (OUT / "manifest.json").write_text(json.dumps(manifest, indent=1) + "\n")
    print(f"manifest {OUT / 'manifest.json'}")


if __name__ == "__main__":
    main()
