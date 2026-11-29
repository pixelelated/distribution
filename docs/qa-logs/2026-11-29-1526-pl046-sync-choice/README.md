# #1526 PL-046: a fresh install's later choice of sync is kept

**Can this be done on the VM?** Yes. A fresh install's state is a config on copy with no migration marker. The QA WebDAV stands in for the cloud. The edited `cloud_sync_helper` was bind-mounted over build 29's copy, a synthetic input; the checkbox on #1526 stays open until a rebuilt image shows the same. Nothing ran on a handheld or in a person's cloud.

**Where it ran.** Build 29's PC image, 2026-11-29 from 14:30 to 14:31 UTC. The fix is `041f0fca2f` on `feature/m7-audit-fixes-20261129`.

Each run: the fresh state, a first saves backup on copy, then the owner sets `BACKUPMETHOD=sync` and a second backup runs.

| | The image's helper | The edited helper |
| --- | --- | --- |
| Migration marker after the first backup | absent | present |
| Second backup | `rclone copy`; config reverted to copy, with "BACKUPMETHOD was 'sync' ... set to 'copy'" | `rclone sync`; the config stays sync |
