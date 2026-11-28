#!/bin/bash
# #1506 criterion 3 proofs: one constructed failure per class, plus the history run that gives
# the classifier an earlier image with a PASS, and a --skip-up run that cannot be classified.
set -u
R=/workspace/repos/rocknix
P=/workspace/tmp/rocknix-session/1506-c3
NEW=/workspace/repos/rocknix.worktrees/m7-round-x64-20261125/target/pixelelated-GENERIC_X64.x86_64-0.0.1-dev+20261128T014924Z.g6169621a4b93-from-ROCKNIX.img.gz
OLD=/workspace/repos/rocknix.worktrees/m7-pc-43d0bc3b-20261125/target/pixelelated-GENERIC_X64.x86_64-0.0.1-from-ROCKNIX.img.gz
: > "$P/friction-scratch.log"; export FRICTION_STUB_LOG="$P/friction-scratch.log"
GUESTSSH='ssh -n -i "$VMQA_KEY" -p "$VMQA_PORT" -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null -o LogLevel=ERROR -o BatchMode=yes root@127.0.0.1'
step() { date -u +"$1 %FT%TZ" >> "$P/times.txt"; }
: > "$P/times.txt"
step "0-history"
VM_QA_PROBE='echo the probe passes here; exit 0' "$R/tools/vm-qa" --only probe "$OLD" > "$P/0-history.out" 2>&1; echo "0 rc=$?" >> "$P/times.txt"
sleep 61; step "I-intermittent"
VM_QA_PROBE='m=/workspace/tmp/rocknix-session/1506-c3/fail-once; if [ -e "$m" ]; then echo passed; else touch "$m"; echo "constructed: the first run fails"; exit 1; fi' \
  "$R/tools/vm-qa" --only probe "$NEW" > "$P/I-intermittent.out" 2>&1; echo "I rc=$?" >> "$P/times.txt"
sleep 61; step "T-this-image"
VM_QA_PROBE='b=$('"$GUESTSSH"' "sed -n s/^BUILD_ID=//p /etc/os-release" | tr -d "\""); echo "guest build $b"; case "$b" in 6169621a4b*) echo "constructed: fails on this build"; exit 1 ;; esac; echo passed' \
  "$R/tools/vm-qa" --only probe "$NEW" > "$P/T-this-image.out" 2>&1; echo "T rc=$?" >> "$P/times.txt"
sleep 61; step "H-test-or-host"
VM_QA_PROBE='echo "constructed: fails on every image"; exit 1' "$R/tools/vm-qa" --only probe "$NEW" > "$P/H-test-or-host.out" 2>&1; echo "H rc=$?" >> "$P/times.txt"
sleep 61; step "S-skip-up"
VM_QA_PROBE='echo "constructed: fails"; exit 1' "$R/tools/vm-qa" --skip-up --only probe > "$P/S-skip-up.out" 2>&1; echo "S rc=$?" >> "$P/times.txt"
"$R/tools/vm-pair" down > "$P/pair-down.out" 2>&1; echo "pair-down rc=$?" >> "$P/times.txt"
step "end"; echo done > "$P/run.rc"
