# #1518 criterion 2: a startup game stored by an older build, after the update to the fixed build

Can this be done on the VM? Yes. The old build is the PC image of the RG35XX SP's build (`bcc866f1f3`, `../2026-11-29-1455-bcc866f1-upgrade/`); the new one is build 29, the PC image of the round's head `ab3dc40407` (run `20261129T015638Z-f922c8f6`, rc 0, `BUILD_DIRTY="no"`), whose EmulationStation is route 17, `3582ac97ce`.

## The runs

`run-all.sh` ran `run-case.sh` four times, 05:03:45 to 05:17:08 UTC, guest a at 640x480 (`VM_RES`), all rc 0 (`all.progress`). Each case boots the old image, stops essway, writes the two keys the old interface stores (`global.bootgame.path`, `global.bootgame.cmd`, the old nes template filled as the old interface fills it) and a dummy iNES ROM, turns the interface's Info log on (`Debug`), copies build 29's tar into `.update` and reboots. Inputs are synthetic and named: the keys are written by the fixture, not set from the menu, and the ROM is 40 KB of zeros behind an iNES header.

| Case | ROM | First boot after the update | Keys after | Frame |
| --- | --- | --- | --- | --- |
| `kept-en` | `/storage/roms/nes/Bootgame.nes` (a game of the nes system) | log: "startup game stored before the launch policy (#1518): sealed again for the next boot" | path kept, command regenerated, `global.bootgame.retirement` holds a `pix-startup-launch-declaration-v1` proof | `first-boot.png`: THE UPDATE KEPT YOUR STARTUP GAME. IT STARTS AGAIN FROM THE NEXT RESTART. |
| `cleared-en` | `/storage/roms/Bootgame.nes` (in no system) | log: "... cleared; the game was not found" | no `global.bootgame.` line left | `first-boot.png`: THE UPDATE COULDN'T KEEP YOUR STARTUP GAME. TO SET IT AGAIN: ADVANCED GAME OPTIONS > LAUNCH THIS GAME AT STARTUP. |
| `kept-fr` | as `kept-en`, `system.language=fr_FR` | as `kept-en` | as `kept-en` | `first-boot.png`: LA MISE À JOUR A CONSERVÉ VOTRE JEU PRÉVU AU DÉMARRAGE. IL SE LANCERA DE NOUVEAU DÈS LE PROCHAIN REDÉMARRAGE. |
| `cleared-fr` | as `cleared-en`, French | as `cleared-en` | as `cleared-en` | `first-boot.png`: LA MISE À JOUR N’A PAS PU CONSERVER VOTRE JEU PRÉVU AU DÉMARRAGE. POUR LE RÉGLER DE NOUVEAU : CONFIGURATION AVANCÉE DU JEU > LANCER CE JEU AU DÉMARRAGE. |

On the first boot no game process ran in either kept case (`game-processes-first-boot.txt` empty): the old command is not started, it is sealed for the next boot and the player is told so.

## The second boot of the kept cases

Each kept case rebooted once more. `second-boot.png` (both languages) is a uniform dark green frame with no dialog: what Nestopia shows for an all-zero ROM, whose backdrop is the NES's power-up palette entry. No message showed a second time.

The script's other second-boot reads came back empty, and they prove nothing either way: it waited for an interface log line ("managed launch") that `launchStartupGame` never writes (it logs nothing on success, and runs before the window exists), and read `exec.log` at a path `runemu.sh` does not use. That was a guess written into the proof instead of a read of the code. Friction line in `docs/friction-log.md`.

`run-case-second-boot.sh` repeated the kept case with the second boot read by process (`kept-en-second-boot/`, 06:02:41 to 06:05:25 UTC, rc 0). The first boot again sealed the game (keys after: command regenerated, `global.bootgame.retirement` holding the proof). On the second boot (boot id changed `63361873…` to `4a597089…`), within seconds:

- `game-processes-second-boot.txt`: the interface's launch with `export PIX_GAME_TICKET=…; /usr/bin/runemu.sh /storage/roms/nes/Bootgame.nes -Pnes --core=nestopia --emulator=retroarch …`, and `/usr/bin/retroarch -L /tmp/cores/nestopia_libretro.so … /storage/roms/nes/Bootgame.nes` running;
- `retirement-dir-second-boot.txt`: `/run/es-game-retirement/active/` holding `entry.json`, `launcher.json`, `command.json` and `request.json`, the launch policy's ticket for a managed launch;
- `es-process-second-boot.txt`: `emulationstation` running.

So the game the old build stored starts from the next restart, through the launch policy, as the message says.

## What is not here

- A cleared case's second boot. By the code, nothing is left to start or to tell: the keys are empty, so `launchStartupGame` returns before it reads a proof, and the message needs the pending state that only an old command without a proof sets.
- A physical boot. Nothing ran on a handheld.
