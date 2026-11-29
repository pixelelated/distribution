# #1518: a boot game stored by the RG35XX SP's build, after the candidate's update

Can this be done on the VM? Yes. A guest booted from `bcc866f1f3`'s PC image (#1455's keep item) is given the two `system.cfg` keys that the old EmulationStation's LAUNCH THIS GAME AT STARTUP writes. It is then updated in place to the candidate's PC tar (`6169621a4b`), and its first boot is read. Nothing ran on a handheld.

## Run 02 (the result), 2026-11-29 01:37:43 to 01:40:39 UTC

- **Before the update** (`bootgame-before.txt`), on `bcc866f1f3`:
  - `global.bootgame.path=/storage/roms/nes/Bootgame.nes`
  - `global.bootgame.cmd=/usr/bin/runemu.sh /storage/roms/nes/Bootgame.nes -Pnes --core=nestopia --emulator=retroarch --controllers="%CONTROLLERSCONFIG%"`
  - There is no `global.bootgame.retirement`; no build before the candidate writes one.
- **After the update**, the first boot reports `BUILD_ID` `6169621a4b…`:
  - The ES log says `ERROR launch retirement control failed: startup; … original code=1 …` (`es-log-startup.txt`).
  - No game process is running (`game-processes.txt` is empty), and `exec.log` has no launch.
  - The frame (`first-boot-after-update.png`) shows: THE STARTUP GAME WAS NOT STARTED. ITS LAUNCH CONFIGURATION HAS NOT BEEN VERIFIED. / OK.
  - Both keys are still there, unchanged (`bootgame-after.txt`), so the same refusal comes back on every boot until the player sets the game again.
- **The frame is 1280x800,** the guest's default size, not the 640x480 the issue's criterion names. The refusal does not depend on the panel. A 640x480 frame belongs to the fixed build's run, where the words shown matter.

## Synthetic inputs, named

- **The keys** were written into `system.cfg` with ES stopped, not through the old ES's menu.
- **The command** is the old image's nes `<command>` (`usr/config/emulationstation/es_systems.cfg`, read offline from its `SYSTEM`), filled in the way the old `FileData::getlaunchCommand(options, false)` fills it: the escaped ROM path, the system, the default emulator and core (`retroarch`, `nestopia`), and `%CONTROLLERSCONFIG%` left for startup to fill.
- **The ROM** is a 40 KB dummy with an iNES magic.
- **None of these decides the result.** The candidate refuses before it reads the command: an empty proof fails `game_retirement startup`'s decode.

## Run 01 (kept, proves nothing)

It read the command template over ssh from `/usr/share/emulationstation/es_systems.cfg`. That file is not where this image keeps it, the read came back empty, and nothing asserted it. The stored `global.bootgame.cmd` was therefore empty, which neither build launches. See the friction log, 2026-11-29 01:38 UTC.
