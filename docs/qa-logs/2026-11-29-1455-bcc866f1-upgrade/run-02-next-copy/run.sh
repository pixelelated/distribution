#!/bin/bash
# #1455 criterion 4, second run: next's copy of tools/vm-upgrade-rehearsal (adaad9dc49), which carries
# the older-state seeds (#1455 criterion 3) and the saves backup over them, from bcc866f1f3 to the candidate.
export VM_PAIR_DIR=/workspace/tmp/rocknix-vm-pair
date -u +%FT%TZ > /workspace/tmp/rocknix-session/rehearsal-bcc866f1f3-to-6169621a4b-02-next-copy/started
/workspace/repos/rocknix/tools/vm-upgrade-rehearsal "/workspace/tmp/rocknix-session/rehearsal-start-bcc866f1f3/pixelelated-GENERIC_X64.x86_64-0.0.1-dev+20261128T222143Z.gbcc866f1f314-from-ROCKNIX.img.gz" "/workspace/repos/rocknix.worktrees/m7-round-x64-20261125/target/pixelelated-GENERIC_X64.x86_64-0.0.1-dev+20261128T014924Z.g6169621a4b93-from-ROCKNIX.tar" 6169621a4b > /workspace/tmp/rocknix-session/rehearsal-bcc866f1f3-to-6169621a4b-02-next-copy/console.log 2>&1; rc=$?
echo "$rc" > /workspace/tmp/rocknix-session/rehearsal-bcc866f1f3-to-6169621a4b-02-next-copy/rc.tmp && mv /workspace/tmp/rocknix-session/rehearsal-bcc866f1f3-to-6169621a4b-02-next-copy/rc.tmp /workspace/tmp/rocknix-session/rehearsal-bcc866f1f3-to-6169621a4b-02-next-copy/rc
date -u +%FT%TZ > /workspace/tmp/rocknix-session/rehearsal-bcc866f1f3-to-6169621a4b-02-next-copy/ended
