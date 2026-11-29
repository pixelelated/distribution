#!/bin/bash
# Queued behind #1518's second-boot rerun: the F-D3-01 VM proof, then nothing (the 672a7c995f build is launched by hand).
P=/workspace/tmp/rocknix-session/f-d3-01-proof
until [ -f /workspace/tmp/rocknix-session/1518-proof/second-boot.rc ]; do sleep 20; done
for i in $(seq 1 40); do pgrep -f 'qemu-system-x86_6[4]' >/dev/null || break; sleep 15; done
pgrep -f 'qemu-system-x86_6[4]' >/dev/null && { echo 2 > $P/rc; exit 2; }
$P/run.sh
