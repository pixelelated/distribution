#!/bin/bash
# Queued behind the build-29 chain: the kept case once more, with the second boot read by process.
P=/workspace/tmp/rocknix-session/1518-proof; C=/workspace/tmp/rocknix-session/chain-b29-rehearsals-vmqa
NEW=/workspace/repos/rocknix.worktrees/m7-round-x64-20261125/target/pixelelated-GENERIC_X64.x86_64-0.0.1-dev+20261129T015640Z.gab3dc4040700-from-ROCKNIX.tar
until [ -f $C/rc ]; do sleep 30; done
for i in $(seq 1 40); do pgrep -f 'qemu-system-x86_6[4]' >/dev/null || break; sleep 15; done
pgrep -f 'qemu-system-x86_6[4]' >/dev/null && { echo 2 > $P/second-boot.rc; exit 2; }
$P/run-case-second-boot.sh kept en "$NEW"; echo "$(cat $P/kept-en-second-boot/rc 2>/dev/null || echo none)" > $P/second-boot.rc
