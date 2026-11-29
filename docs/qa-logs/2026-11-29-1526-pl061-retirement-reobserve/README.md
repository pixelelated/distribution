# #1526 PL-061: a late `consume` at a game's exit is asked again before the exit is called UNKNOWN

**Can this be done on the VM?** Yes, and it was done on the VM, on guest a reimaged with the round's image (build 29, `ab3dc40407`, sha256 checked). That image's EmulationStation is `3582ac97ce`, whose `LaunchRetirement.cpp` matches `bb07a6409`'s byte for byte (`git diff --quiet`, checked by OS coordination).

The device figures are owed: an A53 runs Python start-up and shell-outs several times slower. The CPU caps below stand in for that, for CPU only and with no SD-card latency. Nothing ran on a handheld or in a person's cloud. The time-to-play run used the shared QA WebDAV.

By an agent, with its evidence re-read by OS coordination; the decision is D-SYS-015.

## The defect, on the round's image

A Python wrapper was bind-mounted over `/usr/bin/game_retirement` (`game_retirement.wrapper`, a synthetic aid, removed after) and made one `consume` sleep 3.5 s. The result (`demo-old.txt`, `es-log/`):
- ES logged `retirement=UNKNOWN`.
- `active/` kept its five records and no `accepted.json`.
- The next launch started no game, and `clear` was refused with `unresolved-ticket`.
- The player saw THE GAME MAY STILL BE RUNNING. RESTART THE DEVICE BEFORE STARTING ANOTHER GAME. (`frames/03-second-launch-refused.png`, at the guest's 1280x800, not a reviewed UI frame).

The helper pins its own sha256 in `request.json` at `begin`. So the wrapper was mounted and rewritten only while no ticket was active, and 40 of 40 exits retired with it in place. Through the wrapper, an idle `clear` took 33 ms against 29 ms direct.

## The helper's time at exit

The time is measured from the spawn of `timeout` to the helper's end, recomputed by OS coordination from `timings/*-timings.jsonl`. It is min / median / max in ms.

| Cell | Exits | `consume` |
| --- | --- | --- |
| `tools/time-to-play`'s launches and exits (exit sync on, QA WebDAV) | 15 | 24 / 33 / 40 |
| idle, and a cold page cache | 12 | 23 / 32 / 40 |
| a real `cloud_capture` and a full `cloud_backup` beside it, and CPU and IO stress | 12 | 28 / 46 / 58 |
| the interface's cgroup at 20% of one CPU | 5 | 121 / 193 / 205 |
| at 10% | 5 | 311 / 404 / 508 |
| at 5% | 4 | 704 / 907 / 1110 |

The exit's own capture and sync start only after `finish()` returns, and the 100 ms process sampler saw no `cloud_backup` overlap a `consume`.

At the 5% cap, three `clear` calls from the exit-capture thread were killed at 3 s before the wrapper's first line ran, and each logged `cloud_capture not dispatched`. That is PL-061's shape on another call, with no synthetic input. It is one of the agent's same-shape places, below.

## The fix

ES `87ba812fc` on `m7/pl061-retirement-reobserve`, cut from `9f4a24fe1`. When a `consume` fails, `finish()` asks again: at most three calls, 250 ms apart, none started more than 4 s after the first began. After the last, the answer is UNKNOWN as before. Each attempt is judged on its own reply by the unchanged `call()` and `accept()`.

The info line gains `; consume attempts=N; consume ms=M`, and a WARNING line is logged when more than one call was needed.

| | The round's `LaunchRetirement.cpp` | The fix |
| --- | --- | --- |
| A late `consume`, then one on time | 1 call, UNKNOWN after 3013 ms, nothing accepted: **2 failures** (`test-old-bb07a6409.log`) | 2 calls, RETIRED after 3288 ms, the acceptance committed |
| On time | RETIRED | 1 call, RETIRED |
| Refused every time | UNKNOWN | 3 calls, UNKNOWN, 556 ms |
| Late every time | UNKNOWN after 3 s | 2 calls, UNKNOWN, 6510 ms |
| A retry answered with another ticket's proof | UNKNOWN | UNKNOWN, nothing accepted |
| `tests/launch-retirement-reobserve.py` | exit 1 | 0 failures, exit 0 (`test-fixed.log`) |

`tools/es-syntax-check` on the committed tree, rerun by OS coordination: OK on `LaunchRetirement.cpp`, all 19 `tests/*.py` OK, PASS (`es-syntax-check-coord.txt`).

**Time to play:**
- The happy path is unchanged, one call.
- A late first reply adds about 0.3 s of blank screen (`finish()` runs before `window->init()`), and the device stays playable instead of asking for a restart.
- A helper late every time ends after about 6.3 s instead of 3 s, with the same dialog.

**Already written:** nothing inherited. The ticket lives in `/run/es-game-retirement`, and the update's reboot clears it. The records' shapes are unchanged.

## Owed on a rebuilt image

- Normal exits log `consume attempts=1` and no WARNING.
- The one-shot late wrapper gives `attempts=2`, RETIRED and the WARNING, and the next launch starts with no dialog (a frame).
- A helper late every time gives UNKNOWN after about 6.3 s and the same dialog (a frame).
- `tools/time-to-play`'s exit figures are unchanged.
- `tools/vm-qa` passes.

## Same shape elsewhere (the agent's list, not fixed here)

1. `LaunchRetirement::clear()` is one 3 s call deciding "unresolved" in several places:
   - `FileData.cpp:1110` and `:1235` refuse the launch;
   - `:1463` skips the capture, then the toast COULDN'T RECORD THIS SESSION'S SAVES (seen at the 5% cap);
   - `:1491` does not start the exit sync;
   - `:1411` is the rescan;
   - `main.cpp:549/604/710` at startup.
2. The helper's `consume` and `clear_state` and ES's `accept()` take the base `flock` with `LOCK_NB`, so contention becomes a refusal that ES reads as unresolved.
3. In `consume`, `group_observation` can raise `FileNotFoundError` if systemd removes the scope's cgroup mid-read. This is from reading the code; it was not observed.
4. The launcher's `authorize` (3 s) and `retire` (7 s) are single calls. A `retire` killed before `outcome.json` leaves nothing a `consume` can accept.
5. The helper's `DEADLINE` and `alarm(3)` count from `main()`, while ES's `timeout 3s` counts from spawn. At the 5% cap, Python start-up reached 1.4 s.
6. `accept()` shares the 5 s deadline of the call before it. An `acceptance.pending` left behind lasts until reboot.
7. The startup boot-game path (`startupMode`, `startupProof`, `begin-startup`) also makes single calls.
8. Not PL-061: `tools/time-to-play`'s game-to-game cell read "Not a pass" on `ab3dc40407`, with no exit-sync stamp on any g2g row. It is likely the harness answering a dialog that the bounded wait (#1477) removed.

The agent also noted that busybox `mount -o private` refuses a file bind, so `mount(2)` was used through ctypes. It also left about 33 MB of time-to-play saves on the shared QA WebDAV under `Saves-replaced/2026_11_29-1829...1837`.
