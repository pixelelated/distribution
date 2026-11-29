#!/usr/bin/env python3
"""Host proof for #1526 PL-004 (F-D2b-01, F-D2b-03): dolphin-save-paths.

Outer run: python3 -I -B harness.py
  Each case runs in its own bwrap mount namespace, where <storage>/roms is a
  private tmpfs (a different filesystem from the config folder, as on a
  two-card handheld) or, for the *-samefs case, a bind mount of itself.
Inner run: python3 -I -B harness.py --inner <case> <storage>
Fixtures are made at run time from os.urandom; nothing is read from a device.
"""
import hashlib
import os
from pathlib import Path
import re
import shutil
import subprocess
import sys

BASE = Path("/workspace/tmp/rocknix-session/pl-004")
FIX = Path(os.environ.get("PL004_SCRIPT") or
           "/workspace/repos/rocknix.worktrees/m7-pl004-dolphin-card/projects/ROCKNIX/packages/"
           "emulators/standalone/dolphin-sa/scripts/dolphin-save-paths")
CONTROL = BASE / "control/dolphin-save-paths"
KILLWRAP = BASE / "killwrap.py"
CARD = "MemoryCardA.USA.raw"
CARD_SIZE = 2 * 1024 * 1024 + 12345  # three 1 MiB writes: partial copies are reachable
SHIPPED = {"dsp_coef.bin": 4096, "dsp_rom.bin": 8192, "font-licenses.txt": 1165,
           "font_japanese.bin": 25962, "font_western.bin": 6478}
LEFTOVER = re.compile(r".*\.dolphin-(old|new)$")
CASES = ["a", "a-upstream", "a-samefs", "b", "b-upstream", "c", "c-equal",
         "d1", "d2", "e1", "e2", "e3", "e4", "f", "g1", "g2", "g3", "g4", "h"]


def h(data):
    return hashlib.sha256(data).hexdigest()


def fsha(path):
    return h(Path(path).read_bytes())


def short(digest):
    return digest[:12]


