# Host-side: pair the wrapper's begin/end lines, tag overlap from the sampler,
# and print per-op statistics. Usage: analyse.py timings.jsonl [procs.jsonl] [label]
import json, sys, statistics
rows = [r for r in (json.loads(l) for l in open(sys.argv[1]) if l.strip()) if r["phase"] in ("begin", "end")]
procs = [json.loads(l) for l in open(sys.argv[2])] if len(sys.argv) > 2 and sys.argv[2] != "-" else []
label = sys.argv[3] if len(sys.argv) > 3 else ""
begins, calls = {}, []
for r in rows:
    if r["phase"] == "begin":
        begins[r["pid"]] = r
    else:
        b = begins.pop(r["pid"], r)
        calls.append(dict(b, **{k: r[k] for k in ("t1", "rc", "status", "reason") if k in r}))
for b in begins.values():
    calls.append(dict(b, t1=None, rc="NO-END", status=None))
def beside(a, z):
    if not procs or z is None:
        return set()
    out, cur = set(), set()
    for p in procs:
        if p["t"] <= a:
            cur = set(p["running"])
        elif p["t"] <= z:
            out |= set(p["running"])
    return (out | cur) - {"retroarch"}
for c in calls:
    spawn = c["parent_start"] if c.get("parent") == "timeout" else c["self_start"]
    c["spawn"] = spawn
    c["total"] = None if c["t1"] is None else c["t1"] - spawn
    c["startup"] = c["t0"] - c["self_start"]
    c["work"] = None if c["t1"] is None else c["t1"] - c["t0"]
    c["beside"] = sorted(beside(spawn, c["t1"]))
calls.sort(key=lambda c: c["t0"])
print("calls:", len(calls), label)
for op in ("clear", "policy", "begin", "bind", "authorize", "enter", "retire", "consume"):
    xs = [c for c in calls if c["op"] == op]
    if not xs:
        continue
    t = [c["total"] for c in xs if c["total"] is not None]
    w = [c["work"] for c in xs if c["work"] is not None]
    s = [c["startup"] for c in xs]
    bad = [c for c in xs if c["t1"] is None or c.get("status") not in (None, "CLEAR", "DECLARED", "READY", "BOUND", "AUTHORIZED", "RETIRED", "NOT_STARTED") or (c["rc"] not in (0, "exec"))]
    besides = sorted({x for c in xs for x in c["beside"]})
    print("%-9s n=%3d total min %.3f med %.3f max %.3f | interp start-up med %.3f max %.3f | work med %.3f max %.3f | not ok %d | beside %s"
          % (op, len(xs), min(t), statistics.median(t), max(t), statistics.median(s), max(s),
             statistics.median(w), max(w), len(bad), ",".join(besides) or "-"))
if "-v" in sys.argv:
    for c in calls:
        print("%9.3f %-9s total %s start-up %.3f status %s rc %s beside %s" % (c["t0"], c["op"], "%.3f" % c["total"] if c["total"] is not None else "NO-END", c["startup"], c.get("status"), c["rc"], ",".join(c["beside"]) or "-"))
