# time to play -- e0ed92c019 on webdav

2026-11-30 04:36 UTC, guest at :10023, cloud `webdav`, payload `full`, 1 repeat(s).

Host state: **guest b, build 30, diagnostic exit with Debug=true and a guest recorder (#1526)**. SSH round trip 5 ms (the launch POST goes over it); one screendump 62 ms, which is the resolution of every frame-derived number below.

Seconds, as median / mean / max.

## UI to game, at rest

| from the press to | median / mean / max | n |
| --- | --- | --- |
| the screen leaving the carousel | 0.31 / 0.31 / 0.31 | 1 |
| the handover (a black screen) | 0.31 / 0.31 / 0.31 | 1 |
| RetroArch existing | 0.66 / 0.66 / 0.66 | 1 |
| **the game's first frame** | **1.35 / 1.35 / 1.35** | 1 |
| RetroArch drawing (200 CPU ticks, or 30 four seconds on) | 4.68 / 4.68 / 4.68 | 1 |

## The exit sync, on its own

| from execute_kill to | median / mean / max | n |
| --- | --- | --- |
| the emulator gone | 5.04 / 5.04 / 5.04 | 1 |
| **the last-sync-exit stamp** | **5.04 / 5.04 / 5.04** | 1 |
| the card gone from the screen | 5.53 / 5.53 / 5.53 | 1 |

Outcomes: completed x1. Payload seeded 612 KiB (RetroArch rewrites the auto-state on exit, so what moves is a little less; the log's rclone line has the bytes).


**Not an exclusive benchmark:** no inherited host reservation (RASTERATOPS_BUILD_RUN=unset); host load at start 1.47 1.42 1.76 2/2750 3523742. A cell within its budget stands; one over it is re-run before it is believed.

**Over budget:** the exit sync's stamp took 5.04 s (median of 1), over D-CLOUD-119's 3 s.
