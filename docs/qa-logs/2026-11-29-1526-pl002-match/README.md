# #1526 PL-002, PL-003, PL-038, PL-044: MATCH's selection, rule 3, its count and BIOS, on the VM

Build 29 (`ab3dc40407`), one guest. Each case ran the image's own `cloud_content_restore` (the control), then the edited one (fix branch `86e700b7ae`, sha256 in `new.sha256`) bind-mounted over `/usr/bin/cloud_content_restore`. That is a synthetic input: the edited script is not in this image, and the final proof is on the rebuilt image. Previews only; nothing was applied and nothing deleted. The cloud was a dedicated folder in the local QA WebDAV, removed afterwards.

| Case | Image's script | Edited script |
| --- | --- | --- |
| 1. `--set-systems 'gb themes'` | rc 0, stored | rc 1, refused |
| 2. stored selection `nes themes bezels`; local themes (4 files) and bezels (3); the cloud has `ROMs/nes` only | plans `themes remove 4`, `bezels remove 3` | plans `nes` only |
| 3. the cloud holds only the setup's notes (`ROMs/README.txt`, `BIOS/README.txt`); selection `gb` with 5 local files | plans `gb remove 5` | refuses: the cloud looks empty |
| 4. `gba` with 1,234 local files, absent from the cloud | plans `remove 1` | plans `remove 1234` |
| 5. `bios` with 3 local files; the cloud's BIOS holds only the note | plans `bios sync 3` (deleting all three) | plans nothing |

`verdict.txt` is the run's own summary; the `c*-old.txt` and `c*-new.txt` files are each preview's output and plan. The script hashes printed in `proof.log` show which script each call ran.

Two earlier attempts are not kept here. Attempt 1 checked `gba` with my own quoting error and stopped before any case. In attempt 2, `use-old` never unmounted, because busybox `mountpoint` reads false for a file bind mount, so its "old" runs after case 1 ran the edited script. The hashes in its log showed it, and the helper now unmounts by reading `/proc/mounts`.
