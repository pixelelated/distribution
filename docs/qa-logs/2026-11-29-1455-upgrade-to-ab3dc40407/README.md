# #1455 and #1518: the upgrade from the RG35XX SP's build to build 29

Can this be done on the VM? Yes. Only the RG35XX SP's `BUILD_ID` needed the device; it was read on 2026-11-28 (`../2026-11-28-1455-rg35xxsp-read/`).

- **From:** the PC image of `bcc866f1f3` (`../2026-11-29-1455-bcc866f1-upgrade/`, criterion 2).
- **To:** build 29, the PC image of the round's head `ab3dc40407` with #1518's fix (`…20261129T015640Z.gab3dc4040700-from-ROCKNIX.tar`, sha256 `2a655bee91e82c86…`, `BUILD_DIRTY="no"`).
- **Launched by** `chain.sh` (the build-29 chain), after #1518's four fix cases had brought their guests down. `VM_PAIR_DIR=/workspace/tmp/rocknix-vm-pair`.

| Run | Tool | Time (UTC) | Result |
| --- | --- | --- | --- |
| `run-01-round-copy/` | the round's `tools/vm-upgrade-rehearsal` (`4225f5b14f`: mGBA, folder profiles, DPMS) | 05:16:52 to 05:19:12 | 33 PASS, 0 FAIL, `RESULT PASS`, rc 0 |
| `run-02-next-copy/` | `next`'s copy (sha256 `92a57eb7…`: `adaad9dc49`'s older-state seeds and saves backup, `b42a755ab6`'s boot-game seed) | 05:19:12 to 05:21:41 | 43 PASS, 0 FAIL, `RESULT PASS`, rc 0 |

The boot-game lines in run 02 (#1518 criterion 3):

    PASS a boot game stored with no proof before the update (#1518)
    PASS every system.cfg line from before the update kept (but system.suspend.dpms, #1457, and the boot game's command, #1518)
    PASS a boot game stored with no proof is sealed again for the next boot, path kept (#1518)
    PASS and its old command was not started at the first boot (#1518)

Each folder holds `rehearsal.log`, `rc`, `state-after.txt`, `journal-err-after.txt`, `tool-at-start` (the tool's and `vm-pair`'s sha256 and the tar's checksum line), and `record-folder` (the full record under `/workspace/artifacts/rocknix-images/`). Copies are masked, not filtered: a value after `key=`, `token=`, `pass…=`, `psk=` or `user=` reads `***`, and no line is dropped, because a PASS line that says "keys" is evidence. The post-update journals' only errors are QEMU's empty CD drive (`sr0`).

The two copies still differ, and both ran. They are joined by #1506's hand merge.

## What is not here

- The rehearsals from the RG SP's and the Nova's build (`672a7c995f`): its PC image is built next.
- A physical boot. Nothing ran on a handheld.
