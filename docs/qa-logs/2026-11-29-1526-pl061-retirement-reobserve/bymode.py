# consume (and the exit-time calls) per driver mode: a call belongs to the
# cycle whose [t_launch, t_consumed] window holds its start.
import json, sys, statistics
rows = [r for r in (json.loads(l) for l in open(sys.argv[1]) if l.strip()) if r["phase"] in ("begin", "end")]
cycles = [json.loads(l) for l in open(sys.argv[2]) if l.strip()]
begins, calls = {}, []
for r in rows:
    if r["phase"] == "begin":
        begins[r["pid"]] = r
    else:
        b = begins.pop(r["pid"], r)
        calls.append(dict(b, t1=r.get("t1"), status=r.get("status"), rc=r.get("rc")))
for b in begins.values():
    calls.append(dict(b, t1=None, status="NO-END", rc=None))
for c in calls:
    spawn = c["parent_start"] if c.get("parent") == "timeout" else c["self_start"]
    c["total"] = None if c["t1"] is None else c["t1"] - spawn
for mode in dict.fromkeys(cy["mode"] for cy in cycles):
    cy = [x for x in cycles if x["mode"] == mode]
    for op in ("retire", "consume"):
        xs = [c for c in calls if c["op"] == op and any(x["t_launch"] <= c["t0"] <= x["t_consumed"] + 0.5 for x in cy)]
        t = [c["total"] for c in xs if c["total"] is not None]
        ends = [c for c in xs if c["t1"] is None]
        st = sorted({str(c["status"]) for c in xs})
        print("%-7s %-8s n=%d min %.3f median %.3f max %.3f  no-end %d  statuses %s  values %s"
              % (mode, op, len(xs), min(t), statistics.median(t), max(t), len(ends), st,
                 " ".join("%.3f" % v for v in t)))
    k2c = [x["t_consumed"] - x["t_kill"] for x in cy]
    print("%-7s kill->consume-end seen by driver (incl. 200 ms poll): median %.3f max %.3f" % (mode, statistics.median(k2c), max(k2c)))
