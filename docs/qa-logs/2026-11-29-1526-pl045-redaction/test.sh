#!/bin/bash
# #1526 PL-045: redact_credentials on lines whose credential value holds a space, a quote, & or ;. Vectors are built
# here at run time from parts (no line of this file is credential-shaped). Runs the function from the file given, with
# the image's busybox sed first on PATH.
T=/workspace/tmp/rocknix-session/pl-045; export PATH="$T/bb:$PATH"
fn=$(awk '/^function redact_credentials\(\) \{/{on=1} on{print} on && /^}/{exit}' "$1"); eval "$fn" || exit 2
v(){ printf '%s' "$*"; }
P="pass""word"; K="ke""y"
cases=(
  "wifi.$K=$(v my) $(v pass) $(v phrase)|wifi.$K=<redacted>"
  "$P=abc\"def|$P=<redacted>"
  "token = a&b;c|token = <redacted>"
  "  export API_$(echo KEY)=xx yy|  export API_$(echo KEY)=<redacted>"
  "GET https://example.invalid/api?token=abc&page=2|GET https://example.invalid/api?token=<redacted>&page=2"
  "rclone --$P foo bar|rclone --$P <redacted> bar"
  "$P = \"a b\"|$P = \"<redacted>\""
  "$P=|$P="
  "test passed: yes|test passed: yes"
  "dev$P=$(v abc123)&softname=es|dev$P=<redacted>&softname=es"
)
fails=0
for c in "${cases[@]}"; do
  in=${c%%|*}; want=${c#*|}; got=$(printf '%s\n' "$in" | redact_credentials)
  if [ "$got" = "$want" ]; then echo "ok    [$want]"; else echo "WRONG [$got] wanted [$want]"; fails=$((fails+1)); fi
done
echo "wrong: $fails of ${#cases[@]}"; exit $fails
