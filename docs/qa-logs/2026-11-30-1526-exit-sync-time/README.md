# #1526: the 3.5 s in build 30's exit was the harness's, not the exit's

**Can this be done on the VM?** Yes. Everything here ran on guest b, build 30 (the PC
image of `e0ed92c019`), against the shared QA WebDAV. Nothing ran on a handheld or in
a person's cloud. Measured 2026-11-30, 04:25 to 04:57 UTC.

## The question

`tools/time-to-play`'s exit cell read 5.04 / 5.04 / 5.05 s on build 30 (median of 5,
D-CLOUD-119's budget is 3 s). The round's image (build 29, `ab3dc40407`) read
1.59 s. "The emulator gone" moved the same way, from 0.16 s to 5.04 s.

## What the guest did

A recorder on the guest (`recorder/rec.py`, every 10 ms, kernel start times, on
`CLOCK_MONOTONIC`) watched one exit driven by the unchanged harness. Times are
from the start of the kill helper (`/bin/bash /tmp/ttp-kill`). Full record:
`timelines/build30-before-fix-guest.txt`.

| t (s) | guest event |
| --- | --- |
| +0.000 | the kill helper starts; `execute_kill` signals RetroArch |
| +0.010 | `execute_kill`'s escalation subshell forks, with `sleep 5` |
| +0.023 | the helper exits |
| +0.09 to +0.14 | runemu.sh's `game_retirement retire` |
| +0.177 | runemu.sh gone: the game has ended |
| +0.16 to +0.21 | ES's `game_retirement consume` (ES logged `consume attempts=1; consume ms=34` in the Debug run) |
| +0.33 to +0.40 | ES's two `clear` calls |
| +0.39 to +0.59 | `cloud_capture` |
| +0.63 | `cloud_backup --automatic` dispatched |
| +1.05 to +1.53 | rclone copy |
| **+1.580** | **the last-sync-exit stamp: `completed`** |
| +5.025 | the escalation's `sleep 5` ends and its subshell exits |

The harness read 5.04 s for both the emulator and the stamp. The guest's
`date +%s` before the kill and the stamp's epoch agreed with the recorder:
1 to 2 s.

## The mechanism

1. PL-013 (`1897cf2a43`) gave `execute_kill` upstream's escalation,
   `input_sense:264-270` at `e0ed92c019`: `( sleep 5; kill -9 ${NAMED} ${GAME} ) &`.
   On a device it runs in the background of input_sense's loop and nothing waits for it.
2. `time-to-play` runs the extracted function over SSH (`install_helpers`,
   `tools/time-to-play:425-433` at `7be4c16e28`; `kill_game`, `:267-269`).
   `Guest.sh` captures the channel's output (`:203`), so ssh returns only once
   every holder of the channel has closed it. The subshell held it for 5 s.
3. `measure_exit` takes `t0`, calls `kill_game()` (`:805`) and starts its poll
   thread only after the call returns (`:807`). The first poll found the
   emulator gone and the stamp written, so both read 5.04.
   `deferred_exit_sync` (`:701`) times across the same call.
4. A redirect on the call does not release the channel. For a function called with
   redirections, bash keeps the originals as fds 10-12, and the forked subshell never
   execs. `/proc/<subshell>/fd` showed 0-2 on `/dev/null` and 10, 11 and 12 on pipes,
   and the call still took 5.13 s. With `exec </dev/null >/dev/null 2>&1` before the
   call, the subshell held only `/dev/null` and the call took 0.14 s.

On the blackhole and link-down cells, the cut is armed 0.5 s before the kill, so the
held call ran into it. On build 30 that cell's kill call ended at the 20 s timeout
(`kill_rc` 255), and the card-gone figure read 20.0 s.

## Ruled out, with the artifact

