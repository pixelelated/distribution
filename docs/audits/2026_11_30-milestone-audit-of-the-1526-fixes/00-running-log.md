# Milestone Audit Running Log -- the audit of the fixes to #1526 (the M7 release audit's punch list)

**Auditor:** Code Auditor skill (orchestrator: OS work coordination, Claude Code on Opus 5.5 in Herdr pane w4:p2; seats: `anthropic/claude-fable-5.2` and `openai/gpt-6-astra` through the council Facilitator on OpenRouter, D-QA-048, D-WORKFLOW-049)
**Started:** 2026-11-30 02:18 UTC
**Scope:** the fixes since the audited round. Distribution `ab3dc40407..<final head>` and EmulationStation `3582ac97ce..<final head>`, both on the upstream-bound paths. The heads are final once P-03 and PL-010's stop-flag fix (ES `d708f2097`) pass `tools/es-syntax-check` on build 30's tree and land, with the route after them.
**Spec:** `docs/audits/2026_11_29-milestone-m7-release-candidate/05-punch-list.md` (74 items, each with its acceptance and its Phase 7 row), #1526.
**Why:** release-candidates.md step 4: the audit of the fixes before the device play test (D-WORKFLOW-062).
**Depth:** independent, with the release rule's two reviewers (D-QA-048): Fable 5.2 kept beside the Anthropic primary, as the release audit's review plan records; GPT-6 Astra is the reviewer from the other lab. Blind pass, then the refutation (Phase 4.6).

---

## Log Entries

### [Phase 0] 02:18 -- skill copy checked; folder made; heads pending

- `SKILL.md`, `phases.md`, `review-levels.md` and `templates.md` match `next` (last change `447719b3e3`, 2026-11-19).
- Diff sizes at the provisional heads: distribution `ab3dc40407..e0ed92c019` is 57 files and 507,610 bytes (402,138 without `tools/last-good-scripts-test`); ES `3582ac97ce..681ee2ad4` is 38 files and 171,565 bytes.
- **Packet plan, from the release audit's limits:**
  - GPT: two distribution packets and one ES packet, each about 380 KB or less (a GPT packet near 500 KB fails buffered).
  - Fable: sub-packets of about 130 KB or less (its full-size attempts spent the 128,000-token ceiling on reasoning).
- **Waiting on:** build 30 compiling EmulationStation, so that P-03 (`GuiMenu.cpp`, uncommitted in the ES fix worktree) and `d708f2097` (two headers) can pass `es-syntax-check`. Packets are cut from the heads after that.

### [Phase 0] 03:44 -- heads final; 13 packets cut; the probes started

- **Final heads.** Distribution `7be4c16e28` is route 19 on the fix branch. ES `c2b04fb0e` adds the P-03 fix `c336f48e2` and PL-010's merge, which brings `5a3c434a5` and `d708f2097`. `es-syntax-check` passed on build 30's tree for GuiMenu.cpp, ThreadedHasher.cpp and ThreadedScraper.cpp.
- **Scope.** Distribution `ab3dc40407..7be4c16e28`: 57 files, 507,829 bytes. ES `3582ac97ce..c2b04fb0e`: 39 files, 221,165 bytes. The fixes' own tests are included.
- **Spec.** `seats/punch-list-items.md`, 52,500 bytes: every item's What, Where and Acceptance, with its Phase 7 row.
- **Packets** (`/workspace/tmp/rocknix-session/audit-fixes/cut.py`; 0 wordlist hits):
  - GPT: `fx-dist-01` (49 files, 313,997 bytes), `fx-dist-02` (8, 193,832) and `fx-es-01` (39, 221,165).
  - Fable: `fx-dist-01f` to `07f` and `fx-es-01f` to `03f`, each at most 90 KB. The exception is `fx-dist-06f`, the scripts suite by itself at 105,472 bytes.
- **Review plan.** `second-opinions/review-plan.json` was written before any call, in the release audit's shape (#1525).
- **Probes started 03:42:53 UTC:** `fx-dist-02:gpt` and `fx-dist-07f:claude`, through `/workspace/tmp/rocknix-session/audit-fixes/dispatch.sh`. Harness waiter `baxmg9kwy`. The other 11 calls go once each probe's provenance names the pinned model.
- **Beside the audit.** The standard `vm-qa` run on build 30's image (`e0ed92c019`) started 03:43:33 UTC from that build's worktree. Results go to `/workspace/tmp/rocknix-session/vmqa30/`; waiter `b7mas3cfs`.

