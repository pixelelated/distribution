# Milestone Audit Running Log — the M7 release candidate, everything of ours going upstream (#555)

**Auditor:** Code Auditor skill, read from `next` (orchestrator: Claude Opus 5.5, `claude-opus-5-5`, OS coordination)
**Started:** 2026-11-29 02:13 UTC
**Scope (D-QA-071, Max's words):** "We should audit all of the changes we've made since the last full release." The fork has no full release, so this is D-QA-048's full scope:
- the distribution's upstream-bound paths, from the merge base with `upstream/next` (`0f4806b59b`) to the round's head `ab3dc40407`;
- the EmulationStation fork, from ROCKNIX's master (`1e0e53678`) to route 17's commit `3582ac97ce`.
**Depth:** two external seats through the Facilitator on OpenRouter (release-candidates step 4, D-QA-048, D-WORKFLOW-049): Fable 5.2 and GPT-6 Astra. The orchestrator verifies every Critical and High finding against source or a run.

---

## Log Entries

### [Phase 0] 02:13 — Setup

- **Skill copy:** `next`'s SKILL.md and references, read from the primary checkout. The session's worktree copy is stale and is not used.
- **Tier: milestone.** The scope crosses every M7 epic.
- **Heads frozen:** distribution `ab3dc4040700d779ac3e99fd2265ee86b34ba983` and ES `3582ac97ce0b263ce32663c60ba59d60a4ea7996`. No commit lands on the round while this audit and its build set run.
- **One caveat.** `3582ac97ce` (#1518's fix) has not been through a compiler. Build 29 is the first, so the seat calls wait for its EmulationStation step.
- **Packets** (`seats/manifest.json`): 375 distribution and 254 EmulationStation files, in 9 + 7 packets cut at 380 KB, leaving room under the GPT seat's ~500 KB limit for the embedded rule files.
  - `external/doctest/doctest.h` (vendored, 7,134 lines) is outside the packets. The primary reads its licence and version.
  - The size comparison with the readings not taken is on #555, comment `7249255298`.
- **Packets scanned before anything leaves the machine:**
  - The fork's secret pattern found no hit. The pattern was proven on a constructed line first; an earlier scan with `grep -f` over the pattern file's shell assignment could not have fired, and was discarded.
  - The wordlist found 0 hits.
- **Seat probes** (`seats/probes/`), 1 word each, `outcome=success`, identity read from the provider response:
  - claude: `anthropic/claude-fable-5.2`, Anthropic, effort xhigh;
  - gpt: `openai/gpt-6-astra`, OpenAI, effort max.

### [Phase 1] 02:15 — Provenance, pkgcheck, the vendored header

- **Prior audits:** #307 (September 25, full) and #596 (October 14, delta) are closed with every item ticked. Nothing since October 16 has had an audit.
- **`pkgcheck`:** 97 recipes, 0 failures. Proven to fail on a constructed late-binding violation.
- **P-01 (Low, upstream fit):** doctest's header points at a `LICENSE.txt` that is not shipped.
- **Briefs and manifests** for the 16 packets are written. Each call's prompt is at most about 470 KB.
- **The dispatch** (`/workspace/tmp/rocknix-session/audit-dispatch/dispatch.sh`, four calls at a time, resumable) waits for build 29's EmulationStation step. Harness waiter `befry3sgw` fires on that step's DONE or FAIL, or when the build ends.

### [Phase 1] 02:16 — Freshness; what is committed

- **`fork-package-freshness`:** rc 2. `raofflineproxy` is 10 behind, and 26 of the tool's listed packages have no recipe in the round's tree. This is step 0 (P-02), not a code finding.
- **What is committed:**
  - The packets' `.diff` files are **not committed or pushed**. The round's head and the EmulationStation source are not published, and publication is Max's decision. Sending them to the two seats is the audit itself, as in September and October.
  - Only the text records go on `next`: this log, the notes, the briefs, the source manifests and the probes. Each manifest carries its packet's sha256.

### [Phase 2] 05:05 — The 32 calls started

- **Build 29** (the PC image of `ab3dc40407`, run `20261129T015638Z-f922c8f6`) ended rc 0 at 05:02 UTC, 649/649. Its EmulationStation binary (`emulationstation-m7-20261129-ffabb248901c`, stamped 04:14 UTC) carries the #1518 strings, so the fix the packets show has now been through a compiler.
- **The dispatch started at 05:03:08 UTC**, four calls at a time: `/workspace/tmp/rocknix-session/audit-dispatch/dispatch.sh`, pid 682993 (setsid), progress in `progress.log` beside it, its end in `rc` and `ok-count`. Harness waiter `bpg4g9105` fires when `rc` is written or the dispatch dies. If the session ends the waiter goes with it; the script resumes, skipping calls that hold rc 0.
- **Started later than it could have:** the waiter for the EmulationStation step looked for `[DONE] build emulationstation:target`, and the log writes `install` for a package built as a dependency. It fell through to the build's end, about 48 minutes after the step. Friction line, #1520.

### [Phase 1, correction] 05:07 — P-02 withdrawn

- The 02:16 entry's freshness run was the tool by hand from the round's worktree. With no `FRESHNESS_HEAD` it reads `next`'s package list (#1460's defect, second encounter; the tool's default is now #1521). `tools/rc-preflight --tree <round> --only packages` at `ab3dc40407`: **PASS**, 1 behind and accepted (`raofflineproxy`, D-RA-054), 15 current, 4 inherited, 2 local, 6 pinned. P-02 is withdrawn in `01-research-notes.md`; step 0's packages item is clean.

### [Phase 4.6 plan] 05:11 — The review plan, written late

- `second-opinions/review-plan.json` is written now. The skill asks for it before dispatch; the blind calls went at 05:03 UTC with their plan only in this log's Phase 0 and 1 entries. It records the primary (Claude Opus 5.5, Anthropic, from the session), both reviewers, the 16 blind calls each, and the refutation call each that is still owed.
- **Still owed after the blind pass:** Phase 4.5 (our own refutation of every finding), then one refutation call per reviewer carrying our findings and the blind lists (Phase 4.6's milestone shape), then `04-analysis.md` § Second opinion. Both reviewers are kept although Fable shares the primary's lab: release step 4 and D-QA-048 name both.

### [Phase 4.6 blind] 05:27 — The Fable seat runs out of tokens; the GPT seat continues alone for now

- **What the logs show.** `dist-02-claude` attempt 1: http 200, `model=anthropic/claude-fable-5.2`, `reasoning=128000`, `content=0b`, `outcome=retry(empty_content)` after 1,219 s: the whole 128,000-token ceiling went to reasoning. `dist-01-claude` attempt 1: `outcome=retry(response_body_error)` after 897 s, no model named. The Facilitator retries at the same ceiling (128,000 is the recipe's maximum), so a retry can only succeed by chance.
- **Why it was not seen before.** October's Fable 5.1 blind call (`2026_10_14-…/second-opinions/claude-blind.md.provenance.json`) read a 325,533-token prompt with 86,677 reasoning tokens. These packets are about 130,000 tokens; Fable 5.2 (in the seat since 2026-11-19) reasons further at the same effort. The seat probes were one word and could not show it.
- **What was done** (05:26 UTC): xargs (pid 682996) stopped, so no new call starts; `dispatch.sh` then wrote its `rc` with 2 calls done. The three Fable calls in flight finish their current attempt under `claude-attempt-guard.sh`, which stops a call at its next failed attempt and leaves a success alone (`guard.log`). `dist-03-gpt` finishes where it is. `dispatch-gpt.sh` (pid 925639, from 05:27:05 UTC) runs the GPT seat's other 13 packets three at a time; harness waiter `bp0892x9i` on its `gpt.rc`, `b6xkaqkfp` on the guard.
- **Next for the Fable seat:** read the three attempts' outcomes, then re-cut its packets smaller (the same files, more packets) and run them under the same recipe (Fable 5.2, xhigh, OpenRouter). The seat is paused, not dropped: release step 4 and D-QA-048 need both.

### [Phase 4.6 blind] 05:44 — The three Fable attempts in flight; a correction

- **`dist-01-claude` succeeded on attempt 2:** `anthropic/claude-fable-5.2`, provider Anthropic, identity from the provider response, effort verification PASS; 249,274 prompt tokens, 107,600 reasoning, 36,384 bytes, 33 findings; upstream cost $6.93. Packet dist-01 has its Fable read, so its four sub-packets are not run.
- **`dist-02-claude` attempt 2 and `dist-03-claude` attempt 1 ran out again:** 126,109 and 123,277 reasoning tokens, content cut off (`truncated_content`). The guard stopped each at that failure (05:44 and 05:39 UTC; rc 143). Across the four full-size attempts, one finished.
- **Correction to the 05:26 entry:** "these packets are about 130,000 tokens" was GPT's count (`dist-01-gpt`: 129,085 prompt tokens). Fable counts the same packet as 249,274. So October's Fable 5.1 call (325,533) was larger still, and the difference is the model's reasoning, not only the size.
- **The Fable sub-packets** (`seats/claude/`, 53 at up to 130 KB of diff each, by file, a file larger than that by hunk and then by line, the strict reassembly check passing; diffs excluded from git like the first cut). One single-attempt probe on `dist-02-a` (102 KB) has run since 05:33 UTC (harness waiter `bzooxc3p5`); the fan-out waits for it.

### [Phase 4.6 blind] 05:51 — The Fable probe passed; the Fable fan-out started

- **Probe `dist-02-a`** (102 KB of diff), one attempt: success, `anthropic/claude-fable-5.2` from the provider response, effort PASS; 61,162 prompt tokens, 95,151 reasoning, 29,929 bytes, 18 findings, 1,028 s, upstream $4.78. Reasoning stayed near 95,000 on a quarter of the packet, so a call still has about 33,000 tokens of margin, not more.
- **`dispatch-fable.sh`** (pid 1111227, from 05:51:33 UTC): the other 48 sub-packets (dist-01's four are not run), three at a time, `--max-retries 1` (two attempts each), outputs `seats/claude/<sub>-claude.md`. Harness waiter `bwff55pk6`. Beside it the GPT seat's dispatch, 6 of its 13 done by 05:47.
- **Cost, projected:** GPT about $60 for 16 calls ($3.70 each); Fable about $230 for 48 sub-packets at about $4.80, plus the failed full-size attempts (at most about $31) and dist-01's read ($6.93); then the two refutation calls. About $330-380 in all, inside the $300-450 put to Max.

### [Phase 4.5] 06:29 — Verification so far; a crash proved on the VM

- **Working notes:** `/workspace/tmp/rocknix-session/audit-verification.md` (folded into `04-analysis.md` at synthesis). Every Critical and High item from the outputs in by 06:28 UTC is graded: dist-01 to dist-06 by the orchestrator against the round; dist-07 to dist-09 by two read-only agents whose cited lines were spot-checked; the eight Highs from es-01, es-02, es-04, es-05 and Fable's dist-03-c are with a third.
- **The shape so far.** Most seat Criticals and Highs are real defects in a narrower case than claimed, and re-grade to Medium or Low once reachability is read (who can write the input, what guard follows, how likely the trigger). Those kept at High or above:
  - **F-D3-01 (both seats, independently): the sign-in window's on-screen ENTER kills it. Proved on build 29** (`docs/qa-logs/2026-11-29-signin-osk-enter/`): 4,768 Return events in one millisecond, the process gone. DEL closes the keyboard instead of deleting. **Critical; #1522.**
  - F-D6-03: match removes scraped folders the metadata list misses (fanart, boxart, wheel, mix, maps, screenshots). High.
  - F-D6-01: reserved folders (savefiles, backup, themes...) offered as systems when the cloud's ROMs/ holds them. High.
  - F-D2b-01: dolphin-save-paths refuses every GameCube and Wii launch on a raw memory card upstream's launcher left as a file. High (upstream fit).
  - F-D7-06: the layout check refuses a fresh S3/MinIO folder at the default path. High by reading; one MinIO VM run owed, after the build.
- **P-03 (from #1518's trace):** STOP LAUNCHING THIS GAME AT STARTUP leaves the proof key. Low.
- **#1518 closed as completed** (07739fb587: the kept game starts on the next boot through the launch policy).
- **The handheld builds wait for the punch list.** Confirmed High findings in the fork's own cloud code mean the head moves; H700 and SM8550 (whose build roots were already gone) are built once, from the head with the fixes. The PC image of `672a7c995f` (the RG SP's and the Nova's build) runs now: `m7-generic-x64-672a7c995f-20261129/.build-runs/20261129T062659Z-d56d115a`, submitted 06:26:59 UTC after #1523 (nine unconsumed reservations refused the first launch).

### [Phase 4.5] 06:46 — The GPT seat complete and graded; three VM runs owed

- **GPT-6 Astra: 16 of 16 blind calls**, each `outcome=success`, served model from the provider response, effort verification PASS; upstream $55.21 in all. Every Critical and High it raised is graded (working notes).
- **Batch C** (eight Highs from es-01, es-02, es-04, es-05 and Fable's dist-03-c) graded by a third read-only agent; the toggle gate re-read at the proxy as built (the cached 40201a2a tarball with its 37 patches). New and kept High: **N-1**, the offline-achievements toggle's `submit()` gate also refuses the cloud sign-in window after a hardcore-mode change, until reboot.
- **#1522's fix prepared** (`54c1e5c318` on `feature/m7-audit-fixes-20261129`, local, uncompiled: the host has no GTK headers).
- **VM runs owed once the `672a7c995f` build is off the machine:** F-D7-06 (MinIO CREATE FOLDERS at the default path), N-1 (toggle, change HARDCORE MODE, open a sign-in), N-2 (an open saved network, then ENABLE WI-FI off and on). Each turns a reading into a VM verdict before the punch list.

### [Phase 4.6 blind] 08:53 — The Fable seat complete; its Highs in verification

- **Fable 5.2: every call ended by 08:49:57 UTC.** 49 sub-packet calls (dist-02 to dist-09 and es-01 to es-07) and dist-01's full read, 50 outputs. Each provenance names `anthropic/claude-fable-5.2` from the provider response, served by Anthropic, finish `stop`, and each output's hash matches its record. Tokens across all recorded attempts: about 4.08 M in and 4.95 M out, about $230 at the list price; the four full-size attempts that ran out are on top.
- **Both reviewers' blind passes are done.** Fable raised 1 Critical and 36 Highs:
  - 6 were graded earlier (the keyboard crash, F-D3a-01 = GPT's F-D3-01, independently; the Dolphin refusal; DuckStation's RK3566 link; the SDL2 patch; the two toggle-gate items);
  - 9 repeat GPT items already graded, recorded in the working notes (one note added: the retired Tools entries still sit in `misc/modules/sources/gamelist.xml`, and `rclone-cloud-sync.md:130-131` still describes them);
  - 22 are with three read-only agents (batches D, E and F: the browser lock, the proxy refresh, the seal stage, the setup's README, the object count, the phone keyboard's transport, the saves-root refusal, the last-good copy, `valid()`, `wifictl connect`, the hang policy, the FEX and Steam installers, `OS_BUILD`, and six EmulationStation items). Their cited lines are spot-checked before a grade stands.
- **Running:** the `672a7c995f` PC build at 645/654 (qtdeclarative), harness waiter `bauiabitd`. The three VM runs wait for it.

### [Phase 4.5] 09:05 — Every Critical and High graded

- **All 103 Critical and High items** (GPT 15 + 51, Fable 1 + 36) carry a grade in the working notes. The last 22 were Fable's, graded by three read-only agents (batches D, E and F). The orchestrator re-read the decisive lines of each batch: the proxy's patch 029, `cloud_content_restore:702,772`, `wifictl:173-180`, the kernel configs, `chksysconfig valid()`, `ThreadedHasher.cpp:120-382`, `config/build-identity:42-43`, the Steam extractor's checks, `FileData.cpp:990`, `Scraper.cpp:550`, and the register rows cited.
- **Fable's 22:** one stays High; fourteen re-grade to Medium, three to Low; four are disagreed (F-D3d-01, fixed by patch 029; F-D9c-01, `OS_BUILD` is exported by `config/build-identity`; F-E4b-01 and F-E5b-01, the decided identity in our image and an upstream-fit note only).
- **Kept at High or above, both seats:**
  1. F-D3-01 / F-D3a-01, the keyboard crash: Critical, VM-proved, #1522, fix prepared.
  2. F-D6-03, match removes scraped folders.
  3. F-D6-01 / F-D6a-01, reserved folders offered as systems.
  4. F-D2b-01, the Dolphin refusal (upstream fit).
  5. F-D2b-02, DuckStation's RK3566 link (upstream fit).
  6. F-D7-06, the S3/MinIO layout refusal (VM run owed).
  7. N-1, the toggle gate refusing the sign-in window (VM run owed).
  8. **F-D9b-02 (new):** the Steam client extractor demands one exact 55-file archive while the download follows Valve's moving beta channel, so fresh Steam installs fail once Valve changes the list. October's audit deferred it as G-03 to #563.
- **A release decision, not a code fix: D-NET-012 is still open.** The phone keyboard page crosses the LAN in plain HTTP, PIN included (F-D6c-02, F-D6d-01, both Medium as code findings). The September audit asked for a row deciding it; none was written. It goes to Max with the punch list.
- **Decision drift found:** D-CLOUD-110 (the seal stage shrinks to one cache) is not implemented (F-D5b-01, Medium).
- **New VM run owed:** whether the image's rclone exits from `rclone delete --max-delete` once the cap is hit (host 1.60.1 did not); the match's remove branch is not under the inactivity bound. It runs with F-D6a-03's proof after the build.

### [Phase 3-4.6] 09:11 — 02, 03 and 04 written; the refutation calls started

- **`02-forward-audit.md`:** the index of all 1,261 blind findings (`audit-m7-collect.py --table`) and § Verification, the working notes folded in, one row per Critical and High.
- **`03-retrospective.md`:** across the epics. Copies of one guard drift apart (`conf_valid` three times, two listing tests, reserved names on one side only). Success over a no-op recurs six times after September's rule. The offline-achievements gate has four clients and no recovery short of a reboot.
  - **#596's six fixes are in the round by content.** PL-004 and PL-006 arrived without their commit (`d9054efc46` is not an ancestor; its lines are present).
  - **#307 PL-001's rule fails in two listings** (F-D6-02, F-D6a-02).
- **`04-analysis.md`, through § Finding Verification:**
  - Of 103 filed Critical and High items: 1 Critical and 6 High stand (with N-1, 7 High); 46 go to Medium, 47 to Low, and 6 are disagreed.
  - The orchestrator graded 45 directly; read-only agents graded 58, with decisive lines re-read.
- **Phase 4.6, the refutation pass, dispatched 09:11:34 UTC**, after `review-plan.json` gained the three calls (committed first, `9a7e8a86f0`; the blind pass's plan was written late, and this time it was not). The calls:
  - GPT-6 Astra, one call refuting all 55 of our Medium-or-above findings;
  - Fable 5.2, two calls on the same packet (A: new findings and our dist-01 to dist-06 items; B: dist-07 to dist-09 and EmulationStation), so neither spends its ceiling.

  Packet: 02, 03 and 04 (`refutation.manifest.json`, 242 KB). Dispatcher `dispatch-refute.sh` (setsid), harness waiter `b4dvgoibf`.
- **Still running:** the `672a7c995f` PC build at 648/654; waiter `bauiabitd`.

### [Phase 4.6] 09:46 — Refutations back; the 672a7c995f build accepted; upgrade-start PASS

- **All three refutation calls succeeded:**
  - GPT-6 Astra: one call, 30,373 completion tokens.
  - Fable 5.2 call B: 62,625 completion tokens.
  - Fable 5.2 call A: 127,471 completion tokens, finish `stop`. Without the split it would not have fit.
  - Each receipt names the served model and provider, and each output hash matches.
- **What they raise.**
  - Re-grades upward: the toggle and launch gate, the match safeguards, the phone keyboard's delivery, the hasher race, the offline page's promise, the upstream backup archive's upload.
  - Fourteen new items from Fable (G-01 to G-14).
  - **G-14, a method finding:** sampling by seat severity read GPT's rows about nine times as often as Fable's. Fable files most items at Medium.
- **Grades already settled from the source:**
  - The hasher race needs a pass of one or two games: with none, no thread starts. With one or two, the window is two file writes, so it stands at High.
  - F-D8c-06's ScreenScraper login is the shared JELOS account D-WORKFLOW-166 decided to embed.
  - GPT's case on the Wi-Fi profile rests on a fork-added unkeyed path. `upstream/next`'s `wifictl` has the same path, so that premise is wrong.
- **Extension, running:**
  - four read-only agents on the refutations' source questions (batches G to J);
  - three on the 59 Medium rows in Data loss and Security and on the cross-seat pairs (K, L, M).
  - The VM scripts' agent was asked to add a game launch to N-1's run, and a fourth proof of what the keyboard crash leaves behind (G-05).
- **The `672a7c995f` PC build** ended 09:30:54 UTC, rc 0, 654/654. `image-acceptance` gave 21 PASS and the two PC-only bootloader FAILs build 29 also has. The admission is consumed (`eb9e7404`).
- **Rehearsals from `672a7c995f` to build 29:**
  - Both copies failed one test-side check each: the tool had diverged (#1524, friction logged).
  - The merged tool (`006d2f1965`) passes 52 checks.
  - `rc-preflight --only upgrade-start` reads PASS for all three test devices.
  - **#1455 closed as completed.**

### [Phase 4.6-5] 12:58 — The second opinion graded; the punch list written

- **The refutation pass, graded** (`04-analysis.md` § Second opinion).
  - The seats' challenges were answered from the source by four read-only agents (batches G to J).
  - Fable's method finding G-14 widened the read to the 59 Medium rows in Data loss and Security and to the 68 pairs both seats filed (batches K, L, M).
  - Eight VM runs on build 29. Two harness failures were rerun and kept as records: a leftover QA folder, and a `set -u` helper against the image's `get_setting`.
- **What moved.**
  - Twelve findings rose to High.
  - Down: F-D6-03 to Medium, and seven Mediums to Low.
  - Refuted on the VM: F-D7-06 (S3/MinIO, three shapes), G-01, G-05, and the hang at the match's delete cap.
  - Proved on the VM: N-1 and N-3, and F-D6a-03's count.
  - New: N-3 (High), N-4 (Medium).
  - N-5, one sign-in refused after a reboot, did not reproduce in a six-step diagnosis or an exact replay: a watch item.
- **04's two reassurances withdrawn.**
  - Saves: a replaced save is kept one cycle; the bucket saves folder; the launch gate's leak.
  - Credentials: an adopter's unstripped archive uploads.
- **`05-punch-list.md`: 74 items** (1 Critical, 18 High with one conditional, 52 Medium, 3 Low sweeps), Markdown and YAML index generated from one list (`/workspace/tmp/rocknix-session/audit-m7-punch.py`).
- **`tools/lint-audit-artifacts --phase pre-issue`:** every check passes but the review plan's shape, which the release rule sets and the lint cannot describe: #1525.
- **Committed here:** 02 (Phase 4.6 follow-through and a seat-and-number index), 03 (§ 3.8), 04 (summary, risks, coverage, § Second opinion, recommendations, self-check), 05, and the three refutation outputs with their receipts. The blind seat outputs stay uncommitted (they quote unpublished code; publication is Max's).
