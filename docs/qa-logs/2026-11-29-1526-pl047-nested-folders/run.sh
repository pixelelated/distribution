#!/bin/bash
# #1526 PL-047 on build 29 with the QA WebDAV: the image's cloud_setup, then the edited one bind-mounted (a synthetic
# input). Starting from saves /pixelelated/Saves and settings /pixelelated/Backups each time:
#   1 settings -> /pixelelated/Saves/Backups (inside saves)   2 saves -> /pixelelated/Backups/Saves (inside settings)
#   3 settings -> /pixelelated/Saves (the same folder)        4 settings -> /pixelelated/Archive (a sibling, accepted)
set -u
P=/workspace/tmp/rocknix-session/vm-owed/pl-047-nested; LOG=$P/proof.log; GD=/storage/vm-owed-pl047
REPO=/workspace/repos/rocknix.worktrees/m7-rc-round-20261125
IMG=/workspace/repos/rocknix.worktrees/m7-round-x64-20261125/target/pixelelated-GENERIC_X64.x86_64-0.0.1-dev+20261129T015640Z.gab3dc4040700-from-ROCKNIX.img.gz
export VM_PAIR_DIR=/workspace/tmp/rocknix-vm-pair VM_RES=640x480
DAVDATA=/home/max/.cache/rocknix-cloud-qa/data
cd "$REPO" || { echo 2 > "$P/rc"; exit 2; }
: > "$LOG"; : > "$P/ssh.err"; rm -f "$P/rc" "$P/verdict.txt"
MASK='s/((token|key|pass[a-z]*|psk|user|secret)[a-z_]*"?[ \t]*[=:][ \t]*"?)[^ \t",}]+/\1***/Ig'
mask(){ sed -E "$MASK"; }
say(){ echo "=== $(date -u '+%H:%M:%S') $*" | tee -a "$LOG"; }
ssha(){ timeout 200 ./tools/vm-pair ssh a ". /etc/profile >/dev/null 2>&1; $*" 2>>"$P/ssh.err"; }
g(){ ssha "bash $GD/guest.sh $*"; }
field(){ printf '%s\n' "$1" | sed -n "s/^.*$2=\([^ ]*\).*$/\1/p" | tail -1; }
refuse(){ say "PREFLIGHT REFUSED: $*"; echo 2 > "$P/rc"; exit 2; }
fail(){ say "FIXTURE FAILED: $*"; ./tools/vm-pair down >>"$LOG" 2>&1; echo 2 > "$P/rc"; exit 2; }
for pf in /tmp/rocknix-qemu.pid /tmp/rocknix-qemu-b.pid; do
  [ -f "$pf" ] && kill -0 "$(cat "$pf")" 2>/dev/null && refuse "a guest is running ($pf)"
done
./tools/cloud-test-backend --backend webdav status >>"$LOG" 2>&1 || refuse "WebDAV backend not running"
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
./tools/vm-pair scp a "$P/cloud_setup.new" /tmp/cloud_setup.new 2>>"$LOG" || fail "scp cloud_setup.new"
printf '%s\n' "pass=$DAV_PASS" "url=$DAV_URL" "user=$DAV_USER" "vendor=$DAV_VENDOR" \
  | ./tools/vm-pair ssh a "umask 077; cat > $GD/conn.args" 2>>"$P/ssh.err" || fail "push webdav connection values"
OUT=$(g create qa-dav webdav $GD/conn.args | mask); printf '%s\n' "$OUT" >> "$LOG"
[ "$(field "$OUT" CREATE_RC)" = 0 ] || fail "connection not created"
reset(){ g use old cloud_setup >/dev/null; g setsaves /pixelelated/Saves >/dev/null; g setsettings /pixelelated/Backups >/dev/null; g use "$1" cloud_setup >/dev/null; }
for v in old new; do
  reset $v; g setsettings /pixelelated/Saves/Backups | tee -a "$LOG" > "$P/$v-1.txt"
  reset $v; g setsaves /pixelelated/Backups/Saves | tee -a "$LOG" > "$P/$v-2.txt"
  reset $v; g setsettings /pixelelated/Saves | tee -a "$LOG" > "$P/$v-3.txt"
  reset $v; g setsettings /pixelelated/Archive | tee -a "$LOG" > "$P/$v-4.txt"
done
g use old cloud_setup >/dev/null
./tools/vm-pair down >>"$LOG" 2>&1
rm -rf /home/max/.cache/rocknix-cloud-qa/data/pixelelated
{ echo "PL-047 on build 29 (BUILD_ID $ID); edited cloud_setup $(cat "$P/new.sha256")"
  for v in old new; do for n in 1 2 3 4; do
    f="$P/$v-$n.txt"; rc=$(field "$(cat "$f")" SETSETTINGS_RC); [ -n "$rc" ] || rc=$(field "$(cat "$f")" SETSAVES_RC)
    echo "$v case $n: rc $rc; $(grep '^SETTER:' "$f" | cut -c9- | tr '\n' ' ')| $(grep '^CONF:' "$f" | cut -c7- | tr '\n' ' ')"
  done; done
} | tee -a "$LOG" > "$P/verdict.txt"
say "done"; echo 0 > "$P/rc"
