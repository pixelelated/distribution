#!/bin/bash
# #1526 PL-006: tools/raofflineproxy-lifecycle-test with its new PL-006 case, on build 29.
# Control: the image's lifecycle modules (the PL-006 check must FAIL, the rest PASS).
# Fixed: after a reboot, the edited lifecycle_observe and lifecycle_owner compiled on the
# guest and bind-mounted over the image's (a synthetic input), and every check must PASS.
set -u
P=/workspace/tmp/rocknix-session/vm-owed/pl-006-lifecycle-test; LOG=$P/proof.log; GD=/storage/vm-owed-pl006t
IMG=/workspace/repos/rocknix.worktrees/m7-round-x64-20261125/target/pixelelated-GENERIC_X64.x86_64-0.0.1-dev+20261129T015640Z.gab3dc4040700-from-ROCKNIX.img.gz
export VM_PAIR_DIR=/workspace/tmp/rocknix-vm-pair VM_RES=640x480
SER=/tmp/rocknix-qemu-serial.sock
cd /workspace/repos/rocknix || { echo 2 > "$P/rc"; exit 2; }
: > "$LOG"; : > "$P/ssh.err"; rm -f "$P/rc" "$P/verdict.txt"
say(){ echo "=== $(date -u '+%H:%M:%S') $*" | tee -a "$LOG"; }
ssha(){ timeout 120 ./tools/vm-pair ssh a ". /etc/profile >/dev/null 2>&1; $*" 2>>"$P/ssh.err"; }
ssht(){ timeout 20 ./tools/vm-pair ssh a "$*" 2>>"$P/ssh.err"; }
fail(){ say "FIXTURE FAILED: $*"; ./tools/vm-pair down >>"$LOG" 2>&1; echo 2 > "$P/rc"; exit 2; }
field(){ printf '%s\n' "$1" | sed -n "s/^.*$2=\([^ ]*\).*$/\1/p" | tail -1; }
for pf in /tmp/rocknix-qemu.pid /tmp/rocknix-qemu-b.pid; do
  [ -f "$pf" ] && kill -0 "$(cat "$pf")" 2>/dev/null && { say "a guest is running ($pf)"; echo 2 > "$P/rc"; exit 2; }
done
wait_up(){ for i in $(seq 1 40); do ssht 'echo ok' | grep -q '^ok$' && return 0; sleep 5; done; return 1; }
./tools/vm-pair reimage a "$IMG" >>"$LOG" 2>&1 || fail "vm-pair reimage a"
wait_up || fail "no ssh"
ID=$(ssha 'grep ^BUILD_ID= /etc/os-release | cut -d\" -f2'); say "BUILD_ID $ID"
[ "${ID:0:10}" = ab3dc40407 ] || fail "wrong build: '$ID'"
for i in $(seq 1 40); do ssht 'pgrep -x emulationstatio[n] >/dev/null && echo up' | grep -q up && break; sleep 3; done; sleep 20
KEY=$VM_PAIR_DIR/qa-key; [ -r "$KEY" ] || KEY=$(ls $VM_PAIR_DIR/*key* 2>/dev/null | grep -v '\.pub$' | head -1)
[ -r "$KEY" ] || fail "no QA key"
say "control: the image's lifecycle modules"
bash "$P/raofflineproxy-lifecycle-test" --port 10022 --identity "$KEY" > "$P/control.out" 2>&1; echo "CONTROL_RC=$?" | tee -a "$LOG"
say "reboot"
b0=$(ssht 'cat /proc/sys/kernel/random/boot_id')
./tools/vm-serial --socket "$SER" --timeout 8 sh 'sync; reboot' >>"$LOG" 2>&1; sleep 20
b1=""; for i in $(seq 1 60); do b1=$(ssht 'cat /proc/sys/kernel/random/boot_id'); [ -n "$b1" ] && [ "$b1" != "$b0" ] && break; sleep 5; done
[ -n "$b1" ] && [ "$b1" != "$b0" ] || fail "the guest did not come back with a new boot id"
for i in $(seq 1 40); do ssht 'pgrep -x emulationstatio[n] >/dev/null && echo up' | grep -q up && break; sleep 3; done; sleep 20
say "rebooted: $b0 -> $b1; the edited modules over the image's"
ssha "mkdir -p $GD && chmod 700 $GD && rm -rf /tmp/pl006 && mkdir -m 700 /tmp/pl006" || fail "guest dirs"
./tools/vm-pair scp a "$P/guest.sh" "$GD/guest.sh" 2>>"$LOG" || fail "scp guest.sh"
./tools/vm-pair scp a "$P/lifecycle_observe.py" /tmp/pl006/lifecycle_observe.py 2>>"$LOG" || fail "scp lifecycle_observe.py"
./tools/vm-pair scp a "$P/lifecycle_owner.py" /tmp/pl006/lifecycle_owner.py 2>>"$LOG" || fail "scp lifecycle_owner.py"
OUT=$(ssha "bash $GD/guest.sh pl006-mount"); printf '%s\n' "$OUT" | tee -a "$LOG"
[ "$(field "$OUT" PL006_OBSERVE_ADMISSION)" = yes ] && [ "$(field "$OUT" PL006_SUBMIT_ADMISSION)" = yes ] || fail "the edited modules are not what python imports"
say "fixed: every check"
bash "$P/raofflineproxy-lifecycle-test" --port 10022 --identity "$KEY" > "$P/fixed.out" 2>&1; echo "FIXED_RC=$?" | tee -a "$LOG"
./tools/vm-pair down >>"$LOG" 2>&1
{ echo "PL-006 lifecycle test on build 29 (BUILD_ID $ID); edited modules $(tr '\n' ' ' < "$P/new.sha256")"
  echo "control (image's modules): rc $(sed -n 's/^CONTROL_RC=//p' "$LOG")"; grep -E 'PL-006|^(PASSED|FAILED|CANNOT)' "$P/control.out" | sed 's/^/  /'
  echo "  checks: $(grep -c '^PASS ' "$P/control.out") PASS, $(grep -c '^FAIL ' "$P/control.out") FAIL"
  echo "fixed (edited modules): rc $(sed -n 's/^FIXED_RC=//p' "$LOG")"; grep -E 'PL-006|^(PASSED|FAILED|CANNOT)' "$P/fixed.out" | sed 's/^/  /'
  echo "  checks: $(grep -c '^PASS ' "$P/fixed.out") PASS, $(grep -c '^FAIL ' "$P/fixed.out") FAIL"
} | tee -a "$LOG" > "$P/verdict.txt"
say "done"; echo 0 > "$P/rc"
