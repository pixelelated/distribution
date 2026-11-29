# Analysis — the M7 release candidate, everything of ours going upstream

**Auditor:** Code Auditor skill, milestone tier (orchestrator: Claude Opus 5.5, `claude-opus-5-5`; the seats: `openai/gpt-6-astra` at max and `anthropic/claude-fable-5.2` at xhigh, through the Facilitator on OpenRouter)
**Date:** 2026-11-29
**Subject:** the distribution's upstream-bound diff (`0f4806b59b..ab3dc40407`, 375 files) and the EmulationStation fork's (`1e0e53678..3582ac97ce`, 254 files)
**Spec:** the rule files and `docs/decision-register.md`; scope D-QA-071 (`01-research-notes.md` § 1.1)
**Punch-list issue (Phase 6):** #1526

---

## Executive summary

Both seats read everything of ours going upstream, blind to each other and to us. GPT-6 Astra made 16 calls; Fable 5.2 made 50 (dist-01 whole, then 49 sub-packets, because three of its four full-size attempts spent the reasoning ceiling). Together they returned **1,261 findings**: GPT 207, Fable 1,054, of which they filed **16 Critical and 87 High**. Every one of those 103 was read against the round's source (Phase 4.5). Then both seats were shown our verdicts and asked to knock them down (Phase 4.6: three refutation calls). Their challenges were settled from the source, the register and **eight VM runs on build 29** (N-3, the match count, the crash's after-state, MinIO in three shapes, N-1, the N-5 diagnosis and its replay, besides Phase 4.5's keyboard proof; two harness failures were rerun and are kept as records). On Fable's method finding (G-14), the read was widened to every Medium row in Data loss and Security and to every pair both seats filed (`02-forward-audit.md` § Verification).

What stands, as the punch list's 74 items (`05-punch-list.md`):

- **1 Critical.** The cloud sign-in window's on-screen keyboard kills the window when ENTER is pressed (#1522, both seats, proved on the VM twice). The fix is prepared.
- **18 High**, one of them conditional. In player terms:
  - **MATCH can delete what is not a system.** After SELECT ALL it removes installed themes, bezels and music. CREATE FOLDERS' own README defeats its empty-cloud safeguard. Its count reads 1 for any system of 1,000 files or more (VM).
  - **Cloud sign-in breaks after an ordinary setting change.** After a sign-in, changing HARDCORE MODE refuses every later sign-in until the value goes back or the device restarts (N-1, VM). One sign-in after a restart was refused once in eight tries and did not reproduce in an exact replay; it is a watch item, not a known bug (N-5).
  - **The phone keyboard.** It doubles or drops password characters on flaky Wi-Fi, and it carries the password over plain HTTP on the LAN. The transport is D-NET-012, which is Max's decision.
  - **Saves.** A one-component saves folder on an S3 bucket reads as empty, and the exit backups then overwrite the cloud's saves. Separately, a changed games card stops cloud sync for good, with no way out on the device.
  - **Credentials.** An upstream `ROCKNIX_BACKUP.zip` uploads to the cloud unstripped on the adoption path. ScreenScraper's media URLs may carry the player's password while peer verification is off (conditional).
  - **Crashes and stuck states.** The hasher and the scraper free themselves under a live pointer. A declined BIOS warning lets the next game start during a sync. Backing out of the offline page loses a promised setting. The exit hotkey lost upstream's force-quit of a hung game (a merge regression).
  - **Things that never work.** The CREATE IT offer always fails (N-3, VM). The first Steam install on a fresh device refuses its own plan (VM read). The Steam client extractor demands one exact archive while Valve's channel moves.
  - **Upstream fit.** Dolphin refuses every launch on a raw memory card the old launcher left. DuckStation's RK3566 link is gone, so that device's build fails.
- **52 Medium** and **3 Low sweeps**: the rule drift found, the upstream-fit notes, and the remaining seat items by area.

**Withdrawn from the Phase 4.5 summary.** "Nothing verified deletes a player's game saves or save states on a default path" no longer holds:
- a save replaced in a two-device hand-off, or at a wrong-clock startup, is kept one cycle and then pruned (F-D5a-06, F-D7a-09);
- the bucket saves folder (F-D7-07) loses cloud saves on a configuration the interface accepts;
- the launch gate's leak (F-E1c-01) can start a game on a save a restore is replacing.

"Nothing sends a credential off the device by default" holds for a fresh device. It does not hold for a device that adopted pixelelated from ROCKNIX (F-D8-06).

**Refuted on the VM:**
- the S3/MinIO folder refusal (F-D7-06, all three shapes work);
- launches wedged by the gate (G-01);
- the gate stuck after the keyboard crash (G-05);
- a hang at the match's delete cap.

