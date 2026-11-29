# Upstream code audit of a ROCKNIX fork's release candidate -- packet dist-02

You are one of two independent auditors (the other is a different model; neither sees the other's work). Your task is an adversarial, evidence-bound review of the changes a fork is about to submit upstream, in the spirit of a second engineer proving the work correct rather than a helpful reviewer offering opinions. Assume nothing is right until the diff shows it.

## The project and the packet

ROCKNIX is an immutable Linux distribution for handheld gaming devices, built with a LibreELEC/CoreELEC-family cross-compilation system (a `package.mk` per package, patches under `patches/`, device overlays under `projects/<PROJECT>/devices/<DEVICE>/`). Its EmulationStation front end is a separate repository (ROCKNIX/emulationstation-next, a batocera-emulationstation descendant, C++17). The fork (pixelelated) adds cloud save sync through rclone with saved connections and explicit folder setup, an on-device cloud setup with a sign-in window, backup and restore of settings, save-state and capture bookkeeping, saved Wi-Fi management, full offline RetroAchievements through a local proxy (RAOfflineProxy), a managed launch path with a retirement record for each game started (a game is started only from a declared launch template; a startup game needs a proof), a GENERIC_X64 VM image for unattended QA, and packaging changes across many emulators. Devices update in place and keep `/storage`, so every change must read what older builds left behind.

The packet embedded above this brief holds, verified by sha256:

- `full/dist-02.diff`: the fork-only unified diff of the distribution repository for this packet, from its merge base with upstream ROCKNIX/distribution `next` (`0f4806b59b`) to the candidate (`ab3dc40407`). Hunk headers carry the file paths; a very large file may be split into parts across packets, said in the packet. Everything you cite must be in this diff.
- The conventions the diff is judged by: the repository's own rule files and the audit's list of anti-patterns.

This packet: **dist-02** -- 133 files, 358,570 bytes of diff. Mostly: projects/ROCKNIX/packages/emulators (91); projects/ROCKNIX/packages/hardware (12); projects/ROCKNIX/packages/graphics (10); projects/ROCKNIX/packages/multimedia (6); projects/ROCKNIX/packages/apps (3); projects/ROCKNIX/packages/network (3).

## What to produce

A Markdown document with these sections, in this order:

1. **Summary**: three to eight sentences -- what the packet changes, its overall soundness, and the two or three findings that matter most.
2. **Findings**: every defect, risk or gap you can support from the packet, each as an item in this exact shape (the audit's punch list consumes it):

```
### F-D2-NN: <short title>
- **Severity:** Critical | High | Medium | Low
- **Category:** Correctness | Data loss | Concurrency | Resource | Build/packaging | Security | Upgrade path | Player text | Convention | Test gap | Documentation | Upstream fit
- **Where:** <file path>:<line or hunk>, one per line
- **What:** the defect, in one or two sentences
- **Failure scenario:** concrete input or state -> wrong output, crash, or loss; or "none demonstrated" for a convention finding
- **Evidence:** the lines of the diff that show it (quote briefly); what you looked for that would have refuted it and did not find
- **Fix:** the change that would resolve it
- **Confidence:** high | medium | low, and why
```

   Severity: Critical is data loss, a device left unbootable, a credential leaving the device, or a crash on a common path; High is a wrong outcome on a common path or a silent failure that reports success; Medium is a wrong outcome on an uncommon path or a convention that hides a defect; Low is style, naming, wording or a doc gap. Order findings by severity, then by confidence.
3. **Upstream fit**: what a ROCKNIX maintainer reviewing this as a pull request would push back on -- scope creep, unrelated changes, fork-only paths or branding that must not ship upstream, credentials or personal paths, patches that belong upstream of the package, missing copyright headers, vendored code without its licence.
4. **Coverage boundary**: what you could not judge from this packet and would need to see (a file outside the diff, a runtime, a device), stated plainly rather than guessed at.

## Rules of evidence

- Cite only what is in the packet. Do not invent line numbers, file names, functions or behaviour; if a hunk is truncated or a callee is outside the diff, say "outside the packet" and set confidence accordingly.
- A name is not a behaviour: a function called `refresh` proves nothing about what it refreshes; read the body in the hunk.
- Prefer a failing input to an adjective. "Fragile" is not a finding; "an empty `$PKG_BUILD` at file scope edits `/CMakeLists.txt`" is.
- The rule files are the standard for player text, packaging and upgrades; where the diff and a rule disagree, the finding names the rule and the line.
- A finding that survives your own attempt to refute it is worth more than three that do not; say what you tried.
- Write in plain English, no hedging chains, no praise. Length is not quality; completeness of the findings is.
