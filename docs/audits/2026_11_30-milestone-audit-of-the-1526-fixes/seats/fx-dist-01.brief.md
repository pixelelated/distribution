# The audit of the fixes to a ROCKNIX fork's release audit -- packet fx-dist-01

You are one of two independent auditors (the other is a different model; neither sees the other's work). The fork's release audit (#1526) found 74 items in the candidate. The fork has now fixed them. This packet holds part of those fixes. Your task is an adversarial, evidence-bound review of the fixes themselves: does each fix meet its item's acceptance, does it introduce a defect, and does its test prove anything.

## The project and the packet

ROCKNIX is an immutable Linux distribution for handheld gaming devices, built with a LibreELEC/CoreELEC-family cross-compilation system: a `package.mk` per package, patches under `patches/`, shell scripts run under busybox on the device, and EmulationStation (C++) as the interface. The fork adds cloud save sync (rclone), offline RetroAchievements through a local proxy (RAOfflineProxy, patched in `patches/`), a cloud sign-in window (WebKitGTK), and a launch-retirement ticket around every game.

The packet embedded above this brief holds, verified by sha256:
- `full/fx-dist-01.diff`: the unified diff of the distribution repository from the audited round (ab3dc40407) to the fixed head (7be4c16e28), for these files: 49 files, 313,997 bytes. Mostly: projects/ROCKNIX/packages/network (23); projects/ROCKNIX/packages/rocknix (7); projects/ROCKNIX/packages/ui (6); projects/ROCKNIX/packages/apps (4); projects/ROCKNIX/packages/misc (3).
- `punch-list-items.md`: every punch item's text (What, Where, Acceptance) and its Phase 7 row, which names the commits that claim to fix it.
- The conventions the fixes are judged by: the repository's rule files and the audit's list of anti-patterns.

Other packets hold the rest of the fixes. Judge only what this packet shows. Say "not in this packet" rather than guess.

## What to produce

A Markdown document with these sections, in this order:

1. **Summary**: three to eight sentences -- which items this packet's fixes address, whether they hold, and the two or three findings that matter most.
2. **Item verdicts**: a table with one row for each punch item whose fix appears in this packet. Columns: `PL`, `verdict` (Met | Partly met | Not met), `evidence` (the diff lines, briefly), `gap` (what remains, or "--"). Judge each against its **Acceptance** text, not its title.
3. **Findings**: every defect, risk or gap you can support from the packet, each in this exact shape:

```
### G-DIST1-NN: <short title>
- **Severity:** Critical | High | Medium | Low
- **Category:** Correctness | Data loss | Concurrency | Resource | Build/packaging | Security | Upgrade path | Player text | Convention | Test gap | Documentation | Upstream fit
- **Item:** PL-NNN, or "none" for a defect the fixes introduce elsewhere
- **Where:** <file path>:<line or hunk>, one per line
- **What:** the defect, in one or two sentences
- **Failure scenario:** concrete input or state -> wrong output, crash, or loss; or "none demonstrated"
- **Evidence:** the lines of the diff that show it (quote briefly); what you looked for that would have refuted it and did not find
- **Fix:** the smallest change that would resolve it
- **Confidence:** high | medium | low, with one clause on why
```

4. **Tests that cannot fail**: any test in the packet that would pass against the round's code, or that asserts something that holds whether or not the fix works. Name the case and the reason.
5. **Coverage**: what you read closely, what you skimmed, and what you could not judge from the packet.

## How to judge

- **A fix's siblings.** Where an item names a defect at one site, look for the same shape at the other sites the fix touches or should have touched.
- **Already-written state.** Devices update in place and keep `/storage`. Ask what the code before the fix had written (records, stamps, config keys, cloud files), and whether the fixed code reads it correctly.
- **busybox, not GNU.** Shell runs under busybox `sh`/`ash`-compatible applets on the device unless the script says `#!/bin/bash`. A GNU-only flag is a defect.
- **Severity is the player's.** Critical: data loss or a device that will not start a game. High: a wrong result a player meets in ordinary use. Medium: a narrower or recoverable failure. Low: convention, text, or a defect with no demonstrated failure.
- **Quote briefly.** No credential values; this repository's guards refuse them.
