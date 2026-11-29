#!/bin/bash
# #1526 PL-046 on build 29 with the QA WebDAV: a fresh install's state (conf on copy, no migration marker), one saves
# backup on copy, then the owner chooses BACKUPMETHOD=sync and a second backup runs. The image's cloud_sync_helper, then
# the edited one bind-mounted (a synthetic input). The question: does the second backup run sync, as chosen?
set -u
P=/workspace/tmp/rocknix-session/vm-owed/pl-046-sync-choice; LOG=$P/proof.log; GD=/storage/vm-owed-pl046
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
./tools/vm-pair scp a "$P/cloud_sync_helper.new" /tmp/cloud_sync_helper.new 2>>"$LOG" || fail "scp the edited helper"
printf '%s\n' "pass=$DAV_PASS" "url=$DAV_URL" "user=$DAV_USER" "vendor=$DAV_VENDOR" \
  | ./tools/vm-pair ssh a "umask 077; cat > $GD/conn.args" 2>>"$P/ssh.err" || fail "push webdav connection values"
OUT=$(g create qa-dav webdav $GD/conn.args | mask); printf '%s\n' "$OUT" >> "$LOG"
[ "$(field "$OUT" CREATE_RC)" = 0 ] || fail "connection not created"
CTX=$(g context | mask); CID=$(printf '%s\n' "$CTX" | grep '^{' | jq -r '.config_id' 2>/dev/null)
[ "${#CID}" = 64 ] || fail "no config_id"
g seed saves "$CID" | mask >> "$LOG"
for v in old new; do
  g use $v cloud_sync_helper | tee -a "$LOG"
  g fresh | tee -a "$LOG"
  g backup-saves | mask | tee -a "$LOG" > "$P/$v-first.txt"
  g method-plain sync | tee -a "$LOG" > "$P/$v-choice.txt"
  g backup-saves | mask | tee -a "$LOG" > "$P/$v-second.txt"
done
g use old cloud_sync_helper >/dev/null
./tools/vm-pair down >>"$LOG" 2>&1
rm -rf /home/max/.cache/rocknix-cloud-qa/data/pixelelated
{ echo "PL-046 on build 29 (BUILD_ID $ID); edited cloud_sync_helper $(cat "$P/new.sha256")"
  for v in old new; do
    echo "$v: after the first backup (copy) the owner chose sync, marker then $(field "$(cat "$P/$v-choice.txt")" MIGRATION_MARKER); second backup: $(grep -o 'About to execute: rclone [a-z]*' "$P/$v-second.txt" | tail -1); $(grep '^CONF_AFTER:' "$P/$v-second.txt" | cut -c13-)"
    grep 'BACKUPMETHOD was' "$P/$v-second.txt" | sed 's/^/    /'
  done
} | tee -a "$LOG" > "$P/verdict.txt"
say "done"; echo 0 > "$P/rc"
