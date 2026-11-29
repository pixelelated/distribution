#!/bin/bash
# #1526 PL-016, the scripts' half, on build 29 with the QA WebDAV. A save that is only in the cloud;
# the saves card made to look changed (a record naming another card); BACKUPMETHOD=sync. Control: the
# image's cloud_saves_root and cloud_backup -- accept, then a saves backup. Fix: the edited ones
# bind-mounted (a synthetic input) -- pending, the refusal, count, accept (marker), the backup (copy),
# the marker cleared. The cloud-only save is listed on the host after each backup.
set -u
P=/workspace/tmp/rocknix-session/vm-owed/pl-016-saves-card; LOG=$P/proof.log; GD=/storage/vm-owed-pl016
REPO=/workspace/repos/rocknix.worktrees/m7-rc-round-20261125
IMG=/workspace/repos/rocknix.worktrees/m7-round-x64-20261125/target/pixelelated-GENERIC_X64.x86_64-0.0.1-dev+20261129T015640Z.gab3dc4040700-from-ROCKNIX.img.gz
export VM_PAIR_DIR=/workspace/tmp/rocknix-vm-pair VM_RES=640x480
DAVDATA=/home/max/.cache/rocknix-cloud-qa/data
cd "$REPO" || { echo 2 > "$P/rc"; exit 2; }
: > "$LOG"; : > "$P/ssh.err"; rm -f "$P/rc" "$P/verdict.txt"
MASK='s/((token|key|pass[a-z]*|psk|user|secret)[a-z_]*"?[ \t]*[=:][ \t]*"?)[^ \t",}]+/\1***/Ig'
mask(){ sed -E "$MASK"; }
say(){ echo "=== $(date -u '+%H:%M:%S') $*" | tee -a "$LOG"; }
ssha(){ timeout 360 ./tools/vm-pair ssh a ". /etc/profile >/dev/null 2>&1; $*" 2>>"$P/ssh.err"; }
g(){ ssha "bash $GD/guest.sh $*"; }
field(){ printf '%s\n' "$1" | sed -n "s/^.*$2=\([^ ]*\).*$/\1/p" | tail -1; }
refuse(){ say "PREFLIGHT REFUSED: $*"; echo 2 > "$P/rc"; exit 2; }
fail(){ say "FIXTURE FAILED: $*"; ./tools/vm-pair down >>"$LOG" 2>&1; rm -rf /home/max/.cache/rocknix-cloud-qa/data/pixelelated; echo 2 > "$P/rc"; exit 2; }
for pf in /tmp/rocknix-qemu.pid /tmp/rocknix-qemu-b.pid; do
  [ -f "$pf" ] && kill -0 "$(cat "$pf")" 2>/dev/null && refuse "a guest is running ($pf)"
done
[ "$(./tools/cloud-test-backend --backend webdav path)" = "$DAVDATA" ] || refuse "unexpected WebDAV data path"
./tools/cloud-test-backend --backend webdav status >>"$LOG" 2>&1 || refuse "WebDAV backend not running"
[ -e "$DAVDATA/pixelelated" ] && refuse "the QA WebDAV already holds a pixelelated folder"
DAVSTANZA=$(./tools/cloud-test-backend --backend webdav rclone-conf) || refuse "no webdav stanza"
sv(){ printf '%s\n' "$1" | awk -F' = ' -v k="$2" '$1==k{print $2; exit}'; }
DAV_URL=$(sv "$DAVSTANZA" url); DAV_VENDOR=$(sv "$DAVSTANZA" vendor); DAV_USER=$(sv "$DAVSTANZA" user)
DAV_PASS=$(rclone reveal "$(sv "$DAVSTANZA" pass)" 2>/dev/null)
[ -n "$DAV_URL" ] && [ -n "$DAV_PASS" ] || refuse "could not read the QA connection values"
./tools/vm-pair reimage a "$IMG" >>"$LOG" 2>&1 || fail "vm-pair reimage a"
for i in $(seq 1 40); do ssha 'echo ok' | grep -q '^ok$' && break; sleep 10; done
ID=$(ssha 'grep ^BUILD_ID= /etc/os-release | cut -d\" -f2'); say "BUILD_ID $ID"
[ "${ID:0:10}" = ab3dc40407 ] || fail "wrong build: '$ID'"
for i in $(seq 1 30); do ssha 'pgrep -x emulationstatio[n] >/dev/null && echo up' | grep -q up && break; sleep 3; done
ssha "mkdir -p $GD && chmod 700 $GD" || fail "guest dir"
./tools/vm-pair scp a "$P/guest.sh" "$GD/guest.sh" 2>>"$LOG" || fail "scp guest.sh"
for s in cloud_saves_root cloud_backup cloud_restore; do ./tools/vm-pair scp a "$P/$s.new" /tmp/$s.new 2>>"$LOG" || fail "scp $s.new"; done
printf '%s\n' "pass=$DAV_PASS" "url=$DAV_URL" "user=$DAV_USER" "vendor=$DAV_VENDOR" \
  | ./tools/vm-pair ssh a "umask 077; cat > $GD/conn.args" 2>>"$P/ssh.err" || fail "push webdav connection values"
