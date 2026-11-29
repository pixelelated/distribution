# QA-only: every 100 ms, which of the watched programs are running, with
# CLOCK_BOOTTIME. Writes a line only when the set changes. Stops when
# /storage/qa-pl061/sampler.stop exists.
import os, time, json
WATCH = {"cloud_capture": b"cloud_capture", "cloud_backup": b"cloud_backup", "rclone": b"rclone",
         "retroarch": b"/usr/bin/retroarch", "load": b"pl061-load"}
out = os.open("/storage/qa-pl061/procs.jsonl", os.O_WRONLY | os.O_APPEND | os.O_CREAT, 0o600)
me = str(os.getpid())
last = None
while not os.path.exists("/storage/qa-pl061/sampler.stop"):
    seen = set()
    for p in os.listdir("/proc"):
        if not p.isdigit() or p == me:
            continue
        try:
            with open("/proc/%s/cmdline" % p, "rb") as f:
                c = f.read(512)
        except OSError:
            continue
        for k, v in WATCH.items():
            if v in c:
                seen.add(k)
    now = sorted(seen)
    if now != last:
        os.write(out, (json.dumps({"t": time.clock_gettime(time.CLOCK_BOOTTIME), "running": now}) + "\n").encode())
        last = now
    time.sleep(0.1)
