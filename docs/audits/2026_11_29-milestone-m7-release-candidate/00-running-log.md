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
