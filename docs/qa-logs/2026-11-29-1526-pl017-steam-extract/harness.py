#!/usr/bin/env python3
"""#1526 PL-017 host harness: drive the Steam client extractor and the
recovery journal check of two installers against ZIP fixtures built here.

Usage: harness.py <control Install Steam.sh> <fixed Install Steam.sh>

Fixtures are built at run time with zipfile; nothing is downloaded, and no
path outside this script's runs/ directory is written. Three storage checks
unrelated to staging are shimmed for the journal cases (named in the output):
available(), probe_directory(), check_probe(); they read /storage mounts a
host does not have.
"""
import io
import json
import os
from pathlib import Path
import re
import shutil
import stat
import struct
import sys
import tempfile
import zipfile
import zlib

HERE = Path(__file__).resolve().parent
RUNS = HERE / "runs"
FAILURES = (RuntimeError, ValueError, OSError, struct.error, zlib.error, KeyError, TypeError, IndexError)
STEAM = "/storage/.local/share/Steam"
DOT = "/storage/.steam"
RESULTS = []


def load(path):
    raw = Path(path).read_text()
    m = re.search(r"<<'PY_STEAM_CLIENT'\n(.*?)\nPY_STEAM_CLIENT\n", raw, re.S)
    assert m, "no PY_STEAM_CLIENT heredoc in " + str(path)
    ns = {"__name__": "steam_client_under_test"}
    exec(compile(m.group(1), str(path) + ":PY_STEAM_CLIENT", "exec"), ns)
    ns["plan_global"] = {"steam": STEAM}
    # Storage shims (not staging): the host has no /storage mount.
    ns["available"] = lambda p: {}
    ns["probe_directory"] = lambda v: {"input": v, "path": DOT, "entries": [], "exists": False}
    ns["check_probe"] = lambda p: None
    return ns


def elf(executable):
    # Minimal ARM64 ELF: header + one PT_LOAD covering the file, R+X.
    total = 64 + 56 + 8
    entry = 0x400000 + 64
    header = struct.pack("<16sHHIQQQIHHHHHH", b"\x7fELF\x02\x01\x01" + b"\0" * 9,
                         2 if executable else 3, 183, 1, entry, 64, 0, 0, 64, 56, 1, 64, 0, 0)
    ph = struct.pack("<IIQQQQQQ", 1, 5, 0, 0x400000, 0x400000, total, total, 0x1000)
    return header + ph + b"\0" * 8


# The accepted 55-member format (canonical name -> kind), as the control pins it.
ACCEPTED = None
NAME_MAP = None
LINKS = {"steamrtarm64/libs/libcurl.so": "libcurl.so.4.8.0",
         "steamrtarm64/libs/libnghttp2.so": "libnghttp2.so.14.20.1",
         "steamrtarm64/libs/libnghttp2.so.14": "libnghttp2.so.14.20.1"}
ELF_EXEC = {"steamrtarm64/steam"}
ELF_DYN = {"steamrtarm64/steamclient.so", "steamrtarm64/libtier0_s.so", "steamrtarm64/libvstdlib_s.so"}


def entry(raw, kind, data=b"", system=None, mode=None, compress=None):
    return {"raw": raw, "kind": kind, "data": data, "system": system, "mode": mode, "compress": compress}


def accepted_entries():
    reverse = {v: k for k, v in NAME_MAP.items()}
    out = []
    for canonical, kind in ACCEPTED.items():
        raw = reverse.get(canonical, canonical)
        if kind == "directory":
            out.append(entry(raw, "directory"))
        elif kind == "link":
            out.append(entry(raw, "link", LINKS[canonical].encode()))
        elif canonical in ELF_EXEC:
            out.append(entry(raw, "file", elf(True)))
        elif canonical in ELF_DYN:
            out.append(entry(raw, "file", elf(False)))
        else:
            out.append(entry(raw, "file", ("fixture " + canonical + "\n").encode() * 4))
    return out


def build(entries):
    buf = io.BytesIO()
    with zipfile.ZipFile(buf, "w") as zf:
        for e in entries:
            z = zipfile.ZipInfo(e["raw"])
            z.create_version, z.extract_version = 20, 20
            if e["kind"] == "directory":
                # Accepted shape: MS-DOS host, 0x40000000 (S_IFDIR, no bits), stored.
                z.create_system = 0 if e["system"] is None else e["system"]
                z.external_attr = 0x40000000 if e["mode"] is None else e["mode"] << 16
                z.compress_type = zipfile.ZIP_STORED
            elif e["kind"] == "link":
                # Accepted shape: Unix host (made 788), S_IFLNK|0777, stored.
                z.create_system = 3 if e["system"] is None else e["system"]
                z.external_attr = (0o120777 if e["mode"] is None else e["mode"]) << 16
                z.compress_type = zipfile.ZIP_STORED
            else:
                # Accepted shape: MS-DOS host, attr 2176188416 (0o100666 << 16), deflated.
                z.create_system = 0 if e["system"] is None else e["system"]
                z.external_attr = 2176188416 if e["mode"] is None else e["mode"] << 16
                z.compress_type = zipfile.ZIP_DEFLATED if e["compress"] is None else e["compress"]
            zf.writestr(z, e["data"])
    return buf.getvalue()


