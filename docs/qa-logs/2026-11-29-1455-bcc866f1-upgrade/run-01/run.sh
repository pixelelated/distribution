#!/bin/bash
# #1455 criterion 4: the round's copy of tools/vm-upgrade-rehearsal (4225f5b14f, at 6169621a4b),
# from the RG35XX SP's build bcc866f1f3 (PC image, BUILD_DIRTY=no) to the candidate's PC tar.
# VM_PAIR_DIR on /workspace/tmp keeps the guests' disks off the shared /tmp quota.
export VM_PAIR_DIR=/workspace/tmp/rocknix-vm-pair
date -u +%FT%TZ > /workspace/tmp/rocknix-session/rehearsal-bcc866f1f3-to-6169621a4b-01/started
/workspace/repos/rocknix.worktrees/m7-rc-round-20261125/tools/vm-upgrade-rehearsal "/workspace/tmp/rocknix-session/rehearsal-start-bcc866f1f3/pixelelated-GENERIC_X64.x86_64-0.0.1-dev+20261128T222143Z.gbcc866f1f314-from-ROCKNIX.img.gz" "/workspace/repos/rocknix.worktrees/m7-round-x64-20261125/target/pixelelated-GENERIC_X64.x86_64-0.0.1-dev+20261128T014924Z.g6169621a4b93-from-ROCKNIX.tar" 6169621a4b > /workspace/tmp/rocknix-session/rehearsal-bcc866f1f3-to-6169621a4b-01/console.log 2>&1; rc=$?
echo "$rc" > /workspace/tmp/rocknix-session/rehearsal-bcc866f1f3-to-6169621a4b-01/rc.tmp && mv /workspace/tmp/rocknix-session/rehearsal-bcc866f1f3-to-6169621a4b-01/rc.tmp /workspace/tmp/rocknix-session/rehearsal-bcc866f1f3-to-6169621a4b-01/rc
date -u +%FT%TZ > /workspace/tmp/rocknix-session/rehearsal-bcc866f1f3-to-6169621a4b-01/ended
