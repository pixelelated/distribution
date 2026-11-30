# Research notes -- the audit of the fixes to #1526

## 1.1 Scope and spec

- **What is audited.** The fixes to the M7 release audit's punch list (#1526, 74 items): distribution `ab3dc40407..e7545eaeed` (the fix branch `feature/m7-audit-fixes-20261129`, 57 files) and EmulationStation `3582ac97ce..c2b04fb0e` (`m7/audit-fixes-es-20261129`, 39 files), each fix's own tests included. Whether a test can fail on the round's code is part of the question.
- **The spec.** Each item's What, Where and Acceptance, with its Phase 7 row naming the commits that claim to fix it: `seats/punch-list-items.md`, extracted from `docs/audits/2026_11_29-milestone-m7-release-candidate/05-punch-list.md`.
- **Why now.** `release-candidates.md` step 4: the audit of the fixes before the play test (D-WORKFLOW-062, D-QA-048). Max's decision of 2026-11-29 keeps this release in the old order, with the long VM pass after the audit's fixes (D-WORKFLOW-258, #1533).
- **Depth.** Independent, two outside reviewers, as the release rule requires: Fable 5.2 and GPT-6 Astra through the Facilitator on OpenRouter (`second-opinions/review-plan.json`).

## 1.2 Provenance map (verdicts not transcribed)

- **The release audit** (`2026_11_29-milestone-m7-release-candidate/`) found the 74 items; its Phase 7 table records each item's outcome before this audit: 70 open as "fixed, in no image yet", PL-070 deferred to #1531, PL-073 to #322, PL-074 resolved (#1534).
- **Each fix's proof** is named in its commit and in a QA log under `docs/qa-logs/2026-11-29-1526-*` and `2026-11-30-1526-*`. The proofs are host tests, VM runs on build 30, and harnesses kept in the logs. Where a proof lives only in a session script, it is named as such in § Verification.
- **Build 30** (`e0ed92c019`, PC) carries every distribution fix but the two test-only commits after it and ES `c2b04fb0e`'s merge of PL-010 and P-03. Its standard VM run found two apparent regressions, both the tests' own (`00-running-log.md`, P-1 and P-2 withdrawn); it is not this audit's evidence for any verdict.

## 1.3 Mechanical checks, run

- **The packets.** `/workspace/tmp/rocknix-session/audit-fixes/cut.py` cut 13 packets from the final heads, whole files in path order: GPT 3 (`fx-dist-01`, `-02`, `fx-es-01`), Fable 10 (`fx-dist-01f`..`07f`, `fx-es-01f`..`03f`); 0 wordlist hits.
- **Seat provenance.** Every call's `final.verification.result` and `final.effort_verification.result` read PASS, with the served model from the provider's response (`seats/*.provenance.json`, `seats/claude/*.provenance.json`).
- **The scripts suite** on the audited head: PASS at `e7545eaeed` (the fix run of `c628a84eef` is the audited head plus one fix and its case).

## 1.4 Method

The seats' 198 findings were indexed (`02-forward-audit.md` § Findings index), every High read by OS coordination against the code, and the rest graded by three read-only agents against the code at the audited heads, each row with its decisive line (`verification/*.tsv`). A grader's verdict is a lead: every row graded to block, and every row the fix round acts on, was re-read by OS coordination before it was recorded.
