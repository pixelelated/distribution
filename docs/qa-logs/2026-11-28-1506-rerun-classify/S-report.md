# vm-qa on 43d0bc3bf4

started 2026-11-28 18:30 UTC, guest a at :10022, cloud webdav (port 9010, hash=none modtime=no commit=partial bucket=no), image (already up), display: GL through virgl on /dev/dri/renderD129

| suite | result | time | log |
| --- | --- | --- | --- |
| probe | FAIL (1) | 0s | `probe.log`, `probe-guest/` |

**FAILED** -- 1 suite(s) failed; see the logs beside this file.

finished 2026-11-28 18:30 UTC

renderer: (no RetroArch launch log on the guest) -- the guest's Mesa, from the launch log; display: GL through virgl on /dev/dri/renderD129

## Re-runs of the failed suites (#1506)

- `probe`: **not classified**: no fresh guest could be started, because the run was given no image (--skip-up) or ran on guest d, which vm-pair does not start. Logs: none.