class Fixture:
    def __init__(self, storage):
        self.storage = storage
        self.conf = storage / ".config/dolphin-emu"
        self.gc = self.conf / "GC"
        self.roms = storage / "roms"
        self.bios_gc = self.roms / "bios/GC"
        self.card = self.gc / CARD
        self.canonical = self.bios_gc / CARD
        self.lock = storage.parent / "lock"
        self.err = storage.parent / "launch_error.log"
        self.seed = {}

    def reset(self):
        for path in (self.storage / ".config", self.storage / ".local"):
            if path.is_symlink() or path.exists():
                shutil.rmtree(path)
        for child in self.roms.iterdir():  # the mount point itself stays
            if child.is_dir() and not child.is_symlink():
                shutil.rmtree(child)
            else:
                child.unlink()

    def build(self, shape="minimal", card=True):
        self.reset()
        self.gc.mkdir(parents=True)
        (self.conf / "Dolphin.ini").write_text("[General]\n")
        (self.conf / "GFX.ini").write_text("[Settings]\n")
        self.seed = {"shipped": {}}
        for name, size in SHIPPED.items():
            data = os.urandom(size)
            (self.gc / name).write_bytes(data)
            self.seed["shipped"][name] = h(data)
        if card:
            data = os.urandom(CARD_SIZE)
            self.card.write_bytes(data)
            self.seed["card"] = h(data)
        if shape == "upstream":
            # What upstream's launchers leave: roms/bios/GC copied from the
            # config GC folder, region and state links, the card created by
            # Dolphin after the launch that made those links.
            self.bios_gc.mkdir(parents=True)
            for name in SHIPPED:
                shutil.copy2(self.gc / name, self.bios_gc / name)
            for region in ("EUR", "JAP", "USA"):
                (self.bios_gc / region).mkdir()
                (self.gc / region).symlink_to(self.bios_gc / region)
            (self.roms / "savestates/gamecube").mkdir(parents=True)
            (self.conf / "StateSaves").symlink_to(self.roms / "savestates/gamecube")
            (self.storage / ".local/share").mkdir(parents=True)
            (self.storage / ".local/share/dolphin-emu").symlink_to(self.conf)

    def run(self, script, phase, system, kill=None, env=None):
        if self.err.exists():
            self.err.unlink()
        command = [sys.executable, "-I", "-S", "-B"]
        if kill is not None:
            command += [str(KILLWRAP), str(script), str(kill)]
        else:
            command += [str(script)]
        command += [phase, system, "--storage", str(self.storage), "--lock", str(self.lock),
                    "--error-file", str(self.err)]
        environment = dict(os.environ, LANGUAGE="en")
        environment.update(env or {})
        result = subprocess.run(command, capture_output=True, text=True, env=environment, timeout=120)
        error = self.err.read_text() if self.err.exists() else ""
        return result.returncode, result.stderr, error

    def launch(self, script, system):
        # As the launchers do: check, and only on success prepare.
        rc, err, msg = self.run(script, "check", system)
        if rc != 0:
            return "check", rc, err, msg
        rc, err, msg = self.run(script, "prepare", system)
        return "prepare", rc, err, msg

    def kind(self, path):
        if path.is_symlink():
            return "link"
        if not path.exists():
            return "absent"
        return "dir" if path.is_dir() else "file"

    def leftovers(self):
        found = []
        for base, dirs, files in os.walk(self.storage):
            for name in dirs + files:
                if LEFTOVER.fullmatch(name):
                    found.append(str(Path(base, name).relative_to(self.storage)))
        return sorted(found)

    def state(self):
        def k(path):
            value = self.kind(path)
            if value == "file":
                return "file:" + short(fsha(path))
            if value == "link":
                return "link->" + os.readlink(path).replace(str(self.storage), "<S>")
            return value
        parts = ["S=" + k(self.card), "C=" + k(self.canonical)]
        for path in sorted(self.gc.glob(".MemoryCard*")):
            parts.append("K=" + path.name.split(".")[4] + ":" + k(path))
        if self.bios_gc.is_dir():
            for path in sorted(self.bios_gc.glob(".MemoryCard*")):
                parts.append("T=" + k(path))
            if (self.bios_gc / ".Triforce.dolphin-new").exists():
                parts.append("triforce-stage")
        if (self.roms / "bios/.GC.dolphin-new").exists():
            parts.append("GC-stage")
        return " ".join(parts)

    def intact(self):
        # The seed's bytes are at the first name, the kept second name, or
        # behind a finished link; any one is enough for "data intact".
        want = self.seed["card"]
        if self.kind(self.card) == "file" and fsha(self.card) == want:
            return "at-first-name"
        for path in self.gc.glob(".MemoryCard*.dolphin-old"):
            if self.kind(path) == "file" and fsha(path) == want:
                return "at-second-name"
        if (self.kind(self.card) == "link" and Path(os.readlink(self.card)) == self.canonical
                and self.kind(self.canonical) == "file" and fsha(self.canonical) == want):
            return "behind-link"
        return None

    def adopted(self, minimal=True):
        problems = []
        if self.kind(self.card) != "link" or Path(os.readlink(self.card)) != self.canonical:
            problems.append("config card is %s, not a link to the canonical card" % self.kind(self.card))
        if self.kind(self.canonical) != "file" or fsha(self.canonical) != self.seed["card"]:
            problems.append("canonical card missing or bytes differ")
        elif fsha(self.card) != self.seed["card"]:
            problems.append("bytes read through the link differ")
        if self.leftovers():
            problems.append("leftovers: %s" % self.leftovers())
        for stage in (self.roms / "bios/.GC.dolphin-new", self.bios_gc / ".Triforce.dolphin-new"):
            if stage.exists() or stage.is_symlink():
                problems.append("stage left: %s" % stage)
        for name, digest in self.seed["shipped"].items():
            if fsha(self.gc / name) != digest:
                problems.append("config resource changed: " + name)
            if fsha(self.bios_gc / name) != digest:
                problems.append("canonical resource wrong: " + name)
        return problems


STORAGE = [""]


def show(label, outcome):
    phase, rc, err, msg = outcome
    lines = msg.replace(STORAGE[0], "<S>").splitlines()
    first = lines[3] if len(lines) > 3 else ""
    print("  %-8s %s exit %d%s" % (label, phase, rc, ("  | " + first[:110]) if rc else ""))
    for line in lines[4:]:
        print("  %-8s   path: %s" % ("", line))


