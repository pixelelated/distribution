# Punch list -- the audit of the fixes to #1526

Items are numbered apart from #1526's own: PL-1xx is the fix round's work on #1526's PL-0xx (PL-116 is PL-016), PL-2xx is a defect found outside #1526 or a record item. Each names the findings it closes (`02-forward-audit.md`, `verification/*.tsv`) and what proves it. The issue is #1537.

## PL-101: A key the keyboard built and the page did not handle comes back as a command
- **Of:** PL-001
- **Findings:** C-DIST1-03
- **Acceptance:** `on_key()` lets a `send_event` key through; PL-001's keyboard walk on the final image presses ENTER and DEL with no field focused and neither acts as a command (frames).

## PL-103: MATCH reads another tier's folders as systems
- **Of:** PL-003
- **Findings:** G-DIST1-01 (High), C-DIST2-10
- **Acceptance:** A cloud whose `ROMs/` holds only tier-owned or undeclared folders refuses as empty; firmware in a `BIOS/` subfolder counts (suite `ap`, fails on `e7545eaeed`).

## PL-104: Dolphin's adoption: durability on resume, an identical card in two places, an impossible acceptance
- **Of:** PL-004
- **Findings:** G-DIST1-04, C-DIST1-04, C-DIST7-03
- **Acceptance:** The canonical card is fsynced with its folder before the original goes, on a resumed run too; equal cards are adopted, different ones refused (suite `ar`); PL-004's acceptance names the host harness and a Nova open item (D-SYS-016).

## PL-106: A finished offline-achievements operation re-derived from live state
- **Of:** PL-006
- **Findings:** C-DIST1-01, C-DIST7-02
- **Acceptance:** A finished operation is read from its completion record by every reader after a proxy restart or a HARDCORE change (suite `aA`, fails on `e7545eaeed`); the interface's half is #1542.

## PL-107: The CREATE IT offer proven by a syntax check only
- **Of:** PL-007
- **Findings:** C-ES1-01
- **Acceptance:** The walk on the final image: the CREATE IT offer creates the saves folder and reads DONE (frames, `docs/qa-logs/2026-11-30-1526-image-proofs/PLAN.md`).

