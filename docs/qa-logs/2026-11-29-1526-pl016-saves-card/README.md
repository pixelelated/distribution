# #1526 PL-016: a changed saves card can be accepted on the device, and the first run after is a copy

**Can this be done on the VM?** Yes, for the scripts. A changed card is made by writing a record that names a card which is not there: the guard compares identities, not hardware. The cloud is the QA WebDAV. The edited `cloud_saves_root`, `cloud_backup` and `cloud_restore` were bind-mounted over build 29's copies, a synthetic input; the checkbox on #1526 stays open until a rebuilt image shows the same. The interface row (ES `1fa1c97d6`) needs the rebuilt image for its walk and frames. Nothing ran on a handheld or in a person's cloud.

**Where it ran.** Build 29's PC image (`BUILD_ID ab3dc4040700d779ac3e99fd2265ee86b34ba983`), 2026-11-29 from 14:17 to 14:18 UTC. The fix is `b9f2a42528` on `feature/m7-audit-fixes-20261129`, and D-CLOUD-199 records it.

**The fixture.** A save that exists only in the cloud (`Saves/gb/PL016CloudOnly.srm`), the card made to look changed, and `BACKUPMETHOD=sync`. The migration's marker was set first, as a player who chose sync after the one-time migration to copy would have it (D-CLOUD-079).

| Step | The image's scripts | The edited scripts |
| --- | --- | --- |
| `pending` | (no such verb) | rc 0: a run would refuse |
| saves backup before accepting | refused (rc 1) | refused (rc 1) |
| `count` | (no such verb) | 0: this card has no saves |
| `accept` | rc 0, no marker | rc 0, marker written |
| saves backup after accepting | `rclone sync`: the cloud-only save deleted from `Saves` (`Deleted: 1`; kept for one cycle in `Saves-replaced`) | "BACKUPMETHOD=sync overridden to copy", then `rclone copy`: the save kept, and the marker cleared |
| afterwards | | `first-run` rc 1, `pending` rc 1 |

`run1-control-could-not-fail/` is the first run, from 14:15 to 14:16 UTC. It set sync without the migration's marker, so `cloud_sync_helper` turned it back to copy. The control then passed for the wrong reason: both runs copied. The friction log has the line.
