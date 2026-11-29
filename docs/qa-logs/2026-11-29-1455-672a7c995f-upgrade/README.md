# #1455: the upgrade from the RG SP's and the Nova's build (`672a7c995f`) to build 29 (`ab3dc40407`)

- **The start image:** the PC image of `672a7c995f`, built 06:26:59-09:30:54 UTC (run `20261129T062659Z-d56d115a`, 654/654, rc 0). `image-acceptance-672.txt` has 21 PASS and the two PC-only bootloader FAILs build 29 also has (#1523 owns the tool's PC checks).
- **01-round-copy** (the round's tool) and **02-next-copy** (next's tool) each ended RESULT FAIL on one check, both test-side (#1524):
  - the round's copy compared `cloud_remote list` whole-line, and #1489 added a fifth column;
  - next's copy read the selection baseline before the old image itself published a selection, which #1465 had fixed in the round's copy only.
  Every other check passed (36 and 42).
- **04-next-merged:** next's tool with both copies merged and C05 comparing three columns (`006d2f1965`, #1524). It ended RESULT PASS, rc 0, 52 checks, with one NOTE (the start image already had the new save rules).
- **`rc-preflight-upgrade-start.txt`:** PASS for all three test devices: the RG35XX SP from `bcc866f1f3`, and the RG SP and the Nova from `672a7c995f`.
- Logs are masked, not filtered, so every PASS and FAIL line is kept.
