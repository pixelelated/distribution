# QA-only recorder for #1526's exit-time question, run on a QA guest.
# Every 10 ms: new processes (kernel start time, ppid, comm, masked argv),
# processes gone, and the last-sync-exit stamp changing, on CLOCK_MONOTONIC
# (the journal's short-monotonic clock). Stops at a stop file or after
# argv[1] seconds.
import os, re, sys, time, json
D = "/storage/qa-exit-time"
OUT, STOP = D + "/rec.jsonl", D + "/rec.stop"
MAXT = float(sys.argv[1]) if len(sys.argv) > 1 else 900.0
STAMP = "/storage/.cache/cloud_sync/last-sync-exit"
TCK = os.sysconf("SC_CLK_TCK")
MASK = re.compile(rb"((token|key|passw[a-z]*|psk|user)[=:])[^ \x00]*", re.I)
fd = os.open(OUT, os.O_WRONLY | os.O_APPEND | os.O_CREAT, 0o600)
def w(d):
    os.write(fd, (json.dumps(d) + "\n").encode())
def info(pid):
    with open("/proc/%s/stat" % pid, "rb") as f:
        s = f.read()
    r = s.rfind(b")")
    comm = s[s.find(b"(") + 1:r].decode(errors="replace")
    fl = s[r + 2:].split()
    with open("/proc/%s/cmdline" % pid, "rb") as f:
        c = f.read(400)
    c = MASK.sub(rb"\1***", c).replace(b"\x00", b" ").strip().decode(errors="replace")
    return int(fl[1]), int(fl[19]) / TCK, comm, c
me = str(os.getpid())
known = {}
t_end = time.monotonic() + MAXT
st_last = None
w({"t": time.monotonic(), "boot": time.clock_gettime(time.CLOCK_BOOTTIME), "real": time.time(), "ev": "start"})
first = True
while not os.path.exists(STOP) and time.monotonic() < t_end:
    now = time.monotonic()
    pids = set(p for p in os.listdir("/proc") if p.isdigit())
    for p in pids - set(known):
        if p == me:
            continue
        try:
            ppid, start, comm, c = info(p)
        except (OSError, IndexError, ValueError):
            continue
        known[p] = (start, comm)
        if not first:
            w({"t": now, "ev": "new", "pid": int(p), "ppid": ppid, "start": start, "comm": comm, "cmd": c})
    for p in set(known) - pids:
        start, comm = known.pop(p)
        w({"t": now, "ev": "gone", "pid": int(p), "start": start, "comm": comm})
    first = False
    try:
        st = os.stat(STAMP)
        key = (st.st_mtime_ns, st.st_size)
    except OSError:
        key = None
    if key != st_last:
        try:
            with open(STAMP) as f:
                body = f.read().strip()
        except OSError:
            body = ""
        w({"t": now, "ev": "stamp", "mtime": None if key is None else key[0] / 1e9, "body": body})
        st_last = key
    time.sleep(0.01)
w({"t": time.monotonic(), "boot": time.clock_gettime(time.CLOCK_BOOTTIME), "real": time.time(), "ev": "stop"})
