#!/bin/bash
# #1518 criterion 2: the fixed candidate (ab3dc40407) and a boot game stored by bcc866f1f3.
#   run-case.sh <kept|cleared> <en|fr> <candidate tar>
# kept:    the ROM is a game of the nes system, so the new build seals it again; after a
#          second reboot the game is started by the new proof.
# cleared: the ROM exists but belongs to no system, so the new build clears the keys.
# Guest a at 640x480 (VM_RES). Synthetic inputs as #1518 run 02: keys written with ES
# stopped, the old image's nes template filled as the old ES fills it, a dummy ROM.
set -u
CASE=${1:?kept|cleared}; LANG_=${2:?en|fr}; NEW=${3:?candidate tar}
R=/workspace/tmp/rocknix-session/1518-proof/$CASE-$LANG_-second-boot; mkdir -p $R; : > $R/proof.log
OLD=/workspace/tmp/rocknix-session/rehearsal-start-bcc866f1f3/pixelelated-GENERIC_X64.x86_64-0.0.1-dev+20261128T222143Z.gbcc866f1f314-from-ROCKNIX.img.gz
export VM_PAIR_DIR=/workspace/tmp/rocknix-vm-pair VM_RES=640x480
MON=/tmp/rocknix-qemu-monitor.sock
# The round's vm-pair passes VM_RES to the launcher; next's does not yet.
cd /workspace/repos/rocknix.worktrees/m7-rc-round-20261125 || exit 2
LOG=$R/proof.log
say(){ echo "=== $(date -u '+%H:%M:%S') $*" | tee -a "$LOG"; }
ssha(){ ./tools/vm-pair ssh a ". /etc/profile >/dev/null 2>&1; $*" 2>>"$R/ssh.err"; }
filt(){ grep -v -i -E 'key|pass|token|user|psk'; }
fail(){ say "FIXTURE FAILED: $*"; ./tools/vm-pair down >>"$LOG" 2>&1; echo 2 > $R/rc; exit 2; }
case $CASE in kept) ROM=/storage/roms/nes/Bootgame.nes;; cleared) ROM=/storage/roms/Bootgame.nes;; *) exit 2;; esac
CMD="/usr/bin/runemu.sh $ROM -Pnes --core=nestopia --emulator=retroarch --controllers=\"%CONTROLLERSCONFIG%\""
[ -n "$CMD" ] && [ -f "$NEW" ] || fail "no command or no tar"
say "case $CASE, language $LANG_, candidate $(basename "$NEW")"
./tools/vm-pair up "$OLD" >>"$LOG" 2>&1 || fail "vm-pair up"
for i in $(seq 1 40); do ssha 'echo ok' | grep -q '^ok$' && break; sleep 10; done
B=$(ssha 'grep ^BUILD_ID= /etc/os-release | cut -d\" -f2'); say "old BUILD_ID $B"; [ "${B:0:10}" = bcc866f1f3 ] || fail "old build is $B"
for i in $(seq 1 30); do [ "$(ssha 'systemctl is-active rocknix-autostart.service')" = active ] && break; sleep 2; done
printf 'global.bootgame.path=%s\nglobal.bootgame.cmd=%s\n' "$ROM" "$CMD" > $R/bootgame-lines.txt
[ "$LANG_" = fr ] && printf 'system.language=fr_FR\n' >> $R/bootgame-lines.txt
./tools/vm-pair scp a $R/bootgame-lines.txt /tmp/ 2>>"$LOG" || fail "scp keys"
ssha "systemctl stop essway; mkdir -p \$(dirname $ROM); head -c 40976 /dev/zero > $ROM; printf 'NES\\032' | dd of=$ROM conv=notrunc 2>/dev/null; C=/storage/.config/system/configs/system.cfg; sed -i -e '/^global[.]bootgame[.]/d' -e '/^system[.]language=/d' \$C; cat /tmp/bootgame-lines.txt >> \$C; E=/storage/.config/emulationstation/es_settings.cfg; grep -q 'name=\"Debug\"' \$E || sed -i 's#</config>#<bool name=\"Debug\" value=\"true\" />\\n</config>#' \$E; sync" >>"$LOG" 2>&1
ssha 'grep -E "^(global[.]bootgame|system[.]language)" /storage/.config/system/configs/system.cfg' | filt > $R/keys-before.txt
[ "$(grep -c '^global.bootgame.cmd=/usr/bin/runemu.sh ' $R/keys-before.txt)" = 1 ] && [ "$(grep -c '^global.bootgame.retirement=' $R/keys-before.txt)" = 0 ] || fail "keys not seeded as the old build stores them"
say "seeded: $(tr '\n' ' ' < $R/keys-before.txt | cut -c1-200)"
./tools/vm-pair scp a "$NEW" /storage/.update/ 2>>"$LOG" || fail "scp tar"
B0=$(ssha 'cat /proc/sys/kernel/random/boot_id'); ssha 'sync; reboot' >/dev/null 2>&1
for i in $(seq 1 60); do B1=$(ssha 'cat /proc/sys/kernel/random/boot_id'); if [ -n "$B1" ] && [ "$B1" != "$B0" ]; then ID=$(ssha 'grep ^BUILD_ID= /etc/os-release | cut -d\" -f2'); [ "${ID:0:10}" = ab3dc40407 ] && break; fi; sleep 5; done
say "first boot after the update: BUILD_ID ${ID:-none}"; [ "${ID:0:10}" = ab3dc40407 ] || fail "new build not booted"
for i in $(seq 1 45); do ssha 'grep -q "startup game stored before the launch policy" /var/log/es_log.txt && echo y' | grep -q y && break; sleep 2; done
sleep 8
./tools/vm-visual-qa --monitor $MON shot $R/first-boot.png >>"$LOG" 2>&1
ssha 'grep -E "^global[.]bootgame" /storage/.config/system/configs/system.cfg' | filt > $R/keys-after.txt
ssha 'grep -i -E "startup game|retirement|bootgame|managed launch" /var/log/es_log.txt' | filt > $R/es-log-first-boot.txt
ssha 'pgrep -af "retroarc[h]|runem[u]"' > $R/game-processes-first-boot.txt
say "keys after: $(tr '\n' ' ' < $R/keys-after.txt | cut -c1-160)..."
if [ "$CASE" = kept ]; then
  say "second reboot: the sealed game should start (evidence: the game's process with the ROM in its argv, the launch ticket directory, a frame)"
  B2=$(ssha 'cat /proc/sys/kernel/random/boot_id'); ssha 'sync; reboot' >/dev/null 2>&1
  for i in $(seq 1 60); do B3=$(ssha 'cat /proc/sys/kernel/random/boot_id'); [ -n "$B3" ] && [ "$B3" != "$B2" ] && break; sleep 5; done
  say "second boot id ${B3:-none} (was $B2)"
  : > $R/game-processes-second-boot.txt
  for i in $(seq 1 60); do ssha 'pgrep -af "retroarc[h]|runem[u]|game_retiremen[t]"' > $R/game-processes-second-boot.txt; grep -q 'Bootgame.nes' $R/game-processes-second-boot.txt && break; sleep 2; done
  say "game processes: $(grep -c 'Bootgame.nes' $R/game-processes-second-boot.txt) line(s) naming the ROM"
  ssha 'ls -la /run/es-game-retirement/ 2>&1; find /run/es-game-retirement -maxdepth 2 2>/dev/null | head -20' > $R/retirement-dir-second-boot.txt
  ssha 'pgrep -af emulationstatio[n]' > $R/es-process-second-boot.txt
  ssha 'journalctl -b --no-pager | grep -i -E "runemu|retroarch|game_retirement|bootgame" | tail -30' | filt > $R/journal-second-boot.txt
  sleep 5; ./tools/vm-visual-qa --monitor $MON shot $R/second-boot.png >>"$LOG" 2>&1
fi
./tools/vm-pair down >>"$LOG" 2>&1
say "done"; echo 0 > $R/rc