**The recommendation:**
- Fix the Critical and the 18 Highs on `feature/m7-audit-fixes-20261129`, each with its VM proof. Then build a new head and a cold build of every image from it, and prove the set on the VM again (release step 2 onward).
- Fix the Mediums in the fork's own lanes in the same round where the fix is contained; the rest go to a follow-up issue by area.
- Put D-NET-012 to Max (done, #316). N-5 stays a watch item: the harness now keeps the lifecycle's records at any refused sign-in, which is the evidence that would make it a bug.

## Acceptance-criteria scorecard

The spec for this scope is the rules and the register, so the scorecard is per packet: what each seat filed (Fable's sub-packets are summed into their packet), and what the reading left standing.

| Packet | GPT (C/H/M/L) | Fable (C/H/M/L) | Filed C+H | Stand at High or above | To Medium | To Low | Disagreed |
| --- | --- | --- | ---: | --- | ---: | ---: | ---: |
| dist-01 | 0/2/8/2 | 0/0/12/21 | 2 | -- | 2 | 0 | 0 |
| dist-02 | 1/1/7/0 | 0/3/18/45 | 5 | F-D2b-01 (H), F-D2b-02 (H) | 0 | 3 | 1 |
| dist-03 | 1/1/6/0 | 1/3/30/33 | 6 | F-D3-01 = F-D3a-01 (C, both seats) | 2 | 2 | 1 |
| dist-04 | 0/4/8/0 | 0/1/38/33 | 5 | -- | 2 | 3 | 0 |
| dist-05 | 2/8/11/1 | 0/2/32/37 | 12 | -- | 6 | 6 | 0 |
| dist-06 | 3/6/10/0 | 0/6/35/51 | 15 | F-D6-01 = F-D6a-01 (H, both seats), F-D6-03 (H) | 10 | 2 | 0 |
| dist-07 | 1/12/8/0 | 0/4/33/28 | 17 | F-D7-06 (H) | 5 | 11 | 0 |
| dist-08 | 6/7/6/1 | 0/6/26/36 | 19 | -- | 10 | 9 | 0 |
| dist-09 | 1/1/4/0 | 0/4/27/24 | 6 | F-D9b-02 (H) | 3 | 1 | 1 |
| es-01 | 0/1/9/0 | 0/2/33/46 | 3 | -- | 2 | 1 | 0 |
| es-02 | 0/2/11/2 | 0/2/26/44 | 4 | -- | 1 | 3 | 1 |
| es-03 | 0/0/12/4 | 0/0/37/51 | 0 | -- | 0 | 0 | 0 |
| es-04 | 0/2/9/1 | 0/2/27/34 | 4 | -- | 2 | 2 | 1 |
| es-05 | 0/1/6/0 | 0/1/34/40 | 2 | -- | 0 | 2 | 1 |
| es-06 | 0/1/11/0 | 0/0/25/38 | 1 | -- | 1 | 0 | 0 |
| es-07 | 0/2/4/0 | 0/0/11/12 | 2 | -- | 0 | 2 | 0 |
| **Total** | 15/51/130/11 | 1/36/444/573 | 103 | **C 1, H 6** (+ N-1 from verification) | 46 | 47 | 6 |

The "Disagreed" column overlaps "To Low": a disagreed item keeps a Low when a residue remains (F-D2c-01's test gap, F-E4b-01 and F-E5b-01 as upstream fit). F-D9c-01 has no residue. "Stand" counts defects, so the two items found by both seats are one row each.

## Code Quality Assessment

### Strengths

- **The prior audits' fixes hold.** All six of #596's are in the round by content, and #307's are in place except PL-001's rule in two listings (§ 3.6.5).
- **The fork's identity and wordlist are clean in the packets:** 0 wordlist hits, 0 credential-shaped lines, `pkgcheck` 0 failures over 97 recipes (each guard proven to fire first).
- **Hardening that held under a hostile reading:**
  - the Steam installer's transactional staging (F-D9-01 needs power loss in the writeback window);
  - `cloud_capture`'s retire path;
  - the proxy's lifecycle once patch 029 is in (F-D3d-01);
  - the settings archive's credential strip (F-D8-01 needs a hand edit pugixml never writes).
- **Many Criticals fell on reading,** because the fork's guards sit one call away from the line the seat read: the interface's read-back after `--set-systems` (F-D6-07), ES calling only `--selected` (F-D5-01), `--no-restart` on every reset (F-D8-13).

### Concerns

- **Copies that drift** (§ 3.1): `conf_valid` three times, listing tests twice, the reserved names only on the local side, the README exclusion only on the restore side.
- **Success over a no-op,** six instances in new code after September's rule.
- **The offline-achievements gate:** one terminal test, four clients, no recovery verb.
- **Statics and self-deleting workers in ES** (`sPlayThroughSend`, `ThreadedHasher`, `ThreadedScraper`).

### Complexity hotspots

- `projects/ROCKNIX/packages/network/rclone/sources/cloud_content_restore` (dist-06: 15 Critical/High filed, 2 stand).
- `cloud_backup`, `cloud_restore` and `cloud_capture` (dist-05 and dist-07: 29 filed, 1 stands, 11 Medium).
- `backuptool` and `chksysconfig` (dist-08: 19 filed, the most of any packet; none stands High, 10 Medium).
- The proxy's patch stack (023-039), read here only as applied; a sub-packet that holds one patch misreads it.
- `es-app/src/FileData.cpp`'s launch gate (F-E1c-01, F-E1c-02, F-E1-01).

## Cornerstone Conformance

### Findings (the rows of `03-retrospective.md` § 3.2)

| Rule | Verified breaks | Stand at High or above |
| --- | --- | --- |
| Guards must fail closed | F-D1-01, F-D6-02, F-D6a-02, F-D6-09 | -- |
| Success reported over a no-op | F-D5-07, F-D5-09, F-D6-07, F-D4d-01, F-D1-02 | -- |
| Outcome vocabulary | F-D6a-03, F-D4-02 | -- |
| Every change lands on devices with state | F-D2b-01 | F-D2b-01 |
| Least surprise | F-E4-02, F-D6-03, F-D7a-02 | F-D6-03 |
| Upstream fit | F-D2b-02, F-E4b-01, F-E5b-01, F-D8-07, P-01 | F-D2b-02 |
| Flow and visual evidence | F-D3-01 (no keyboard walk) | F-D3-01 |
| The rules' own accuracy | `handheld-evidence.md:63-67`, `rclone-cloud-sync.md:130-131` | -- |

## Spec Fidelity

### Aligned

- D-CLOUD-054 (a changed saves card refuses), D-SYS-003 (the hang policy), D-NET-017 (verification waived for media only), D-WORKFLOW-243 (no retirement retry), D-WORKFLOW-144/145 (the name and the wordmark), D-CLOUD-063 (capture never refuses): the code does what each row says. Where that hurts, it is § Diverged's question for the row, not a code defect (F-D7a-02, F-D8c-03, F-E4b-02, F-E1c-02).

### Diverged

- **D-CLOUD-110:** decided, not implemented (F-D5b-01).
- **D-NET-012:** open; the release would ship an undecided trade-off (F-D6c-02, F-D6d-01).
- **D-CLOUD-175:** the content scripts still assume the retired migration's layout (F-D6-01, F-D6a-02).

## Missing Artifacts

- A walk over the sign-in window's on-screen keyboard (#1522 owes it with the fix).
- VM runs: CREATE FOLDERS on MinIO at the default path (F-D7-06); N-1; N-2; a match over 1,000 files, and `rclone delete --max-delete` at the cap on the image's rclone (F-D6a-03).
- An upgrade-rehearsal seed carrying a raw Dolphin memory card (F-D2b-01).
- An RK3566 build, or a check of upstream's devices beyond our three (F-D2b-02).
- D-NET-012's row; doctest's `LICENSE.txt` (P-01).

## Risk assessment

| Risk | Where | Likelihood | Impact | Standing |
| --- | --- | --- | --- | --- |
| Signing in on the handheld kills the sign-in window | `cloud-signin-window.c` `on_key`/`osk_type` (F-D3-01) | high (ENTER on the on-screen keyboard, the handheld's way to type) | medium (the sign-in cannot finish on the device; the phone route works) | Critical, VM-proved, #1522 |
| Scraped artwork removed from the device by a match | `cloud_content_restore --match` (F-D6-03) | medium (any match where the cloud lacks screenshots, fanart, boxart, wheel, mix or maps) | medium (re-scrape; time and API quota) | High |
| Saves, screenshots or backups treated as a system and restored or matched | `cloud_content_restore` (F-D6-01) | low (needs a copied-up `roms` folder and the player choosing it) | high (match removes local folders of another tier) | High |
| Every GameCube and Wii launch refused after the update | `dolphin-save-paths` (F-D2b-01) | medium on upstream's Dolphin devices; the Nova already runs it | high (no game until files are moved by hand) | High, upstream fit |
| RK3566 builds of DuckStation break | `duckstation-sa` (F-D2b-02) | certain on RK3566 | medium (a build failure, caught by the first RK3566 build) | High, upstream fit |
| A fresh S3/MinIO cloud cannot be set up at the default path | `cloud_setup` (F-D7-06) | high for S3/MinIO users | medium (a different path works) | High, VM run owed |
| Fresh Steam installs fail once Valve changes its client list | `Install Steam.sh` (F-D9b-02) | certain, at an unknown date | medium (fails safe; needs an OS update) | High |
| A sign-in refused until reboot after a hardcore change | the proxy's toggle gate (N-1) | medium (an ordinary sequence) | medium (restart the device) | High, VM run owed |
| A credential seen on the LAN | the phone keyboard page (F-D6c-02) | low (an observer on the same Wi-Fi during an opt-in sign-in) | high (a provider password) | High after 4.6 (technical); D-NET-012 put to Max |
| Installed themes, bezels and music deleted by MATCH | `cloud_content_restore` selection (G-03) | medium (SELECT ALL, then MATCH) | medium (re-installable, but the player's own) | High |
| Cloud saves overwritten after a false "nothing to restore" | bucket remotes with a one-component folder (F-D7-07) | low (a configuration the interface accepts) | high (another device's saves) | High |
| A replaced save pruned after one cycle | `cloud_backup`, `cloud_restore` (F-D5a-06, F-D7a-09) | low (a missed hand-off, a wrong clock) | high (the other copy of a save) | Medium |
| An adopter's unstripped archive uploaded | `cloud_backup` settings phase (F-D8-06) | medium for adopters from ROCKNIX | high (passwords and keys in the cloud) | High |
| A hung game that the hotkey cannot end | `input_sense` (G-12) | low per session, certain when a core hangs | medium (a power-cycle, with the writes that interrupts) | High |

## Coverage boundary

- **Agent-graded rows rest partly on the agents' citations.** The orchestrator re-read each batch's decisive lines (02 names them), not every line an agent cited. Each Medium or High fix re-reads its own lines before the code changes.
- **The seats read diffs and rule files, not the tree.** Fable read sub-packets of at most 130 KB, so a fix in another sub-packet was outside its view. F-D3d-01 read patch 024 without patch 029. The orchestrator's reading closes such gaps only for Critical and High.
- **The 1,158 Medium and Low items are the seats' own severities, not verified individually.** The protocol's kill pass is for Critical and High. They are leads for the fix round, and the punch list carries only those a verified item points at.
- **Runtime evidence:** F-D3-01 at Phase 4.5; at 4.6, eight runs on build 29 (§ Second opinion). Still read, not run: N-2 and the Wi-Fi profile findings (the VM kernel has no `mac80211_hwsim`), the phone browser's `/favicon.ico` against the PIN lockout, the hasher race's timing, the retirement helper's time at exit, and whether ScreenScraper's media URLs carry credentials (it needs a scrape with a QA account). No device was touched (D-QA-015).
- **N-5 is unexplained and not reproduced.** One sign-in after a reboot was refused with nothing on record. Six controlled sign-ins in a diagnosis run and the exact replay of the run were all admitted. It is kept as a watch item (bugs-are-agent-first.md), with the lifecycle's records captured at any future refusal.
- **The extension read** covers every Medium row in Data loss and Security (59) and every pair both seats filed (68). The other Medium rows (about 400 correctness, upgrade, concurrency and resource rows, mostly Fable's) are still the seats' own severities.
- **The proxy** was read as built: patches 023-039 applied to the cached `40201a2a` tarball (batches C and D).
- **The image's rclone (1.76.0) was not run** for F-D6a-03's count format; the host's 1.60.1 was, on scratch files.
- **Upstream's other devices are read, not built** (F-D2b-02 was found by reading).
- **Commit hygiene and the PR series are outside this audit:** the packets are range diffs, and the series is cut by content.
- **The vendored `doctest.h`** was read for its licence and version only.

## Finding Verification (Phase 4.5)

All 103 Critical and High seat items are in `02-forward-audit.md` § Verification, plus two the orchestrator found while verifying (N-1, N-2) and two primary findings from traces (P-01, P-03).

- **Verdicts,** over 104 graded rows (the 103 seat items, less F-D3a-01, which shares F-D3-01's row, plus N-1 and N-2):
  - 13 confirmed as described; a repeat of a re-graded GPT item keeps that item's lower severity;
  - 43 confirmed and re-graded;
  - 41 agreed and narrowed;
  - 6 disagreed with the artifact;
  - 1 lead (N-2, one VM run from settled).
- **Final severities:** 1 Critical (one defect, found by both seats), 7 High (six from the seats, one of them found by both, plus N-1), 46 Medium, 47 Low, 1 with no residue.
- **Method:**
  - The orchestrator graded 45 directly: GPT's dist-01 to dist-06, es-06 and es-07, and Fable's dist-02 and its repeats.
  - Read-only agents graded 58: GPT's dist-07 to dist-09 (28); GPT's es-01, es-02, es-04 and es-05 Highs with Fable's dist-03-c (8); and 22 of Fable's. Each section of 02 names the lines the orchestrator re-read. The rest of an agent's rows rest on its citations (§ Coverage boundary).
  - One item was proved on the VM (F-D3-01).
  - Ten of Fable's items repeat a GPT item (F-D3a-01 and nine more) and carry its grade.

## Second opinion (Phase 4.6)

**Primary:** Claude Code, `claude-opus-5-5` (Anthropic), from the session metadata.
**Depth:** independent, with the release rule's two seats (D-QA-048): GPT-6 Astra is the reviewer from another lab (D-WORKFLOW-137). Fable 5.2 is kept although its lab is the primary's, because release-candidates.md step 4 names both. **Perspectives:** 3. **External reviewers:** 2.
**Calls:**
- **Blind:** GPT 16; Fable 50 (dist-01 whole and 49 sub-packets), plus four full-size attempts that spent the ceiling.
- **Refutation:** GPT 1; Fable 2, split by our findings (A: dist-01 to dist-06 and N-1, plus new findings for the whole packet; B: dist-07 to dist-09 and EmulationStation).

**Run:** `tools/council/run invoke --member <gpt|claude> --provider openrouter --source-manifest second-opinions/refutation.manifest.json --prompt-file second-opinions/<gpt-brief|claude-brief-a|claude-brief-b>.md --output second-opinions/<gpt-audit|claude-audit-a|claude-audit-b>.md`, dispatched 09:11:34 UTC after `review-plan.json` gained the calls (`9a7e8a86f0`). The packet was 02, 03 and 04 through § Finding Verification (242 KB, hashed 09:10:57 UTC).

**Identity**, from each receipt (`second-opinions/*.provenance.json`):

| Call | Served model | Provider | Finish | Completion tokens | Output hash |
| --- | --- | --- | --- | ---: | --- |
| GPT | `openai/gpt-6-astra` | OpenAI | stop | 30,373 (24,344 reasoning) | matches |
| Fable A | `anthropic/claude-fable-5.2` | Anthropic | stop | 127,471 (116,116 reasoning) | matches |
| Fable B | `anthropic/claude-fable-5.2` | Anthropic | stop | 62,625 (55,757 reasoning) | matches |

Fable A came within 529 tokens of the 128,000 ceiling, so the split was needed. The blind calls' receipts are in `02-forward-audit.md` § How this phase was run.

**How the seat items were graded.** Every refutation and new finding is a lead. The orchestrator settled each one against the source, a VM run or a register row:

- four read-only agents answered the refutations' source questions (batches G to J);
- G-14's method finding was answered by extending the read to every Medium row in Data loss and Security (59; batches K and L) and to the pairs both seats filed (batch M);
- seven VM runs on build 29 settled the runtime questions.

The decisive lines of each batch were re-read; `02-forward-audit.md` § Verification, under "Phase 4.6 follow-through", holds every row.

### Grading of the seats' new findings (Fable A; GPT filed none)

| Seat item | Orchestrator's grade | Evidence |
| --- | --- | --- |
| G-01 a drifted gate refuses game launches too | **disagree, with the artifact** | `runemu.sh:60-75` checks `authorize`, the admission lock and `transition.json`, never `observe()`. N-1's VM run admitted all four launches after HARDCORE changes, in both orders. Widened instead: a sign-in alone arms the drift for later sign-ins (N-1). |
| G-02 the match confirmation is relied on while its count is wrong | **confirmed** (High as part of the match group) | VM: 1,234 files plan as 1 (rclone 1.76.0). The fix order (selection and rule-3 fixes with or before the count fix) goes into the punch item. G-02 (c), the hang at the cap, **does not hold**: the apply ended by itself, rc 7. |
| G-03 reserved and non-system folders are matched with no unusual layout | **confirmed, widened** | SELECT ALL stores `themes`, `bezels`, `music`, and MATCH plans their removal; `bios` from the BIOS page meets the rule-3 gap (batch H, H1). |
| G-04 the config put-back and validator fix | **disagree on point 1**; points 2-3 **confirmed** as fix design | An absent `.bak` exits before `source` (`clean_exit 1`). The fix needs both the key allowlist and integer checks (`RCLONE_OUTER` takes no `$`). |
| G-05 the Critical's after-state | **disagree, with the artifact** | VM: after the crash through `cloud_oauth`, the operation reached RESTORED (terminal), the proxy was back, and a second sign-in opened. |
| G-06 one present / absent / unknown helper for listings | **confirmed** as fix design | FTP's "absent" is exit 1, S3's is exit 3 (the VM, case C), rclone's not-found is 3/4; the fix round's listing helper decides absence by listing the parent. |
| G-07 F-D6-08's fix as written doubles characters | **confirmed** as fix design | Acknowledged-only advance re-sends a POST whose reply was lost; the fix numbers batches and the device drops repeats. |
| G-08 the fork fills storage its writers do not survive | **confirmed** (folded into F-D5b-01, Medium) | The stage has no reader (batch K); "do not seal until a reader ships" is the fix. |
| G-09 adopting raw Dolphin cards on every device | **agree, narrowed** | F-D2b-03 holds (a SIGKILL during the short copy leaves a stage that refuses later launches); F-D2b-06 does not reach a shipped mount. The adopt fix keeps the original card under a second name and is rehearsed. |
| G-10 the sign-in window: no sandbox, root, gesture-only host check | **confirmed**, Medium | `-DENABLE_BUBBLEWRAP_SANDBOX=OFF`; the unit has no `User=`; `cloud-signin-window.c:1393`. No register row accepts it. |
| G-11 "0 credential-shaped lines" against a hard-coded login | **disagree, with the register** | The recipe's login is the shared JELOS ScreenScraper identity, embedded by D-WORKFLOW-166; the scan was right. The strength is reworded to name it. |
| G-12 rows narrowed by "needs power loss" share a trigger the diff makes likelier | **confirmed** | The exit hotkey lost upstream's SIGKILL escalation in merge `f207c4ccd3` (now High, below); a hung emulator then ends at the power button. |
| G-13 relaxing the Steam client pin removes the only check | **disagree, with the artifact** | The client archive is checked against the manifest's sha256 over https-only curl (`Install Steam.sh:2246-2250,2464-2465`). |
| G-14 the kill pass sampled one seat about nine times as heavily | **confirmed**; the read was extended | 59 Medium Data-loss and Security rows read (batches K and L): F-D5a-06 and F-D7a-09 (saves kept one cycle only) and F-D2d-02 (avahi advertises root SSH) stand at Medium; none rose above Medium except through the refutation questions. The cross-seat pairs: batch M. |

### Grading of the seats' refutations of our findings

| Our finding (graded at Phase 4.5) | Seat says | Orchestrator's grade | Evidence |
| --- | --- | --- | --- |
| F-D1-01 build identity, failed `git status` | GPT High; Fable ceiling Medium | **disagree with the raise**; Medium | Needs a corrupt index on the build worktree; builds 29 and 672 read clean; the publisher refuses `dirty != "no"`, which the bug can fool. |
| F-D1-02 bootloader install reports success | GPT High; Fable Low | **agree, re-graded Medium -> Low** (Fable) | No automated path publishes a GENERIC_X64 image (batch J, J5). |
| F-D2b-01 Dolphin refusal | both agree High; Fable widen | **confirmed, narrowed in reach**; High | Exposure is a raw card still a real file; Wii launches refused too (batch J). |
| F-D2b-02 DuckStation RK3566 | GPT agree; Fable: depends on `cp` failing | **confirmed**; High | `set -e` stops the RK3566 build (batch J); loud, one-line fix. |
| F-D3-01 keyboard crash | both agree Critical | **confirmed**; Critical | Also through `cloud_oauth` on the VM (G-05). |
| F-D3-02 failed owner start | Fable: re-read on the final tree | **confirmed on the final tree**; Medium | Batch G, G2. |
| F-D3c-01 toggle refused after HARDCORE change | both: High (same defect as N-1) | **agree, re-graded Medium -> High** | Same terminal test as N-1, which the VM proved. |
| F-D4-02 failed top-up not retried | GPT High; Fable Medium | **disagree with the raise**; Medium | The next game played or the next boot retries; the card's sentence is the defect. Fable's caution stands: a failure marker with a backoff, not an unthrottled retry. |
| F-D4d-01 refresh counted done | GPT Medium; Fable Low | **agree, re-graded -> Low** (Fable) | No caller in the image (batch J, J1). |
| F-D5-03 / F-D7-02 validator arithmetic bypass | GPT Low; Fable conditional | **agree, re-graded Medium -> Low** | A restore lands the file only from a custom-LOCATIONS or hand-made archive (batch H, H4). |
| F-D5-04 / F-D7-04 put-back unchecked | GPT: one grade for both; Fable: depends on `.bak` | **agree, one grade**; Low | Needs a valid `.bak` and a failing `cp`/`mv` (batch H, H3). |
| F-D5-07 journal writes unchecked | GPT High; Fable Medium, widen | **agree with Fable**; Medium | A full card is the trigger (G-08 makes it likelier, not common). |
| F-D5-09 rotated-only settings folder reads COMPLETED | GPT High; Fable Medium | **agree with Fable**; Medium | A refused backuptool run reads COULDN'T FINISH, not COMPLETED (batch H, H6); F-E3-09 (the lost reason) stands at Medium. |
| F-D5-10 settings marker not bound to the account | GPT High; Fable widen | **agree with Fable**; Medium, widened | The marker also trusts local memory when the cloud copy is deleted (D-CLOUD-175). The fix checks that the remote copy exists. |
| F-D5b-01 seal stage, unbounded | GPT High; Fable Medium, other fix | **agree with Fable**; Medium | One copy per claimed path; no reader; D-CLOUD-110 unimplemented. The fix is: do not seal until a reader ships. |
| F-D6-01 / F-D6a-01 reserved folders as systems | both: widen | **confirmed, widened**; High | G-03 above. Backup direction: **disagree** (`--selected` never uploads them). |
| F-D6-02 match per-system listing | both agree Medium | **confirmed**; Medium | Fix with G-06's helper. |
| F-D6-03 match removes six media folders | GPT High; Fable narrow | **agree with Fable, re-graded High -> Medium** | Nothing in the image writes them; the remove branch keeps images, videos and gamelist.xml (batch H, H2). |
| F-D6-05 / F-D6-08 / F-D6c-01 phone keyboard delivery | GPT: F-D6-08 High; Fable: one defect, High | **agree, re-graded Medium -> High** | A masked provider password doubled or truncated without the player seeing it, on a route the risk table offered as the crash's workaround; fix per G-07. |
| F-D6-06 match skips an absent local system | GPT High; Fable Medium | **agree with Fable**; Medium | Needs the folder gone by other means. |
| F-D6-09 BIOS listing failure | GPT High; Fable Medium | **agree with Fable**; Medium | A transient fault; fix with G-06. |
| F-D6a-02 the setup's README defeats rule 3 | both: High | **agree, re-graded Medium -> High** | CREATE FOLDERS itself makes the evidence; the dialog's count is wrong for large systems (G-02). |
| F-D6a-03 the match count | GPT: target evidence; Fable: High if it hangs | **confirmed on the VM (count); hang refuted**; Medium | Batch "owed VM runs". |
| F-D6c-02 / F-D6d-01 phone page plain HTTP | GPT Critical; Fable High until D-NET-012 | **agree, re-graded Medium -> High** (technical) | A provider password in cleartext on the LAN on an offered route; disposition is D-NET-012, put to Max. Plus F-D6d-05 (PIN lockout by any LAN host) and F-D6c-18 (English-only pages), both Medium. |
| N-1 sign-in after a HARDCORE change | both agree High | **confirmed on the VM**; High | S3 and S5 refused, S4 admitted. |
| F-D7-03 / F-D7c-01 redaction tails | GPT narrow Medium; Fable: High if the bundle takes system.cfg | **confirmed, narrowed**; Medium | The bundle takes no `system.cfg` (batch I, I1). |
| F-D7-06 S3/MinIO layout refusal | both agree High, pending the run | **disagree, with the artifact** | VM cases A, B and C all create the folders and the marker. |
| F-D7-07 slashless bucket saves folder | GPT High; Fable likely High | **agree, re-graded Medium -> High** | The startup send and exit backups overwrite cloud saves after the false empty (batch H, H5); the rule's one-level refusal does not exist. |
| F-D7a-02 saves-root refusal, no way out | GPT Medium; Fable High | **agree with Fable, re-graded Medium -> High** | Replacing the games card on a two-slot device is ordinary; sync then stops for good with a "try again" that never works. The fix keeps what D-CLOUD-054 protects. |
| F-D8-02 changed backup folder exposes snapshots | GPT Medium; Fable Low | **agree with Fable, re-graded -> Low** | Two hand edits. |
| F-D8-03 boot check deletes a whole `.tmp` | GPT High; Fable Medium | **agree with Fable**; Medium | Needs an old-writer cut; one predicate for a whole `system.cfg` (Fable B). |
| F-D8-04 / F-D8a-01 restore not flushed | GPT Critical; Fable Medium, window wider | **agree with Fable**; Medium | Settings only; flush the two files, not a global `sync`. |
| F-D8-06 upstream archive uploads | GPT Critical; Fable High | **agree with Fable, re-graded Medium -> High** | Batch I, I2; 04's credential sentence is withdrawn for adopters. |
| F-D8-08 / F-D8b-01 refused launch leaves a ticket | GPT High; Fable: High if drift refuses launches | **confirmed**; Medium | Launches are not refused on drift (G-01, VM). The window is a launch during a live transition, which includes a sign-in window open with offline achievements on. |
| F-D8a-02 `valid()` refuses comments | GPT Medium; Fable: depends on the boot order | **confirmed**; Medium | `verify` runs before `sort_settings` (`001-setup:26-29`), so the session's settings are lost. |
| F-D8c-02 `wifictl connect` deletes first | GPT High for a "fork-added unkeyed path" | **disagree with the premise**; Medium | Upstream/next's unkeyed path is the same (`connection up`, delete, connect). Fable's fix note kept: keep the old profile until the new activation succeeds. |
| F-D8c-03 hang policy | GPT widen, Medium; Fable High | **agree with GPT**; Medium, widened | No trace on three RK families; `handheld-evidence.md` overstates. |
| F-D9-02 FEX preparation and the Steam-root plan | GPT High; Fable: depends on the fresh image | **agree, re-graded Medium -> High** | VM: a fresh device lacks `/storage/.local/share`. |
| F-D9a-01 FEX's 900 s clock | GPT Medium; Fable needs a number | **confirmed**; Medium | The size is not recorded; no progress is shown. |
| F-D9b-01 client download interruption | both Medium; Fable fix: boot id | **confirmed**; Medium | The fix records the boot id with the pid. |
| F-D9b-02 Steam client archive pin | both agree High | **confirmed**; High | Attributes: made 2.0 MS-DOS, mode 0666, deflate, per member (batch J). |
| F-E1c-01 play-through flag leak | both: High | **agree, re-graded Medium -> High** | The declined-warning path; the gate covers the startup restore (batch G, G4). |
| F-E1c-02 one helper call decides | GPT Medium; Fable High | **agree with GPT**; Medium, pending a measurement | Rate unmeasured; a read-only re-observation is a register decision. |
| F-E2b-01 hasher race | both: High | **agree, re-graded Medium -> High** | Window of two atomic writes on a daily pass with one or two games. |
| F-E4-02 offline page promise lost on BACK | both: High | **agree, re-graded Medium -> High** | About 20 s of "Checking..." to back out of (batch G, G5). |
| F-E4b-02 / F-E5b-06 media without peer verification | GPT Critical; Fable Medium; batch L High if URLs carry credentials | **agree, conditional**; Medium (High if the URLs carry credentials) | The premise is ScreenScraper's API, not the tree; a question for D-NET-017. |
| F-E6-01 the masker | both: Low | **agree, re-graded Medium -> Low** | No logged producer; an apostrophe SSID is masked. |
| F-D7-04, F-D6-07, F-D4-03, F-D8-10, F-E4-01, F-E5-01, F-D9-01, P-03 ("graded too low") | GPT / Fable B | F-D8-10 **agree -> Medium** (a bundle sent to a stranger carries save data); F-E4-01 **agree -> Medium** (UAF confirmed); F-D9-01 **agree -> Medium** (batch J, J4); F-D7-04 one grade with F-D5-04 (Low); F-D6-07, F-D4-03, F-E5-01, P-03 **disagree** (the interface refuses on a mismatch; the next index repairs; N-2 unproved; a downgrade or cross-build restore is not a supported path) | As cited. |
| F-D8-01 default-path variant (Fable B) | read F-D8a-07, F-E4a-11 | **disagree**: no leak today; F-D8a-07 Low (fragility) | Every secret-named key is stripped (batch I, I3). |
| G-12's exit hotkey (gpt F-D8-15, claude F-D8c-04) | both Medium | **confirmed, re-graded Medium -> High** | A merge regression of upstream's force-quit (`0bf9356953`). |

**New from the orchestrator during 4.6:** N-3 (the CREATE IT offer always fails, VM-proved, High), N-4 (turning offline achievements off undoes a later HARDCORE ON, Medium), N-5 (a sign-in refused after a reboot once; not reproduced in six controlled tries or the exact replay; a watch item).

**Net effect:** 12 findings re-graded up to High; 1 down from High (F-D6-03); 7 down from Medium to Low (F-D1-02, F-D4d-01, F-D5-03/F-D7-02, F-D5-04/F-D7-04, F-D8-02, F-E6-01); 3 up from Low to Medium (F-D8-10, F-E4-01, F-D9-01). F-D7-06 refuted on the VM. New from the orchestrator: N-3 (High, VM), N-4 (Medium) and N-5 (one sign-in refused after a restart, once in eight tries, not reproduced in an exact replay: a watch item). From the extension: two save-retention Mediums (F-D5a-06, F-D7a-09), the avahi advertisement (F-D2d-02) and the Mediums batch M kept. Disagreed with the artifact: G-01, G-04 point 1, G-05, G-11, G-13, F-D6-01's backup direction and F-D8c-02's premise. What the seats said they could not judge is in § Coverage boundary. The punch list carries the result as 74 items.


## Instruction File Recommendations

### Coverage Gaps (would-have-prevented)

- **`es-ui-style-guide.md` § Keep the flow and its visual evidence together:** the sign-in window's on-screen keyboard had no walk, and the Critical lived three months. Add the keyboard to `tools/vm-walks/` with #1522's fix, and name the sign-in window in the walk list.
- **`generic-x64-vm-testing.md`:** the VM has no simulated Wi-Fi radio (`# CONFIG_MAC80211_HWSIM is not set`), so every Wi-Fi profile finding is read, not run. Either enable hwsim on the GENERIC_X64 kernel or say in the rule which Wi-Fi claims the VM cannot make.
- **`rclone-cloud-sync.md`:** three statements do not match the code or the VM (`:130-131`, `:256`, `:770-772`); `handheld-evidence.md:63-67` overstates the hang policy. These are PL items; the rules change with them.

### Codification Gaps (needs-new-rule; 3+ instances)

- **Copies of one guard drift.** September's audit named it, and this one found it again: `conf_valid` three times, two listing tests, reserved names on one side, two maskers, two copies of a test tool. A rule alone was not enough twice. The step up is a shared helper (one listing helper, one validator, one name list) that the scripts source, with a check that refuses a second definition.
- **A contract changed without its callers.** N-3 (one ES caller of `cloud_setup --seed-folders` left on the old arguments) is the shape the session memory "grep callers by the name you changed" describes. The step up is a test that runs every ES call of each fork script against that script's argument parser.
- **Taking upstream back by hand loses pieces.** Two instances (G-12's force-quit, F-D2b-02's link). The step up: after a merge or take-back that touches a fork-modified file, list upstream's commits to that file since the merge base and say which are kept.

### Recommended Action Sequence

1. The Critical's fix built and proved (#1522), with the keyboard walk.
2. The match group in G-02's order: the selection and rule-3 fixes, then the count.
3. The gate (N-1, F-D3c-01), after N-5's replay is read.
4. The other Highs, each with its VM proof; then the Mediums in the fork's lanes.
5. The rule drift, in the same change as each code fix it describes.

## Quality self-check

| Item | Status |
| --- | --- |
| Acceptance-criteria scorecard present, IDs match 02 | present (per packet, the seats' filings; the post-4.6 counts are in the executive summary and 05) |
| Cornerstone conformance tables present | present (§ Cornerstone Conformance; 03 § 3.2) |
| Coverage boundary present (02 + 04) | present |
| Finding verification recorded for all Critical/High | present (103 of 103, 02 § Verification) |
| Second opinion recorded (Phase 4.6) | present; `tools/lint-audit-artifacts` does not accept this audit's review plan (two reviewers, one from the primary's lab, per-packet blind calls and a split refutation, all required by release step 4 and D-QA-048). The mismatch is a tool gap, #1525, not bent to fit; every other artifact check passes (`--phase pre-issue`). |
| Instruction file recommendations | present |
| Tier B visual-QA consolidation | absent: no UI change was made by this audit; the keyboard walk is a punch item |
| Verdicts use the defined vocabulary only | yes |
| Traceability / evidence / reproducible / actionable / complete | self-checked: every grade cites a file and line, a VM log or a register row; the VM scripts and logs are under `/workspace/tmp/rocknix-session/vm-owed/` (session scratch, not committed) |