def verdict(ok, text):
    print(("  PASS " if ok else "  FAIL ") + text)
    return ok


def fresh(fx, shape="minimal"):
    fx.build(shape)
    return fx


def case_adopt(fx, system, shape):
    # a / b: control refuses; fix adopts, links, verifies, leaves nothing.
    ok = True
    fresh(fx, shape)
    print("  seed card sha256 %s (%d bytes); config dev %d, roms dev %d"
          % (short(fx.seed["card"]), CARD_SIZE, os.stat(fx.conf).st_dev, os.stat(fx.roms).st_dev))
    out = fx.launch(CONTROL, system)
    show("control", out)
    ok &= verdict(out[1] == 250 and "needs attention" in out[3] and fx.intact() == "at-first-name",
                  "control refuses with exit 250, card untouched at its first name")
    out = fx.launch(FIX, system)
    show("fix", out)
    print("  after fix: " + fx.state())
    problems = fx.adopted()
    ok &= verdict(out[0] == "prepare" and out[1] == 0 and not problems,
                  "fix exit 0; link to roms/bios/GC/%s; sha256 equal to seed; no second name or temporary left %s"
                  % (CARD, problems or ""))
    return ok


def case_conflict(fx, system, equal):
    ok = True
    fresh(fx)
    fx.bios_gc.mkdir(parents=True)
    data = fx.card.read_bytes() if equal else os.urandom(CARD_SIZE - 7)
    fx.canonical.write_bytes(data)
    before = (fsha(fx.card), fsha(fx.canonical))
    print("  config card %s, canonical card %s" % (short(before[0]), short(before[1])))
    for label, script in (("control", CONTROL), ("fix", FIX)):
        out = fx.launch(script, system)
        show(label, out)
        prepared = fx.run(script, "prepare", system)
        print("  %-8s prepare (direct) exit %d" % (label, prepared[0]))
        after = (fx.kind(fx.card), fx.kind(fx.canonical), fsha(fx.card), fsha(fx.canonical))
        ok &= verdict(out[1] == 250 and prepared[0] == 250 and after == ("file", "file", *before)
                      and not fx.leftovers() and "needs attention" in out[3],
                      "%s refuses (check and prepare), both cards unchanged, nothing moved" % label)
    return ok


def case_sweep(fx, system, shape, nested):
    # d: die before every state-changing call of a prepare, then run the
    # real launch sequence and require it to finish with the bytes intact.
    ok = True
    total = None
    rows = 0
    for n in range(1, 1000):
        fresh(fx, shape)
        rc, err, _ = fx.run(FIX, "prepare", system, kill=n)
        if rc == 0 and "COMPLETED" in err:
            total = n - 1
            print("  run completes after %d state-changing calls; swept kill points 1..%d" % (total, total))
            break
        event = next((line for line in err.splitlines() if line.startswith("KILLED")), "no kill line")
        state = fx.state()
        intact = fx.intact()
        out = fx.launch(FIX, system)
        problems = fx.adopted()
        good = rc == 137 and intact is not None and out[1] == 0 and not problems
        rows += 1
        print("  N=%-3d %-62s | %-72s | data %-14s | next: %s %d %s"
              % (n, event.replace("KILLED before event %d: " % n, "")[:62].replace(str(fx.storage), "<S>"),
                 state[:72], intact, out[0], out[1], "OK" if good else "FAIL %s" % problems))
        ok &= good
        if nested and good and ("K=" in state or "T=" in state or "stage" in state):
            ok &= nested_sweep(fx, system, shape, n)
    ok &= verdict(total is not None and rows == total and ok,
                  "every one of %s kill points: data intact after the kill, next launch exit 0, adopted" % total)
    return ok


