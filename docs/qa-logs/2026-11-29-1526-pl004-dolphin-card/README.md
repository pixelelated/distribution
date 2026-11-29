# #1526 PL-004 and PL-023: Dolphin adopts a raw memory card instead of refusing every launch

**Can this be done on the VM?** Not as a launch. The PC image does not ship `dolphin-sa` (`projects/ROCKNIX/packages/virtual/emulators/package.mk`, GENERIC_X64 case), so neither `tools/vm-upgrade-rehearsal` nor a VM run can start a GameCube or Wii game.

The proof here is the helper itself, driven on the host by `harness.py`:
- Each case runs in its own `bwrap` mount namespace, with `roms` a separate filesystem from the config folder, as on a two-card handheld. One case runs on the same filesystem.
- It always runs `check`, then `prepare`, as the launchers do.
- The fixtures are made from random bytes at run time.

The launch on a device that ships Dolphin (the Nova, SM8550) is an open item to test. Nothing ran on a handheld or in a person's cloud.

**The fix.** `63cb4bdd3f`, merged into `feature/m7-audit-fixes-20261129` as `fd3fdab21e`. A raw card that Dolphin wrote into its config folder, with no card of that name in `roms/bios/GC`, is adopted, in this order:
1. The original is set aside under a second name.
2. Its bytes are copied beside the canonical card and checked.
3. The copy is published, linked, and read back.
4. Only then is the kept original removed.

Leftovers carry the original's inode number, so the next run finishes only what it can prove it started. A card in both places is still refused. A killed staging copy (`.GC.dolphin-new`) whose target is absent is cleared, and the copy redone (PL-023).

**Results**
- `out-final.txt`: the agent's run, 19 cases with the unchanged script as the control. Every GameCube and Wii case the control refused now passes. The kill sweep stops the process before each state-changing call: 65 points on the GameCube tree, 28 on the Wii tree, and 2,508 more inside the recovery runs. After every kill the card's bytes were at its first name, its second name, or behind the finished link, and the next launch succeeded.
- `out-mutant.txt`: the sweep fails against a deliberately broken publish step, so the sweep can fail.
- `rerun-committed-63cb4bdd3f.txt`: the same harness, rerun by the coordinator against the committed file. Summary: "19 cases, all PASS", rc 0.

**Not covered.** exFAT and vfat cards, power loss (the sweep kills between calls), running as root, and the 30-second alarm on a slow card. The other managed paths (StateSaves, the region folders, the shared data folder) still refuse a real directory. Upstream's launchers recreate those as links on every launch.