## PL-108: The phone's first batch binds to whatever page is there when it arrives
- **Of:** PL-008
- **Findings:** G-DIST1-03, with G-DIST1-12, C-DIST3-12, C-DIST3-13, C-DIST3-15
- **Acceptance:** A field token the probe issues travels with every batch; a batch for a page that is gone is refused as moved (agent C's case fails on `e7545eaeed`).

## PL-110: PL-010's acceptance asks for a join upstream never does
- **Of:** PL-010
- **Findings:** G-ES1-01, C-DIST4-14
- **Acceptance:** PL-010's acceptance amended to the shipped design (the instance cleared after the last worker's run, threads detached as upstream's are) and its Phase 7 row corrected.

## PL-111: A launch's permission spent on a job it did not wait for
- **Of:** PL-011
- **Findings:** G-ES1-02, C-ES1-01
- **Acceptance:** The permission names the runs it waited through (`tests/launch-play-through.py`, fails on `c2b04fb0e`); the walk on the final image.

## PL-112: TURN ON then BACK during Checking proven by a syntax check only
- **Of:** PL-012
- **Findings:** C-ES1-01
- **Acceptance:** The walk on the final image: TURN ON, BACK during CHECKING..., and the index setting reads on (frames and `system.cfg`'s line).

## PL-113: The quit hotkey kills the retirement, and its SIGKILL may hit a reused PID
- **Of:** PL-013
- **Findings:** C-DIST4-01, C-DIST4-03, G-DIST1-07
- **Acceptance:** The retirement is outside the kill set; the 5 s SIGKILL goes only to a process whose start time still matches (agent C's case fails on `e7545eaeed`).

## PL-115: A one-part bucket folder unreadable with a scoped key
- **Of:** PL-015
- **Findings:** C-DIST3-06
- **Acceptance:** With the bucket list refused, the folder itself is asked (suite `au`, fails on `e7545eaeed`).

## PL-116: An accepted saves card protected for one run, not the card
- **Of:** PL-016
- **Findings:** C-DIST3-01 (blocking), C-DIST2-05, C-DIST3-17, C-ES1-07
- **Acceptance:** Copies until a backup and a restore have each completed; `first-run` answers 2 on a fault; the marker is synced before the record (suite `ao`, D-CLOUD-201); the row's line for an empty record (ES `4a439148c`).

## PL-117: A new backslash name in Valve's archive refused
- **Of:** PL-017
- **Findings:** C-DIST5-03
- **Acceptance:** Every backslash is a separator before the path checks (the PL-017 harness's 83 outcomes plus a new member, fails on `e7545eaeed`).

## PL-129: Two wall-clock timers left after PL-029, and its proof outside the tree
- **Of:** PL-029
- **Findings:** C-DIST2-01, C-DIST2-02, C-DIST6-15
- **Acceptance:** `raofflineproxy-ctl`'s budget and `cloud_content_transfer`'s guard read `/proc/uptime`; a clock-step case in the suite fails on the round's code (suites `aE`, `as`); PL-029's Phase 7 row corrected.

## PL-133: PL-033's acceptance contradicts D-CLOUD-149
- **Of:** PL-033
- **Findings:** C-DIST2-04, C-DIST3-03
- **Acceptance:** PL-033's acceptance amended to D-CLOUD-149's first-assignment rule, citing `bb837cd544`'s Already written line.

## PL-135: A host name counted as a route of the cloud's own
- **Of:** PL-035
- **Findings:** C-DIST2-03, C-DIST3-04
- **Acceptance:** With no default route, a named cloud is "cannot tell": it goes on to rclone's probe but its silence is the network gone (suite `at`, fails on `e7545eaeed`; D-CLOUD-203).

## PL-147: A saves folder at the root nested with nothing; a false premise in a comment
- **Of:** PL-047
- **Findings:** G-DIST1-02, C-DIST3-05, C-DIST3-07
- **Acceptance:** A folder of slashes holds every folder, an unset one none (suite `aq`, fails on `e7545eaeed`); the comment corrected.

## PL-148: A system.cfg cut at a line end by an old writer
- **Of:** PL-048
- **Findings:** C-DIST6-05
- **Acceptance:** Deferred to #1540 with its design question (a whole `.tmp` against a partial one).

## PL-149: The restore mark removed before the tree it guards is on the card
- **Of:** PL-049
- **Findings:** C-DIST6-08, C-DIST3-16, the grader's `backuptool:1775` finding
- **Acceptance:** Sync before each removal of the mark; a mark this run made over an untouched tree goes with the failure (suite `b`, three checks, fail on `e7545eaeed`).

## PL-153: wifictl deletes the working profile
- **Of:** PL-053
- **Findings:** C-DIST4-02 = G-DIST1-06 (blocking), C-DIST4-10
- **Acceptance:** Rename by UUID before deleting; a connected leftover is adopted, every network's leftovers swept (suite `u`, fails on `e7545eaeed`).

## PL-159: An ownerless Steam download record held for good
- **Of:** PL-059
- **Findings:** C-DIST5-01
- **Acceptance:** Retired as an earlier boot's (the PL-059 harness extended: 29 of 29, 25 of 29 on `e7545eaeed`; D-SYS-017).

## PL-162: A folder judged racy against the scan's start
- **Of:** PL-062
- **Findings:** G-ES1-03
- **Acceptance:** Each stamp is judged against its own moment (ES `FolderStampsTests.cpp`, fails on `c2b04fb0e`).

## PL-165: The connections page adopts a moved first read as its baseline
- **Of:** PL-065
- **Findings:** C-ES1-02
- **Acceptance:** The first read is a baseline only over unmoved files (ES `tests/cloud-connections-refresh.py`, fails on `c2b04fb0e`).

## PL-166: The content picker's CONTINUE proven by a syntax check only
- **Of:** PL-066
- **Findings:** C-ES1-01
- **Acceptance:** The walk on the final image: CONTINUE exists only while a system is ticked (frames).

## PL-167: One why for two restore outcomes
- **Of:** PL-067
- **Findings:** C-ES1-05
- **Acceptance:** Each outcome has its own why, with French (ES `tests/maintenance-why.py`, fails on `c2b04fb0e`; `backuptool`).

## PL-201: Two clears at a managed exit refuse each other
- **Of:** #1535
- **Findings:** (found on build 30)
- **Acceptance:** `clear` waits briefly for the root lock (suite `ai` case G, fails on `e7545eaeed`).

## PL-202: Gamepad calibration's quit hotkey kills every python3
- **Of:** #1538
- **Findings:** (found while grading)
- **Acceptance:** The calibration runs and registers as `gpcal` (suite `aD`, fails on `e7545eaeed`); fullscreen is an open item to test on a handheld.

## PL-203: The core-dump floor case reads the host disk's free space
- **Of:** #1539
- **Findings:** (found running the control)
- **Acceptance:** The case runs on a private 8 MB tmpfs (section x3, five checks; fails with the keeper before G-03).

## PL-204: Offline-achievements toggles meet the service's own connection check
- **Of:** #1536
- **Findings:** (found on build 30)
- **Acceptance:** A toggle during start waits for readiness; the connection check holds no admission lease; a stop during it ends the service (suites `aB`, `aC`, fail on `e7545eaeed`).

## PL-205: The Lows not fixed in the round
- **Of:** --
- **Findings:** the standing Lows the fix round does not close
- **Acceptance:** Deferred to their tracking issue, each with its id and the reason it is Low.

## PL-206: #1526's record: acceptances and Phase 7 rows that do not match what shipped
- **Of:** --
- **Findings:** C-DIST7-03, G-ES1-01, C-DIST2-04, C-DIST4-14, PL-005's empty diff, PL-006's first clause, PL-014 and PL-059's holds, PL-029's row
- **Acceptance:** Each amended in `2026_11_29-milestone-m7-release-candidate/05-punch-list.md` with a dated note, or covered by a register row.

## PL-207: The suite's network test depends on the host's DNS
- **Of:** #1541
- **Findings:** (agent A)
- **Acceptance:** Resolution stood in; the section passes with DNS blocked.

## PL-208: CHECK SETTING STATUS reads a finished enable as unknown once HARDCORE is on
- **Of:** #1542
- **Findings:** C-DIST7-02's interface half (agent A)
- **Acceptance:** The parser accepts it; a unit test fails on `4a439148c`.
## PL-209: The quit hotkey's 5 s SIGKILL could cut a save still being written
- **Of:** #1543
- **Findings:** C-DIST4-03 re-graded Medium, RB-04 (the second opinion)
- **Acceptance:** A watch item: the slowest emulator's exit save time measured on the VM; a register row decides if any exceeds 5 s.

## Index

```yaml
punch_index:

- id: PL-101
  of: "PL-001"
  source_finding: "C-DIST1-03"
  outcome: open

- id: PL-103
  of: "PL-003"
  source_finding: "G-DIST1-01 (High), C-DIST2-10"
  outcome: resolved

- id: PL-104
  of: "PL-004"
  source_finding: "G-DIST1-04, C-DIST1-04, C-DIST7-03"
  outcome: resolved

- id: PL-106
  of: "PL-006"
  source_finding: "C-DIST1-01, C-DIST7-02"
  outcome: resolved

- id: PL-107
  of: "PL-007"
  source_finding: "C-ES1-01"
  outcome: open

- id: PL-108
  of: "PL-008"
  source_finding: "G-DIST1-03, with G-DIST1-12, C-DIST3-12, C-DIST3-13, C-DIST3-15"
  outcome: resolved

- id: PL-110
  of: "PL-010"
  source_finding: "G-ES1-01, C-DIST4-14"
  outcome: resolved

- id: PL-111
  of: "PL-011"
  source_finding: "G-ES1-02, C-ES1-01"
  outcome: open

- id: PL-112
  of: "PL-012"
  source_finding: "C-ES1-01"
  outcome: open

- id: PL-113
  of: "PL-013"
  source_finding: "C-DIST4-01, C-DIST4-03, G-DIST1-07"
  outcome: resolved

- id: PL-115
  of: "PL-015"
  source_finding: "C-DIST3-06"
  outcome: resolved

- id: PL-116
  of: "PL-016"
  source_finding: "C-DIST3-01 (blocking), C-DIST2-05, C-DIST3-17, C-ES1-07"
  outcome: resolved

- id: PL-117
  of: "PL-017"
  source_finding: "C-DIST5-03"
  outcome: resolved

- id: PL-129
  of: "PL-029"
  source_finding: "C-DIST2-01, C-DIST2-02, C-DIST6-15"
  outcome: resolved

- id: PL-133
  of: "PL-033"
  source_finding: "C-DIST2-04, C-DIST3-03"
  outcome: resolved

- id: PL-135
  of: "PL-035"
  source_finding: "C-DIST2-03, C-DIST3-04"
  outcome: resolved

- id: PL-147
  of: "PL-047"
  source_finding: "G-DIST1-02, C-DIST3-05, C-DIST3-07"
  outcome: resolved

- id: PL-148
  of: "PL-048"
  source_finding: "C-DIST6-05"
  outcome: deferred

- id: PL-149
  of: "PL-049"
  source_finding: "C-DIST6-08, C-DIST3-16, the grader's `backuptool:1775` finding"
  outcome: resolved

- id: PL-153
  of: "PL-053"
  source_finding: "C-DIST4-02 = G-DIST1-06 (blocking), C-DIST4-10"
  outcome: resolved

- id: PL-159
  of: "PL-059"
  source_finding: "C-DIST5-01"
  outcome: resolved

- id: PL-162
  of: "PL-062"
  source_finding: "G-ES1-03"
  outcome: resolved

- id: PL-165
  of: "PL-065"
  source_finding: "C-ES1-02"
  outcome: resolved

- id: PL-166
  of: "PL-066"
  source_finding: "C-ES1-01"
  outcome: open

- id: PL-167
  of: "PL-067"
  source_finding: "C-ES1-05"
  outcome: resolved

- id: PL-201
  of: "#1535"
  source_finding: "(found on build 30)"
  outcome: resolved

- id: PL-202
  of: "#1538"
  source_finding: "(found while grading)"
  outcome: resolved

- id: PL-203
  of: "#1539"
  source_finding: "(found running the control)"
  outcome: resolved

- id: PL-204
  of: "#1536"
  source_finding: "(found on build 30)"
  outcome: resolved

- id: PL-205
  of: "--"
  source_finding: "the standing Lows the fix round does not close"
  outcome: deferred

- id: PL-206
  of: "--"
  source_finding: "C-DIST7-03, G-ES1-01, C-DIST2-04, C-DIST4-14, PL-005's empty diff, PL-006's first clause, PL-014 and PL-059's holds, PL-029's row"
  outcome: resolved

- id: PL-207
  of: "#1541"
  source_finding: "(agent A)"
  outcome: resolved

- id: PL-208
  of: "#1542"
  source_finding: "C-DIST7-02's interface half (agent A)"
  outcome: open

- id: PL-209
  of: "#1543"
  source_finding: "C-DIST4-03, RB-04"
  outcome: deferred

```

## Phase 7 resolution gate

Distribution commits are on `feature/m7-fixes-of-fixes-20261130`, ES commits on `m7/audit-fixes-es-20261129`. "Open" means the fix or its proof is still owed; an item whose proof is a walk on the final image stays Open until its frames are filed.

| Item | Outcome | Evidence |
| --- | --- | --- |
| PL-101 | Open | fixed `7dbdbfd1a4`; the keyboard walk on the final image owed |
| PL-103 | Resolved | `fa0ac3deb4`, `1dc7d34368` (an empty tier left alone, the second opinion); suite `ap` fails on `e7545eaeed` |
| PL-104 | Resolved | `50f5675542`, `6eeb8d3c35`; suite `ar`; D-SYS-016; the PL-004 harness 18 of 19 with c-equal's expectation the old one; acceptance amended `83f475271a` |
| PL-106 | Resolved | `6b1aa74346`; suite `aA`; acceptance amended `83f475271a`; the interface's half is PL-208 (#1542) |
| PL-107 | Open | the walk on the final image owed |
| PL-108 | Resolved | `025e442a88` (agent C); `tools/cloud-input-test` 52 tests, 6 new failing on `e7545eaeed`; C-DIST3-13 left to the Low backlog (a design change) |
| PL-110 | Resolved | acceptance and Phase 7 row amended `83f475271a` |
| PL-111 | Open | ES `162f3d1f4`; the walk on the final image owed |
| PL-112 | Open | the walk on the final image owed |
| PL-113 | Resolved | `40eee10a08` (agent C), `5a9e6edd5c` (agent A, RA-06); suites `cA`, `aD`; the slow-exit question is #1543 |
| PL-115 | Resolved | `3b247925d4`; suite `au` |
| PL-116 | Resolved | `c628a84eef`, `268891b419`, `d3a92fdcf5`, `bad975429e` (whole-tree runs only, the second opinion), ES `4a439148c`; suite `ao`; D-CLOUD-201 |
| PL-117 | Resolved | `8006c74f5c`; the PL-017 harness, 83 outcomes and the new member |
| PL-129 | Resolved | `a9b6acef7f`, `114018c370`, `bad975429e` (`wait_for`); suites `aE`, `as`; Phase 7 row of #1526 corrected `83f475271a` |
| PL-133 | Resolved | acceptance amended `83f475271a` (D-CLOUD-149) |
| PL-135 | Resolved | `af53340e4d`; suite `at`; D-CLOUD-203 |
| PL-147 | Resolved | `98f9df40fe`, `4c91351fe1` (copy at the root, the second opinion); suites `aq`, A22 |
| PL-148 | Deferred | #1540 |
| PL-149 | Resolved | `a851deda02`, `1668199a6c` (the removal flushed, the second opinion); suite `b` |
| PL-153 | Resolved | `90aee23f37`, `078e701666`, `ee4ba88e3b`, `58ead26cbd` (duplicates and adoption order, the second opinion); suite `u` |
| PL-159 | Resolved | `8006c74f5c`; the PL-059 harness extended; D-SYS-017 |
| PL-162 | Resolved | ES `1e6e8553b` |
| PL-165 | Resolved | ES `3c994187e` |
| PL-166 | Open | the walk on the final image owed |
| PL-167 | Resolved | ES `a01c46030`, `3a24d4a5cf` |
| PL-201 | Resolved | `a89da1aad3`; suite `ai` case G; #1535 |
| PL-202 | Resolved | `af1b3b7034`; suite `aD`; #1538 |
| PL-203 | Resolved | `5330d6a70f`; #1539 |
| PL-204 | Resolved | `614a128c67`, `95b5221e64`; suites `aB`, `aC`; #1536 |
| PL-205 | Deferred | #1544 (99 Lows, each with its id and fix; D-QA-072) |
| PL-206 | Resolved | `83f475271a` (#1526's punch list amended); register rows D-SYS-016, D-SYS-017 |
| PL-207 | Resolved | `ecfc5d55b3` (agent A); #1541 |
| PL-208 | Open | #1542 |
| PL-209 | Deferred | #1543 (keep an eye on) |