def nested_sweep(fx, system, shape, first):
    # Kill the recovery run too, at each of its own calls, then recover again.
    ok = True
    count = 0
    for m in range(1, 1000):
        fresh(fx, shape)
        fx.run(FIX, "prepare", system, kill=first)
        rc, err, _ = fx.run(FIX, "prepare", system, kill=m)
        if rc == 0 and "COMPLETED" in err:
            break
        intact = fx.intact()
        out = fx.launch(FIX, system)
        problems = fx.adopted()
        count += 1
        if not (rc == 137 and intact and out[1] == 0 and not problems):
            ok = False
            print("      nested N=%d M=%d FAIL state=%s intact=%s next=%s %s"
                  % (first, m, fx.state(), intact, out[1], problems))
    print("      nested: killed the recovery of N=%d at each of its %d calls; %s"
          % (first, count, "all recovered" if ok else "FAILURES above"))
    return ok


def case_stage(fx, variant):
    ok = True
    fresh(fx)
    if variant == "e1":
        stage = fx.roms / "bios/.GC.dolphin-new"
        stage.mkdir(parents=True, mode=0o700)
        (stage / "dsp_coef.bin").write_bytes((fx.gc / "dsp_coef.bin").read_bytes()[:1000])
        print("  leftover roms/bios/.GC.dolphin-new (partial copy), roms/bios/GC absent")
    elif variant == "e2":
        fx.bios_gc.mkdir(parents=True)
        for name in SHIPPED:
            shutil.copy2(fx.gc / name, fx.bios_gc / name)
        stage = fx.bios_gc / ".Triforce.dolphin-new"
        stage.mkdir(mode=0o700)
        (stage / "partial").write_bytes(b"x" * 10)
        print("  leftover roms/bios/GC/.Triforce.dolphin-new, roms/bios/GC/Triforce absent")
    elif variant == "e3":
        fx.bios_gc.mkdir(parents=True)
        for name in SHIPPED:
            shutil.copy2(fx.gc / name, fx.bios_gc / name)
        stage = fx.roms / "bios/.GC.dolphin-new"
        stage.mkdir(mode=0o700)
        (stage / "keep-me").write_bytes(b"y" * 10)
        print("  leftover roms/bios/.GC.dolphin-new while roms/bios/GC exists (must stay refused)")
    else:
        other = fx.storage / "elsewhere"
        other.mkdir(exist_ok=True)
        (other / "keep-me").write_bytes(b"z" * 10)
        (fx.roms / "bios").mkdir(parents=True)
        stage = fx.roms / "bios/.GC.dolphin-new"
        stage.symlink_to(other)
        print("  roms/bios/.GC.dolphin-new is a symlink to a folder (must stay refused)")
    if variant in ("e1", "e2"):
        out = fx.launch(CONTROL, "gamecube")
        show("control", out)
        ok &= verdict(out[1] == 250 and stage.exists(), "control refuses on the leftover stage")
        out = fx.launch(FIX, "gamecube")
        show("fix", out)
        problems = fx.adopted()
        triforce = fx.kind(fx.bios_gc / "Triforce")
        ok &= verdict(out[1] == 0 and not stage.exists() and not problems and triforce == "dir",
                      "fix removes the stage, seeds roms/bios/GC (%s), Triforce=%s, card adopted %s"
                      % ("shipped files byte-equal" if not problems else problems, triforce, problems or ""))
    else:
        before = sorted(p.name for p in (stage.iterdir() if stage.is_dir() else []))
        out = fx.launch(FIX, "gamecube")
        show("fix", out)
        ok &= verdict(out[1] == 250 and (stage.exists() or stage.is_symlink())
                      and sorted(p.name for p in stage.iterdir()) == before
                      and fx.intact() == "at-first-name",
                      "fix still refuses; stage and card untouched")
    return ok


def snapshot(root):
    result = {}
    for base, dirs, files in os.walk(root):
        for name in sorted(dirs + files):
            path = Path(base, name)
            st = path.lstat()
            entry = [oct(st.st_mode), st.st_mtime_ns, st.st_ino]
            if path.is_symlink():
                entry.append(os.readlink(path))
            elif path.is_file():
                entry.append(fsha(path))
            result[str(path.relative_to(root))] = entry
    return result