def meta_for(root):
    nodes = [(str(root / "package"), "directory", None),
             (str(root / "package/beta"), "file", "7075626c6963626574610a"),
             (DOT, "directory", None),
             (DOT + "/steam", "link", STEAM),
             (DOT + "/sdkarm64", "link", STEAM + "/linuxarm64")]
    return {"dot": {"input": DOT, "path": DOT, "entries": [], "exists": False}, "mounts": {},
            "nodes": [{"path": p, "kind": k, "value": v, "before": None} for p, k, v in nodes]}


def extract(ns, data, label):
    root = Path(tempfile.mkdtemp(dir=RUNS, prefix=label + "-"))
    tx = ns["Transaction"](root, DOT, meta_for(root))
    tx.begin()
    try:
        fd = tx.add("manifest", "file")
        tx.append({"op": "transfer-start", "serial": 1})
        os.write(fd, b"synthetic manifest\n")
        os.close(fd)
        tx.append({"op": "transfer-stopped", "serial": 1})
        fd = tx.add("archive", "file")
        tx.append({"op": "transfer-start", "serial": 2})
        assert os.write(fd, data) == len(data)
        os.fsync(fd)
        os.close(fd)
        tx.append({"op": "transfer-stopped", "serial": 2})
        try:
            tx.extract(len(data))
            outcome = "EXTRACTED"
        except FAILURES as error:
            outcome = "REFUSED (" + str(error) + ")"
    finally:
        os.close(tx.journal)
        tx.journal = None
    return outcome, root


def staged(root, name):
    p = root / ".steam-client-update" / "payload" / name
    s = p.lstat()
    if stat.S_ISLNK(s.st_mode):
        return "link->" + os.readlink(p)
    return oct(stat.S_IMODE(s.st_mode))


def journal(root):
    raw = (root / ".steam-client-update" / "owner.jsonl").read_bytes()
    return [json.loads(line) for line in raw.splitlines()]


def schema(ns, rows, root):
    try:
        ns["journal_schema"](rows, root)
        return "ACCEPTED"
    except FAILURES as error:
        return "REFUSED (" + str(error) + ")"


def record(case, side, outcome, want):
    ok = outcome.startswith(want)
    RESULTS.append(ok)
    print("  %-7s %-4s %s  [expected %s]" % (side, "ok" if ok else "FAIL", outcome, want))


def replace(entries, canonical_raw, new):
    out = [new if e["raw"] == canonical_raw else e for e in entries]
    assert out != entries, canonical_raw
    return out


def without(entries, raw):
    out = [e for e in entries if e["raw"] != raw]
    assert len(out) == len(entries) - 1, raw
    return out


