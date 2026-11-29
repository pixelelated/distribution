#!/bin/bash
# #1518 criterion 1: does the candidate start a boot game that bcc866f1f3 stored?
# Guest a boots bcc866f1f3's PC image, gets the two keys the old ES's LAUNCH THIS GAME
# AT STARTUP writes (global.bootgame.path, global.bootgame.cmd; no retirement proof),
# is updated in place to the candidate 6169621a4b, and its first boot is read.
# Synthetic input, named: the keys are written by set_setting with ES stopped, not by
# the old ES's menu; the command is the old image's nes <command> with the old ES's
# substitutions, written out (run 01 read an empty template over ssh); the ROM is a dummy file.
set -u
R=/workspace/tmp/rocknix-session/1518-repro-02
OLD=/workspace/tmp/rocknix-session/rehearsal-start-bcc866f1f3/pixelelated-GENERIC_X64.x86_64-0.0.1-dev+20261128T222143Z.gbcc866f1f314-from-ROCKNIX.img.gz
NEW=/workspace/repos/rocknix.worktrees/m7-round-x64-20261125/target/pixelelated-GENERIC_X64.x86_64-0.0.1-dev+20261128T014924Z.g6169621a4b93-from-ROCKNIX.tar
export VM_PAIR_DIR=/workspace/tmp/rocknix-vm-pair
MON=/tmp/rocknix-qemu-monitor.sock
cd /workspace/repos/rocknix || exit 2
LOG=$R/repro.log; : > "$LOG"
say(){ echo "=== $(date -u '+%H:%M:%S') $*" | tee -a "$LOG"; }
ssha(){ ./tools/vm-pair ssh a ". /etc/profile >/dev/null 2>&1; $*" 2>>"$R/ssh.err"; }
filt(){ grep -v -i -E 'key|pass|token|user|psk'; }
say "pair up from bcc866f1f3"
./tools/vm-pair up "$OLD" >>"$LOG" 2>&1 || { say "vm-pair up FAILED"; echo 2 > $R/rc; exit 2; }
for i in $(seq 1 40); do ssha 'echo ok' | grep -q '^ok$' && break; sleep 10; done
say "old BUILD_ID $(ssha 'grep ^BUILD_ID= /etc/os-release')"
for i in $(seq 1 30); do [ "$(ssha 'systemctl is-active rocknix-autostart.service')" = active ] && break; sleep 2; done
ROM=/storage/roms/nes/Bootgame.nes
# The old image's nes <command> (usr/config/emulationstation/es_systems.cfg, read offline) with the
# old FileData::getlaunchCommand(options, false) substitutions: escaped ROM path, system, the default
# emulator and core (retroarch, nestopia), and %CONTROLLERSCONFIG% left for startup to fill.
CMD='/usr/bin/runemu.sh /storage/roms/nes/Bootgame.nes -Pnes --core=nestopia --emulator=retroarch --controllers="%CONTROLLERSCONFIG%"'
echo "stored cmd: $CMD" >> "$LOG"
say "stop ES, write the boot game the old menu writes, turn on ES's Info log"
printf 'global.bootgame.path=%s\nglobal.bootgame.cmd=%s\n' "$ROM" "$CMD" > $R/bootgame-lines.txt
./tools/vm-pair scp a $R/bootgame-lines.txt /tmp/ 2>>"$LOG" || { say "scp of the keys FAILED"; echo 2 > $R/rc; exit 2; }
ssha "systemctl stop essway; mkdir -p /storage/roms/nes; head -c 40976 /dev/zero > $ROM; printf 'NES\\032' | dd of=$ROM conv=notrunc 2>/dev/null; C=/storage/.config/system/configs/system.cfg; sed -i '/^global[.]bootgame[.]/d' \$C; cat /tmp/bootgame-lines.txt >> \$C; E=/storage/.config/emulationstation/es_settings.cfg; grep -q 'name=\"Debug\"' \$E || sed -i 's#</config>#<bool name=\"Debug\" value=\"true\" />\\n</config>#' \$E; sync" >>"$LOG" 2>&1
ssha 'grep "^global.bootgame" /storage/.config/system/configs/system.cfg' | filt | tee $R/bootgame-before.txt >> "$LOG"
ssha 'grep -c Debug /storage/.config/emulationstation/es_settings.cfg' >> "$LOG"
say "stage the candidate and reboot"
./tools/vm-pair scp a "$NEW" /storage/.update/ 2>>"$LOG" || { say "scp FAILED"; echo 2 > $R/rc; exit 2; }
B0=$(ssha 'cat /proc/sys/kernel/random/boot_id'); ssha 'sync; reboot' >/dev/null 2>&1
for i in $(seq 1 60); do B=$(ssha 'cat /proc/sys/kernel/random/boot_id'); if [ -n "$B" ] && [ "$B" != "$B0" ]; then ID=$(ssha 'grep ^BUILD_ID= /etc/os-release | cut -d\" -f2'); [ "${ID:0:10}" = 6169621a4b ] && break; fi; sleep 5; done
say "new BUILD_ID ${ID:-none} boot $B"
for i in $(seq 1 60); do ssha 'pgrep -x emulationstation >/dev/null && echo up' | grep -q up && break; sleep 2; done
say "ES up after $i polls; waiting 25 s for startup"
sleep 25
python3 -I tools/vm-visual-qa --monitor $MON shot $R/first-boot-after-update.png >>"$LOG" 2>&1 || ./tools/vm-visual-qa --monitor $MON shot $R/first-boot-after-update.png >>"$LOG" 2>&1
ssha 'grep "^global.bootgame" /storage/.config/system/configs/system.cfg' | filt > $R/bootgame-after.txt
ssha 'pgrep -af "retroarc[h]|runem[u]"' > $R/game-processes.txt
ssha 'grep -i -E "startup|retire|bootgame|launch" /var/log/es_log.txt' | filt > $R/es-log-startup.txt
ssha 'journalctl -b --no-pager | grep -i -E "game_retirement|bootgame|runemu"' | filt > $R/journal-startup.txt
ssha 'cat /tmp/logs/exec.log 2>/dev/null | tail -20' | filt > $R/exec-log.txt
say "processes: $(wc -l < $R/game-processes.txt) lines; es log lines: $(wc -l < $R/es-log-startup.txt)"
./tools/vm-pair down >>"$LOG" 2>&1
say "done"; echo 0 > $R/rc