- **`LaunchRetirement::call()`'s 5 s bound.** `consume` took 34 ms on one attempt
  (ES's Debug log) and 48 ms in the recorder, and the retry did not fire.
- **The capture (PL-030, PL-037) and the rescan (PL-062).** The capture was 0.20 s,
  and the rescan ran in the same millisecond as the capture's dispatch.
- **The launcher (PL-050).** runemu.sh had finished by +0.18 s.
- **Taken together**, the guest stamped at +1.58 s. That is the round's figure.

## The fix (`feature/m7-exit-sync-time`, `tools/time-to-play`)

- The helper runs `exec </dev/null >/dev/null 2>&1` and then `execute_kill`, so
  nothing it leaves behind holds the channel.
- It extracts `game_pids` with `execute_kill`. PL-013's version calls it, and the
  helper had run it undefined (`type game_pids`: not found on the guest).
- `measure_exit` and `deferred_exit_sync` fire the kill on a thread (`start_kill`
  and `finish_kill`). The observers start with the clock, and the call's own length
  is kept as `t_kill_returned`.

`input_sense` is unchanged, so its 5 s SIGKILL for a hung emulator stays where it
is, off the player's wait.

## Numbers, guest b, build 30, `--rom /storage/roms/gb/TTProbe.gb`

| run | kill call (s) | emulator gone | **stamp** (median / mean / max) | card gone | report |
| --- | --- | --- | --- | --- | --- |
| unfixed tool, x5 | (not kept) | 5.04 | **5.04 / 5.04 / 5.05** | 5.52 | `reports/before-unfixed-x5` |
| thread only, helper still held, x5 | 5.02-5.04 | 0.14 | **1.55 / 1.54 / 1.69** | 4.00 | `reports/thread-only-x5` |
| this fix, x5 | 0.022-0.031 | 0.14 | **1.57 / 1.55 / 1.59** | 3.50 | `reports/after-fixed-x5` |
| the round, build 29, x1 (`ab3dc40407`) | - | 0.16 | 1.59 | 3.51 | artifacts `qa-ab3dc40407-webdav-a-20261129-0522` |

- **Game to game, x1, fixed:** the second game's first frame came at 2.00 s, and the
  deferred exit's stamp at 1.756 s. The round read 2.01 s and 1.771 s
  (`reports/after-fixed-g2g-x1`).
- **Blackhole, x1:** the unfixed tool read `kill_rc` 255 and a card gone at 20.0 s.
  The fixed tool read 0 and 7.0 s. Both stamped `cloud-refused` at 1 s on the
  guest's clock.
- **One fixed exit with the recorder running:** the harness read the stamp at 1.688 s,
  and the guest wrote it at 1.651 s. The subshell still lived to +5.025 s on the
  guest, as it does on a device, and the kill call returned at 0.024 s
  (`timelines/build30-after-fix-guest.txt`).

The thread-only row is the guard's proof. With the real escalation still holding the
call for 5 s, the cell measured the exit correctly.

## A separate defect seen on the way: a refused `clear` skips the capture

This is not fixed here. On build 30's first exit after boot (the coordinator's run,
r1, 23:25:33 guest time), ES logged:
`launch retirement control failed: clear; observation=0; observed terminal=1; original code=1`
and `cloud_capture not dispatched: unresolved managed launch`. The screen then said
COULDN'T RECORD THIS SESSION'S SAVES. THEY'RE STILL ON THIS DEVICE. See
`build30-r1-capture-toast-1280x800.png`, a frame at the guest's 1280x800 that is
not a reviewed UI frame.

It was 1 of 29 exits with a capture on guest b's five boots of build 30, counted from
the journals. ES calls `clear()` twice at once after
every exit with a capture: the posted rescan (`FileData.cpp:1411` at `681ee2ad4`)
and the capture worker (`:1463`). The recorder saw both start in the same 10 ms
tick. `clear_state()` takes `LOCK_EX | LOCK_NB` (`game_retirement:274`), and
`main()` turns `BlockingIOError` into REFUSED, exit 1. The helper's refusal reason
was not captured, so contention is the likely mechanism, read from the code, and
not proven. These are items 1 and 2 of PL-061's same-shape list
(`2026-11-29-1526-pl061-retirement-reobserve/README.md`).

## Already written

Nothing on a device or in a cloud: the harness runs on QA guests and writes only its
own reports. Reports taken with the old helper on an image carrying PL-013 carry the
held call's 5 s in every exit, deferral and card-gone figure, and 255 / 20 s in the
blackhole and link-down cells. Of the built trees, only build 30 carries PL-013;
`vmqa30/ttp-b` is one of those reports. They are not re-read; a re-run with this
tool replaces them.

## Not done

- Guest b was not reimaged to build 29. The round's own report and the guest-side
  timeline answered the comparison.
- `tools/last-good-scripts-test` was not run: no guest script changed, and it
  cannot see a host-side Python harness.
- The link-down cell and the other offline cells were not run. They take the same
  `start_kill` path as the blackhole cell.
- The escalation's `kill -9` names PIDs without checking that they are the same
  processes. `pid_max` is 4194304 on the guest, so reuse within 5 s is not credible
  there. It was not read on a handheld.