### [Phase 1 / 2] 04:28 -- the probes passed; 11 calls running; build 30's standard run failed five suites, two of them real

- **The probes passed identity.** `fx-dist-02:gpt`: `openai/gpt-6-astra`, served by OpenAI at max effort, 28,974 reasoning tokens. `fx-dist-07f:claude`: `anthropic/claude-fable-5.2` at xhigh, 47,674 reasoning tokens. The other 11 calls were dispatched at 03:58:36 UTC (waiter `bxry4bds4`).
- **Read so far:**
  - `fx-dist-02-gpt`: 8 findings (6 Medium, 2 Low). Its 32 "Partly met: test-only" verdicts come from the packet split: the production changes are in `fx-dist-01`.
  - `fx-dist-07f-claude`: 15 findings (6 Medium, 9 Low), on the rehearsal and lifecycle tests.
- **Build 30's standard `vm-qa` run** (`qa-e0ed92c019-webdav-a-20261130-0344`): VERDICT FAIL. Eleven suites passed, the scripts suite and the walks among them; five failed.
  - **register:** the fix branch's copy of the register lacks D-CLOUD-200. The final head takes `next`'s register.
  - **round-trip:** the test's ghost name was refused by PL-002's fix. The test is fixed (`e7545eaeed`) and passes on guest b.
  - **frame-diff:** PL-066's intended change on the systems page. Claimed (`e7545eaeed`).
  - **P-1, lifecycle, a regression:** #1467's retry disable is refused `busy` while the previous owner is still deactivating, and the guest stays stuck until a reboot. The round passed this case. An agent is bisecting patches 040 to 044 on guest a.
  - **P-2, time-to-play, a regression:** the exit sync's stamp takes 5.04 / 5.04 / 5.05 s over five runs on guest b, against D-CLOUD-119's 3 s; build 29 measured about 1.6 s. The sync itself takes about 1 s, so the time is spent before it starts. An agent is finding the step on guest b.
- **The host ES suites had read another tree.** Lifetime, french, quoting and menumap read `qa-integration` at `16dbac521`, because the build's copy of `vm-qa` predates #1513's gate. Rerun with `ES_SRC` at the shipped ES `c2b04fb0e`: all six PASS (`qa-e0ed92c019-webdav-a-20261130-0420`).

### [Phase 2 / 4.5] 04:47 -- 13 of 13 calls in; 198 findings; the four Highs verified

- **All 13 calls ended rc 0**, the last at 04:45:36 UTC. Every provenance file shows `outcome=success`, identity PASS and effort PASS: `openai/gpt-6-astra` and `anthropic/claude-fable-5.2`.
- **198 findings: 4 High, 77 Medium, 117 Low** (`02-forward-audit.md` § Findings index).
- **The four Highs were read against the fix branch.** G-DIST1-01 (PL-003) is confirmed High. G-DIST1-02 (PL-047), G-DIST1-03 (PL-008) and G-DIST1-04 (PL-004) are confirmed at Medium.
- **Findings both seats made:** PL-016's first-run guard; PL-033 implemented the opposite way to its acceptance; PL-059's legacy Steam start record; `wifictl`'s cleanup deleting the profile that just connected (`97996b9d84`'s follow-up).
- **Next.** The 48 code Mediums are graded in batches by read-only agents once the two regression agents return, with the decisive lines re-read here. The 28 test-gap Mediums and the Lows come after.

### [Phase 2.5] 05:00 -- P-2 withdrawn: the harness held the clock; #1535 filed for a race the timeline showed

- **P-2 (exit sync 5.04 s) is not a product regression.** Guest b's own clock stamped the exit sync at +1.580 s, as in the round (1.59 s). PL-013's `execute_kill` (`input_sense:264-270`) leaves `( sleep 5; kill -9 ... ) &`, which held `tools/time-to-play`'s SSH call open for 5 s, and the exit cell starts its clock only after that call returns.
  - Fixed on `feature/m7-exit-sync-time` (`80ec634bcc`, QA log `06358ca778`): five runs, stamp median 1.57 s.
  - Verified here: the commits, the five-run report, and the `sleep 5` subshell in `input_sense`.
- **#1535 (bug), found by the same timeline.** ES calls `LaunchRetirement::clear()` twice at once after an exit with a capture owed (`FileData.cpp:1411` and `:1463`). `clear_state()` takes `LOCK_EX|LOCK_NB`, and the losing call is refused: the capture is skipped and the player reads COULDN'T RECORD THIS SESSION'S SAVES.
  - It happened on 1 of 29 exits on guest b.
  - Both calls are in the round (`3582ac97ce`:1400, 1452), so it predates the fixes. It is one of PL-061's same-shape items.

