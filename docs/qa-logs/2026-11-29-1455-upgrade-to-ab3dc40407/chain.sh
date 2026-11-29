#!/bin/bash
# After #1518's four proofs: both rehearsal copies from bcc866f1f3 (the RG35XX SP's build) to
# build 29 (ab3dc40407), then the standard vm-qa run on build 29 with the round's runner and
# the image's ES pin as ES_SRC (#1513). Each step writes its own rc; the chain writes rc last.
set -u
S=/workspace/tmp/rocknix-session; C=$S/chain-b29-rehearsals-vmqa
OLD=$S/rehearsal-start-bcc866f1f3/pixelelated-GENERIC_X64.x86_64-0.0.1-dev+20261128T222143Z.gbcc866f1f314-from-ROCKNIX.img.gz
T=/workspace/repos/rocknix.worktrees/m7-round-x64-20261125/target
NEW=$T/pixelelated-GENERIC_X64.x86_64-0.0.1-dev+20261129T015640Z.gab3dc4040700-from-ROCKNIX.tar
IMG=$T/pixelelated-GENERIC_X64.x86_64-0.0.1-dev+20261129T015640Z.gab3dc4040700-from-ROCKNIX.img.gz
RT=/workspace/repos/rocknix.worktrees/m7-rc-round-20261125
export VM_PAIR_DIR=/workspace/tmp/rocknix-vm-pair
log(){ echo "$(date -u +%FT%TZ) $*" >> $C/chain.log; }
log "waiting for the #1518 proofs"
until [ -f $S/1518-proof/all.rc ]; do sleep 30; done
for i in $(seq 1 40); do pgrep -x qemu-system-x86 >/dev/null || pgrep -f '^qemu-system-x86_64' >/dev/null || break; sleep 15; done
if pgrep -f 'qemu-system-x86_6[4]' >/dev/null; then log "a QEMU guest is still up after the proofs; stopping the chain"; echo 2 > $C/rc; exit 2; fi
step(){ name=$1; shift; d=$S/rehearsal-bcc866f1f3-to-ab3dc40407-$name; mkdir -p $d; log "start $name"; date -u +%FT%TZ > $d/started
  sha256sum "$1" "$RT/tools/vm-pair" /workspace/repos/rocknix/tools/vm-pair > $d/tool-at-start 2>&1; grep -h "" $T/*.tar.sha256 >> $d/tool-at-start
  "$@" > $d/console.log 2>&1; rc=$?; echo $rc > $d/rc; date -u +%FT%TZ > $d/ended; log "end $name rc=$rc"; }
step 01-round-copy $RT/tools/vm-upgrade-rehearsal "$OLD" "$NEW" ab3dc40407
step 02-next-copy /workspace/repos/rocknix/tools/vm-upgrade-rehearsal "$OLD" "$NEW" ab3dc40407
V=$S/vmqa-standard-b29-ab3dc40407; mkdir -p $V; log "start vm-qa"; date -u +%FT%TZ > $V/started
( cd $RT && ES_SRC=/home/max/Development/emulationstation-next.worktrees/pin-3582ac97ce0b ./tools/vm-qa "$IMG" ) > $V/vm-qa.log 2>&1; echo $? > $V/rc; date -u +%FT%TZ > $V/ended; log "end vm-qa rc=$(cat $V/rc)"
echo done > $C/rc
