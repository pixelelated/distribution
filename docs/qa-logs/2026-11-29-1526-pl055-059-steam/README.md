# #1526 PL-055, PL-056, PL-058 and PL-059: the Steam installer's recovery, fetch bounds and download ownership

**Can this be done on the VM?** The installer's recovery logic can, and was proven on the build host. Each harness runs the real `Install Steam.sh` heredocs (the FEX helper, the runtime helper and the client helper) over a `/storage` stand-in, with fixtures built at run time. It kills the real helper with SIGKILL at the window the audit names, then drives recovery in a fresh process. FEX runs only on the ARM64 handhelds, so the real fetcher and real link speeds need a device. A real power cut and a real reboot are stood in for: a SIGKILL, and a `boot_id` that reports another boot. Nothing ran on a handheld or in a person's cloud.

**The fixes.** By an agent, on `feature/m7-mediums-steam`, to be merged:
- `24dc965a78` **PL-055.** The FEX commit is synced. Its copies are retired from what the journal recorded, not from today's packaged config.
- `da991f2b45` **PL-056.** Runtime recovery removes its own lone `state.tmp`.
- `a4522e5c85` **PL-058.** The FEX fetch is bounded by its progress (a stall, the unpacking, a backstop). It shows a line every 30 s.
- `6bf2398fa5` **PL-059.** A client download's start record names its owner and its boot. A record from an earlier boot is retired.

Each harness takes the control (`041f0fca2f`) and the fix, and counts the outcomes it expects of each. Run by OS coordination on 2026-11-29 between 15:01 and 15:03 UTC (the output files' times):

| Harness | Control and fix (`pl0NN-fix-and-control.txt`) | Control in both places (`pl0NN-control-as-fix.txt`) |
| --- | --- | --- |
| PL-055 | 29 of 29 as expected | 16 of 29: fails |
| PL-056 | 32 of 32 | 28 of 32: fails |
| PL-058 | 14 of 14 | 6 of 14: fails |
| PL-059 | 26 of 26 | 17 of 26: fails |

**New lines the player can see.** All are in the installer's console and English only, as the installer is:
- "The Steam support environment changed after its last update; preparing it again."
- "Downloading the Steam support environment: N MB so far." / "Unpacking ...", every 30 s.
- After "FEX fetch stopped: ": "FEX download or extraction made no progress for 5 minutes.", "FEX download reached its time limit.", or "FEX extraction reached its time limit."
- After "Steam client setup stopped: ": "A Steam download was interrupted. Restart the device, then run Install Steam again."

**PL-059 differs from the acceptance's literal words on purpose.** The acceptance says to retire the record when the process is gone. In the same boot, an owner that is gone does not prove that a detached download it started is gone too, and the October review (`followup-03e130.md`) made that hold deliberate. So the player is told to restart; a restart is the proof.

**Not covered by these fixes.**
- The runtime commit's barrier and its committed-phase recovery (F-D9b-04).
- The client helper's SIGHUP handling and its stage-node window.
- The fetcher log keeping its first 64 KiB rather than its last.
- The guardian's once-a-second walk of the stage, whose cost on a device is unmeasured.
