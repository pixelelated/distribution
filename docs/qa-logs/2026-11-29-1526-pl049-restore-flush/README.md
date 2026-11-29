# #1526 PL-049: the restore's copy and mark reach the card before the extraction

**Can this be done on the VM?** Partly. A power cut cannot be dropped on a guest at the exact moment the extraction starts. What the fix changes is the order of calls: flush the copy and the mark, then extract. That order is observable anywhere the script runs whole. `test.sh` runs the whole `backuptool` inside bwrap, as `tools/last-good-scripts-test` case b runs it. Shims for `sync` and `tar` log each call, then run the host's own. This is a synthetic input: it shows the order of calls, not data surviving a cut. Nothing ran on a handheld or in a person's cloud.

**Where it ran.** The build host, 2026-11-29 at 15:08 UTC. The fix is `770ee5db1d` on `feature/m7-audit-fixes-20261129`.

| Check | The round's `backuptool` | The fix |
| --- | --- | --- |
| 1. a restore runs and puts the backup's file back | ok | ok |
| 2. before the first extraction, the copy's `.partial` is flushed | no `sync` before extraction | `sync .../archive/<stamp>-PRE_RESTORE-...tar.gz.partial` |
| 3. then its folder | no | `sync /storage/roms/backup/archive` |
| 4. the mark's `.tmp` is flushed | no | `sync /storage/.config/.restore-in-progress.tmp` |
| 5. then its folder | no | `sync /storage/.config` |
| 6. a mark whose flush fails | extraction ran anyway | the restore stops before writing, rc 1, no mark left |
| 7. and says so | no | COULDN'T KEEP A COPY OF YOUR CURRENT SETTINGS, SO NOTHING WAS CHANGED |
| 8. a copy whose flush fails | extraction ran anyway | the restore stops the same way |

The round's script gets 7 of 8 wrong (`old.txt`); the fix gets 0 of 8 (`new.txt`). The input files' hashes are in `inputs.sha256`.

**The image's own `sync`.** The image's busybox 1.36.1 `sync`, run on the build host, flushed a named file (rc 0) and a named folder (rc 0), and refused a missing name (rc 1). The fix relies on all three.

**The suite.** `tools/last-good-scripts-test` case b carries checks 2 to 8 in three lines. It passed 1311 checks with 0 failures on the fix branch at 15:17 UTC.

**Not shown.** A real power cut during a restore, on a device's card.
