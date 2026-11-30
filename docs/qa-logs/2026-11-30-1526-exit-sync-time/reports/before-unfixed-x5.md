# time to play -- e0ed92c019 on webdav

2026-11-30 04:43 UTC, guest at :10023, cloud `webdav`, payload `full`, 5 repeat(s).

Host state: **guest b, build 30, exit x5, unfixed tool e7545eaeed (control, #1526)**. SSH round trip 5 ms (the launch POST goes over it); one screendump 62 ms, which is the resolution of every frame-derived number below.

Seconds, as median / mean / max.

## UI to game, at rest

| from the press to | median / mean / max | n |
| --- | --- | --- |
| the screen leaving the carousel | 0.28 / 0.27 / 0.28 | 5 |
| the handover (a black screen) | 0.28 / 0.27 / 0.28 | 5 |
| RetroArch existing | 0.64 / 0.63 / 0.66 | 5 |
| **the game's first frame** | **1.25 / 1.26 / 1.35** | 5 |
| RetroArch drawing (200 CPU ticks, or 30 four seconds on) | 4.70 / 4.71 / 4.75 | 5 |

## The exit sync, on its own

| from execute_kill to | median / mean / max | n |
| --- | --- | --- |
| the emulator gone | 5.04 / 5.04 / 5.04 | 5 |
| **the last-sync-exit stamp** | **5.04 / 5.04 / 5.05** | 5 |
| the card gone from the screen | 5.52 / 5.52 / 5.53 | 5 |

Outcomes: completed x5. Payload seeded 612 KiB (RetroArch rewrites the auto-state on exit, so what moves is a little less; the log's rclone line has the bytes).


**Not an exclusive benchmark:** no inherited host reservation (RASTERATOPS_BUILD_RUN=unset); host load at start 2.04 4.81 3.61 1/2708 3564570. A cell within its budget stands; one over it is re-run before it is believed.

**Over budget:** the exit sync's stamp took 5.04 s (median of 5), over D-CLOUD-119's 3 s.