### [Phase 2.5] 05:12 -- P-1 withdrawn: a race in the test and two defects in PL-006's case; #1536 filed

- **P-1 (lifecycle) is not a product regression.** `raofflineproxy.service` holds the admission lock shared during its connection check, at every start and every 15 s. Build 30's retry was submitted 0.29 s after RESTORED and got a by-design `busy`. The same check failed once on build 23 (#1503), before patches 040 to 044 existed.
  - With a resolver that never answers, the round's own test on the round's own modules fails too; build 30 passed 3 of 3 after reboots.
  - Verified here: the fixed test's three runs (25 PASS, 0 FAIL each) and the round's slow-DNS control (7 FAIL).
- **The rerun's stuck guest came from PL-006's test case** (`3dd7196865`). Its cleanup never ran, because `set_setting` in the test's own shell replaces the EXIT trap. Its last disable also left a record the test's own guard reads as pending. The product accepted the next toggle (04:26 UTC).
- **The fix:** `aa898f1ec3` (the test) and `6a7080ae45` (QA log), on `feature/m7-lifecycle-1467`. #1503 is commented with the cause.
- **#1536 (bug), three older product findings:** a toggle during the service's startup ends REFUSED; a busy toggle names the wrong reason; a stop during the startup check leaves the unit failed.
- **Both P-1 and P-2 were harness defects.** Build 30's product regressions: none found by the standard run.

### [Phase 4.5] 05:27 -- the 47 code Mediums graded; two defects block; #1537 and #1538 filed

- **The grading.** A read-only agent graded the 47 code Mediums at `e7545eaeed` and `c2b04fb0e`: 23 confirmed, 16 partly, 7 duplicates, 1 refuted; none Critical or High. Rows: `verification/mediums-graded.tsv`; verdicts: `02-forward-audit.md` § the 47 code Mediums.
- **Re-read by OS coordination.** PL-016's first-run marker (`cloud_saves_root:216-217`, called from `cloud_backup:2100` after any completed run) and the defaults (`BACKUPMETHOD=copy`); the dialog's promise (`GuiMenu.cpp:5950`); `chksysconfig:98`; `GPcal.sh:12` with `set_kill` (`001-functions:484`) and `input_sense:197-269`.
- **Blocking.** PL-053's wifictl defect (both seats) and PL-016's one-run marker (C-DIST3-01). The grader's fix for the second is not enough on a card that already had saves; the fix clears the marker only after both a backup and a restore have completed.
- **Not blocking.** PL-048's line-end cut (C-DIST6-05): follow-up.
- **Filed.** #1537, the audit's own issue (D-WORKFLOW-132: the fix round's work needs it before it starts); #1538, the gamepad calibration's quit hotkey running `killall python3`.
- **Running.** Two read-only graders for the remaining 147: 30 Mediums with the 35 test-gap Lows, and the 82 code Lows. They read the `e7545eaeed` worktree, so the fix round works in a worktree of its own.

### [Phases 1, 3, 4] 06:39 -- all 198 graded; the fix round under way; 01, 03 and 04 written

- **Grading done.** The two remaining graders: 65 test-gap rows (one blocks, C-ES1-01: PL-007, 011, 012 and 066 proven by syntax checks only) and 82 code Lows (none blocks). Recorded in `02-forward-audit.md` and `verification/`.
- **The fix round.** It runs on `feature/m7-fixes-of-fixes-20261130` from `e7545eaeed`, issue #1537.
  - OS coordination's fixes so far: PL-016, 053, 003, 047, 004, 029, 035, 015, 049, 059, 017, 001, #1535 and #1539, each with a case that fails on the audited head.
  - Agent B's five ES fixes (PL-011, 062, 065, 067, C-ES1-07) were re-checked by OS coordination. PL-011's test was rerun against both heads, and es-syntax-check passed on all six changed sources. The ES fix branch was fast-forwarded to `4a439148c`.
  - Agent A (the offline-achievements service, #1536, #1538, PL-006, PL-029's ctl half) and agent C (the quit hotkey's kill set, PL-008's typing) are running.
- **The scripts suite.** `a851deda02` failed seven checks, all the tests' own; `ee4ba88e3b` corrected them and passes (rc 0).
- **Register.** D-CLOUD-201..203, D-SYS-016, D-SYS-017.
- **Next.** Merge A and C; run the suite on the fix head; the second opinion (Phase 4.6) over 02, 03, 04 and the fix round's diff; then 05, the issue's checklist, and Phase 7.
