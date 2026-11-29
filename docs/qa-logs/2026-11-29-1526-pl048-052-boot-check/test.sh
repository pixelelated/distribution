#!/bin/bash
# #1526 PL-048 / PL-052: chksysconfig verify and backup on a cut live file beside a whole .tmp, and on a
# system.cfg with a comment or an indented line. Usage: test.sh <chksysconfig> <001-functions> <bbdir>
# The functions are lifted as tools/last-good-scripts-test lifts them, and run with the image's applets first
# on PATH (busybox tr head wc cmp tail mv cat rm sed awk stat chmod, and the image's own GNU grep).
CHK="$1"; FN="$2"; BBD="$3"; W=$(mktemp -d) || exit 2; trap 'rm -rf "$W"' EXIT
C="$W/cfg/system/configs"; mkdir -p "$C" "$W/def/system/configs" "$W/mvfail" || exit 2
{ sed -n '/^function prepare_settings_temp() {/,/^}/p' "$FN"
  awk '/^[a-z_]+\(\) *\{/{p=1} p{print} p&&/^\}/{p=0}' "$CHK"
  printf 'logger() { echo "logger $*" >&2; }\nCONFIG_ROOT=%q; DEFAULT_ROOT=%q\nCFG_PATH="${CONFIG_ROOT}/system/configs"; CFG="${CFG_PATH}/system.cfg"; BACKUP="${CFG}.backup"\nrsync() { :; }\n' "$W/cfg" "$W/def"
} > "$W/fns.sh" || exit 2
printf 'system.hostname=DEFAULT\n' > "$W/def/system/configs/system.cfg"
printf '#!/bin/sh\ncase "$*" in *system.cfg.tmp*) echo "mv: I/O error" >&2; exit 1 ;; esac\nexec %s/mv "$@"\n' "$BBD" > "$W/mvfail/mv"; chmod +x "$W/mvfail/mv"
run() { PATH="$BBD:$PATH" bash -c ". '$W/fns.sh'; $1" 2>"$W/err"; }
runmvfail() { PATH="$W/mvfail:$BBD:$PATH" bash -c ". '$W/fns.sh'; $1" 2>"$W/err"; }
seed() { rm -f "$C"/system.cfg*; [ "$1" = - ] || printf "$1" > "$C/system.cfg"; [ "$2" = - ] || printf "$2" > "$C/system.cfg.tmp"; [ "$3" = - ] || printf "$3" > "$C/system.cfg.backup"; }
show() { [ -e "$1" ] && tr '\n' '|' < "$1" || echo "(none)"; }
fails=0
ok() { if eval "$2"; then echo "ok    $1"; else echo "WRONG $1 -- live [$(show "$C/system.cfg")] tmp [$(show "$C/system.cfg.tmp")] record [$(show "$C/system.cfg.backup")]"; fails=$((fails+1)); fi; }
TMPW='system.hostname=X\na.b=1\nc.d=22\ne.f=3\n'
# PL-048
seed 'system.hostname=X\na.b=1\nc.d=2' "$TMPW" 'system.hostname=X\na.b=0\n'; run verify
ok "PL-048 1: live cut after an = (passes valid) is the start of a whole .tmp: the .tmp is put in place, not swept" '[ "$(show "$C/system.cfg")" = "system.hostname=X|a.b=1|c.d=22|e.f=3|" ] && [ ! -e "$C/system.cfg.tmp" ] && grep -q "start of" "$W/err"'
seed 'system.hostn' 'system.hostname=TMP\n' 'system.hostname=REC\n'; run verify
ok "PL-048 2: live cut mid-key, the start of a whole .tmp, beside a good record: the .tmp wins, as the interface chooses" '[ "$(show "$C/system.cfg")" = "system.hostname=TMP|" ] && [ ! -e "$C/system.cfg.tmp" ]'
seed '' "$TMPW" 'system.hostname=REC\n'; run verify
ok "PL-048 3: an empty live file beside a whole .tmp and a good record: the .tmp wins, as the interface chooses" '[ "$(show "$C/system.cfg")" = "system.hostname=X|a.b=1|c.d=22|e.f=3|" ] && [ ! -e "$C/system.cfg.tmp" ]'
seed 'garbage' 'system.hostname=TMP\n' 'system.hostname=REC\n'; run verify
ok "PL-048 4 (unchanged): a damaged live file that is not the .tmp's start: the record wins and the .tmp is swept" '[ "$(show "$C/system.cfg")" = "system.hostname=REC|" ] && [ ! -e "$C/system.cfg.tmp" ]'
seed 'system.hostname=X\na.b=1\n' "$TMPW" -; run verify
ok "PL-048 5 (unchanged): a live file that ends in a line end is its own, even when a longer .tmp begins with it: the .tmp is swept" '[ "$(show "$C/system.cfg")" = "system.hostname=X|a.b=1|" ] && [ ! -e "$C/system.cfg.tmp" ]'
seed 'system.hostn' "$TMPW" 'system.hostname=REC\n'; runmvfail verify
ok "PL-048 6: the .tmp that cannot be moved into place is kept, and no restore writes through it" '[ "$(show "$C/system.cfg.tmp")" = "system.hostname=X|a.b=1|c.d=22|e.f=3|" ] && [ "$(show "$C/system.cfg")" = "system.hostn" ] && grep -q "is the good copy" "$W/err"'
seed 'system.hostn' 'system.hostname=MINE\na.b=1\n' -; run verify
ok "PL-064 (unchanged): a cut live file with no record and a whole .tmp takes the .tmp" '[ "$(show "$C/system.cfg")" = "system.hostname=MINE|a.b=1|" ] && [ ! -e "$C/system.cfg.tmp" ]'
# PL-052
seed 'system.hostname=X\n# my note\n  indented=1\na.b=1\n' - 'system.hostname=OLD\n'; run verify
ok "PL-052 1: a system.cfg with a comment and an indented line is usable: verify leaves it, no restore" '[ "$(show "$C/system.cfg")" = "system.hostname=X|# my note|  indented=1|a.b=1|" ] && ! grep -q restored "$W/err"'
seed 'system.hostname=X\n# my note\n  indented=1\na.b=1\n' - 'system.hostname=OLD\n'; run backup
ok "PL-052 2: and the shutdown's backup records it" '[ "$(show "$C/system.cfg.backup")" = "system.hostname=X|# my note|  indented=1|a.b=1|" ]'
seed 'system.hostname=X\na.b\nc=1\n' - 'system.hostname=OLD\n'; run verify
ok "PL-052 3 (unchanged): a kept line with no = is still damaged: the record is restored" '[ "$(show "$C/system.cfg")" = "system.hostname=OLD|" ]'
echo "wrong: $fails of 10"; exit $fails
