#!/bin/bash
# #1526 PL-040, PL-041, PL-043 on build 29 with the QA WebDAV, a content folder of its own (vm-pl040/Content).
# Cloud: ROMs/gb/pl040.gb, ROMs/gba/pl040.gba, BIOS/pl043.bin, BIOS/oops.srm, BIOS/save/x.srm. Device: gb/pl040.gb,
# bios/pl043.bin, no gba folder; systems selected: gb gba. Each step with the image's cloud_content_restore, then
# the edited one bind-mounted (a synthetic input):
#   PL-043 scan: the bios line's files-in-cloud-not-here (the two saves the transfer never brings);
#   PL-040 match preview + apply: what it says of gba;
#   PL-041 --selected restore with the content root unlistable (mode 111) and BIOS unreadable (000).
set -u
P=/workspace/tmp/rocknix-session/vm-owed/pl-040-041-043-content; LOG=$P/proof.log; GD=/storage/vm-owed-pl040
REPO=/workspace/repos/rocknix.worktrees/m7-rc-round-20261125
IMG=/workspace/repos/rocknix.worktrees/m7-round-x64-20261125/target/pixelelated-GENERIC_X64.x86_64-0.0.1-dev+20261129T015640Z.gab3dc4040700-from-ROCKNIX.img.gz
export VM_PAIR_DIR=/workspace/tmp/rocknix-vm-pair VM_RES=640x480
DAVDATA=/home/max/.cache/rocknix-cloud-qa/data; C=$DAVDATA/vm-pl040/Content
cd "$REPO" || { echo 2 > "$P/rc"; exit 2; }
: > "$LOG"; : > "$P/ssh.err"; rm -f "$P/rc" "$P/verdict.txt"
MASK='s/((token|key|pass[a-z]*|psk|user|secret)[a-z_]*"?[ \t]*[=:][ \t]*"?)[^ \t",}]+/\1***/Ig'
mask(){ sed -E "$MASK"; }
say(){ echo "=== $(date -u '+%H:%M:%S') $*" | tee -a "$LOG"; }
ssha(){ timeout 400 ./tools/vm-pair ssh a ". /etc/profile >/dev/null 2>&1; $*" 2>>"$P/ssh.err"; }
g(){ ssha "bash $GD/guest.sh $*"; }
field(){ printf '%s\n' "$1" | sed -n "s/^.*$2=\([^ ]*\).*$/\1/p" | tail -1; }
perms_back(){ [ -d "$C" ] && chmod 755 "$C" 2>/dev/null; [ -d "$C/BIOS" ] && chmod 755 "$C/BIOS" 2>/dev/null; true; }
cleanup(){ perms_back; rm -rf /home/max/.cache/rocknix-cloud-qa/data/vm-pl040; }
refuse(){ say "PREFLIGHT REFUSED: $*"; echo 2 > "$P/rc"; exit 2; }
fail(){ say "FIXTURE FAILED: $*"; ./tools/vm-pair down >>"$LOG" 2>&1; cleanup; echo 2 > "$P/rc"; exit 2; }
for pf in /tmp/rocknix-qemu.pid /tmp/rocknix-qemu-b.pid; do
  [ -f "$pf" ] && kill -0 "$(cat "$pf")" 2>/dev/null && refuse "a guest is running ($pf)"
