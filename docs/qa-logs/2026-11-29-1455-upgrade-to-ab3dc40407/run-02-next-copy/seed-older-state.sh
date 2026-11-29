#!/bin/bash
set -u
REM=$1 CONF=$2 SYSCFG=$3 ESCFG=$4 RULES=$5 MIGREC=$6 OWNER_RULE=$7
printf '%s\n' '{"schema":1,"step":1,"from":1,"to":2,"remote":"rehearsal:","fingerprint":"0000","fingerprint_format":"rclone-json-v1","source":{"saves":"/ROCKNIX/Saves","backups":"/ROCKNIX/Backups","content":"/ROCKNIX","discarded":"/ROCKNIX/Saves-replaced"},"configured":{"saves":"/ROCKNIX/Saves","backups":"/ROCKNIX/Backups","content":"/ROCKNIX"},"stage":"saves"}' > "$MIGREC"
printf 'layout=2\n' | rclone rcat "${REM}Rehearsal/.layout"
sed -i '/^LAYOUT_KEEP=/d' "$CONF" && printf 'LAYOUT_KEEP="1"\n' >> "$CONF"
sed -i -E '/retroachievements[.]sound/d; /^rocknix[.]sway[.]hide_cursor=/d; /^ngpc[.]inte[r]?gerscale=/d; /^wifi[.]country=/d' "$SYSCFG"
printf 'global.retroachievements.soundenable=1\nnes.retroachievements.soundenable=0\nngpc.intergerscale=1\n' >> "$SYSCFG"
systemctl stop essway
mkdir -p /storage/roms/nes
head -c 40976 /dev/zero > /storage/roms/nes/Rehearsal.nes && printf 'NES\032' | dd of=/storage/roms/nes/Rehearsal.nes conv=notrunc 2>/dev/null
sed -i '/^global[.]bootgame[.]/d' "$SYSCFG"
printf '%s\n' 'global.bootgame.path=/storage/roms/nes/Rehearsal.nes' 'global.bootgame.cmd=/usr/bin/runemu.sh /storage/roms/nes/Rehearsal.nes -Pnes --core=nestopia --emulator=retroarch --controllers="%CONTROLLERSCONFIG%"' >> "$SYSCFG"
mkdir -p "${ESCFG%/*}"
[ -s "$ESCFG" ] || printf '<?xml version="1.0"?>\n<config>\n</config>\n' > "$ESCFG"
sed -i '/name="CollectionSystemsAuto"/d' "$ESCFG"
awk '/<\/config>/ { print "\t<string name=\"CollectionSystemsAuto\" value=\"favorites\" />" } { print }' "$ESCFG" > "$ESCFG.seed" && mv -f "$ESCFG.seed" "$ESCFG"
[ -s "$RULES" ] || cp /usr/config/cloud_sync-rules.txt "$RULES"
{ printf '%s\n' "$OWNER_RULE"; cat "$RULES"; } > "$RULES.seed" && mv -f "$RULES.seed" "$RULES"
sync
