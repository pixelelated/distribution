# #1526 PL-013: one press of the exit hotkey ends a hung game

**Can this be done on the VM?** Yes. The game is made to hang with `kill -STOP` on RetroArch, so it cannot act on the SIGTERM. The hotkey press is `execute_kill`, extracted from `/usr/bin/input_sense` and run by the test, so the pad's own input path is not exercised. Nothing ran on a handheld or in a person's cloud.

**Where it ran.** One `vm-pair` guest from build 29's PC image (`BUILD_ID ab3dc4040700d779ac3e99fd2265ee86b34ba983`), 2026-11-29 from 13:20 to 13:23 UTC. The runner is `run.sh`; the test is `tools/emulator-exit-test` as next and the fix branch now carry it.

**The synthetic input.** The edited `input_sense` (sha256 `5ad69a883c9c1ac6`, uncommitted on the fix branch when the run began) was bind-mounted over `/usr/bin/input_sense`. It is not in this image. The open item on #1526 stays open until a rebuilt image shows the same result without the mount.

## Result

| Run | `input_sense` | Cells | Result |
| --- | --- | --- | --- |
| Control | the image's (`3d725fcdb6740c79`) | A, E | A passes. E fails: the stopped RetroArch is still running 11 s after the press. |
| Fixed | edited (`5ad69a883c9c1ac6`) | A to E | All pass. E: RetroArch is gone 5 s after the press, which is upstream's SIGKILL escalation. |

The full output is in `control.out` and `fixed.out`, and `verdict.txt` summarizes both.

## The test, merged

Before this run the test existed in two copies. next's copy launched through `runemu.sh` and failed every launch on the candidate (`runemu: verified managed launch ticket required`, #1430). The round's copy launched through the interface's API but lacked #1506's failure lines. The first attempt at 13:10 used next's copy, and every launch failed for that reason.

The copy committed now takes the round's API launch, next's failure lines (#1506) and the new cell E. It also extracts `game_pids` along with `execute_kill`, since the fixed `execute_kill` calls it. `emulator-exit-test.as-run` is the copy that ran. It differs from the committed tool only in cell E's last label, which printed `present0` and now prints `present`. #1527 tracks the drift between the two copies.