done
[ "$(./tools/cloud-test-backend --backend webdav path)" = "$DAVDATA" ] || refuse "unexpected WebDAV data path"
./tools/cloud-test-backend --backend webdav status >>"$LOG" 2>&1 || refuse "WebDAV backend not running"
[ -e "$DAVDATA/vm-pl040" ] && refuse "vm-pl040 already exists in the QA WebDAV"
DAVSTANZA=$(./tools/cloud-test-backend --backend webdav rclone-conf) || refuse "no webdav stanza"
sv(){ printf '%s\n' "$1" | awk -F' = ' -v k="$2" '$1==k{print $2; exit}'; }
DAV_URL=$(sv "$DAVSTANZA" url); DAV_VENDOR=$(sv "$DAVSTANZA" vendor); DAV_USER=$(sv "$DAVSTANZA" user)
DAV_PASS=$(rclone reveal "$(sv "$DAVSTANZA" pass)" 2>/dev/null)
[ -n "$DAV_URL" ] && [ -n "$DAV_PASS" ] || refuse "could not read the QA connection values"
mkdir -p "$C/ROMs/gb" "$C/ROMs/gba" "$C/BIOS/save" || refuse "fixture dirs"
printf 'pl040 game\n' > "$C/ROMs/gb/pl040.gb"; printf 'pl040 gba\n' > "$C/ROMs/gba/pl040.gba"
printf 'pl043 bios\n' > "$C/BIOS/pl043.bin"; printf 'pl043 save\n' > "$C/BIOS/oops.srm"; printf 'pl043 save2\n' > "$C/BIOS/save/x.srm"
./tools/vm-pair reimage a "$IMG" >>"$LOG" 2>&1 || fail "vm-pair reimage a"
for i in $(seq 1 40); do ssha 'echo ok' | grep -q '^ok$' && break; sleep 10; done
ID=$(ssha 'grep ^BUILD_ID= /etc/os-release | cut -d\" -f2'); say "BUILD_ID $ID"
[ "${ID:0:10}" = ab3dc40407 ] || fail "wrong build: '$ID'"
for i in $(seq 1 30); do ssha 'pgrep -x emulationstatio[n] >/dev/null && echo up' | grep -q up && break; sleep 3; done
ssha "mkdir -p $GD && chmod 700 $GD" || fail "guest dir"
./tools/vm-pair scp a "$P/guest.sh" "$GD/guest.sh" 2>>"$LOG" || fail "scp guest.sh"
./tools/vm-pair scp a "$P/cloud_content_restore.new" /tmp/cloud_content_restore.new 2>>"$LOG" || fail "scp the edited script"
printf '%s\n' "pass=$DAV_PASS" "url=$DAV_URL" "user=$DAV_USER" "vendor=$DAV_VENDOR" \
  | ./tools/vm-pair ssh a "umask 077; cat > $GD/conn.args" 2>>"$P/ssh.err" || fail "push webdav connection values"
OUT=$(g create qa-dav webdav $GD/conn.args | mask); printf '%s\n' "$OUT" >> "$LOG"
[ "$(field "$OUT" CREATE_RC)" = 0 ] || fail "connection not created"
OUT=$(g set-content "/vm-pl040/Content" | mask); printf '%s\n' "$OUT" >> "$LOG"
[ "$(field "$OUT" SET_CONTENT_RC)" = 0 ] || fail "content folder not set"
g local | tee -a "$LOG"
for v in old new; do
  g use-$v | tee -a "$LOG"
  g set-systems "'gb gba'" | tee -a "$LOG" > "$P/sel-$v.txt"
  g scan | mask | tee -a "$LOG" > "$P/scan-$v.txt"
  g preview | mask >> "$LOG"
  g apply | mask | tee -a "$LOG" > "$P/apply-$v.txt"
  chmod 111 "$C" && chmod 000 "$C/BIOS" || fail "could not make the root unlistable"
  g selected | mask | tee -a "$LOG" > "$P/selected-$v.txt"
  perms_back
done
g use-old >/dev/null
./tools/vm-pair down >>"$LOG" 2>&1
cleanup
{ echo "PL-040/041/043 on build 29 (BUILD_ID $ID); edited cloud_content_restore $(cat "$P/new.sha256")"
  for v in old new; do
    echo "$v:"
    echo "  PL-043 scan, bios line: $(grep '^SCAN: bios|' "$P/scan-$v.txt" | cut -c7-)  (field 5 = cloud files not on this device)"
    echo "  PL-040 apply, gba: $(grep 'APPLY: .*gba' "$P/apply-$v.txt" | cut -c8-)"
    echo "  PL-041 --selected with the root unlistable: rc $(field "$(cat "$P/selected-$v.txt")" SELECTED_RC); $(grep '^SELECTED:' "$P/selected-$v.txt" | cut -c11- | tr '\n' ' ')"
  done
} | tee -a "$LOG" > "$P/verdict.txt"
say "done"; echo 0 > "$P/rc"
