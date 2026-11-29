# #1526 PL-030: a capture whose journal cannot be written fails, rather than reporting nothing changed

**Can this be done on the VM?** Yes, and it was done on the build host. `tools/last-good-scripts-test` A8 runs `cloud_capture` whole in its bwrap sandbox, with jq, `cloud_saves_root` and a device id stub. A full card is stood in for by a preload shim (`failops.c`, built at run time). The shim fails every append-open of the capture's operation journal with ENOSPC and lets its creation through. bash opens a `>>` redirection with the exported `open`, so the preload reaches it; a shim on `write` would not, because the `printf` builtin writes through stdio's internal path. This is a synthetic input, and a real full card on the rebuilt image is the last proof. Nothing ran on a handheld or in a person's cloud.

**The fix.** `8c0d480e5d` on `feature/m7-audit-fixes-20261129`:
- The journal's creation now refuses the run when it fails.
- `emit_op` marks the run when an op is empty (a render that failed) or its append fails.
- STEP 9 then finishes 1 (`journal-write-failed`), with the reason in the log.

| | The control (`--old` at `4260f1c848`) | The fix |
| --- | --- | --- |
| A save played again, the journal's appends failing | rc 0, stamp 0: "nothing changed", nothing recorded | rc 1, stamp 1, the log says "an operation could not be written to the journal" |
| The next capture with a working journal | records the save | records the save |
| The whole suite | 1317 PASS, exactly that check FAIL | 1318 PASS, 0 FAIL |

Both runs finished at 22:17 and 22:26 UTC (the rc files' times). The case's lines and each run's summary are here.