def main():
    global ACCEPTED, NAME_MAP
    old, new = load(sys.argv[1]), load(sys.argv[2])
    ACCEPTED, NAME_MAP = old["EXPECTED"], old["NAME_MAP"]
    assert len(ACCEPTED) == 55 and new["NAME_MAP"] == NAME_MAP and new["LEGACY_55"] == ACCEPTED
    if RUNS.exists():
        shutil.rmtree(RUNS)
    RUNS.mkdir()
    base = accepted_entries()
    print("control:", sys.argv[1])
    print("fix:    ", sys.argv[2])
    print("fixture base: %d members; shims: available(), probe_directory(), check_probe()" % len(base))

    def both(case, entries, want_old, want_new, after=None):
        print(case)
        data = build(entries)
        roots = {}
        for side, ns, want in (("control", old, want_old), ("fix", new, want_new)):
            outcome, root = extract(ns, data, side)
            record(case, side, outcome, want)
            roots[side] = (outcome, root)
            if after and outcome == "EXTRACTED":
                after(side, root)
        return roots

    def modes(side, root):
        names = ["steamrtarm64/steam", "steamrtarm64/steamclient.so", "steamrtarm64/libs/libcurl.so"]
        names += [n for n in ("steamrtarm64/newlib.so", "steamrtarm64/libmiles.so") if (root / ".steam-client-update/payload" / n).exists() or (root / ".steam-client-update/payload" / n).is_symlink()]
        print("          %s staged: %s" % (side, ", ".join(n.split("/", 1)[1] + "=" + staged(root, n) for n in names)))

    r1 = both("1. the accepted 55-member shape", base, "EXTRACTED", "EXTRACTED", modes)
    extra = base + [entry("steamrtarm64/newlib.so", "file", b"new library\n")]
    r2 = both("2. plus one extra member steamrtarm64/newlib.so", extra, "REFUSED", "EXTRACTED", modes)
    both("2b. one non-core member dropped (libmiles.so)", without(base, "steamrtarm64/libmiles.so"),
         "REFUSED", "EXTRACTED", modes)
    folders = base + [entry("steamrtarm64/", "directory"),
                      entry("steamrtarm64/newdir/", "directory", system=3, mode=0o040755),
                      entry("steamrtarm64/newdir/data.bin", "file", b"data\n", system=3, mode=0o100644,
                            compress=zipfile.ZIP_STORED)]
    both("2c. a steamrtarm64/ folder entry and a new Unix-made folder with a stored file", folders,
         "REFUSED", "EXTRACTED")
    reattr = replace(base, "steamrtarm64/steamwebhelper",
                     entry("steamrtarm64/steamwebhelper", "file", b"helper\n", system=3, mode=0o100755))
    both("3. steamwebhelper re-attributed: Unix host, mode 0o100755", reattr, "REFUSED", "EXTRACTED", modes)
    stored = replace(base, "steamrtarm64/libaudio.so",
                     entry("steamrtarm64/libaudio.so", "file", b"audio\n", compress=zipfile.ZIP_STORED))
    both("3b. one file stored instead of deflated", stored, "REFUSED", "EXTRACTED")
    for bad in ("steamrtarm64/../evil", "/abs", "steamrtarm64\\..\\x", "other/x", "steamrtarm64/./x",
                "steamrtarm64//x", "steamrtarm64/bad\x01name"):
        both("4. path-escaping member %r (in place of libaudio.so)" % bad,
             replace(base, "steamrtarm64/libaudio.so", entry(bad, "file", b"x\n")), "REFUSED", "REFUSED")
    both("4b. a raw and a canonical libcurl.so (duplicate after NAME_MAP)",
         extra + [entry("steamrtarm64/libs/libcurl.so", "file", b"dup\n")], "REFUSED", "REFUSED")
    for target in ("../steam", "libmissing.so", "/etc/passwd", "libnghttp2.so.14"):
        both("5. link libs/libcurl.so -> %r" % target,
             replace(base, "steamrtarm64\\libs\\libcurl.so", entry("steamrtarm64\\libs\\libcurl.so", "link", target.encode())),
             "REFUSED", "REFUSED")
    for core in ("steamclient.so", "steam", "steamui.so", "steamwebhelper", "libtier0_s.so"):
        both("6. core file steamrtarm64/%s missing" % core, without(base, "steamrtarm64/" + core), "REFUSED", "REFUSED")
    print("6b. new-only structural refusals (control refuses all of these too, by its pin)")
    for case, entries in (
            ("character device mode", extra + [entry("steamrtarm64/dev", "file", b"", system=3, mode=0o020644)]),
            ("FIFO mode", extra + [entry("steamrtarm64/fifo", "file", b"", system=3, mode=0o010644)]),
            ("S_IFLNK from an MS-DOS host", extra + [entry("steamrtarm64/l", "link", b"steam", system=0)]),
            ("S_IFDIR mode without a trailing /", extra + [entry("steamrtarm64/d", "file", b"", system=3, mode=0o040755)]),
            ("folder with content", extra + [entry("steamrtarm64/full/", "directory", b"abc")]),
            ("file that is also an implied folder", extra + [entry("steamrtarm64/steam/x", "file", b"x\n")]),
            ("241 members (count bound)", extra + [entry("steamrtarm64/f%03d" % i, "file", b"f\n") for i in range(185)]),
            ("240 members in 241 nodes (node bound)", base + [entry("steamrtarm64/f%03d" % i, "file", b"f\n") for i in range(185)]),
            ("148 members in 242 nodes, one folder per file", base + [entry("steamrtarm64/d%03d/f" % i, "file", b"f\n") for i in range(93)]),
    ):
        both("    " + case, entries, "REFUSED", "REFUSED")
    both("6c. at the bound: 239 members in 240 nodes", base + [entry("steamrtarm64/f%03d" % i, "file", b"f\n") for i in range(184)],
         "REFUSED", "EXTRACTED")

    print("7. recovery journal (journal_schema) after an extraction")
    old_rows, old_root = journal(r1["control"][1]), r1["control"][1]
    new_rows, new_root = journal(r2["fix"][1]), r2["fix"][1]
    ops = [r["op"] for r in new_rows]
    print("  fix journal for fixture 2: %d rows, policy %s, ops %s"
          % (len(new_rows), new_rows[0]["policy"], sorted(set(ops))))
    inv = ops.index("inventory")
    first_payload = next(i for i, r in enumerate(new_rows) if r["op"] == "stage" and r["path"] == "payload")
    print("  inventory row at %d, first payload stage row at %d, %d inventory nodes"
          % (inv, first_payload, len(new_rows[inv]["nodes"])))
    files = [i for i, r in enumerate(new_rows) if r["op"] == "stage" and r["kind"] == "file" and r["path"].startswith("payload/")]
    mid = files[len(files) // 2]

    def evil(path, kind="file"):
        return {"op": "stage", "path": path, "kind": kind,
                "id": [1, 99, {"file": stat.S_IFREG, "directory": stat.S_IFDIR, "link": stat.S_IFLNK}[kind]]}

    def check(label, ns, rows, root, want, side="fix"):
        record(label, side, schema(ns, rows, root), want)

    print("7a. control on its own fixture-1 journal (policy %s)" % old_rows[0]["policy"])
    old_mid = [i for i, r in enumerate(old_rows) if r["op"] == "stage" and r["kind"] == "file" and r["path"].startswith("payload/")]
    old_mid = old_mid[len(old_mid) // 2]
    check("full", old, old_rows, old_root, "ACCEPTED", "control")
    check("mid", old, old_rows[:old_mid + 1], old_root, "ACCEPTED", "control")
    check("extra", old, old_rows[:old_mid + 1] + [evil("payload/steamrtarm64/evil.so")], old_root, "REFUSED", "control")
    print("     (full, killed mid-staging, mid-staging + unrecorded payload/steamrtarm64/evil.so)")
    print("7b. fix on its own fixture-2 journal (newlib.so recorded in the inventory)")
    check("full", new, new_rows, new_root, "ACCEPTED")
    check("mid", new, new_rows[:mid + 1], new_root, "ACCEPTED")
    check("extra", new, new_rows[:mid + 1] + [evil("payload/steamrtarm64/evil.so")], new_root, "REFUSED")
    check("kind", new, new_rows[:mid + 1] + [evil("payload/steamrtarm64/newlib.so", "directory")], new_root, "REFUSED")
    check("escape", new, new_rows[:mid + 1] + [evil("payload/../evil")], new_root, "REFUSED")
    noinv = [r for r in new_rows[:mid + 1] if r["op"] != "inventory"]
    check("no-inventory", new, noinv, new_root, "REFUSED")
    twice = new_rows[:mid + 1] + [new_rows[inv]]
    check("two-inventories", new, twice, new_root, "REFUSED")
    print("     (full, mid, + unrecorded file, recorded path wrong kind, payload/../evil,"
          " inventory row removed, inventory row twice)")
    tree = json.loads(json.dumps(new_rows))
    prep = next(r for r in tree if r["op"] == "prepared")
    prep["tree"]["evil.so"] = dict(prep["tree"]["newlib.so"])
    check("tree", new, tree, new_root, "REFUSED")
    links = json.loads(json.dumps(new_rows))
    link = next(r for r in links if r["op"] == "stage" and r["kind"] == "link")
    link["target"] = "../steam"
    check("link-target", new, links, new_root, "REFUSED")
    print("     (prepared tree with an extra path, link row retargeted to ../steam)")
    print("7c. fix reads a journal the control (55-member installer) left behind")
    check("legacy-full", new, old_rows, old_root, "ACCEPTED")
    check("legacy-mid", new, old_rows[:old_mid + 1], old_root, "ACCEPTED")
    check("legacy-extra", new, old_rows[:old_mid + 1] + [evil("payload/steamrtarm64/evil.so")], old_root, "REFUSED")
    legacy_inv = old_rows[:old_mid + 1] + [new_rows[inv]]
    check("legacy+inventory", new, legacy_inv, old_root, "REFUSED")
    print("7d. control reads the fix's journal (a downgrade)")
    check("downgrade", old, new_rows, new_root, "REFUSED", "control")
    for path in RUNS.iterdir():
        shutil.rmtree(path)
    print("RESULT: %d of %d outcomes as expected%s" % (sum(RESULTS), len(RESULTS), "" if all(RESULTS) else " -- FAIL"))
    sys.exit(0 if all(RESULTS) else 1)


if __name__ == "__main__":
    main()
