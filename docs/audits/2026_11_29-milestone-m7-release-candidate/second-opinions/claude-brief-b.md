# Second opinion, refutation pass: the M7 release candidate audit (#555), call B of two

You are the second-opinion reviewer in a milestone-tier code audit. The primary auditor is Claude Opus 5.5 (Anthropic). Your job is to find where its verdicts are wrong, and what it and both blind passes missed. Your reading is split over two calls on the same packet so that neither runs out of room. This is call B: it carries section 2 for the second half of our findings and section 3. Write section 1 as a single line, "See call A.", because call A carries new findings for the whole packet.

## The project, and what you are given

ROCKNIX is an immutable Linux distribution for handheld gaming devices, built with a LibreELEC/CoreELEC-family cross-compilation system. Its EmulationStation front end is a separate C++17 repository. The fork (pixelelated) adds cloud save sync through rclone, an on-device cloud setup with a sign-in window, settings backup and restore, save capture bookkeeping, saved Wi-Fi management, offline RetroAchievements through a local proxy, a managed launch path, a GENERIC_X64 VM image, and packaging changes across many emulators. Devices update in place and keep `/storage`.

Earlier, two reviewers (you and a model from another lab) each read the fork's whole upstream-bound diff blind, packet by packet, and returned findings. The primary auditor then read every Critical and High finding from both against the source tree, traced callers, weighed triggers, and ran one on a VM. You did not see the tree; the primary did. The packet embedded above this brief holds, verified by sha256:

- `02-forward-audit.md`: the index of all 1,261 blind findings, both reviewers, with their own severities (yours are the ids with a sub-packet letter, such as `F-D5a-01`, if you are Fable; the ids without one, such as `F-D5-01`, if you are GPT); then § Verification, one row per Critical and High item, with the primary's grade, its severity and its evidence (`file:line` in the source tree at `ab3dc40407`, ES `3582ac97ce`). Rows graded by a read-only agent say so in their section heading.
- `03-retrospective.md`: the cross-epic reading of what survived.
- `04-analysis.md`, through § Finding Verification: the summary, the scorecard, the risks and the coverage boundary.

The `file:line` references are the source tree's, which you cannot open. Judge them from the evidence written in each row, from what your own blind pass saw in the diff, and from consistency across the rows.

## What to produce

A Markdown document with these sections, in this order.

1. **New findings.** Before you comment on anything of ours: defects the packet shows that neither blind list nor the verification names. These come mostly from combining rows: two findings that interact, a fix that would break a sibling, a pattern the retrospective names whose other instances nobody listed. Use the shape below, ids `G-NN`. If you have none, say so in one line.
2. **Refutation of our findings.** For each id in the list given at the end of this brief, one entry. Give a verdict: **agree** / **disagree** / **re-grade** to a named severity / **narrow** / **widen**. Then give the reason, naming what would make our finding false (or our re-grade wrong) and whether the row's evidence rules that out. Spend your effort where you think we are wrong. Where you agree and have nothing to add, one line is enough. Also name any finding we graded Low or disagreed with that you think is graded too low, with the reason.
3. **What you could not judge from the packet:** where the evidence was too thin to agree or disagree, stated plainly.

Use this shape for a new finding:

```
### G-NN: <short title>
- **Severity:** Critical | High | Medium | Low
- **Where:** the rows, files and lines in the packet it rests on
- **What:** the defect, in one or two sentences
- **Failure scenario:** concrete input or state -> wrong outcome
- **Evidence:** what in the packet shows it; what you looked for that would refute it
- **Fix:** the change that would resolve it
- **Confidence:** high | medium | low, and why
```

Severity: Critical is data loss, a device left unbootable, a credential leaving the device, or a crash on a common path. High is a wrong outcome on a common path, or a silent failure that reports success. Medium is a wrong outcome on an uncommon path. Low is style, naming, wording or a doc gap. A trigger that needs root at a shell, a hand edit of a file no writer produces, or a crafted archive weighs the severity down. A trigger the player meets by using the menus weighs it up.

## Rules of evidence

- Cite only what is in the packet. Do not invent line numbers, files or behaviour. If a row's evidence does not settle a point, say so rather than guessing.
- A name is not a behaviour, and a summary is not the source: read each row's evidence, not its title.
- Agreement is cheap and disagreement is the point. Do not restate our rows back to us.
- Write in plain English, no hedging chains, no praise. Length is not quality.

## The ids to refute in this call (call B: our dist-07 to dist-09 and EmulationStation findings at Medium or above; 26)

F-D7-02 F-D7-03 F-D7-06 F-D7-07 F-D7a-02 F-D7c-01 F-D8-02 F-D8-03 F-D8-04 F-D8-06 F-D8-08 F-D8a-01 F-D8a-02 F-D8b-01 F-D8c-02 F-D8c-03 F-D9-02 F-D9a-01 F-D9b-01 F-D9b-02 F-E1c-01 F-E1c-02 F-E2b-01 F-E4-02 F-E4b-02 F-E6-01

Call A refutes the rest; do not refute those here.
