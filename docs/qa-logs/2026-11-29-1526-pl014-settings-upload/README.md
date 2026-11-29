# #1526 PL-014: the settings phase sends only this OS's archives

**Can this be done on the VM?** Yes. The upstream `ROCKNIX_BACKUP.zip` was built on the guest. Its one `system.cfg` line carries a marker that the guest assembled at run time, so no fixture holds a credential-shaped value. The cloud was the QA WebDAV (`tools/cloud-test-backend`). Nothing ran on a handheld or in a person's cloud.

**Where it ran.** One `vm-pair` guest from build 29's PC image (`BUILD_ID ab3dc4040700d779ac3e99fd2265ee86b34ba983`), 2026-11-29 from 13:23 to 13:24 UTC. The runner is `run.sh` and the guest half is `guest.sh`. The connection was created the way the provider form creates it, and the folders the way CREATE FOLDERS does (saves and settings).

**The synthetic input.** The edited `cloud_backup` (sha256 `dd1a80e15c589610`) was bind-mounted over `/usr/bin/cloud_backup`. It is not in this image. The open item on #1526 stays open until a rebuilt image shows the same result without the mount.

## Two cases

- **Alone.** The upstream zip is the only file at the backups folder's root. This is the state of a device that has just updated from ROCKNIX: an automatic sync's settings phase runs without `backuptool`.
- **Beside.** A fresh `backuptool` archive, with the upstream zip next to it.

Before each case the folder's root, the upload marker and the cloud's `Backups` folder were emptied.

| Script | Case | Outcome | In the cloud | Upstream zip / marker lines |
| --- | --- | --- | --- | --- |
| The image's | alone | `Settings backup: COMPLETED` | `2026_11_29-082400-ROCKNIX_BACKUP.zip`, `device.json` | 1 / 1 |
| The image's | beside | `COMPLETED` | the fresh archive, `2026_11_29-082403-ROCKNIX_BACKUP.zip`, `device.json` | 1 / 1 |
| Edited | alone | `SKIPPED - NOTHING TO SEND YET` | nothing | 0 / 0 |
| Edited | beside | `COMPLETED` (the size check passes) | the fresh archive, `device.json` | 0 / 0 |

Each run's own log lines are in `alone-*.txt` and `beside-*.txt`. The edited script logs `Not sending ROCKNIX_BACKUP.zip: only this OS's dated *_SETTINGS.tar.gz archives go up, and this one may hold sign-ins`.

## A caller found before the proof

The first edit skipped the zip only in the upload loop. The size check after the upload sums every archive at the root, so it would then have compared the zip's bytes with a cloud that never received them. On the "beside" case that reads `THE COPY IN YOUR CLOUD ISN'T COMPLETE`. On the "alone" case it would have blamed the network for a check that had nothing to read. The fix puts one test, `sendable_settings_archive`, in front of the selection, the "unchanged" marker and the size check. A root with nothing sendable ends as SKIPPED, not COMPLETED.
