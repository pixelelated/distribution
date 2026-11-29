#!/bin/bash
# #1526 PL-014: the settings phase sends only this OS's dated *_SETTINGS.tar.gz, never an upstream
# ROCKNIX_BACKUP.zip beside it. Build 29, one guest, the QA WebDAV at the default folder (/pixelelated).
# The image's cloud_backup first (the control), then the edited one bind-mounted over it (a synthetic
# input; the final proof is the rebuilt image). The legacy zip is built on the guest with a marker line
# assembled at run time.
set -u
P=/workspace/tmp/rocknix-session/vm-owed/pl-014-settings-upload; LOG=$P/proof.log; GD=/storage/vm-pl014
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
fail(){ say "FIXTURE FAILED: $*"; ./tools/vm-pair down >>"$LOG" 2>&1; echo 2 > "$P/rc"; exit 2; }
for pf in /tmp/rocknix-qemu.pid /tmp/rocknix-qemu-b.pid; do
  [ -f "$pf" ] && kill -0 "$(cat "$pf")" 2>/dev/null && refuse "a guest is running ($pf)"
done
[ "$(./tools/cloud-test-backend --backend webdav path)" = "$DAVDATA" ] || refuse "unexpected WebDAV data path"
./tools/cloud-test-backend --backend webdav status >>"$LOG" 2>&1 || refuse "WebDAV backend not running"
rm -rf /home/max/.cache/rocknix-cloud-qa/data/pixelelated
DAVSTANZA=$(./tools/cloud-test-backend --backend webdav rclone-conf) || refuse "no webdav stanza"
sv(){ printf '%s\n' "$1" | awk -F' = ' -v k="$2" '$1==k{print $2; exit}'; }
DAV_URL=$(sv "$DAVSTANZA" url); DAV_VENDOR=$(sv "$DAVSTANZA" vendor); DAV_USER=$(sv "$DAVSTANZA" user)
DAV_PASS=$(rclone reveal "$(sv "$DAVSTANZA" pass)" 2>/dev/null)
[ -n "$DAV_URL" ] && [ -n "$DAV_PASS" ] || refuse "could not read the QA connection values"

./tools/vm-pair reimage a "$IMG" >>"$LOG" 2>&1 || fail "vm-pair reimage a"
for i in $(seq 1 40); do ssha 'echo ok' | grep -q '^ok$' && break; sleep 10; done
ID=$(ssha 'grep ^BUILD_ID= /etc/os-release | cut -d\" -f2'); say "BUILD_ID $ID"
[ "${ID:0:10}" = ab3dc40407 ] || fail "wrong build: '$ID'"
ssha "mkdir -p $GD && chmod 700 $GD" || fail "guest dir"
./tools/vm-pair scp a "$P/guest.sh" "$GD/guest.sh" 2>>"$LOG" || fail "scp guest.sh"
./tools/vm-pair scp a "$P/cloud_backup.new" /tmp/cloud_backup.new 2>>"$LOG" || fail "scp the edited script"
printf '%s\n' "pass=$DAV_PASS" "url=$DAV_URL" "user=$DAV_USER" "vendor=$DAV_VENDOR" \
  | ./tools/vm-pair ssh a "umask 077; cat > $GD/conn.args" 2>>"$P/ssh.err" || fail "push webdav connection values"
OUT=$(g create qa-dav webdav $GD/conn.args | mask); printf '%s\n' "$OUT" >> "$LOG"
[ "$(field "$OUT" CREATE_RC)" = 0 ] || fail "connection not created"
CTX=$(g context | mask); CID=$(printf '%s\n' "$CTX" | grep '^{' | jq -r '.config_id' 2>/dev/null)
[ "${#CID}" = 64 ] || fail "no config_id"
OUT=$(g seed saves,settings "$CID" | mask); printf '%s\n' "$OUT" | tee -a "$LOG"
say "the cloud after CREATE FOLDERS: $(cd $DAVDATA && find pixelelated -maxdepth 2 | sort | tr '\n' ' ')"

cloudlist(){ ( cd $DAVDATA && find pixelelated/Backups -type f 2>/dev/null | sort ); }
clearcloud(){ find /home/max/.cache/rocknix-cloud-qa/data/pixelelated/Backups -type f -delete 2>/dev/null; true; }
markers(){ # the AUDIT-MARKER lines inside every zip the cloud holds
  local f n=0; while IFS= read -r f; do
    case "$f" in *.zip) n=$(( n + $(unzip -p "$DAVDATA/$f" 2>/dev/null | grep -c 'AUDIT-MARKER') )) ;; esac
  done < <(cloudlist); echo $n; }
case1(){ # <old|new>: the upstream zip alone at the root, as an upgraded device holds it before its first settings backup
  clearcloud; g clear-root | tee -a "$LOG"; g legacy-zip | mask >> "$LOG"
  g system-only | mask | tee -a "$LOG" > "$P/alone-$1.txt"; cloudlist > "$P/cloud-alone-$1.txt"
  echo "$(markers)" > "$P/markers-alone-$1.txt"
  say "$1, the upstream zip alone: $(field "$(cat "$P/alone-$1.txt")" SYSTEM_ONLY_RC) rc; cloud: $(sed 's|.*/||' "$P/cloud-alone-$1.txt" | tr '\n' ' '); marker lines $(cat "$P/markers-alone-$1.txt")"; }
case2(){ # <old|new>: a fresh backuptool archive with the upstream zip beside it
  clearcloud; g clear-root | tee -a "$LOG"; g backup | mask >> "$LOG"; g legacy-zip | mask >> "$LOG"
  g system-only | mask | tee -a "$LOG" > "$P/beside-$1.txt"; cloudlist > "$P/cloud-beside-$1.txt"
  echo "$(markers)" > "$P/markers-beside-$1.txt"
  say "$1, a fresh archive beside it: $(field "$(cat "$P/beside-$1.txt")" SYSTEM_ONLY_RC) rc; cloud: $(sed 's|.*/||' "$P/cloud-beside-$1.txt" | tr '\n' ' '); marker lines $(cat "$P/markers-beside-$1.txt")"; }
say "control: the image's cloud_backup"
g use-old | tee -a "$LOG"; case1 old; case2 old
say "the edited cloud_backup"
g use-new | tee -a "$LOG"; case1 new; case2 new
g use-old >/dev/null
./tools/vm-pair down >>"$LOG" 2>&1
{ echo "PL-014 on build 29 (BUILD_ID $ID); the edited cloud_backup $(cut -c1-16 "$P/new.sha256")"
  for v in old new; do for c in alone beside; do
    echo "$v / $c: rc $(field "$(cat "$P/$c-$v.txt")" SYSTEM_ONLY_RC); $(grep '^SUMMARY:' "$P/$c-$v.txt" | tail -1)"
    echo "  in the cloud: $(sed 's|.*/||' "$P/cloud-$c-$v.txt" | tr '\n' ' ')"
    echo "  upstream zips in the cloud: $(grep -c 'ROCKNIX_BACKUP' "$P/cloud-$c-$v.txt"); marker lines: $(cat "$P/markers-$c-$v.txt")"
    grep '^LOG:' "$P/$c-$v.txt" | sed 's/^/  /'
  done; done
} | tee -a "$LOG" > "$P/verdict.txt"
rm -rf /home/max/.cache/rocknix-cloud-qa/data/pixelelated
say "done"; echo 0 > "$P/rc"
