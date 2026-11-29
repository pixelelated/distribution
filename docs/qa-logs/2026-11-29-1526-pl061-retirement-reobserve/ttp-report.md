# time to play -- ab3dc40407 on webdav

2026-11-29 23:20 UTC, guest at :10022, cloud `webdav`, payload `full`, 5 repeat(s).

Host state: **PL-061 measurement, game_retirement timing wrapper mounted, ES Debug=true**. SSH round trip 5 ms (the launch POST goes over it); one screendump 62 ms, which is the resolution of every frame-derived number below.

Seconds, as median / mean / max.

## UI to game, at rest

| from the press to | median / mean / max | n |
| --- | --- | --- |
| the screen leaving the carousel | 0.28 / 0.24 / 0.31 | 5 |
| the handover (a black screen) | 0.28 / 0.24 / 0.31 | 5 |
| RetroArch existing | 0.63 / 0.61 / 0.65 | 5 |
| **the game's first frame** | **1.25 / 1.28 / 1.49** | 5 |
| RetroArch drawing (200 CPU ticks, or 30 four seconds on) | 4.67 / 4.69 / 4.75 | 5 |

## The exit sync, on its own

| from execute_kill to | median / mean / max | n |
| --- | --- | --- |
| the emulator gone | 0.16 / 0.16 / 0.16 | 5 |
| **the last-sync-exit stamp** | **1.57 / 1.60 / 1.82** | 5 |
| the card gone from the screen | 3.51 / 3.71 / 4.02 | 5 |

Outcomes: completed x5. Payload seeded 612 KiB (RetroArch rewrites the auto-state on exit, so what moves is a little less; the log's rclone line has the bytes).

## Game to game, on immediate relaunch

| from execute_kill to | median / mean / max | n |
| --- | --- | --- |
| the emulator gone | 0.15 / 0.16 / 0.17 | 5 |
| the relaunch sent | 0.16 / 0.16 / 0.17 | 5 |
| answer input sent (dialog not verified) | 1.35 / 1.35 / 1.36 | 5 |
| **the next game's first frame** | **2.01 / 2.01 / 2.02** | 5 |
| the exit sync's stamp | - | 5 |

Observed new exit-sync stamp token(s): `?` x5.


**Not a pass:** a game-to-game row has no exit sync stamp; a game-to-game row has no exit sync stamp; a game-to-game row has no exit sync stamp; a game-to-game row has no exit sync stamp; a game-to-game row has no exit sync stamp.
