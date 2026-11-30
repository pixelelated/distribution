# time to play -- e0ed92c019 on webdav

2026-11-30 04:50 UTC, guest at :10023, cloud `webdav`, payload `full`, 1 repeat(s).

Host state: **guest b, build 30, g2g x1, fixed tool (#1526)**. SSH round trip 5 ms (the launch POST goes over it); one screendump 63 ms, which is the resolution of every frame-derived number below.

Seconds, as median / mean / max.

## Game to game, on immediate relaunch

| from execute_kill to | median / mean / max | n |
| --- | --- | --- |
| the emulator gone | 0.15 / 0.15 / 0.15 | 1 |
| the relaunch sent | 0.15 / 0.15 / 0.15 | 1 |
| answer input sent (dialog not verified) | - | 1 |
| **the next game's first frame** | **2.00 / 2.00 / 2.00** | 1 |
| the exit sync's stamp | - | 1 |

Observed new exit-sync stamp token(s): `?` x1.

1 of 1 relaunch(es) claimed the exit sync before it started (PL-009): no question, no stamp until the next exit, whose sync carried the saves -- its stamp: `completed` in 1.756 s.


**Not an exclusive benchmark:** no inherited host reservation (RASTERATOPS_BUILD_RUN=unset); host load at start 1.04 2.10 2.74 1/2603 3599824. A cell within its budget stands; one over it is re-run before it is believed.
