# #1526 PL-060, PL-062, PL-063, PL-065, PL-067, PL-068 and PL-069: EmulationStation Mediums

**Can this be done on the VM?** The logic can, and was proven on the build host:
- doctest unit tests and the ES repository's `tests/*.py`, which compile the shipped sources with stand-ins;
- es-syntax-check, using the image build's own commands.

What a player sees needs walks on a rebuilt image. Those are owed and listed below; under `es-ui-style-guide.md`, the screen changes in PL-060, PL-063 and PL-067 are not complete until their frames and evidence index exist. Nothing ran on a handheld or in a person's cloud.

**The fixes.** By an agent, on ES `m7/es-mediums-20261129`, merged into `m7/audit-fixes-es-20261129` as `9f4a24fe1`. Each test was run against `bb07a6409`'s code, or against its defect planted in a copy of the source (`pl0NN-old.log`), and on the fix (`pl0NN-new*.log`):

| Item | Commit | Against the old code | With the fix |
| --- | --- | --- | --- |
| PL-060, a why before a part's first unit is that part's | `9d7cefa6b` | jobs-tests: 2 cases, 5 checks fail (SAVES blamed for ROMS AND BIOS) | 9 cases, 51 assertions pass |
| PL-062, the rescan stamps every folder it read | `a321d8186` | FolderStamps: 5 of 7 fail | 7 of 7; app-unit 25 cases, 139 assertions |
| PL-063, the hash library is fetched on a worker (#300) | `012fe9693` | 6 of 9 fail: `start()` took 1,501 ms on the calling thread | 9 of 9, 0 ms |
| PL-065, the cloud hub's return check reads on a worker, after a change | `3d8a35d0c` | 3 of 6 fail: 5 reads on the interface thread | 6 of 6 |
| PL-067, a failure says a why it knows, translated, or the row's sentence | `f0b65bede` | 6 of 9 fail: tool lines raw, English under French | 9 of 9; es-unit-tests 5,120 |
| PL-068, the protocol shapes are read from the scripts | `5023f970e` | the old tree fails on two whys the table lacked | 219 shapes, PASS |
| PL-069, three tests now fail on the defect each guards | `b54d91144` | each old test passes on its planted defect | each new test fails on it, and passes on the shipped source |

**Checked by OS coordination on the merged ES tree** (2026-11-29; the outputs were written at 21:50 and 21:51 UTC):
- `tools/es-syntax-check` printed PASS on CloudText, CloudTransferJob, SystemData, ThreadedHasher, GuiMenu, WifiText and GuiWifi, with all 18 `tests/*.py` OK (`coord-syntax-merged.txt`).
- `tests/cloud-protocol-emitters.py` against the merged distribution scripts (fix branch `635c761924`, the cloud saves merge included): 219 shapes, 0 failing (`coord-emitters-merged.txt`).
- `es-unit-tests`: 4,961 assertions pass. That is the batch's 4,958 plus PL-064's 3; the protocol rows moved to the generated test.

**Behaviour to know.**
- **PL-067:** `factoryreset` prints no `>>> why`, so its failures now show the row's own sentence, not its English last line. Example: THE STANDALONE EMULATOR CONFIGS COULDN'T ALL BE RESET. Making that more specific needs `factoryreset` to print whys.
- **PL-062's cost on the interface thread**, per system without a game list, per check, measured on the host with a warm cache:
  - 61 µs for 5,000 files in 201 folders;
  - 629 µs for 4,000 files in 2,001 one-game folders;
  - before the fix, 0.36 µs.

  An A53 is several times slower; the time-to-play number on the rebuilt image is the measure.
- **es-syntax-check** now needs `ES_BUILD_ROOT` or `ES_DISTRIBUTION_PACKAGES`, for the generated protocol test. The standard invocation sets the first, and a bare run fails closed.
- **New French:** CETTE SAUVEGARDE CONTIENT DES FICHIERS QU’UNE RESTAURATION NE PEUT PAS REMETTRE EN PLACE, and UNE SYNCHRONISATION DU CLOUD EST DÉJÀ EN COURS. Both are also in `CloudText::whySentences`, and `msgfmt --check` passes.

**Owed on the rebuilt image** (walks and frames, with the evidence index):
- **PL-060:** a composed backup whose content part fails before its first unit. The done page should name ROMS AND BIOS.
- **PL-062:** a ROM restored into an existing subfolder of a system with no game list appears after a game's exit. Also a game-to-game time-to-play number.
- **PL-063:** the interface keeps responding while the library is fetched from a stalled endpoint, and the index card comes when it arrives.
- **PL-065:** no stall when a dialog over CLOUD closes, and the hub refreshes after a connection change on a child page.
- **PL-067:** failure dialogs in French and English, for a backuptool refusal and a factoryreset failure.

**A rule to sweep when the pin moves.** `es-code-traps.md` § "A pooled connection" still calls the off-thread fetch #300's follow-up. It is true of the shipped pin until this merge ships.
