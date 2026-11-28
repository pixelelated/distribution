# #1506 criterion 3: a failed suite is re-run and classified

Can this be done on the VM? Yes. This is the host runner, on `vm-pair`'s guests from two PC images: build 26 (`6169621a4b`), the image under test, and the previous device build (`43d0bc3bf4`). The runs were made on 2026-11-28 between 18:19 and 18:31 UTC (`times.txt`). Nothing ran on a handheld or in a person's cloud. The friction stub went to a scratch log.

## How the runner classifies

After every suite has run, each failed suite runs again. The report gains a section, "Re-runs of the failed suites", with one verdict line per suite:
- **A host suite** runs again on the same tree. It passes: **intermittent**. It fails: **the test or the host**, because a host suite reads no image.
- **A guest suite** runs again on a fresh guest of this image. It passes: **intermittent**. It fails, so it runs on the last image it passed on:
  - that image is `--last-good <img.gz>` if given;
  - otherwise it is found in the newest earlier report whose row for the suite is PASS, from another build, with the image file still on disk.

  It passes there: **this image**. It fails there too: **the test or the host**. No such image: **this image, or the test or the host**, said as that.
- **No fresh guest can be made**, because the run had no image (`--skip-up`) or ran on guest d: **not classified**, with the reason.

Before the first re-run, the run's own guest disk moves to `/workspace/artifacts/rocknix-images/vm-qa-kept-disks/`, outside the RAM-backed `/tmp`. The next run on that guest removes it. A re-run that fails keeps its own `<suite>-guest/` evidence. The re-runs come last because they replace the guests, and the report says so. The run's exit status is unchanged: a failure that turned out intermittent still fails the run.

## The constructions (`run.sh`)

`--only probe` runs `VM_QA_PROBE`, a host command with the guest's port and key in its environment. It is opt-in, like `link`, and never in the default run.

| Run | Image | Probe | Verdict line in its report |
| --- | --- | --- | --- |
| 0, history | `43d0bc3bf4` | `exit 0` | `probe` PASS: the earlier report the classifier later finds |
| I | `6169621a4b` | fails the first time only (a host-side marker) | **intermittent**: it passed on a fresh guest of this image |
| T | `6169621a4b` | fails when the guest's BUILD_ID is `6169621a4b` | **this image**: failed again on a fresh guest of this image and passed on 43d0bc3bf4 |
| H | `6169621a4b` | always fails | **the test or the host**: failed again here and on 43d0bc3bf4, where it had passed before |
| S | none (`--skip-up`) | always fails | **not classified**: no fresh guest could be started |

- **Each re-run log shows what ran** (`*-rerun.log`, `*-last-good.log`):
  - T's re-run read `guest build 6169621a4b…`, and its last-good run read `guest build 43d0bc3bf4…` and passed.
  - H's two logs both say `constructed: fails on every image`.
- **The last-good image was found, not given.** No run passed `--last-good`. T and H found run 0's report (`0-report.md`), whose image file names `43d0bc3bf4`.
- **Kept disks.** Each run removed the previous run's kept disk on guest a, and printed the path (`T-this-image.out`, line 1). After S, the folder is empty.
- **The control is the unchanged runner.** On #1506 criterion 2's constructed `walks` failure, its report (`docs/qa-logs/2026-11-28-1506-guest-evidence/F-report-control-old.md`) ends at the FAILED footer, with no re-run and no verdict. It has no `probe` suite, so it could not run these constructions.

## Not in this criterion

- **Each suite's own failure lines** (observed beside expected) are criterion 1.
- **The re-run of a suite that needs state an earlier suite made** runs alone on a fresh guest, as the issue asks. If such a suite fails only after another suite, the verdict reads intermittent, and its log beside the main run's log is where the difference shows.
