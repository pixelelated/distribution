#!/bin/bash
# Guest half of the F-D7-06 proof (vm-owed/f-d7-06-minio/run.sh). Copied to
# /storage/vm-owed-f-d7-06/guest.sh on a disposable GENERIC_X64 QA guest and
# run over ssh. Prints KEY=value lines the host parses; the host masks every
# line before it reaches a file. rclone.conf is read only for a section's
# header and its directory_markers line, never a credential line.
#
#   guest.sh info
#   guest.sh create <name> <type> <args-file>   ES's provider form (GuiMenu.cpp:7913-7940)
#   guest.sh select <name>                      ES's USE CONNECTION (GuiMenu.cpp:8663, 8624)
#   guest.sh state                              active connection, list, --folder-state
#   guest.sh context                            ES's cloudFolderContext (GuiMenu.cpp:7230)
#   guest.sh seed <csv> <config-id>             ES's CREATE CLOUD FOLDERS (GuiMenu.cpp:7420)
#   guest.sh probe <remote:>                    the marker read cloud_setup makes, by hand
set -u
. /etc/profile >/dev/null 2>&1
# The bound cloud_setup gives every listing (RCLONE_LIST_OPTS, cloud_setup:258).
O=(--contimeout 15s --timeout 30s --low-level-retries 3 --retries 1)

case "${1:-}" in
info)
    echo "GUEST_RCLONE=$(rclone version 2>/dev/null | head -1)"
    echo "GUEST_UPTIME=$(cut -d' ' -f1 /proc/uptime)"
    echo "SYNC_STARTUP=$(get_setting cloudsaves.startup) SYNC_GAMEEXIT=$(get_setting cloudsaves.gameexit)"
    if [ -f /storage/.config/cloud_sync.conf ]; then
        echo "CLOUD_SYNC_CONF=present"
        grep -E '^(SAVES|SETTINGS|CONTENT)_REMOTE=' /storage/.config/cloud_sync.conf
    else
        echo "CLOUD_SYNC_CONF=absent"
    fi
    echo "RCLONE_CONF=$([ -e /storage/.config/rclone/rclone.conf ] && echo present || echo absent)"
    ;;
create)
    # The form's command, argv for argv: timeout 100 /usr/bin/cloud_remote
    # create '<name>' '<backend>' ['provider=<sub>'] '<key>=<value>'... 2>&1
    # The key=value lines arrive in a 0600 file written from stdin by the
    # host, so no value is on the host's disk or in its process list.
    name=$2; type=$3; f=$4
    mapfile -t A < "$f"; rm -f "$f"
    [ "${#A[@]}" -gt 0 ] || { echo "CREATE_ARGS=missing"; echo "CREATE_RC=99"; exit 1; }
    out=$(timeout 100 /usr/bin/cloud_remote create "$name" "$type" "${A[@]}" 2>&1); rc=$?
    unset A
    printf '%s\n' "$out"
    echo "CREATE_RC=$rc"
    grep -q "^${name} = \|^\[${name}\]" /storage/.config/rclone/rclone.conf 2>/dev/null \
        && echo "CREATE_SECTION=present" || echo "CREATE_SECTION=absent"
    # cloud_remote appends directory_markers=true for s3 (cloud_remote:282);
    # the line's presence is the evidence, its value is not a credential.
    awk -v s="[${name}]" '$0==s{f=1;next} /^\[/{f=0} f && /^directory_markers/' \
        /storage/.config/rclone/rclone.conf 2>/dev/null | sed 's/^/CREATE_/'
    ;;
state)
    echo "ACTIVE=$(/usr/bin/cloud_remote active 2>/dev/null)"
    echo "--- cloud_remote list"
    /usr/bin/cloud_remote list 2>&1
    echo "--- cloud_setup --folder-state"
    out=$(timeout 60 /usr/bin/cloud_setup --folder-state 2>&1); rc=$?
    printf '%s\n' "$out"; echo "FOLDER_STATE_RC=$rc"
    grep -E '^(SAVES|SETTINGS|CONTENT)_REMOTE=' /storage/.config/cloud_sync.conf 2>/dev/null
    ;;
context)
    # ES: cloudReadFolderJson("timeout 5 /usr/bin/cloud_setup --validation-context")
    timeout 5 /usr/bin/cloud_setup --validation-context; rc=$?
    echo; echo "CONTEXT_RC=$rc"
    ;;