def case_idempotent(fx):
    ok = True
    fresh(fx)
    out = fx.launch(FIX, "gamecube")
    show("fix", out)
    before = snapshot(fx.storage)
    for system in ("gamecube", "gamecube"):
        again = fx.launch(FIX, system)
        show("again", again)
        ok &= again[1] == 0
    after = snapshot(fx.storage)
    changed = sorted(k for k in set(before) | set(after) if before.get(k) != after.get(k))
    print("  %d entries compared (mode, mtime_ns, inode, link target or sha256)" % len(before))
    return verdict(ok and out[1] == 0 and not changed and not fx.adopted(),
                   "second and third runs exit 0 and change nothing %s" % (changed or ""))


def case_ownership(fx, variant):
    ok = True
    fresh(fx)
    fx.bios_gc.mkdir(parents=True)
    for name in SHIPPED:
        shutil.copy2(fx.gc / name, fx.bios_gc / name)
    card_bytes = fx.card.read_bytes()
    if variant == "g1":
        # A second-name file whose number is not its own inode: not ours.
        ino = fx.card.lstat().st_ino
        wrong = fx.gc / (".%s.%d.dolphin-old" % (CARD, ino + 1))
        os.rename(fx.card, wrong)
        print("  only %s exists (number is not its inode)" % wrong.name)
        watch = [wrong]
    elif variant == "g2":
        stray = fx.bios_gc / (".%s.%d.dolphin-new" % (CARD, fx.card.lstat().st_ino))
        stray.write_bytes(card_bytes[:5000])
        print("  raw config card plus a staged-name file with no kept original")
        watch = [stray, fx.card]
    elif variant == "g3":
        kept = fx.gc / (".%s.%d.dolphin-old" % (CARD, fx.card.lstat().st_ino))
        os.rename(fx.card, kept)
        fx.canonical.write_bytes(os.urandom(4096))
        print("  proven kept original, canonical card with other bytes (e.g. roms card swapped)")
        watch = [kept, fx.canonical]
    else:
        kept = fx.gc / (".%s.%d.dolphin-old" % (CARD, fx.card.lstat().st_ino))
        os.rename(fx.card, kept)
        fx.card.write_bytes(os.urandom(4096))
        print("  proven kept original, and a new raw card at the first name")
        watch = [kept, fx.card]
    before = {str(p): (fx.kind(p), fsha(p)) for p in watch}
    out = fx.launch(FIX, "gamecube")
    show("fix", out)
    after = {str(p): (fx.kind(p), fsha(p)) for p in watch}
    # The refusal must name the path that blocks (the first watched one).
    listed = str(watch[0]).replace(str(fx.storage), "") in out[3]
    ok &= verdict(out[1] == 250 and before == after and fx.kind(fx.canonical) in ("absent", "file")
                  and (variant == "g3" or fx.kind(fx.canonical) == "absent"),
                  "refused, nothing moved or removed; message names the paths: %s" % listed)
    return ok


def case_french(fx):
    fresh(fx)
    kept = fx.gc / (".%s.%d.dolphin-old" % (CARD, fx.card.lstat().st_ino))
    os.rename(fx.card, kept)
    fx.card.write_bytes(os.urandom(64))
    rc, err, msg = fx.run(FIX, "check", "gamecube", env={"LANGUAGE": "fr"})
    print("  error file (LANGUAGE=fr), storage prefix shown as <S>:")
    for line in msg.replace(str(fx.storage), "<S>").splitlines():
        print("    | " + line)
    ok = verdict(rc == 250 and "nécessitent votre attention" in msg and "DOLPHIN N’A PAS DÉMARRÉ" in msg,
                 "refusal is translated; paths are data and untranslated")
    # The display break the native message needs, on the device's own paths.
    namespace = {"__name__": "under_test"}
    exec(compile(FIX.read_bytes(), str(FIX), "exec"), namespace)
    samples = ["/storage/.config/dolphin-emu/GC/MemoryCardA.USA.raw",
               "/storage/.config/dolphin-emu/GC/.MemoryCardA.USA.raw.1234567.dolphin-old",
               "/storage/roms/bios/GC/.MemoryCardA.USA.raw.1234567.dolphin-new",
               "/storage/roms/bios/GC/MemoryCardA.USA.raw",
               "/storage/roms/bios/.GC.dolphin-new"]
    for sample in samples:
        print("  visible_path %-72s -> %r" % (sample, namespace["visible_path"](sample)))
    broken = [namespace["visible_path"](x).count("\n") for x in samples]
    return ok & verdict(broken == [1, 1, 1, 0, 0],
                        "the card and the two reserved card names break at their final slash; others unchanged")


