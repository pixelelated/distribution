# #1526 on the rebuilt image: what each item still owes

The plan for step 3 on build 30 (the PC image of `e0ed92c019`, route 18), and on H700 and SM8550 where a physical arch matters. It is built from each item's acceptance in `05-punch-list.md` and the proof columns of #1526's progress comments. An item is ticked on #1526 when its row here has its artifact.

**Can this be done on the VM?** Yes for every row but PL-005, which needs an arm64 image: the file is read from the H700 image's squashfs, and no device is needed. Nothing here runs on a handheld or in a person's cloud.

## Already proven by a test that fails on the round's code and passes with the fix

All Mediums but those below, and PL-017 and PL-019. Each one's QA log names its control. On the image, `tools/vm-qa`'s standard suites, run on the image's own scripts, are the regression check for them.

## Owed on build 30 (VM, guest a)

| Item | What to run | Artifact |
| --- | --- | --- |
| PL-001 | A walk over the sign-in window's on-screen keyboard. ENTER submits once and the window lives; DEL deletes one character and the keyboard stays; every key types once. Add it to `tools/vm-walks/` (es-ui-style-guide § flow evidence). | the walk's frames and its journal lines |
| PL-002, 003, 038, 044 | The five MATCH cases from `2026-11-29-1526-pl002-match/`, run on the image's own scripts | each case's plan and outcome |
| PL-006 | The N-1 replay of eight sign-ins and the toggle after a HARDCORE MODE change | all admitted |
| PL-007 | A walk: the CREATE IT offer creates the saves folder and reads DONE | frames |
| PL-011 | A walk: a declined end-of-game wait leaves nothing for the next launch | frames and the launch log |
| PL-012 | A walk: TURN ON, BACK during "Checking...", then the index setting reads on | frames and `system.cfg`'s line |
| PL-013 | Cells A to E of `tools/emulator-exit-test` on the image | each cell's PASS line |
| PL-014 | A seeded legacy zip, alone and beside a dated archive | SKIPPED, then COMPLETED with only the dated archive in the cloud |
| PL-015 | MinIO, with `SAVES_REMOTE` a bucket and one part: the setter refuses, and a two-part folder restores | the outcome lines |
| PL-016 | A walk: the saves card's identity swapped; USE THIS CARD FOR SAVES; the first run is a copy | frames and the run's log |
| PL-018 | A fresh guest: the Steam installer's plan and link steps with a stubbed download | first-time pass |
| PL-019 | One ScreenScraper request with the QA account. Media URLs verify against the image's CA bundle, and nothing with a credential reaches the log. | the masked log lines |
| PL-031 | A settings backup with only rotated archives on the device | SKIPPED, the stamp unchanged |
| PL-036 | Ten runs' replaced-saves folders in the QA WebDAV | ten at rest |
| PL-037 | An exit capture: no new stage copy, an old one gone | `stage/` before and after |
| PL-042 | A long content transfer's `/tmp` use, read while it runs | the trace's size |
| PL-050, 027, 071, 025, 028 | The VM steps in each commit message (`2026-11-29-1526-pl025-028-050-071-launch-ra/`) | each step's outcome |
| PL-061 | Normal exits log `consume attempts=1`; a one-shot late helper gives `attempts=2`, RETIRED, and the next launch starts | the log lines and a frame |
| PL-060, 062, 063, 065, 067 | The walks `2026-11-29-1526-pl060-069-es/` lists | frames, French and English |
| PL-066 | A walk: the content picker's CONTINUE exists only while a system is ticked | frames |
| PL-008, 009 | The phone keyboard pages in French, and a dropped delivery | frames and the probe's count |
| PL-053 | No radio on the guest (#796): the logic stays proven against a fake `nmcli` | open until #796 |

## Owed on the H700 image

| Item | What to read | Artifact |
| --- | --- | --- |
| PL-005 | `unsquashfs -ll SYSTEM` for DuckStation's RK3566 config link, then the same for the H700's own | the listing lines |

## Beside the image

- PL-010: the AddressSanitizer race test (an agent, ES branch `m7/pl010-asan-race`).
- PL-074: the sweep issue (an agent drafts it).

## Every ES screen change

`es-ui-style-guide.md` § Keep the flow and its visual evidence together: a screen changed in route 18 gets its reviewed frames and an evidence-index row, with the menu map updated, before the pin is called complete.
