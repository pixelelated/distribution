# Analysis -- the audit of the fixes to #1526

## Executive summary

**The audit.** Two outside reviewers, Fable 5.2 and GPT-6 Astra through the Facilitator, read every fix to the release audit's 74 items in 13 packets and returned 198 findings. Every finding was settled against the code at the audited heads (distribution `e7545eaeed`, EmulationStation `c2b04fb0e`): 75 confirmed (the 4 Highs read by OS coordination and 71 graded), 72 partly, 33 duplicates and 18 refuted. (This read 71, the graders' count alone, until both second-opinion seats summed it to 194; corrected.)

**The fixes hold for the most part.** No finding is Critical. One code defect is High: G-DIST1-01, MATCH THIS DEVICE TO THE CLOUD reading another tier's folders as systems (PL-003). The other High is a proof gap: four interface fixes were proven only by a syntax check (C-ES1-01: PL-007, PL-011, PL-012, PL-066). About eighteen distinct Mediums stand.

**What blocked the release:**
- the MATCH (G-DIST1-01);
- `wifictl` deleting the working profile (PL-053);
- an accepted saves card protected for one run only (PL-016);
- the proof gap C-ES1-01.

**What the fix round does.** It fixes every confirmed Medium and the Lows that ride on the same code, each with a test that fails on the audited head. It also amends the record. Three outside defects found while grading were filed and fixed with it: #1535, #1538 and #1539. Two deliberate holds that never ended are reversed by register rows: D-SYS-016 and D-SYS-017. Five walks remain owed on the final image: the four interface fixes and PL-001's keyboard.

## Acceptance-criteria scorecard

Graded per item from the findings that stand (confirmed or partly, duplicates and refuted removed). Rows: `verification/*.tsv` and § Verification of `02-forward-audit.md`.

| Standing | Items | Which |
| --- | ---: | --- |
| Holds a High | 5 | PL-003 (G-DIST1-01); PL-007, PL-011, PL-012, PL-066 (C-ES1-01, proof) |
| Holds a Medium | 18 | PL-001, PL-004, PL-006, PL-008, PL-013, PL-015, PL-016, PL-017, PL-029, PL-035, PL-047, PL-048, PL-053, PL-059, PL-062, PL-065, PL-067, plus PL-010 (record) |
| Holds only Lows | 43 | the rest touched; rows in the tables |
| No standing finding | 8 | the items no seat faulted |

The fix round's resolution of each is the punch list's Phase 7 table (`05-punch-list.md`).

## Code Quality Assessment

The fixes' own code is careful where the round looked hard: the proxy's lifecycle, the archive readers and the launch retirement. The defects that survived are the four shapes in `03-retrospective.md` § 3.1. Removal-before-durability and the fixes-without-siblings shape came from fixes written fast against a named site.

## Finding Verification (Phase 4.5)

- **The 4 Highs:** read by OS coordination; one stays High, three are Medium (`02-forward-audit.md` § Verification, every High).
- **The 47 code Mediums:** graded by a read-only agent; the two blocking rows and every row the fix round acts on were re-read by OS coordination (§ the 47 code Mediums).
- **The other 147:** graded by two read-only agents; the blocking row C-ES1-01 was re-read against the Phase 7 table (§ the remaining 147).

**Withdrawn after VM runs on build 30:** P-1, a race in the lifecycle test and two defects in PL-006's case; and P-2, a measuring artifact. Their causes are #1503, #1535 and #1536 (`00-running-log.md`).

## Risk assessment

| Risk | Where it stands | What holds it |
| --- | --- | --- |
| A fix in the fix round is itself wrong | each has a test that fails on the audited head; the scripts suite and its control on each batch | the second opinion reads the fix round's diff too (§ Second opinion), and the long VM pass on the final image |
| A test the fix round changed now passes wrongly | three stand-ins changed (NetworkManager twice, the core-dump case) | each changed section was run alone against both heads, and the control lists exactly the intended FAILs |
| The interface's four walks are owed | C-ES1-01 | the final image's long pass, frames per `PLAN.md`; nothing reaches the handheld before |
| A reversal of a deliberate hold is wrong | D-SYS-016, D-SYS-017 | each row argues why the old hold cannot be safe; the harnesses prove the new path |
| The release slips | each larger finding costs most of a rebuild | the three images are built once, from the final head |

## Coverage boundary

- **Read closely:** every High, every confirmed Medium, every row the fix round acts on.
- **Graded by agents and spot-read:** the Lows.
- **Not run in this audit:** the long VM pass on the final image (the next step) and a power cut. Power loss is reasoned from the order of writes and syncs, and tested by recording that order, not by losing power.
- **Settled only on a device or a provider:**
  - C-DIST1-03, whether this WebKitGTK re-dispatches an unhandled key (the PL-001 walk);
  - C-DIST3-06, which providers refuse a scoped key's bucket list.

