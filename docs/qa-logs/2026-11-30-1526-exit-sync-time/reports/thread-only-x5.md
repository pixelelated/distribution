# time to play -- e0ed92c019 on webdav

2026-11-30 04:44 UTC, guest at :10023, cloud `webdav`, payload `full`, 5 repeat(s).

Host state: **guest b, build 30, exit x5, fixed tool feature/m7-exit-sync-time (#1526)**. SSH round trip 5 ms (the launch POST goes over it); one screendump 62 ms, which is the resolution of every frame-derived number below.

Seconds, as median / mean / max.

## UI to game, at rest

| from the press to | median / mean / max | n |
| --- | --- | --- |
| the screen leaving the carousel | 0.27 / 0.26 / 0.28 | 5 |
| the handover (a black screen) | 0.27 / 0.26 / 0.28 | 5 |
| RetroArch existing | 0.64 / 0.62 / 0.66 | 5 |
| **the game's first frame** | **1.27 / 1.26 / 1.28** | 5 |
| RetroArch drawing (200 CPU ticks, or 30 four seconds on) | 4.67 / 4.67 / 4.73 | 5 |

## The exit sync, on its own

| from execute_kill to | median / mean / max | n |
| --- | --- | --- |
| the emulator gone | 0.14 / 0.15 / 0.15 | 5 |
| **the last-sync-exit stamp** | **1.55 / 1.54 / 1.69** | 5 |
| the card gone from the screen | 4.00 / 3.80 / 4.00 | 5 |

Outcomes: completed x5. Payload seeded 612 KiB (RetroArch rewrites the auto-state on exit, so what moves is a little less; the log's rclone line has the bytes).


**Not an exclusive benchmark:** no inherited host reservation (RASTERATOPS_BUILD_RUN=unset); host load at start 1.10 3.71 3.33 1/2790 3572258. A cell within its budget stands; one over it is re-run before it is believed.
