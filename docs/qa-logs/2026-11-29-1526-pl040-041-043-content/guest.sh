#!/bin/bash
# Guest half of the F-D6a-03 proof (vm-owed/f-d6a-03-match-count/run.sh).
# Copied to /storage/vm-owed-f-d6a-03/guest.sh on a disposable GENERIC_X64 QA
# guest and run over ssh. Prints KEY=value lines the host parses; the host
# masks every line before it reaches a file. Never reads rclone.conf.
#
#   guest.sh info
#   guest.sh create <name> <type> <args-file>   ES's provider form (GuiMenu.cpp:7913-7940)
#   guest.sh set-content <path>                 ES's folder editor (GuiMenu.cpp:6810-6812)
#   guest.sh set-systems <names>                ES's picker close (GuiMenu.cpp:4286)
#   guest.sh make-files <total>                 synthetic ROMs in /storage/roms/vmowedtest
#   guest.sh size                               rclone size's own words for that folder
#   guest.sh preview                            ES's match preview (GuiMenu.cpp:5478)
#   guest.sh apply-start                        ES's apply (GuiMenu.cpp:5568-5569), backgrounded
#   guest.sh apply-sample                       a running apply, read from /proc
#   guest.sh apply-result                       what the apply printed and left
#   guest.sh apply-stop                         end a still-running apply's session, by pid
#   guest.sh count                              files left in the test folder
set -u
. /etc/profile >/dev/null 2>&1
SYS=vmowedtest
DIR=/storage/roms/$SYS
OUT=/tmp/vmowed-apply.out
START=/tmp/vmowed-apply.start

session_pids() { # <sid>: every live pid in that session, from /proc
    local sid=$1 d stat rest
    for d in /proc/[0-9]*; do
        stat=$(cat "$d/stat" 2>/dev/null) || continue
        rest=${stat##*) }
        # fields after "comm)": state ppid pgrp session ...
        set -- $rest
        [ "${4:-}" = "$sid" ] && echo "${d#/proc/}"
    done
}

case "${1:-}" in
info)
    echo "GUEST_RCLONE=$(rclone version 2>/dev/null | head -1)"
    echo "GUEST_TIMEOUT=$(readlink -f "$(command -v timeout)")"
    echo "SYNC_STARTUP=$(get_setting cloudsaves.startup) SYNC_GAMEEXIT=$(get_setting cloudsaves.gameexit)"
    echo "TEST_DIR_EXISTS=$([ -e "$DIR" ] && echo yes || echo no)"
    ;;
create)
    # timeout 100 /usr/bin/cloud_remote create '<name>' '<backend>' '<key>=<value>'... 2>&1
    name=$2; type=$3; f=$4
    mapfile -t A < "$f"; rm -f "$f"
    [ "${#A[@]}" -gt 0 ] || { echo "CREATE_ARGS=missing"; echo "CREATE_RC=99"; exit 1; }
    out=$(timeout 100 /usr/bin/cloud_remote create "$name" "$type" "${A[@]}" 2>&1); rc=$?
    unset A
    printf '%s\n' "$out"; echo "CREATE_RC=$rc"
    echo "ACTIVE=$(/usr/bin/cloud_remote active 2>/dev/null)"
    ;;
set-content)
    # The editor's context comes from cloudSetupInfo(): timeout 10 /usr/bin/cloud_setup --info
    ctx=$(timeout 10 /usr/bin/cloud_setup --info 2>/dev/null | sed -n 's/^FOLDER_CONTEXT_ID=//p')
    echo "FOLDER_CONTEXT_ID_LEN=${#ctx}"
    out=$(timeout 30 /usr/bin/cloud_setup --set-content-remote "$2" "$ctx" 2>&1); rc=$?
    printf '%s\n' "$out"; echo "SET_CONTENT_RC=$rc"
    grep -E '^CONTENT_REMOTE=' /storage/.config/cloud_sync.conf
    ;;
