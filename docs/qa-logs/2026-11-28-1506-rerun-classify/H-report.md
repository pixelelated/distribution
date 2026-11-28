# vm-qa on 6169621a4b

started 2026-11-28 18:27 UTC, guest a at :10022, cloud webdav (port 9010, hash=none modtime=no commit=partial bucket=no), image /workspace/repos/rocknix.worktrees/m7-round-x64-20261125/target/pixelelated-GENERIC_X64.x86_64-0.0.1-dev+20261128T014924Z.g6169621a4b93-from-ROCKNIX.img.gz, display: GL through virgl on /dev/dri/renderD129

| suite | result | time | log |
| --- | --- | --- | --- |
| probe | FAIL (1) | 0s | `probe.log`, `probe-guest/` |

**FAILED** -- 1 suite(s) failed; see the logs beside this file.

finished 2026-11-28 18:27 UTC

renderer: (no RetroArch launch log on the guest) -- the guest's Mesa, from the launch log; display: GL through virgl on /dev/dri/renderD129

## Re-runs of the failed suites (#1506)

- `probe`: **the test or the host**: it failed again on a fresh guest of this image (exit 1) and on 43d0bc3bf4 (/workspace/repos/rocknix.worktrees/m7-pc-43d0bc3b-20261125/target/pixelelated-GENERIC_X64.x86_64-0.0.1-from-ROCKNIX.img.gz, exit 1), where it had passed before. Logs: `probe-rerun/`, `probe-last-good/`.

The run's own guest disk was moved to /workspace/artifacts/rocknix-images/vm-qa-kept-disks/a-qa-6169621a4b-webdav-a-20261128-1827.qcow2 before the re-runs, and the next vm-qa run on guest a removes it. The guests now run the re-runs' images, not this run's.