seed)
    # ES's command (GuiMenu.cpp:7420) inside GuiCloudTransfer's wrapper
    # (CloudTransferJob.cpp:639-640): setsid sh -c 'echo ">>> pid $$";
    # { trap '' PIPE; <command> ; }' 2>&1. Two additions, both the proof's:
    # `timeout 180` as a bound (the page has none) and the ">>> rc" line.
    csv=$2; id=$3
    t0=$(date +%s)
    setsid sh -c 'echo ">>> pid $$"; { trap "" PIPE; timeout 180 /usr/bin/cloud_setup --seed-folders "$0" "$1" ; echo ">>> rc $?" ; }' \
        "$csv" "$id" 2>&1
    echo "SEED_SECONDS=$(( $(date +%s) - t0 ))"
    ;;
use-new)
    while grep -q " /usr/bin/cloud_backup " /proc/mounts; do umount /usr/bin/cloud_backup || break; done
    cp /tmp/cloud_backup.new /tmp/cb-new && chmod 755 /tmp/cb-new && mount --bind /tmp/cb-new /usr/bin/cloud_backup
    echo "SCRIPT=new $(sha256sum /usr/bin/cloud_backup | cut -c1-16)"
    ;;
use-old)
    while grep -q " /usr/bin/cloud_backup " /proc/mounts; do umount /usr/bin/cloud_backup || break; done
    echo "SCRIPT=old $(sha256sum /usr/bin/cloud_backup | cut -c1-16)"
    ;;
legacy-zip)
    # An upstream-style ROCKNIX_BACKUP.zip at the backups folder's root, built here:
    # one system.cfg line carrying a marker (assembled at run time, never a literal
    # in any file), so the cloud's copy can be searched for it.
    B=$(sed -n 's/^SETTINGS_BACKUPS="\{0,1\}\([^"]*\)"\{0,1\}$/\1/p' /storage/.config/cloud_sync.conf | tail -1); B=${B:-/storage/roms/backup}
    mkdir -p "$B" /tmp/legacy/storage/.config/system/configs
    printf 'wifi.%s=%s\n' key "AUDIT-MARKER-$(date +%s)" > /tmp/legacy/storage/.config/system/configs/system.cfg
    (cd /tmp/legacy && rm -f "$B/ROCKNIX_BACKUP.zip" && zip -qr "$B/ROCKNIX_BACKUP.zip" storage) || echo "ZIP_FAILED"
    echo "BACKUPS_DIR=$B"; ls -1 "$B" | sed 's/^/ROOT: /'
    ;;
backup)
    out=$(/usr/bin/backuptool backup 2>&1); rc=$?
    printf '%s\n' "$out" | tail -3; echo "BACKUPTOOL_RC=$rc"
    B=$(sed -n 's/^SETTINGS_BACKUPS="\{0,1\}\([^"]*\)"\{0,1\}$/\1/p' /storage/.config/cloud_sync.conf | tail -1); B=${B:-/storage/roms/backup}
    ls -1 "$B" | sed 's/^/ROOT: /'
    ;;
system-only)
    # This run's lines only: the log is counted before and read after.
    L=/var/log/cloud_sync.log; n0=$(wc -l < "$L" 2>/dev/null || echo 0)
    out=$(timeout 300 /usr/bin/cloud_backup --yes --system-only 2>&1); rc=$?
    printf '%s\n' "$out" | sed 's/\x1b\[[0-9;]*m//g' | grep -E 'Settings backup:' | tail -2 | sed 's/^/SUMMARY: /'
    echo "SYSTEM_ONLY_RC=$rc"
    tail -n +$((n0+1)) "$L" 2>/dev/null | grep -E 'Uploading|Not sending|no settings archive|bytes against|unchanged since' | sed 's/^[^]]*] //;s/^/LOG: /'
    ;;
clear-root)
    # Every file at the backups folder's root (archive/ is left), and the upload
    # marker, so each case starts from the state it names.
    B=$(sed -n 's/^SETTINGS_BACKUPS="\{0,1\}\([^"]*\)"\{0,1\}$/\1/p' /storage/.config/cloud_sync.conf | tail -1); B=${B:-/storage/roms/backup}
    find "$B" -maxdepth 1 -type f -delete; rm -f /storage/.cache/cloud_sync/settings-backup.uploaded
    echo "ROOT_FILES=$(find "$B" -maxdepth 1 -type f | wc -l)"
    ;;
*) echo "unknown verb $1"; exit 2 ;;
esac
