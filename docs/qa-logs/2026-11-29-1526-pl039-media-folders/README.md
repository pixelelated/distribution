# #1526 PL-039: a match keeps every scraper folder a ROMs transfer leaves out, and a ROMs backup leaves magazines/ out

**Can this be done on the VM?** Yes. `tools/last-good-scripts-test` case A1c runs `cloud_content_restore --match` and `cloud_content_backup --selected` whole, in its bwrap sandbox, against a local rclone remote, on the build host. A VM run of the same match is owed with the rebuilt image. Nothing ran on a handheld or in a person's cloud.

**The fix.** `4260f1c848` on `feature/m7-audit-fixes-20261129`:
- **One media list.** `MEDIA_DIRS` gains `magazines` in `cloud_content_backup`, `cloud_content_restore` and `cloud_folder_validate`.
- **The match's excludes.** They keep the five folders it already protected at any depth. Every `MEDIA_DIRS` folder is now also protected at the system's own level (`/<dir>/**`), anchored as the transfers anchor it. The match runs per system, so a port's own nested `maps/` stays content the match manages.

| | The control (`--old` at `635c761924`, the merged head without this change) | The fix |
| --- | --- | --- |
| A match over a system with eleven media folders and a nested `hack/maps/`, the cloud holding only the ROM | removed screenshots, fanart, boxart, wheel, mix and maps | all eleven kept; the nested `maps/level.dat` removed |
| A ROMs backup of that system | uploaded `magazines/` | left `magazines/` out (and the other ten) |
| The whole suite | 1314 PASS, exactly these 2 FAIL | 1316 PASS, 0 FAIL |

Both runs used the merged tree: the cloud saves, phone keyboard and Steam batches, with case h's uptime deadline (`902ce6a999`). They finished at 21:58 and 22:07 UTC (the rc files' times). The files here are the case's lines (`fix-A1c.txt`, `control-A1c.txt`) and each run's summary.

**Already written.** Clouds whose ROMs tier already holds `magazines/` from earlier backups. A ROMs restore now leaves it out, and a content restore with media brings it. Nothing is deleted from a cloud.
