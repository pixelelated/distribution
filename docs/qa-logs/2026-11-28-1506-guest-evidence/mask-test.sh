#!/bin/bash
# #1506 c2: vm-qa's evidence_mask, read from the tool itself, against fake values
# assembled at run time (engineering-practices.md: a scanner's fixture is built, not written).
VMQA=${1:-/workspace/repos/rocknix/tools/vm-qa}
eval "$(sed -n '/^evidence_mask() {/,/^}/p' "$VMQA")"
v=FAKEVALUE
{
  printf '%s=%s1\n' key "$v"; printf '%s = %s2\n' pass "$v"; printf '"%s": "%s3"\n' token "$v"
  printf 'Authorization: %s %s4\n' Bearer "$v"; printf '%s=%s5\n' psk "$v"; printf '%s = %s6\n' user "$v"
  printf 'GET /dorequest.php?r=login&u=%s7&y=%s8 HTTP\n' "$v" "$v"; printf 'wifi.%s=%s9\n' key "$v"
  printf "client_%s: '%s10'\n" secret "$v"; printf 'dev%s=%s11&devid=x\n' password "$v"
  printf 'Pass%s=%s12\n' phrase "$v"; printf 'PreShared%s=%s13\n' Key "$v"
  echo 'lifecycle: PASS renew-phone'; echo 'PASS: 13 lines'; echo 'essway.service: Main process exited, status=0/SUCCESS'
} | evidence_mask
