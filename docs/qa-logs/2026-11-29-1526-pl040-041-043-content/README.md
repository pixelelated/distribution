# #1526 PL-040, PL-041, PL-043: the content restore's BIOS and missing-folder answers

**Can this be done on the VM?** Yes for PL-040 and PL-043, with the QA WebDAV and a content folder made for the run (`vm-pl040/Content`, removed after it). The edited `cloud_content_restore` was bind-mounted over build 29's copy, a synthetic input; the checkboxes on #1526 stay open until a rebuilt image shows the same. PL-041 needs a cloud whose content root will not list while its systems still do. The permission fixture used here (mode 111 on the root, 000 on BIOS) failed every listing instead, so the VM run could not tell old from new. That decision was tested on the host instead (`pl041-host/`), with the scripts' own functions and a stub `rclone` that fails every listing, another synthetic input. Nothing ran on a handheld or in a person's cloud.

**Where it ran.** Build 29's PC image (`BUILD_ID ab3dc4040700d779ac3e99fd2265ee86b34ba983`), 2026-11-29 from 14:22 to 14:23 UTC. The fix is `1e9d681030` on `feature/m7-audit-fixes-20261129`.

**The fixture.**
- Cloud: `ROMs/gb/pl040.gb`, `ROMs/gba/pl040.gba`, `BIOS/pl043.bin`, `BIOS/oops.srm`, `BIOS/save/x.srm`.
- Device: `gb/pl040.gb` and `bios/pl043.bin`, with no `gba` folder.
- Selected systems: `gb` and `gba`.

| Item | The image's script | The edited script |
| --- | --- | --- |
| PL-043, the scan's BIOS line | `bios\|34\|1\|11\|2\|0\|23\|0`: 2 cloud files "not on this device", which are the two saves the transfer never brings | `bios\|11\|1\|11\|0\|0\|0\|0` |
| PL-040, the match apply on `gba` | "Nothing to remove from gba: it already matches the cloud." | "Nothing to remove from gba: this device has no gba folder." |
| PL-041, VM | rc 3, every listing failed | rc 3, every listing failed (not a discrimination) |
| PL-041, host, every listing failing | BIOS read as absent: the restore goes on without it | the content root could not be listed (rc 5): the restore refuses |
