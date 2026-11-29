#!/bin/bash
# #1526 PL-013: the exit hotkey ends a hung game. tools/emulator-exit-test (next, with cell E) on build 29:
# first against the image's input_sense (the control: E must fail), then with the edited input_sense
# bind-mounted over /usr/bin/input_sense (a synthetic input: not in this image; the tool extracts
# execute_kill from that file at each press). All five cells must pass the second time.
set -u
P=/workspace/tmp/rocknix-session/vm-owed/pl-013-exit-hotkey; LOG=$P/proof.log
IMG=/workspace/repos/rocknix.worktrees/m7-round-x64-20261125/target/pixelelated-GENERIC_X64.x86_64-0.0.1-dev+20261129T015640Z.gab3dc4040700-from-ROCKNIX.img.gz
export VM_PAIR_DIR=/workspace/tmp/rocknix-vm-pair VM_RES=640x480
cd /workspace/repos/rocknix || { echo 2 > "$P/rc"; exit 2; }
: > "$LOG"; rm -f "$P/rc" "$P/verdict.txt"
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
KEY=$VM_PAIR_DIR/qa-key; [ -r "$KEY" ] || KEY=$(ls $VM_PAIR_DIR/*key* 2>/dev/null | grep -v '\.pub$' | head -1)
say "control: the image's input_sense ($(ssha 'sha256sum /usr/bin/input_sense' | cut -c1-16)), cells A and E"
./tools/emulator-exit-test --port 10022 --identity "$KEY" --vm --only AE > "$P/control.out" 2>&1; echo "CONTROL_RC=$?" | tee -a "$LOG"
cat "$P/control.out" >> "$LOG"
./tools/vm-pair scp a "$P/input_sense.new" /tmp/input_sense.new 2>>"$LOG" || fail "scp input_sense.new"
ssha 'chmod 755 /tmp/input_sense.new && mount --bind /tmp/input_sense.new /usr/bin/input_sense && sha256sum /usr/bin/input_sense' | tee -a "$LOG"
say "with the edited input_sense: all five cells"
./tools/emulator-exit-test --port 10022 --identity "$KEY" --vm > "$P/fixed.out" 2>&1; echo "FIXED_RC=$?" | tee -a "$LOG"
cat "$P/fixed.out" >> "$LOG"
./tools/vm-pair down >>"$LOG" 2>&1
{ echo "PL-013 on build 29 (BUILD_ID $ID); edited input_sense $(cut -c1-16 "$P/new.sha256")"
  echo "control (image's input_sense, A and E): rc $(sed -n 's/^CONTROL_RC=//p' "$LOG")"; grep -E '^(A|E) |PASS|FAIL|PASSED|FAILED' "$P/control.out" | sed 's/^/  /'
  echo "fixed (edited input_sense, A-E): rc $(sed -n 's/^FIXED_RC=//p' "$LOG")"; grep -E '^[A-E] |PASS|FAIL|PASSED|FAILED' "$P/fixed.out" | sed 's/^/  /'
} | tee -a "$LOG" > "$P/verdict.txt"
say "done"; echo 0 > "$P/rc"
