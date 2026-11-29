#!/bin/bash
# #1526 PL-018 on build 29: the Steam installer's plan, verify and link steps on a fresh guest, in the
# old order and the new (see guest.sh). No download, no FEX, no Steam: the steps that refused.
set -u
P=/workspace/tmp/rocknix-session/vm-owed/pl-018-steam-root; LOG=$P/proof.log
REPO=/workspace/repos/rocknix.worktrees/m7-rc-round-20261125
IMG=/workspace/repos/rocknix.worktrees/m7-round-x64-20261125/target/pixelelated-GENERIC_X64.x86_64-0.0.1-dev+20261129T015640Z.gab3dc4040700-from-ROCKNIX.img.gz
export VM_PAIR_DIR=/workspace/tmp/rocknix-vm-pair VM_RES=640x480
cd "$REPO" || { echo 2 > "$P/rc"; exit 2; }
: > "$LOG"; : > "$P/ssh.err"; rm -f "$P/rc" "$P/verdict.txt"
say(){ echo "=== $(date -u '+%H:%M:%S') $*" | tee -a "$LOG"; }
ssha(){ timeout 120 ./tools/vm-pair ssh a ". /etc/profile >/dev/null 2>&1; $*" 2>>"$P/ssh.err"; }
fail(){ say "FIXTURE FAILED: $*"; ./tools/vm-pair down >>"$LOG" 2>&1; echo 2 > "$P/rc"; exit 2; }
for pf in /tmp/rocknix-qemu.pid /tmp/rocknix-qemu-b.pid; do
  [ -f "$pf" ] && kill -0 "$(cat "$pf")" 2>/dev/null && { say "a guest is running ($pf)"; echo 2 > "$P/rc"; exit 2; }
done
./tools/vm-pair reimage a "$IMG" >>"$LOG" 2>&1 || fail "vm-pair reimage a"
for i in $(seq 1 40); do ssha 'echo ok' | grep -q '^ok$' && break; sleep 10; done
ID=$(ssha 'grep ^BUILD_ID= /etc/os-release | cut -d\" -f2'); say "BUILD_ID $ID"
[ "${ID:0:10}" = ab3dc40407 ] || fail "wrong build: '$ID'"
for i in $(seq 1 30); do ssha 'pgrep -x emulationstatio[n] >/dev/null && echo up' | grep -q up && break; sleep 3; done; sleep 10
ssha 'rm -rf /tmp/pl018 && mkdir -m 700 /tmp/pl018' || fail "guest dir"
./tools/vm-pair scp a "$P/guest.sh" /tmp/pl018/guest.sh 2>>"$LOG" || fail "scp guest.sh"
./tools/vm-pair scp a "$P/install-steam.sh" /tmp/pl018/install-steam.sh 2>>"$LOG" || fail "scp the installer"
ssha 'bash /tmp/pl018/guest.sh' > "$P/guest.out" 2>&1; echo "GUEST_RC=$?" >> "$P/guest.out"
cat "$P/guest.out" >> "$LOG"
./tools/vm-pair down >>"$LOG" 2>&1
{ echo "PL-018 on build 29 (BUILD_ID $ID); the installer's steam_root_layout, $(sha256sum "$P/install-steam.sh" | cut -c1-16)"
  grep -E '^(FRESH|STATE_|ORDER_)' "$P/guest.out" | sed 's/^/  /'
} | tee -a "$LOG" > "$P/verdict.txt"
say "done"; echo 0 > "$P/rc"
