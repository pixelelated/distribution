# #1526 PL-047: the saves and settings folders cannot be one folder or nested

**Can this be done on the VM?** Yes. The setters are `cloud_setup --set-syncpath` and `--set-settings-remote`, run as the folder editor runs them, against the QA WebDAV. The edited `cloud_setup` was bind-mounted over build 29's copy, a synthetic input; the checkbox on #1526 stays open until a rebuilt image shows the same. Nothing ran on a handheld or in a person's cloud.

**Where it ran.** Build 29's PC image, 2026-11-29 from 14:27 to 14:28 UTC. The fix is `ba669cfd60` on `feature/m7-audit-fixes-20261129`, and its interface sentence is ES `63d506388`. Each case started from saves `/pixelelated/Saves` and settings `/pixelelated/Backups`.

| Case | The image's setter | The edited setter |
| --- | --- | --- |
| 1, settings to `/pixelelated/Saves/Backups` (inside saves) | accepted | refused |
| 2, saves to `/pixelelated/Backups/Saves` (inside settings) | accepted | refused |
| 3, settings to `/pixelelated/Saves` (the same folder) | accepted | refused |
| 4, settings to `/pixelelated/Archive` (a sibling) | accepted | accepted |

The refusal line is "Your saves and settings folders can't be the same folder or inside each other." The folder editor shows its own sentence for it: KEEP THE SAVES FOLDER AND THE SETTINGS BACKUP FOLDER APART, NEITHER INSIDE THE OTHER. (with French and a unit test).