OUT=$(g create qa-dav webdav $GD/conn.args | mask); printf '%s\n' "$OUT" >> "$LOG"
[ "$(field "$OUT" CREATE_RC)" = 0 ] || fail "connection not created"
CTX=$(g context | mask); CID=$(printf '%s\n' "$CTX" | grep '^{' | jq -r '.config_id' 2>/dev/null)
[ "${#CID}" = 64 ] || fail "no config_id"
g seed saves "$CID" | mask >> "$LOG"
SAVES="$DAVDATA/pixelelated/Saves"; [ -d "$SAVES" ] || fail "no saves folder in the cloud after CREATE FOLDERS"
seedcloud(){ mkdir -p "$SAVES/gb" && printf 'PL016-cloud-only-%s' "$(date -u +%s)" > "$SAVES/gb/PL016CloudOnly.srm"; }
cloudsave(){ [ -f "$SAVES/gb/PL016CloudOnly.srm" ] && echo present || echo absent; }
g method sync | tee -a "$LOG"
say "control: the image's cloud_saves_root and cloud_backup"
g use old cloud_saves_root >> "$LOG"; g use old cloud_backup >> "$LOG"
seedcloud; g fakecard | tee -a "$LOG"
g backup-saves | mask | tee -a "$LOG" > "$P/old-refused.txt"
g sr accept | tee -a "$LOG" > "$P/old-accept.txt"
g backup-saves | mask | tee -a "$LOG" > "$P/old-after-accept.txt"
echo "$(cloudsave)" > "$P/old-cloudsave.txt"; say "control: the cloud-only save after the backup: $(cat "$P/old-cloudsave.txt")"
say "fix: the edited scripts"
g use new cloud_saves_root >> "$LOG"; g use new cloud_backup >> "$LOG"; g use new cloud_restore >> "$LOG"
seedcloud; g fakecard | tee -a "$LOG"
g sr pending | tee -a "$LOG" > "$P/new-pending.txt"
g backup-saves | mask | tee -a "$LOG" > "$P/new-refused.txt"
g sr count | tee -a "$LOG" > "$P/new-count.txt"
g sr accept | tee -a "$LOG" > "$P/new-accept.txt"
g sr first-run | tee -a "$LOG" > "$P/new-first-run.txt"
g backup-saves | mask | tee -a "$LOG" > "$P/new-after-accept.txt"
echo "$(cloudsave)" > "$P/new-cloudsave.txt"; say "fix: the cloud-only save after the backup: $(cat "$P/new-cloudsave.txt")"
g sr first-run | tee -a "$LOG" > "$P/new-first-run-after.txt"
g sr pending | tee -a "$LOG" > "$P/new-pending-after.txt"
for s in cloud_saves_root cloud_backup cloud_restore; do g use old $s >/dev/null; done
./tools/vm-pair down >>"$LOG" 2>&1
rm -rf /home/max/.cache/rocknix-cloud-qa/data/pixelelated
{ echo "PL-016 scripts on build 29 (BUILD_ID $ID); edited $(tr '\n' ' ' < "$P/new.sha256")"
  echo "control (image's): before accept rc $(field "$(cat "$P/old-refused.txt")" BACKUP_RC); accept rc $(field "$(cat "$P/old-accept.txt")" SR_RC), marker $(field "$(cat "$P/old-accept.txt")" MARKER); backup after accept rc $(field "$(cat "$P/old-after-accept.txt")" BACKUP_RC); the cloud-only save: $(cat "$P/old-cloudsave.txt")"
  grep -E '^(OUT|LOG):' "$P/old-after-accept.txt" | sed 's/^/    /'
  echo "fix: pending rc $(field "$(cat "$P/new-pending.txt")" SR_RC); before accept rc $(field "$(cat "$P/new-refused.txt")" BACKUP_RC); count $(grep '^SR: ' "$P/new-count.txt" | head -1 | cut -c5-); accept rc $(field "$(cat "$P/new-accept.txt")" SR_RC), marker $(field "$(cat "$P/new-accept.txt")" MARKER); first-run rc $(field "$(cat "$P/new-first-run.txt")" SR_RC)"
  echo "     backup after accept rc $(field "$(cat "$P/new-after-accept.txt")" BACKUP_RC), marker after $(field "$(cat "$P/new-after-accept.txt")" MARKER); the cloud-only save: $(cat "$P/new-cloudsave.txt"); first-run after rc $(field "$(cat "$P/new-first-run-after.txt")" SR_RC); pending after rc $(field "$(cat "$P/new-pending-after.txt")" SR_RC)"
  grep -E '^(OUT|LOG):' "$P/new-after-accept.txt" | sed 's/^/    /'
} | tee -a "$LOG" > "$P/verdict.txt"
say "done"; echo 0 > "$P/rc"
