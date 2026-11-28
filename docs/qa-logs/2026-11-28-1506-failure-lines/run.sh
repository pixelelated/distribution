#!/bin/bash
# #1506 criterion 1, first rows: fresh and the exit test, constructed failures, fixed vs unchanged.
set -u
R=/workspace/repos/rocknix
P=/workspace/tmp/rocknix-session/1506-c1
NEW=/workspace/repos/rocknix.worktrees/m7-round-x64-20261125/target/pixelelated-GENERIC_X64.x86_64-0.0.1-dev+20261128T014924Z.g6169621a4b93-from-ROCKNIX.img.gz
KEY=/tmp/rocknix-vm-pair/qa-key
G() { ssh -n -i "$KEY" -p 10022 -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null -o LogLevel=ERROR -o BatchMode=yes root@127.0.0.1 "$@"; }
: > "$P/friction-scratch.log"; export FRICTION_STUB_LOG="$P/friction-scratch.log"
step() { date -u +"$1 %FT%TZ" >> "$P/times.txt"; }
: > "$P/times.txt"
step start
"$R/tools/vm-pair" up "$NEW" > "$P/pair-up.out" 2>&1; echo "pair-up rc=$?" >> "$P/times.txt"
git -C "$R" show HEAD:tools/vm-qa > "$R/tools/.vm-qa-1506c1-control" && chmod 755 "$R/tools/.vm-qa-1506c1-control"
git -C "$R" show HEAD:tools/emulator-exit-test > "$R/tools/.emulator-exit-test-1506c1-control" && chmod 755 "$R/tools/.emulator-exit-test-1506c1-control"
# fresh: a copied file, a missing link, a link elsewhere, no .configured
G 'cp --remove-destination /usr/config/emulationstation/es_features.cfg /storage/.config/emulationstation/es_features.cfg; rm -f /storage/.config/emulationstation/es_systems.cfg; ln -sfn /tmp/elsewhere /storage/.config/SDL-GameControllerDB/gamecontrollerdb.txt; mv /storage/.configured /storage/.configured.aside-1506' > "$P/construct-fresh.out" 2>&1; echo "construct-fresh rc=$?" >> "$P/times.txt"
step J-fresh-fixed; "$R/tools/vm-qa" --skip-up --only fresh --no-rerun > "$P/J-fresh-fixed.out" 2>&1; echo "J rc=$?" >> "$P/times.txt"
sleep 61
step K-fresh-old; "$R/tools/.vm-qa-1506c1-control" --skip-up --only fresh --no-rerun > "$P/K-fresh-old.out" 2>&1; echo "K rc=$?" >> "$P/times.txt"
# exit: RetroArch cannot start
G 'mount --bind /bin/false /usr/bin/retroarch' > "$P/construct-exit.out" 2>&1; echo "construct-exit rc=$?" >> "$P/times.txt"
step L-exit-fixed; "$R/tools/emulator-exit-test" --port 10022 --identity "$KEY" --vm --only A > "$P/L-exit-launch-fixed.out" 2>&1; echo "L rc=$?" >> "$P/times.txt"
step M-exit-old; "$R/tools/.emulator-exit-test-1506c1-control" --port 10022 --identity "$KEY" --vm --only A > "$P/M-exit-launch-old.out" 2>&1; echo "M rc=$?" >> "$P/times.txt"
G 'umount /usr/bin/retroarch' >> "$P/construct-exit.out" 2>&1; echo "unconstruct-exit rc=$?" >> "$P/times.txt"
step N-exit-pass; "$R/tools/emulator-exit-test" --port 10022 --identity "$KEY" --vm --only A > "$P/N-exit-pass-fixed.out" 2>&1; echo "N rc=$?" >> "$P/times.txt"
rm -f -- "$R/tools/.vm-qa-1506c1-control" "$R/tools/.emulator-exit-test-1506c1-control"
"$R/tools/vm-pair" down > "$P/pair-down.out" 2>&1; echo "pair-down rc=$?" >> "$P/times.txt"
step end; echo done > "$P/run.rc"
