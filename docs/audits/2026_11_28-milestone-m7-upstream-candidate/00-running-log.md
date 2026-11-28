# Running log: the M7 upstream-candidate audit (milestone tier)

Release-candidate step 4 (`release-candidates.md`), for everything going upstream (D-QA-048), on the round's final head. Owner: OS coordination. Tracked on #555. The size question is with Max (put 2026-11-28 11:05 UTC).

## 2026-11-28 18:01 UTC: Phase 0, both sizes measured at the final heads and packets cut; nothing dispatched (#555)

**Why now.** The round's head is final and built for all three targets: `6169621a4b`, builds 26 (PC), 27 (H700) and 28 (SM8550), one build ID. #555's scope plan of 2026-11-27 00:39 UTC said Phase 0 runs once the head is final. Two things still wait:
- The audit's own reading (Phases 1 to 4) follows step 3. Step 3's RG35XX SP rehearsal (#1455) waits on Max's answer about the build that device runs.
- The reviewer calls wait on his choice of size.

**Heads** (full hashes in `scope-manifest.json`):

| | Distribution | EmulationStation |
| --- | --- | --- |
| Head | `6169621a4b` (`build/m7-rc-round-20261125`) | `e67f28e18` (the round's pin) |
| Full-scope base | `0f4806b59b`, the head's merge base with `upstream/next` (2026-11-24) | `1e0e53678`, ROCKNIX's master, merged in the pin (2026-11-19) |
| Narrow-scope base | `fac608ff89`, the October audit's head | `3178b832b`, the October audit's ES head |

Both October heads are ancestors of today's heads (`git merge-base --is-ancestor`).

**What each size reads.**
- **Full:** every upstream-bound path, as its diff from the base to the head.
  - Distribution: every path that does not match `.githooks/pre-push`'s `PERSONAL_PATTERNS`, matched by prefix as the guard matches them (read at `e4ac74e1c5`).
  - ES: every path except the ES fork's own `.githooks/`, `.claude/`, `.agents/`, `AGENTS.md` and `CLAUDE.md`.
- **Narrow:** the full scope's paths that changed since the October audit's heads, as their diff from those heads.

| Size | Side | Files | Diff bytes | Packets | Largest packet |
| --- | --- | ---: | ---: | ---: | ---: |
| Full | distribution | 375 | 3,034,564 | 8 | 446,560 |
| Full | ES | 255 | 2,515,190 | 7 | 449,380 |
| Narrow | distribution | 180 | 1,086,830 | 3 | 445,651 |
| Narrow | ES | 92 | 476,643 | 2 | 423,354 |

The full scope is 15 code packets per pass and the narrow one 5, before the evidence packet. Each seat runs a blind pass and a refutation pass at this tier. That makes the code packets alone 30 calls per seat for the full scope and 10 for the narrow one.

**Against the November 27 estimate.** Then the full distribution was 402 files at `fd8dadd564` with a looser exclusion, and the ES 263, which included its 8 hook and agent files. The narrow scope was about 1.5 MB, and it is 1.56 MB here.

**Packets.**
- **How they are cut:** whole files, at most 450,000 bytes each. The GPT seat fails much over 500 KB. A file over the cap would be split at hunk boundaries, and none is at this cut.
- **Where they are:** outside the tree, at `/workspace/tmp/rocknix-session/audit-m7/{full,narrow}/`. Each packet's sha256 and paths are in `scope-manifest.json`.
- **They regenerate exactly:** `python3 -I inputs/audit-m7-scope.py <out>` was run a second time into a fresh folder, and all 20 packet hashes were identical.
- **Checked before any transfer:**
  - `tools/forbidden-terms-check --stdin` over all 20 packets: 0 hits.
  - The commit guard's `.githooks/secret-patterns`: 0 matching lines.

**Spending, read at 18:00 UTC, numbers only.**
- **The OpenRouter key** reports no spending limit of its own.
- **The account's credits** stand at 24,300 with 22,966.32 used, about 1,334 left. The balance is shared with the account's other uses.
- **Against the estimate:** the full scope's figure (300 to 450 dollars, #555 2026-11-27 00:50 UTC) fits today.
- **Not readable here:** any account-level monthly cap, like the one that stopped September's audit for two days.

**Primary and seats.**
- **Primary:** this OS lane, Claude Opus 5.5 in Claude Code (Anthropic). Per #555, a fresh Opus or Fable lane takes the primary role if one is available when Phase 1 starts, because this session wrote much of the round.
- **Seats:** D-QA-048's two, both through the Facilitator on OpenRouter (D-WORKFLOW-049):
  - Claude Fable 5.2 at `xhigh`, the same lab as the primary;
  - GPT-6 Astra at `max`, the cross-lab perspective.

**Next.**
- **Phase 1** when step 3 has its artifact.
- **When the size is known:** `second-opinions/review-plan.json` and the briefs.
- **Before any call:** a probe of each seat, its served model checked.
