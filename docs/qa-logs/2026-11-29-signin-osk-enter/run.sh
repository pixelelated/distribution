#!/bin/bash
# #555 audit, F-D3-01 (gpt dist-03): does the sign-in window's on-screen "enter" re-enter on_key, and
# does "del" close the keyboard instead of deleting? Build 29's PC image, guest a, 640x480. Synthetic
# input named: the page is a local test form on 127.0.0.1 (the window always permits localhost), keys
# come from QEMU sendkey (F1 = the handheld's X, arrows = d-pad, Return = A).
set -u
P=/workspace/tmp/rocknix-session/f-d3-01-proof; LOG=$P/proof.log; : > $LOG
IMG=/workspace/repos/rocknix.worktrees/m7-round-x64-20261125/target/pixelelated-GENERIC_X64.x86_64-0.0.1-dev+20261129T015640Z.gab3dc4040700-from-ROCKNIX.img.gz
export VM_PAIR_DIR=/workspace/tmp/rocknix-vm-pair VM_RES=640x480
MON=/tmp/rocknix-qemu-monitor.sock
cd /workspace/repos/rocknix.worktrees/m7-rc-round-20261125 || exit 2
say(){ echo "=== $(date -u '+%H:%M:%S') $*" | tee -a "$LOG"; }
ssha(){ ./tools/vm-pair ssh a ". /etc/profile >/dev/null 2>&1; $*" 2>>"$P/ssh.err"; }
key(){ ./tools/vm-visual-qa --monitor $MON key "$@" >>"$LOG" 2>&1; sleep 0.6; }
shot(){ ./tools/vm-visual-qa --monitor $MON shot "$P/$1.png" >>"$LOG" 2>&1; }
alive(){ ssha 'pid=$(cat /tmp/osk.pid 2>/dev/null); [ -n "$pid" ] && kill -0 $pid 2>/dev/null && echo alive || echo gone'; }
fail(){ say "FIXTURE FAILED: $*"; ./tools/vm-pair down >>"$LOG" 2>&1; echo 2 > $P/rc; exit 2; }
./tools/vm-pair up "$IMG" >>"$LOG" 2>&1 || fail "vm-pair up"
for i in $(seq 1 40); do ssha 'echo ok' | grep -q '^ok$' && break; sleep 10; done
ID=$(ssha 'grep ^BUILD_ID= /etc/os-release | cut -d\" -f2'); say "BUILD_ID $ID"; [ "${ID:0:10}" = ab3dc40407 ] || fail "wrong build"
for i in $(seq 1 30); do ssha 'pgrep -x emulationstatio[n] >/dev/null && echo up' | grep -q up && break; sleep 3; done; sleep 15
./tools/vm-pair scp a $P/index.html /tmp/ 2>>"$LOG" || fail "scp page"
ssha 'mkdir -p /tmp/osk && mv /tmp/index.html /tmp/osk/ && cd /tmp/osk && { (nohup python3 -m http.server 8765 --bind 127.0.0.1 >/tmp/osk-http.log 2>&1 &); sleep 2; wget -q -O /dev/null http://127.0.0.1:8765/ 2>/dev/null || httpd -p 127.0.0.1:8765 -h /tmp/osk; } ; sleep 1; wget -q -O - http://127.0.0.1:8765/ | grep -c "osk test"' | tee -a $LOG | grep -q 1 || fail "local page not served"
SESS=$(ssha 'for u in /run/user/* /var/run/*; do for d in "$u"/wayland-*; do case "$d" in *.lock) ;; *) [ -e "$d" ] && { echo "$u $(basename "$d")"; exit 0; }; esac; done; done'); say "wayland: $SESS"; [ -n "$SESS" ] || fail "no wayland session"
set -- $SESS
ssha "XDG_RUNTIME_DIR=$1 WAYLAND_DISPLAY=$2 GDK_BACKEND=wayland CLOUD_SIGNIN_DEBUG=1 CLOUD_SIGNIN_PAGE_FILE=/tmp/osk-page CLOUD_SIGNIN_DONE_FILE=/tmp/osk-done nohup /usr/bin/cloud-signin-window 'http://127.0.0.1:8765/' '127.0.0.1' --exit-hint '' >/tmp/osk-window.log 2>&1 & echo \$! > /tmp/osk.pid"
sleep 12; say "window: $(alive)"; shot 01-page
say "step 1: the keyboard is up at load with the cursor on 1 (run 1's frame 01); Return types 1"
shot 02-loaded; key ret; sleep 1; shot 03-typed-1
say "step 2: up to the extras row, right x3 to del (frame), Return (correct: the 1 deleted and the keyboard stays; the finding: the keyboard closes and the 1 stays)"
key up; key right --times 3; shot 04-on-del; key ret; sleep 1; shot 05-after-del; say "window after del: $(alive)"
say "step 3: F1 raises the keyboard; right to enter (frame); Return (the finding: on_key presses enter again until the stack runs out)"
key f1; sleep 1; shot 06-keyboard-again; key right; shot 07-on-enter; key ret; sleep 4; shot 08-after-enter
W=$(alive); say "window after enter: $W"
ssha 'tail -40 /tmp/osk-window.log' | grep -v -i -E 'key=|token|pass' > $P/window-log-tail.txt
ssha 'journalctl -b --no-pager | grep -i -E "cloud-signin|segfault|core|SIGSEGV|stack" | tail -20' > $P/journal.txt
ssha 'grep -c "key " /tmp/osk-window.log; grep "key " /tmp/osk-window.log | tail -12' > $P/key-lines.txt
./tools/vm-pair down >>"$LOG" 2>&1
say "done: $W"; echo 0 > $P/rc
