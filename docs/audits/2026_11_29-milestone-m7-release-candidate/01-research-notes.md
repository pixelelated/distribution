# Research notes — the M7 release candidate audit (#555)

## 1.1 Scope and spec

- **Scope:** D-QA-071, everything of ours going upstream, at the round's head `ab3dc40407` and ES `3582ac97ce`. `seats/manifest.json` lists every path.
- **The spec** is not one document. The candidate gathers M7's milestone body, the register rows its changes cite, and the rule files. The seats judge the diff against the rules embedded in each packet. The primary verifies their findings against the source and, for runtime behaviour, the VM.

## 1.2 Provenance map of prior audits (verdicts not transcribed)

| Audit | Date | Scope | Seats | Punch list |
| --- | --- | --- | --- | --- |
| `docs/audits/2026_09_25-milestone-rc-round-since-258/` | 2026-09-25 to 28 | everything going upstream at the time (232 distribution files, plus the ES fork) | Fable 5.1 and GPT-6 Astra, through the Facilitator | #307, 78 items, closed; every checkbox ticked |
| `docs/audits/2026_10_14-milestone-m7-next-candidate/` | 2026-10-14 to 16 | a delta: 30 distribution and 24 ES files since the 11 October candidate | primary Codex (its served slug unverified), with Fable blind and refutation calls | #596, 6 findings, closed; every checkbox ticked |

No audit has read the work merged since 2026-10-16, which is most of M7. Milestone 6's assessment is a separate scope (D-WORKFLOW-245, D-WORKFLOW-255) and is not an input here.

## 1.3 Mechanical checks, run (not read)

- **`tools/pkgcheck`** over the 97 recipes the scope changes, at `ab3dc40407`: 0 failures.
  - Proven able to fail: a constructed recipe with a file-scope `${PKG_BUILD}` gave rc 1, "late binding violation : ref PKG_BUILD".
- **The vendored `external/doctest/doctest.h`** (doctest 2.4.12, MIT): its header says "See accompanying file LICENSE.txt", and no licence file is beside it in the ES tree (`git ls-tree` of `external/doctest/` lists only the header). This is primary finding **P-01**: Low, upstream fit. Fix: add doctest's `LICENSE.txt` beside the header.

- **`tools/fork-package-freshness`** at `ab3dc40407`: rc 2.
  - 14 CURRENT, 6 PINNED with stated reasons, 1 LOCAL, 4 INHERITED.
  - **`raofflineproxy` is BEHIND:** 10 commits behind `4db6eb1bcf` (2026-11-25).
  - **26 UNKNOWN,** each "no package.mk in the working tree": the tool's list names fork packages the round's tree no longer carries.
  - This is release step 0's packages item, not a code finding. It is on #555's step 0 (#1456, #1460), and it must be brought current or accepted by a register row before the call. It is carried as **P-02**: step 0 is not clean at the audit's head.
  - **Withdrawn at 05:07 UTC: P-02 was wrong.** The run above was the tool by hand from the round's worktree, and with no `FRESHNESS_HEAD` it lists `next`'s packages (#1460's defect, which was fixed in `rc-preflight` only). The 26 UNKNOWN are `next`'s overrides, and the one BEHIND, `raofflineproxy`, is accepted in `docs/releases/rc-accept.txt` by D-RA-054 (the 10 commits change only `gradle/` and `lambda/`, the Android app and a payment function; upstream's head is still `4db6eb1bcf`). `tools/rc-preflight --tree <round> --only packages` at `ab3dc40407` reads **PASS**: 1 behind (accepted), 15 current, 4 inherited, 2 local, 6 pinned. The tool's default is #1521. There is no P-02.

## 1.4 Still to run (Phase 1)

- `tools/rc-preflight` on the round with the new build set, once the images exist.
