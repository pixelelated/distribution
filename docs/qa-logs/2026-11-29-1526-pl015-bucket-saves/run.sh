#!/bin/bash
# #1526 PL-015: a one-part saves folder on a bucket remote. MinIO (tools/cloud-test-backend s3), build 29,
# one guest. A bucket qa-pl015 made here with gb/PL015.srm in it; SAVES_REMOTE=qa-pl015 set by the image's
# own setter (which accepts it). The startup restore, the image's cloud_restore then the edited one
# (bind-mounted: a synthetic input). Then the edited cloud_setup on qa-pl015 (refused) and qa-pl015/Saves
# (accepted). The bucket is removed at the end by its literal name.
set -u
P=/workspace/tmp/rocknix-session/vm-owed/pl-015-bucket-saves; LOG=$P/proof.log; GD=/storage/vm-owed-pl015
REPO=/workspace/repos/rocknix.worktrees/m7-rc-round-20261125
IMG=/workspace/repos/rocknix.worktrees/m7-round-x64-20261125/target/pixelelated-GENERIC_X64.x86_64-0.0.1-dev+20261129T015640Z.gab3dc4040700-from-ROCKNIX.img.gz
export VM_PAIR_DIR=/workspace/tmp/rocknix-vm-pair VM_RES=640x480
cd "$REPO" || { echo 2 > "$P/rc"; exit 2; }
: > "$LOG"; : > "$P/ssh.err"; rm -f "$P/rc" "$P/verdict.txt"
MASK='s/((token|key|pass[a-z]*|psk|user|secret)[a-z_]*"?[ \t]*[=:][ \t]*"?)[^ \t",}]+/\1***/Ig'
mask(){ sed -E "$MASK"; }
say(){ echo "=== $(date -u '+%H:%M:%S') $*" | tee -a "$LOG"; }
ssha(){ timeout 200 ./tools/vm-pair ssh a ". /etc/profile >/dev/null 2>&1; $*" 2>>"$P/ssh.err"; }
g(){ ssha "bash $GD/guest.sh $*"; }
field(){ printf '%s\n' "$1" | sed -n "s/^.*$2=\([^ ]*\).*$/\1/p" | tail -1; }
refuse(){ say "PREFLIGHT REFUSED: $*"; echo 2 > "$P/rc"; exit 2; }
STATE="${CLOUD_QA_STATE:-${XDG_CACHE_HOME:-$HOME/.cache}/rocknix-cloud-qa}"; S3CONF="$STATE/s3-host.conf"
host_s3(){ rclone --config "$S3CONF" "$@"; }
has_bucket(){ host_s3 lsd qa-host: 2>/dev/null | awk '{print $NF}' | grep -qx qa-pl015; }
cleanup_bucket(){ host_s3 purge qa-host:qa-pl015 >>"$LOG" 2>&1; has_bucket && say "WARNING: bucket qa-pl015 survived its removal" || say "bucket qa-pl015 removed"; }
fail(){ say "FIXTURE FAILED: $*"; ./tools/vm-pair down >>"$LOG" 2>&1; cleanup_bucket; echo 2 > "$P/rc"; exit 2; }
for pf in /tmp/rocknix-qemu.pid /tmp/rocknix-qemu-b.pid; do
  [ -f "$pf" ] && kill -0 "$(cat "$pf")" 2>/dev/null && refuse "a guest is running ($pf)"
done
./tools/cloud-test-backend --backend s3 status >>"$LOG" 2>&1 || refuse "MinIO backend not running"
./tools/cloud-test-backend --backend s3 ls >/dev/null 2>&1
[ -f "$S3CONF" ] || refuse "no $S3CONF"
has_bucket && refuse "a bucket qa-pl015 already exists; not ours to remove"
S3STANZA=$(./tools/cloud-test-backend --backend s3 rclone-conf) || refuse "no s3 stanza"
sv(){ printf '%s\n' "$1" | awk -F' = ' -v k="$2" '$1==k{print $2; exit}'; }
S3_AK=$(sv "$S3STANZA" access_key_id); S3_SK=$(sv "$S3STANZA" secret_access_key); S3_EP=$(sv "$S3STANZA" endpoint); S3_PROV=$(sv "$S3STANZA" provider)
[ -n "$S3_AK" ] && [ -n "$S3_SK" ] && [ -n "$S3_EP" ] || refuse "could not read the QA connection values"
host_s3 mkdir qa-host:qa-pl015 >>"$LOG" 2>&1 || refuse "could not make bucket qa-pl015"
printf 'PL015-cloud-%s' "$(date -u +%s)" > "$P/PL015.srm" || fail "fixture save"
host_s3 copyto "$P/PL015.srm" qa-host:qa-pl015/gb/PL015.srm >>"$LOG" 2>&1 || fail "put the cloud's save"
say "the cloud: $(host_s3 lsf -R qa-host:qa-pl015 2>/dev/null | tr '\n' ' ')"

