# Analysis -- the audit of the fixes to #1526

## Executive summary

**The audit.** Two outside reviewers, Fable 5.2 and GPT-6 Astra through the Facilitator, read every fix to the release audit's 74 items in 13 packets and returned 198 findings. Every finding was settled against the code at the audited heads (distribution `e7545eaeed`, EmulationStation `c2b04fb0e`): 71 confirmed, 72 partly, 33 duplicates and 18 refuted.

**The fixes hold for the most part.** No finding is Critical. One code defect is High: G-DIST1-01, MATCH THIS DEVICE TO THE CLOUD reading another tier's folders as systems (PL-003). The other High is a proof gap: four interface fixes were proven only by a syntax check (C-ES1-01: PL-007, PL-011, PL-012, PL-066). About eighteen distinct Mediums stand.

**What blocked the release:**
- the MATCH (G-DIST1-01);
- `wifictl` deleting the working profile (PL-053);
- an accepted saves card protected for one run only (PL-016);
- the proof gap C-ES1-01.

**What the fix round does.** It fixes every confirmed Medium and the Lows that ride on the same code, each with a test that fails on the audited head. It also amends the record. Three outside defects found while grading were filed and fixed with it: #1535, #1538 and #1539. Two deliberate holds that never ended are reversed by register rows: D-SYS-016 and D-SYS-017. Four interface walks remain owed on the final image.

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

Pending: one GPT-6 Astra call and two Fable 5.2 calls, each with this folder's 02, 03 and 04 and the fix round's own diff, after agents A and C return.

## Quality self-check

- **Did every PASS cite an artifact?** Yes. Each verdict cites a `file:line`, and each fix cites the FAIL line of its test on the audited head.
- **Was any verdict taken from a summary?** No. Grader rows are leads, re-read where they decide anything; three grader claims were corrected that way (C-DIST3-01's fix, the core-dump flake, A25).
- **What would make this audit wrong?** A shared blind spot of both seats and the graders. The second opinion over the fix round's diff is the remaining check against that.
