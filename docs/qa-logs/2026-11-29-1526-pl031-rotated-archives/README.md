# #1526 PL-031: a settings folder of rotated archives only is skipped, not COMPLETED

**Can this be done on the VM?** Yes, and it was done on the build host. `tools/last-good-scripts-test` runs `cloud_backup --yes --system-only` whole in its bwrap sandbox against a local rclone remote, in the PR fixture. Nothing ran on a handheld or in a person's cloud.

**PL-031 has two halves.**
- **The ES half** is ES `1fa1c97d6` (with PL-016): backuptool's `>>> why` lines now reach the transfer page, and its exit code still gates the upload.
- **The distribution half**, F-D5-09, was fixed by `432fdd044d`, PL-014's commit, which does not name PL-031. The round tested the settings folder with `ls -A` and uploaded only root-level archives. A folder holding only `archive/`, the rotated copies that never leave the device, went on with an empty list, sent nothing, said COMPLETED and wrote the stamp. `432fdd044d` added the branch that skips an empty list.

The third progress comment on #1526 counted PL-031 fixed from the ES commit alone; friction-log 23:32 UTC. The evidence derivation found it.

**The case** (`ea2fa7520f`). Only `archive/<date>-QA-ROCKNIX_SETTINGS.tar.gz` is in the settings folder. The stamp is set to a sentinel (`1700000000 0`) first, so a rewrite in the same second as the run before cannot pass for an untouched stamp.

| | The round (`BASE_REF=ab3dc40407 --old`) | The fix branch's head (`ea2fa7520f`) |
| --- | --- | --- |
| The run | rc 0, the stamp **rewritten as a success** (`1795996957 0`): a run that sent nothing was recorded as one that did | rc 0, `Settings backup: SKIPPED - NOTHING TO SEND YET`, the stamp left at the sentinel |
| The whole suite | the round fails every case added since it; only this case's line is cited here | 1360 PASS, 0 FAIL, rc file 23:57:35 UTC |

The control's summary field shows the round's first matching line, `SENDING YOUR SETTINGS BACKUP`; the stamp is the evidence. The lines are in `cases.txt`.

**Already written:** stamps. A device whose settings run reported COMPLETED over an archive-only folder holds a `last-settings-backup` saying success for a run that sent nothing. The fix does not rewrite it. The next settings run that sends something replaces it, and a skipped run leaves it alone (D-UI-028: a stamp records a run that happened). The stamp itself is not migrated: it records a time and an exit code, and nothing tells a false success from a true one.

**Owed on the rebuilt image:** a settings backup on the VM with only rotated archives on the device, which reads SKIPPED on the transfer page with the stamp unchanged.
