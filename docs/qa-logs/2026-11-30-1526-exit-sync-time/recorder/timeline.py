# Print one exit's timeline from rec.jsonl, t=0 at the kill helper's start.
import json, sys
rows = [json.loads(l) for l in open(sys.argv[1])]
win = float(sys.argv[2]) if len(sys.argv) > 2 else 12.0
anchor_pat = sys.argv[3] if len(sys.argv) > 3 else "/tmp/ttp-kill"
k = [r for r in rows if r["ev"] == "new" and r["cmd"].startswith(anchor_pat)]
if not k:
    sys.exit("no anchor process")
out = []
for a in k:
    t0 = a["start"]
    print("=== anchor pid %d cmd %r start %.2f (seen %.3f)" % (a["pid"], a["cmd"], t0, a["t"]))
    starts = {}
    for r in rows:
        if r["ev"] == "new":
            starts[r["pid"]] = r
    for r in rows:
        if r["ev"] == "new" and -1.0 <= r["start"] - t0 <= win:
            print("%+7.3f  start  pid %-5d ppid %-5d %-16s %s" % (r["start"] - t0, r["pid"], r["ppid"], r["comm"], r["cmd"][:150]))
        elif r["ev"] == "gone" and -1.0 <= r["t"] - t0 <= win:
            print("%+7.3f  end    pid %-5d (started %+.3f) %s" % (r["t"] - t0, r["pid"], r["start"] - t0, r["comm"]))
        elif r["ev"] == "stamp" and -1.0 <= r["t"] - t0 <= win:
            print("%+7.3f  STAMP  %s" % (r["t"] - t0, r["body"]))