./tools/vm-pair reimage a "$IMG" >>"$LOG" 2>&1 || fail "vm-pair reimage a"
for i in $(seq 1 40); do ssha 'echo ok' | grep -q '^ok$' && break; sleep 10; done
ID=$(ssha 'grep ^BUILD_ID= /etc/os-release | cut -d\" -f2'); say "BUILD_ID $ID"
[ "${ID:0:10}" = ab3dc40407 ] || fail "wrong build: '$ID'"
for i in $(seq 1 30); do ssha 'pgrep -x emulationstatio[n] >/dev/null && echo up' | grep -q up && break; sleep 3; done
ssha "mkdir -p $GD && chmod 700 $GD" || fail "guest dir"
./tools/vm-pair scp a "$P/guest.sh" "$GD/guest.sh" 2>>"$LOG" || fail "scp guest.sh"
./tools/vm-pair scp a "$P/cloud_restore.new" /tmp/cloud_restore.new 2>>"$LOG" || fail "scp cloud_restore.new"
./tools/vm-pair scp a "$P/cloud_setup.new" /tmp/cloud_setup.new 2>>"$LOG" || fail "scp cloud_setup.new"
g info | mask | tee -a "$LOG" > "$P/guest-info.txt"
grep -q 'SYNC_STARTUP=1\|SYNC_GAMEEXIT=1' "$P/guest-info.txt" && fail "automatic save sync is on"
{ printf 'provider=%s\n' "$S3_PROV"; printf '%s\n' "access_key_id=$S3_AK" "endpoint=$S3_EP" "secret_access_key=$S3_SK" | sort; } \
  | ./tools/vm-pair ssh a "umask 077; cat > $GD/conn.args" 2>>"$P/ssh.err" || fail "push s3 connection values"
OUT=$(g create qa-s3 s3 $GD/conn.args | mask); printf '%s\n' "$OUT" >> "$LOG"
[ "$(field "$OUT" CREATE_RC)" = 0 ] || fail "connection not created"
say "the image's setter: SAVES_REMOTE=qa-pl015"
OUT=$(g setsaves qa-pl015 | mask); printf '%s\n' "$OUT" | tee -a "$LOG" > "$P/setter-old-qa-pl015.txt"
grep -q '^CONF: SAVES_REMOTE="qa-pl015"' "$P/setter-old-qa-pl015.txt" || fail "the image's setter did not store qa-pl015"
say "control: the image's cloud_restore, the startup restore"
g use old cloud_restore | tee -a "$LOG"
g restore | mask | tee -a "$LOG" > "$P/restore-old.txt"
say "the edited cloud_restore, the same restore"
g use new cloud_restore | tee -a "$LOG"
g restore | mask | tee -a "$LOG" > "$P/restore-new.txt"
g use old cloud_restore >/dev/null
say "the edited setter: qa-pl015, then qa-pl015/Saves"
g use new cloud_setup | tee -a "$LOG"
g setsaves qa-pl015 | mask | tee -a "$LOG" > "$P/setter-new-qa-pl015.txt"
g setsaves qa-pl015/Saves | mask | tee -a "$LOG" > "$P/setter-new-qa-pl015-Saves.txt"
g use old cloud_setup >/dev/null
./tools/vm-pair down >>"$LOG" 2>&1
cleanup_bucket
want="$(cat "$P/PL015.srm")"
{ echo "PL-015 on build 29 (BUILD_ID $ID); edited $(tr '\n' ' ' < "$P/new.sha256")"
  echo "the image's setter accepted qa-pl015: $(grep '^CONF:' "$P/setter-old-qa-pl015.txt")"
  for v in old new; do
    echo "$v cloud_restore: rc $(field "$(cat "$P/restore-$v.txt")" RESTORE_RC); $(grep '^SAVE=' "$P/restore-$v.txt" | sed "s/$want/the cloud's bytes/")"
    grep '^OUT:' "$P/restore-$v.txt" | sed 's/^/  /'
  done
  echo "edited setter, qa-pl015: rc $(field "$(cat "$P/setter-new-qa-pl015.txt")" SETSAVES_RC)"; grep -E '^(SETTER|CONF):' "$P/setter-new-qa-pl015.txt" | sed 's/^/  /'
  echo "edited setter, qa-pl015/Saves: rc $(field "$(cat "$P/setter-new-qa-pl015-Saves.txt")" SETSAVES_RC)"; grep -E '^(SETTER|CONF):' "$P/setter-new-qa-pl015-Saves.txt" | sed 's/^/  /'
} | tee -a "$LOG" > "$P/verdict.txt"
say "done"; echo 0 > "$P/rc"