def inner(case, storage):
    STORAGE[0] = str(storage)
    fx = Fixture(storage)
    if case in ("a", "a-samefs"):
        return case_adopt(fx, "gamecube", "minimal")
    if case == "a-upstream":
        return case_adopt(fx, "gamecube", "upstream")
    if case == "b":
        return case_adopt(fx, "wii", "minimal")
    if case == "b-upstream":
        return case_adopt(fx, "wii", "upstream")
    if case == "c":
        return case_conflict(fx, "gamecube", equal=False) & case_conflict(fx, "wii", equal=False)
    if case == "c-equal":
        return case_conflict(fx, "gamecube", equal=True)
    if case == "d1":
        return case_sweep(fx, "gamecube", "minimal", nested=True)
    if case == "d2":
        return case_sweep(fx, "wii", "upstream", nested=True)
    if case == "d2-flat":
        return case_sweep(fx, "wii", "upstream", nested=False)
    if case in ("e1", "e2", "e3", "e4"):
        return case_stage(fx, case)
    if case == "f":
        return case_idempotent(fx)
    if case in ("g1", "g2", "g3", "g4"):
        return case_ownership(fx, case)
    if case == "h":
        return case_french(fx)
    raise SystemExit("unknown case " + case)


TITLES = {
    "a": "prepare gamecube, raw config card, roms on another filesystem (tmpfs), roms/bios absent",
    "a-upstream": "prepare gamecube on the tree upstream's launcher leaves (region/state links, bios/GC present)",
    "a-samefs": "as a, roms a bind mount on the same filesystem as the config folder",
    "b": "prepare wii, same seed as a",
    "b-upstream": "prepare wii on the upstream-shaped tree",
    "c": "card in both places, different bytes (gamecube, then wii)",
    "c-equal": "card in both places, identical bytes",
    "d1": "kill before every state-changing call, gamecube, minimal tree (seeding + adoption), nested",
    "d2": "kill before every state-changing call, wii, upstream-shaped tree, nested",
    "d2-flat": "as d2, without the nested recovery sweep (used for the mutant control)",
    "e1": "F-D2b-03: leftover roms/bios/.GC.dolphin-new, roms/bios/GC absent",
    "e2": "F-D2b-03: leftover roms/bios/GC/.Triforce.dolphin-new, Triforce absent",
    "e3": "F-D2b-03 negative: leftover .GC.dolphin-new but roms/bios/GC present",
    "e4": "F-D2b-03 negative: .GC.dolphin-new is a symlink",
    "f": "idempotence: runs after success change nothing",
    "g1": "ownership: second-name file whose number is not its inode",
    "g2": "ownership: staged-name file with no kept original",
    "g3": "ownership: kept original, canonical holds other bytes",
    "g4": "ownership: kept original plus a new card at the first name",
    "h": "refusal message in French with a reserved path",
}


def outer(selected):
    runs = BASE / "runs"
    if runs.exists():
        shutil.rmtree(runs)
    failed = []
    for case in selected:
        root = runs / case
        storage = root / "storage"
        (storage / "roms").mkdir(parents=True)
        mount = (["--bind", str(storage / "roms"), str(storage / "roms")] if case.endswith("samefs")
                 else ["--tmpfs", str(storage / "roms")])
        print("== %s: %s" % (case, TITLES[case]), flush=True)
        result = subprocess.run(["bwrap", "--dev-bind", "/", "/", *mount, "--",
                                 sys.executable, "-I", "-B", __file__, "--inner", case, str(storage)],
                                timeout=3600)
        if result.returncode != 0:
            failed.append(case)
        print(flush=True)
    print("SUMMARY: %d cases, %s" % (len(selected), "all PASS" if not failed else "FAILED: " + " ".join(failed)))
    return 1 if failed else 0


if __name__ == "__main__":
    if len(sys.argv) > 1 and sys.argv[1] == "--inner":
        sys.exit(0 if inner(sys.argv[2], Path(sys.argv[3])) else 1)
    sys.exit(outer(sys.argv[1:] or CASES))
