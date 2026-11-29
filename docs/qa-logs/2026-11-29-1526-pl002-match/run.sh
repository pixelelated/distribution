#!/bin/bash
# #1526 PL-002/PL-003 (and F-D6a-03, F-D6-02 by the same change): MATCH's selection, rule 3, the count
# and BIOS, on build 29 (ab3dc40407). Each case runs twice on one guest: the image's own
# cloud_content_restore (the control), then the edited one bind-mounted over it (a synthetic input:
# the edited script is not in this image; the final proof is on the rebuilt one). Previews only --
# nothing is applied, nothing deleted. Cloud: a dedicated folder vm-pl002/Content in the QA WebDAV.
set -u
P=/workspace/tmp/rocknix-session/vm-owed/pl-002-003-match-fix; LOG=$P/proof.log; GD=/storage/vm-pl002
REPO=/workspace/repos/rocknix.worktrees/m7-rc-round-20261125
IMG=/workspace/repos/rocknix.worktrees/m7-round-x64-20261125/target/pixelelated-GENERIC_X64.x86_64-0.0.1-dev+20261129T015640Z.gab3dc4040700-from-ROCKNIX.img.gz
export VM_PAIR_DIR=/workspace/tmp/rocknix-vm-pair VM_RES=640x480
CROOT=vm-pl002/Content
cd "$REPO" || { echo 2 > "$P/rc"; exit 2; }
: > "$LOG"; : > "$P/ssh.err"; rm -f "$P/rc" "$P/verdict.txt"
MASK='s/((token|key|pass[a-z]*|psk|user|secret)[a-z_]*"?[ \t]*[=:][ \t]*"?)[^ \t",}]+/\1***/Ig'
mask(){ sed -E "$MASK"; }
say(){ echo "=== $(date -u '+%H:%M:%S') $*" | tee -a "$LOG"; }
ssha(){ timeout 300 ./tools/vm-pair ssh a ". /etc/profile >/dev/null 2>&1; $*" 2>>"$P/ssh.err"; }
g(){ ssha "bash $GD/guest.sh $*"; }
field(){ printf '%s\n' "$1" | sed -n "s/^.*$2=\([^ ]*\).*$/\1/p" | tail -1; }
refuse(){ say "PREFLIGHT REFUSED (nothing started): $*"; echo 2 > "$P/rc"; exit 2; }
fail(){ say "FIXTURE FAILED: $*"; ./tools/vm-pair down >>"$LOG" 2>&1; echo 2 > "$P/rc"; exit 2; }
for pf in /tmp/rocknix-qemu.pid /tmp/rocknix-qemu-b.pid; do
  [ -f "$pf" ] && kill -0 "$(cat "$pf")" 2>/dev/null && refuse "a vm-pair guest is running ($pf)"
done
./tools/cloud-test-backend --backend webdav status >>"$LOG" 2>&1 || refuse "WebDAV backend not running"
DAVDATA=$(./tools/cloud-test-backend --backend webdav path) || refuse "no WebDAV data path"
[ -d "$DAVDATA" ] || refuse "WebDAV data path missing: $DAVDATA"
[ "$DAVDATA" = /home/max/.cache/rocknix-cloud-qa/data ] || refuse "unexpected WebDAV data path: $DAVDATA"
[ ! -e "$DAVDATA/vm-pl002" ] || refuse "the QA WebDAV already holds vm-pl002; this proof needs it fresh"
DAVSTANZA=$(./tools/cloud-test-backend --backend webdav rclone-conf) || refuse "no webdav stanza"
sv(){ printf '%s\n' "$1" | awk -F' = ' -v k="$2" '$1==k{print $2; exit}'; }
DAV_URL=$(sv "$DAVSTANZA" url); DAV_VENDOR=$(sv "$DAVSTANZA" vendor); DAV_USER=*** "$DAVSTANZA" user)
DAV_PASS=*** reveal "$(sv "$DAVSTANZA" pass)" 2>/dev/null)
[ -n "$DAV_URL" ] && [ -n "$DAV_PASS" ] || refuse "could not read the QA connection values"
# CREATE FOLDERS' shape: the two notes and nothing else
mkdir -p "$DAVDATA/$CROOT/ROMs" "$DAVDATA/$CROOT/BIOS"
printf 'setup note\n' > "$DAVDATA/$CROOT/ROMs/README.txt"; printf 'setup note\n' > "$DAVDATA/$CROOT/BIOS/README.txt"
say "cloud (setup's notes only): $(cd "$DAVDATA/$CROOT" && find . -type f | sort | tr '\n' ' ')"

