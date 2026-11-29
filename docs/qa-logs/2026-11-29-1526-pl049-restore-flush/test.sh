#!/bin/bash
# #1526 PL-049: backuptool restore flushes the pre-restore copy and the restore mark (each file before its
# rename, each folder after it) before the first extraction over the live tree; a flush that fails stops the
# restore with nothing written. backuptool runs WHOLE inside bwrap as tools/last-good-scripts-test's case b
# runs it: a fake /storage, shims first on PATH. The sync and tar shims log each call, in order, then run the
# host's own. Usage: test.sh <backuptool>. A synthetic input: the order of calls, not a power cut.
BT="$1"; W=$(mktemp -d) || exit 2; trap 'rm -rf "$W"' EXIT
ST="$W/storage"; mkdir -p "$ST/.config/system/configs" "$ST/.config/test" "$ST/roms/backup" "$W/shim" "$W/repo" || exit 2
cp "$BT" "$W/repo/backuptool" || exit 2
printf 'export PATH=/shim:/usr/bin:/bin\nexport OS_NAME=ROCKNIX\n' > "$W/profile"
printf '#!/bin/sh\necho "logger $*" >&2\n' > "$W/shim/logger"
printf '#!/bin/sh\necho "systemctl $*"\n' > "$W/shim/systemctl"
printf '#!/bin/sh\nexit 0\n' > "$W/shim/sleep"
cat > "$W/shim/sync" <<'EOS'
#!/bin/bash
echo "sync $*" >> /storage/.calls
[ -e /storage/.syncfail ] && case "$*" in *"$(cat /storage/.syncfail)"*) exit 1 ;; esac
exec /usr/bin/sync "$@"
EOS
cat > "$W/shim/tar" <<'EOS'
#!/bin/bash
[ "$1" = "-xzf" ] && echo "tar $1 $2" >> /storage/.calls
exec /usr/bin/tar "$@"
EOS
chmod +x "$W/shim"/*
printf 'system.hostname=X\n' > "$ST/.config/system/configs/system.cfg"
printf 'LOCATIONS=(\n  /storage/.config/system/configs/system.cfg\n  /storage/.config/test/*\n)\n' > "$ST/.config/backuptool.conf"
for i in 1 2 3; do echo "file$i" > "$ST/.config/test/f$i"; done
bt() { RC=$( ( setsid -w bwrap --die-with-parent --tmpfs / --ro-bind /usr /usr \
        --symlink usr/bin /bin --symlink usr/lib /lib --symlink usr/lib64 /lib64 \
        --ro-bind /etc /etc --ro-bind "$W/profile" /etc/profile \
        --bind "$ST" /storage --ro-bind "$W/shim" /shim --ro-bind "$W/repo" /repo \
        --dev /dev --proc /proc --tmpfs /tmp \
        bash /repo/backuptool "$@" > "$W/out" 2>&1; echo $? ) 2>/dev/null ); }
fails=0
ok() { if eval "$2"; then echo "ok    $1"; else echo "WRONG $1"; echo "      calls: $(tr '\n' '|' < "$ST/.calls" 2>/dev/null | cut -c1-600)"; echo "      out: $(grep -v '^logger' "$W/out" | tail -2 | tr '\n' '|')"; fails=$((fails+1)); fi; }
bt backup; [ "$RC" -eq 0 ] || { echo "setup: backup rc $RC"; exit 2; }
echo changed > "$ST/.config/test/f1"; rm -f "$ST/.calls"
bt restore --no-restart
# The calls before the first extraction that is not the copy's own (archive/ is the copy's folder).
pre=$(awk '/^tar -xzf / && $3 !~ /\/archive\// {exit} {print}' "$ST/.calls" 2>/dev/null)
ok "1. the restore ran and f1 is the backup's again (rc $RC)" '[ "$RC" -eq 0 ] && [ "$(cat "$ST/.config/test/f1")" = file1 ]'
ok "2. before the first extraction: the copy flushed before its rename (sync ...PRE_RESTORE....partial)" 'printf "%s\n" "$pre" | grep -qE "^sync .*/archive/[^ ]*PRE_RESTORE[^ ]*\.tar\.gz\.partial$"'
ok "3. and its folder after (sync .../archive)" 'printf "%s\n" "$pre" | grep -qE "^sync /storage/roms/backup/archive$"'
ok "4. the mark flushed before its rename (sync .../.restore-in-progress.tmp)" 'printf "%s\n" "$pre" | grep -qx "sync /storage/.config/.restore-in-progress.tmp"'
ok "5. and its folder after (sync /storage/.config)" 'printf "%s\n" "$pre" | grep -qx "sync /storage/.config"'
# A flush that fails: the restore stops before writing.
echo changed > "$ST/.config/test/f1"; rm -f "$ST/.calls"; printf '.restore-in-progress.tmp' > "$ST/.syncfail"
bt restore --no-restart
ok "6. a mark whose flush fails stops the restore: rc non-zero ($RC), f1 untouched, no mark left, no extraction" '[ "$RC" -ne 0 ] && [ "$(cat "$ST/.config/test/f1")" = changed ] && [ ! -e "$ST/.config/.restore-in-progress" ] && ! grep -qE "^tar -xzf /storage/roms/backup/[^/]*$" "$ST/.calls"'
ok "7. and the screen says the copy could not be kept, nothing changed" 'grep -q "COULDN.T KEEP A COPY OF YOUR CURRENT SETTINGS, SO NOTHING WAS CHANGED" "$W/out"'
rm -f "$ST/.syncfail" "$ST/.calls"
printf 'PRE_RESTORE' > "$ST/.syncfail"
bt restore --no-restart
ok "8. a copy whose flush fails stops the restore the same way (rc $RC, f1 untouched, no mark left)" '[ "$RC" -ne 0 ] && [ "$(cat "$ST/.config/test/f1")" = changed ] && [ ! -e "$ST/.config/.restore-in-progress" ] && ! grep -qE "^tar -xzf /storage/roms/backup/[^/]*$" "$ST/.calls"'
echo "wrong: $fails of 8"; exit $fails
