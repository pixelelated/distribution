# time to play -- e0ed92c019 on webdav

2026-11-30 04:56 UTC, guest at :10023, cloud `webdav`, payload `full`, 1 repeat(s).

Host state: **guest b, build 30, exit x1 with the guest recorder, fixed tool 80ec634bcc (#1526)**. SSH round trip 5 ms (the launch POST goes over it); one screendump 63 ms, which is the resolution of every frame-derived number below.

Seconds, as median / mean / max.

## UI to game, at rest

| from the press to | median / mean / max | n |
| --- | --- | --- |
| the screen leaving the carousel | 0.30 / 0.30 / 0.30 | 1 |
| the handover (a black screen) | 0.30 / 0.30 / 0.30 | 1 |
| RetroArch existing | 0.67 / 0.67 / 0.67 | 1 |
| **the game's first frame** | **1.31 / 1.31 / 1.31** | 1 |
| RetroArch drawing (200 CPU ticks, or 30 four seconds on) | 4.75 / 4.75 / 4.75 | 1 |

## The exit sync, on its own

| from execute_kill to | median / mean / max | n |
| --- | --- | --- |
| the emulator gone | 0.15 / 0.15 / 0.15 | 1 |
| **the last-sync-exit stamp** | **1.69 / 1.69 / 1.69** | 1 |
| the card gone from the screen | 4.00 / 4.00 / 4.00 | 1 |

Outcomes: completed x1. Payload seeded 612 KiB (RetroArch rewrites the auto-state on exit, so what moves is a little less; the log's rclone line has the bytes).


**Not an exclusive benchmark:** no inherited host reservation (RASTERATOPS_BUILD_RUN=unset); host load at start 0.99 1.53 2.28 3/2590 3624724. A cell within its budget stands; one over it is re-run before it is believed.
