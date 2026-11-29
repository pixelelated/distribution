# #1526 PL-019: do ScreenScraper's media URLs carry the developer pair or the player's sign-in?
# One jeuInfos request with the QA account (values from the environment, never argv or output).
# Prints counts, the media hosts and the query parameter NAMES only.
import json, os, sys, urllib.parse, urllib.request
need = ["SS_QA_USER", "SS_QA_PASSWORD", "SS_QA_DEVID", "SS_QA_DEVPASSWORD"]
vals = {k: os.environ.get(k, "") for k in need}
if not all(vals.values()):
    print("CANNOT RUN: a QA value is missing"); sys.exit(2)
q = {"devid": vals["SS_QA_DEVID"], "devpassword": vals["SS_QA_DEVPASSWORD"], "softname": "pixelelated-qa",
     "output": "json", "ssid": vals["SS_QA_USER"], "sspassword": vals["SS_QA_PASSWORD"],
     "systemeid": "1", "romtype": "rom", "romnom": "Sonic The Hedgehog (USA, Europe).zip"}
url = "https://api.screenscraper.fr/api2/jeuInfos.php?" + urllib.parse.urlencode(q)
try:
    with urllib.request.urlopen(url, timeout=40) as r:
        status, body = r.status, r.read(4 * 1024 * 1024).decode("utf-8", "replace")
except Exception as e:
    print("REQUEST FAILED:", type(e).__name__, getattr(e, "code", "")); sys.exit(1)
print("HTTP", status, "bytes", len(body))
try:
    doc = json.loads(body)
except ValueError:
    print("NOT JSON; first 80 chars with digits masked:", "".join("#" if c.isdigit() else c for c in body[:80])); sys.exit(1)
urls = []
def walk(x):
    if isinstance(x, dict):
        for k, v in x.items():
            if k == "url" and isinstance(v, str): urls.append(v)
            else: walk(v)
    elif isinstance(x, list):
        for v in x: walk(v)
walk(doc.get("response", {}).get("jeu", {}).get("medias", []))
print("media urls:", len(urls))
hosts, names, hits = {}, {}, {k: 0 for k in need}
for u in urls:
    p = urllib.parse.urlparse(u)
    hosts[p.scheme + "://" + p.netloc] = hosts.get(p.scheme + "://" + p.netloc, 0) + 1
    for name, _ in urllib.parse.parse_qsl(p.query, keep_blank_values=True):
        names[name] = names.get(name, 0) + 1
    for k, v in vals.items():
        if v and (v in u or urllib.parse.quote(v, safe="") in u): hits[k] += 1
print("hosts:", hosts)
print("query parameter names (count of urls):", dict(sorted(names.items())))
print("urls containing each QA value:", hits)
raw_hits = {k: body.count(v) for k, v in vals.items() if v}
print("occurrences of each QA value anywhere in the response:", raw_hits)
