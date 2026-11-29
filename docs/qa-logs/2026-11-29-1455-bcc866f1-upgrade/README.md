# #1455: the PC image of the RG35XX SP's build, and the upgrade from it to the candidate

Can this be done on the VM? Yes. Only the RG35XX SP's `BUILD_ID` needed the device; it was read on 2026-11-28 (`../2026-11-28-1455-rg35xxsp-read/`).

## Criterion 2: the start image

- Cold GENERIC_X64 build of `bcc866f1f3`, run `20261128T222142Z-2d7f826c`, 22:21:42 to 01:21:20 UTC, 654 of 654 (`build.status`, `runner-result.json`, `admission.json`).
- `os-release.txt` is the image's own `/etc/os-release`, read from `SYSTEM` through the read filter: `BUILD_ID` `bcc866f1f3143b30…`, `BUILD_DIRTY="no"`. The identity file and both `.sha256` files are beside it.
- The keep items, with sizes, owner and release event, are in #1455 comment `7248885481`. The build root was removed (124.5 GB measured).

## Criterion 4: the rehearsal, two copies

The two copies of `tools/vm-upgrade-rehearsal` have diverged: the round's (`4225f5b14f`) and `next`'s (`adaad9dc49`) each carry seeds the other lacks. Both ran from the same start to the candidate's PC tar `…g6169621a4b93…tar`.

- `run-01/`: the round's copy. 01:24:00 to 01:26:39 UTC, 33 PASS, 0 FAIL.
- `run-02-next-copy/`: `next`'s copy. 01:27:26 to 01:29:54 UTC, 40 PASS, 0 FAIL.

Each folder holds `rehearsal.log`, `rc`, `state-after.txt`, `journal-err-after.txt`, the `run.sh` that launched it, and `tool-at-start` (the tool and `vm-pair` hashes and the tar's checksum line). Apart from QEMU's empty CD drive (`sr0`), the post-update journals have no errors.

## What is not here

- **The boot game,** refused after this update: #1518, `../2026-11-29-1518-bootgame-repro/`. Criteria 3 and 4 stay open for its seed.
- **A physical boot.** Nothing ran on a handheld.
