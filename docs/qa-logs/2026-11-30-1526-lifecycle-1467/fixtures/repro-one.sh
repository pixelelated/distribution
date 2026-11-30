#!/bin/bash
# #1526 / #1467 lifecycle regression on build 30: one iteration.
# Reboot guest a, wait for a new boot and a settled system, then run
# vm-qa --only lifecycle from the given tree (default: build 30's own tools).
#   repro-one.sh <label> [tree]
set -u
label=${1:?label}
tree=${2:-/workspace/repos/rocknix.worktrees/m7-round-x64-30}
E=/workspace/tmp/rocknix-session/lifecycle-1467/runs
mkdir -p "$E" /workspace/tmp/rocknix-session/vmqa30/tmp || exit 1
export VM_PAIR_DIR=/workspace/tmp/rocknix-vm-pair VM_QEMU_RUNTIME_DIR=/workspace/tmp/rocknix-vm-runtime
P=/workspace/repos/rocknix/tools/vm-pair
log="$E/$label.out"
say() { printf '%s %s\n' "$(date -u +%H:%M:%S)" "$*" | tee -a "$log"; }

before=$(timeout 20 "$P" ssh a 'cat /proc/sys/kernel/random/boot_id' 2>/dev/null)
[ -n "$before" ] || { say "guest a does not answer before the reboot"; exit 1; }
say "boot before: $before; rebooting guest a"
timeout 15 "$P" ssh a 'systemctl reboot' >/dev/null 2>&1
now=""
for i in $(seq 1 90); do
    sleep 2
    now=$(timeout 8 "$P" ssh a 'cat /proc/sys/kernel/random/boot_id' 2>/dev/null)
    [ -n "$now" ] && [ "$now" != "$before" ] && break
    now=""
done
[ -n "$now" ] || { say "guest a did not come back with a new boot in 180 s"; exit 1; }
for i in $(seq 1 60); do
    st=$(timeout 8 "$P" ssh a 'systemctl is-system-running' 2>/dev/null)
    case "$st" in running|degraded) break ;; esac
    sleep 2
done
say "boot after: $now; system $st; uptime $(timeout 8 "$P" ssh a 'cut -d" " -f1 /proc/uptime')"
say "guest: flags $(timeout 20 "$P" ssh a '/usr/bin/raofflineproxy-lifecycle flags | tr "\n" " "; systemctl show raofflineproxy.service -p ActiveState --value; cat /run/rocknix/resolv.conf 2>/dev/null | head -1')"
if [ -n "${SETUP:-}" ]; then
    timeout 120 "$P" ssh a "$SETUP" 2>&1 | tee -a "$log"
    [ "${PIPESTATUS[0]}" = 0 ] || { say "setup failed; no run"; exit 1; }
fi
[ -n "$tree" ] && cd -- "$tree" || exit 1
say "tree $(git -C "$tree" rev-parse --short HEAD) ($(git -C "$tree" rev-parse --abbrev-ref HEAD)); vm-qa --skip-up --only lifecycle"
TMPDIR=/workspace/tmp/rocknix-session/vmqa30/tmp timeout 900 tools/vm-qa --skip-up --only lifecycle > "$E/$label.vmqa" 2>&1
rc=$?
rep=$(sed -n 's/^report: //p' "$E/$label.vmqa" | tail -1)
say "vm-qa rc=$rc report=$rep"
[ -n "$rep" ] && d=$(dirname "$rep") && cp "$d/lifecycle.log" "$E/$label.lifecycle.log" 2>/dev/null
grep -E '^(PASS|FAIL|CANNOT|RESTORED|REBOOT|PASSED|FAILED)|why:|cannot run' "$E/$label.lifecycle.log" 2>/dev/null |
    sed -E 's/((token|key|passw[a-z]*|psk|user)[=:])[^ ]*/\1***/Ig' | tee -a "$log"
grep -E 'VERDICT' "$E/$label.vmqa" | tee -a "$log"
exit 0