say "boot guest a (build 29)"
./tools/vm-pair reimage a "$IMG" >>"$LOG" 2>&1 || fail "vm-pair reimage a"
for i in $(seq 1 40); do ssha 'echo ok' | grep -q '^ok$' && break; sleep 10; done
ID=$(ssha 'grep ^BUILD_ID= /etc/os-release | cut -d\" -f2'); say "BUILD_ID $ID"
[ "${ID:0:10}" = ab3dc40407 ] || fail "wrong build: '$ID'"
ssha "mkdir -p $GD && chmod 700 $GD" || fail "guest dir"
./tools/vm-pair scp a "$P/guest.sh" "$GD/guest.sh" 2>>"$LOG" || fail "scp guest.sh"
./tools/vm-pair scp a "$P/cloud_content_restore.new" /tmp/cloud_content_restore.new 2>>"$LOG" || fail "scp the edited script"
OUT=$(g supported "'gb gba nes'"); printf '%s\n' "$OUT" | tee -a "$LOG"
for s in gb gba nes; do [ "$(field "$OUT" "SUPPORTED_$s")" -ge 1 ] 2>/dev/null || fail "$s is not a system in this image's es_systems.cfg"; done
printf '%s\n' "pass=***" "url=$DAV_URL" "user=***" "vendor=$DAV_VENDOR" \
  | ./tools/vm-pair ssh a "umask 077; cat > $GD/conn.args" 2>>"$P/ssh.err" || fail "push webdav connection values"
OUT=$(g create qa-dav webdav $GD/conn.args | mask); printf '%s\n' "$OUT" >> "$LOG"
[ "$(field "$OUT" CREATE_RC)" = 0 ] || fail "connection not created"
OUT=$(g set-content "/$CROOT" | mask); printf '%s\n' "$OUT" >> "$LOG"
[ "$(field "$OUT" SET_CONTENT_RC)" = 0 ] || fail "content folder not set"

both(){ # <label> <verb and args>: the same call with the image's script, then the edited one
  local label=$1; shift
  g use-old | tee -a "$LOG"; g "$@" | mask | tee -a "$LOG" > "$P/$label-old.txt"
  g use-new | tee -a "$LOG"; g "$@" | mask | tee -a "$LOG" > "$P/$label-new.txt"
}
plan(){ sed -n '/^--- plan/,/^--- log/p' "$1" | grep '|' | tr '\n' ' '; }

say "case 1: --set-systems naming themes"
both c1 set-systems "'gb themes'"
say "case 3 (rule 3): the cloud holds only the setup's notes; a selection of gb with 5 local files"
g fill gb 5 | tee -a "$LOG"; g write-selection gb | tee -a "$LOG"
both c3 preview
say "the cloud gains real content: ROMs/nes/fixture.nes"
mkdir -p "$DAVDATA/$CROOT/ROMs/nes"; printf 'pl-002 cloud fixture, not a ROM\n' > "$DAVDATA/$CROOT/ROMs/nes/fixture.nes"
say "case 2: a stored selection naming nes, themes and bezels; local themes (4 files) and bezels (3)"
g fill themes 4 | tee -a "$LOG"; g fill bezels 3 | tee -a "$LOG"; g write-selection "'nes themes bezels'" | tee -a "$LOG"
both c2 preview
say "case 4: gba with 1,234 local files, absent from the cloud"
g fill gba 1234 | tee -a "$LOG"; g write-selection gba | tee -a "$LOG"
both c4 preview
say "case 5: bios selected with 3 local files; the cloud's BIOS holds only the setup's note"
g fill bios 3 | tee -a "$LOG"; g write-selection bios | tee -a "$LOG"
both c5 preview
g use-old >/dev/null
./tools/vm-pair down >>"$LOG" 2>&1

{ echo "PL-002/PL-003 on build 29 (BUILD_ID $ID); the edited script $(cut -c1-16 "$P/new.sha256")"
  echo "case 1 --set-systems 'gb themes': old rc=$(field "$(cat "$P/c1-old.txt")" SET_SYSTEMS_RC) selection=[$(field "$(cat "$P/c1-old.txt")" SELECTION_FILE)...]; new rc=$(field "$(cat "$P/c1-new.txt")" SET_SYSTEMS_RC)"
  echo "case 3 rule 3, notes only: old rc=$(field "$(cat "$P/c3-old.txt")" PREVIEW_RC) plan=[$(plan "$P/c3-old.txt")]; new rc=$(field "$(cat "$P/c3-new.txt")" PREVIEW_RC) plan=[$(plan "$P/c3-new.txt")]"
  echo "case 2 nes+themes+bezels: old plan=[$(plan "$P/c2-old.txt")]; new plan=[$(plan "$P/c2-new.txt")]"
  echo "case 4 gba 1234 files: old plan=[$(plan "$P/c4-old.txt")]; new plan=[$(plan "$P/c4-new.txt")]"
  echo "case 5 bios, cloud notes only: old plan=[$(plan "$P/c5-old.txt")]; new plan=[$(plan "$P/c5-new.txt")]"
} | tee -a "$LOG" > "$P/verdict.txt"
[ "$DAVDATA" = /home/max/.cache/rocknix-cloud-qa/data ] && rm -rf /home/max/.cache/rocknix-cloud-qa/data/vm-pl002
say "done"; echo 0 > "$P/rc"