use-new)
    # The edited script over the image's, for this boot only (a synthetic input, named in README).
    while grep -q " /usr/bin/cloud_content_restore " /proc/mounts; do umount /usr/bin/cloud_content_restore || break; done
    cp /tmp/cloud_content_restore.new /tmp/ccr-new && chmod 755 /tmp/ccr-new && mount --bind /tmp/ccr-new /usr/bin/cloud_content_restore
    echo "SCRIPT=new $(sha256sum /usr/bin/cloud_content_restore | cut -c1-16)"
    ;;
use-old)
    while grep -q " /usr/bin/cloud_content_restore " /proc/mounts; do umount /usr/bin/cloud_content_restore || break; done
    echo "SCRIPT=old $(sha256sum /usr/bin/cloud_content_restore | cut -c1-16)"
    ;;
supported)
    for s in $2; do echo "SUPPORTED_$s=$(grep -c "<path>/storage/roms/$s<" /usr/config/emulationstation/es_systems.cfg 2>/dev/null)"; done
    ;;
fill)
    # fill <dir under /storage/roms> <n>: n synthetic files (adds to what is there)
    d=/storage/roms/$2; mkdir -p "$d"; have=$(find "$d" -type f | wc -l); i=$((have + 1))
    while [ "$i" -le "$3" ]; do printf 'pl-002 synthetic %05d\n' "$i" > "$(printf '%s/rom-%05d.bin' "$d" "$i")"; i=$((i + 1)); done
    echo "FILES_$2=$(find "$d" -type f | wc -l)"
    ;;
set-systems)
    out=$(/usr/bin/cloud_content_restore --set-systems "$2" 2>&1); rc=$?
    printf '%s\n' "$out"; echo "SET_SYSTEMS_RC=$rc"
    echo "SELECTION_FILE=$(tr '\n' ' ' < /storage/.cache/cloud_sync/content-systems 2>/dev/null)"
    ;;
write-selection)
    # an older build's selection, written as it would have been: one name a line
    mkdir -p /storage/.cache/cloud_sync; printf '%s\n' $2 > /storage/.cache/cloud_sync/content-systems
    echo "SELECTION_FILE=$(tr '\n' ' ' < /storage/.cache/cloud_sync/content-systems)"
    ;;
preview)
    rm -f /storage/.cache/cloud_sync/content-match-plan
    /usr/bin/cloud_content_restore --match 2>&1; rc=$?
    echo "PREVIEW_RC=$rc"
    echo "--- plan"; cat /storage/.cache/cloud_sync/content-match-plan 2>&1
    echo "--- log"; grep -h 'match:' /storage/.config/cloud_sync.log 2>/dev/null | tail -6
    ;;
apply)
    /usr/bin/cloud_content_restore --match --apply 2>&1 | grep -E 'Nothing to remove|Removing|Matching|Refusing' | sed 's/^/APPLY: /'
    echo "APPLY_RC=${PIPESTATUS[0]}"
    ;;
selected)
    out=$(timeout 300 /usr/bin/cloud_content_restore --selected 2>&1); rc=$?
    printf '%s\n' "$out" | grep -E "Couldn|Skipped|COMPLETED|Restoring|restored|Nothing|>>> why" | tail -5 | sed 's/^/SELECTED: /'
    echo "SELECTED_RC=$rc"
    ;;
scan)
    out=$(timeout 300 /usr/bin/cloud_content_restore --scan 2>&1); rc=$?
    printf '%s\n' "$out" | grep -E '^(bios|gb|gba)\|' | sed 's/^/SCAN: /'
    echo "SCAN_RC=$rc"
    ;;
local)
    mkdir -p /storage/roms/gb /storage/roms/bios
    printf 'pl040 game\n' > /storage/roms/gb/pl040.gb
    printf 'pl043 bios\n' > /storage/roms/bios/pl043.bin
    rm -rf /storage/roms/gba
    echo "LOCAL gb=$(ls /storage/roms/gb | wc -l) bios=$(ls /storage/roms/bios | wc -l) gba=$([ -d /storage/roms/gba ] && echo present || echo absent)"
    ;;
*) echo "unknown verb $1"; exit 2 ;;
esac