## Second opinion (Phase 4.6)

**Refutation calls, 2026-11-30 08:32-08:51 UTC.** Three calls through the Facilitator on OpenRouter, each verified: GPT-6 Astra (`gpt-refute.md`, one call over 02, 03, 04 and the three graded tables), and Fable 5.2 (`claude-refute-a.md` over 02, 03, 04 and the Mediums' table; `claude-refute-b.md` over the test gaps' and code Lows' tables). Provenance: `final.verification` PASS, served model as declared, effort PASS. A second set over the fix round's own diff runs when the round's last commits land.

**What they changed.** Both seats independently found the one point that reopened a blocking fix, and the fix round took it:

| Finding | Seat | Disposition |
| --- | --- | --- |
| PL-016: the exit sync's `--recent` copy counted as the whole-tree backup (RA-01, High; GPT's widening) | both | fixed `bad975429e` (only a full pass counts); case in `ao` |
| PL-049: the mark's removal must itself be flushed; the pair re-graded Medium | GPT, Fable B | fixed `1668199a6c` on top of `a851deda02` |
| RA-03: at the remote's root a sync mirror keeps nothing | Fable A | fixed `4c91351fe1` (copy at the root) |
| RA-04 / RB-01: two profiles under one name after a kill; adoption without an order | Fable A, B | fixed `58ead26cbd` |
| RA-05: `cloud_saves_root`'s `wait_for`, PL-029's third clock site | Fable A | fixed `bad975429e` |
| RA-08: `accept`'s sync of every filesystem under ES's 10 s bound | Fable A | fixed `bad975429e` (the marker and its folder only) |
| G-DIST1-01's BIOS leg: a firmware-only cloud let MATCH remove every ROM system | Fable A | fixed `1dc7d34368` (an empty tier is left alone) |
| RA-06: the proxy killable by name through any `python3` registration | Fable A | agent A, in progress |
| RB-03: PL-026's 7z sibling reads an entry into memory unbounded | Fable B | agent A, in progress |
| C-DIST6-05 (PL-048): disagree with follow-up | GPT | taken: #1540, agent B, in progress |
| C-DIST4-01: block, and cover the named set | Fable A | done by agent C (`40eee10a08`): the helper is out of the named set too |
| C-DIST2-05: an empty marker also reads "not first" | Fable A | already answered: `first-run` exits 2 for an empty or unreadable marker (`d3a92fdcf5`) |
| C-DIST4-03 / RB-04: the 5 s SIGKILL can cut a save still being written, and the exit sync sends it | Fable A, B | filed as its own issue (upstream's escalation, restored by PL-013; no exit slower than 5 s is measured) |
| RA-07: differing Dolphin cards still refuse | Fable A | not taken: they are the player's choice (D-SYS-016); the old launcher refused every launch while a raw card was there, so a second, diverged card needs a hand copy and play after it |
| R-01: a network whose own SSID ends `.wifictl-<digits>` matches the leftover sweep | GPT | Low backlog: it needs that SSID |
| RB-02, RB-05 (the other clock sites), RB-06, RB-07, RA-09, C-ES2-01's test gap, G-ES1-01's exception path | Fable, GPT | Low backlog (PL-205), each with its reason |
| R-02, RA-10, RB-08: the record's own numbers | all three | corrected here and in 03 |

**Not settled by the calls.** The suspend case of the uptime clock (RA-05's third part): `/proc/uptime` counts time asleep, so a transfer across a suspend reads the sleep as silence, as the wall clock did before; not a regression, noted. Whether the PL-011 test can speak to the round's gate: it does not run on `3582ac97ce` (the code it lifts did not exist), so PL-011's gate stays with its walk.

## Quality self-check

- **Did every PASS cite an artifact?** Each graded verdict cites a `file:line`; the four High rows cite the function and quote its line. Each fix cites the FAIL line of its test on the audited head. Where a verdict turns on a QA log's README or a commit message (C-DIST7-01, G-DIST2-02, C-ES3-06, C-DIST5-02, C-DIST5-04), the row says so -- the second opinion's RB-08 named those.
- **Was any verdict taken from a summary?** No. Grader rows are leads, re-read where they decide anything; three grader claims were corrected that way (C-DIST3-01's fix, the core-dump flake, A25).
- **What would make this audit wrong?** A shared blind spot of both seats and the graders. The second opinion over the fix round's diff is the remaining check against that.
