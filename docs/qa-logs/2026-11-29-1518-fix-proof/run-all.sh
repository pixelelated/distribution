#!/bin/bash
# #1518 c2 on build 29 (ab3dc40407): four cases in turn, then an rc.
P=/workspace/tmp/rocknix-session/1518-proof; NEW=/workspace/repos/rocknix.worktrees/m7-round-x64-20261125/target/pixelelated-GENERIC_X64.x86_64-0.0.1-dev+20261129T015640Z.gab3dc4040700-from-ROCKNIX.tar
date -u +%FT%TZ > $P/all.started
for c in "kept en" "cleared en" "kept fr" "cleared fr"; do set -- $c; $P/run-case.sh $1 $2 "$NEW"; echo "$1-$2 rc=$(cat $P/$1-$2/rc 2>/dev/null || echo none)" >> $P/all.progress; done
date -u +%FT%TZ > $P/all.ended; echo done > $P/all.rc
