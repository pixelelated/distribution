#!/bin/bash
# #1526 PL-006: the N-1 replay (n-1b-replay-with-records, 12:50-12:58 UTC, the
# control: S3 and S5 refused on the image's modules) run again with the edited
# lifecycle_observe and lifecycle_owner bind-mounted (pl006-mount), plus a
# HARDCORE change after the reboot (H5), a sign-in after it (S8), and another
# change (H6) before the toggle, so a toggle after a change is tried too.
# Every sign-in and the toggle must be admitted.
#
# From the N-1 header: the proxy lifecycle's submit() refuses a new
# operation (75) while the previous one is not terminal, and observe() calls a
# finished BROWSER_DONE terminal only while the live flags -- hardcore among
# them -- equal the ones it recorded. So: sign in, change HARDCORE MODE, and
# the next sign-in's window is refused until a reboot?
# Plus the coordinator's two orders for game launches (runemu.sh's admission):
#   (b) sign-in, HARDCORE MODE change, launch, launch again;
#   (a) offline achievements on then off, HARDCORE MODE change, launch, again.
# Build 29 of ab3dc40407, one guest (a), 640x480. Synthetic inputs: README.md.
# No backend is needed; nothing outside this host is contacted (the guest's
# default route is removed before the first sign-in).
# rc: 0 the steps ran (verdict in verdict.txt), 2 the fixture failed.
set -u
P=/workspace/tmp/rocknix-session/vm-owed/pl-006-admission
LOG=$P/proof.log
REPO=/workspace/repos/rocknix.worktrees/m7-rc-round-20261125
IMG=/workspace/repos/rocknix.worktrees/m7-round-x64-20261125/target/pixelelated-GENERIC_X64.x86_64-0.0.1-dev+20261129T015640Z.gab3dc4040700-from-ROCKNIX.img.gz
export VM_PAIR_DIR=/workspace/tmp/rocknix-vm-pair VM_RES=640x480
MON=/tmp/rocknix-qemu-monitor.sock
SER=/tmp/rocknix-qemu-serial.sock
GD=/storage/vm-owed-pl006
ROM=/storage/roms/nes/Bootgame.nes
cd "$REPO" || { echo 2 > "$P/rc"; exit 2; }
: > "$LOG"; : > "$P/ssh.err"; rm -f "$P/rc" "$P/verdict.txt" "$P/classes.txt"

MASK='s/((token|key|pass[a-z]*|psk|user|secret)[a-z_]*"?[ \t]*[=:][ \t]*"?)[^ \t",}]+/\1***/Ig; s/^(PIN=).*/\1***/; s#^(ADDRESS=http://[^/]*).*#\1#'
mask(){ sed -E "$MASK"; }
say(){ echo "=== $(date -u '+%H:%M:%S') $*" | tee -a "$LOG"; }
ssha(){ timeout 120 ./tools/vm-pair ssh a ". /etc/profile >/dev/null 2>&1; $*" 2>>"$P/ssh.err"; }
ssht(){ timeout 20 ./tools/vm-pair ssh a "$*" 2>>"$P/ssh.err"; }
g(){ ssha "bash $GD/guest.sh $*"; }
shot(){ ./tools/vm-visual-qa --monitor "$MON" shot "$P/$1.png" >>"$LOG" 2>&1; }
dismiss(){ ./tools/vm-visual-qa --monitor "$MON" dismiss >>"$LOG" 2>&1; }
refuse(){ say "PREFLIGHT REFUSED (nothing started): $*"; echo 2 > "$P/rc"; exit 2; }
fail(){ say "FIXTURE FAILED: $*"; ./tools/vm-pair down >>"$LOG" 2>&1; echo 2 > "$P/rc"; exit 2; }
field(){ printf '%s\n' "$1" | sed -n "s/^.*$2=\([^ ]*\).*$/\1/p" | tail -1; }
class(){ echo "$1 $2" | tee -a "$LOG" >> "$P/classes.txt"; }
patch_modules(){ # the edited modules over the image's, again after every boot
  local out
  ssha 'rm -rf /tmp/pl006 && mkdir -m 700 /tmp/pl006' || fail "pl006 dir"
  ./tools/vm-pair scp a "$P/lifecycle_observe.py" /tmp/pl006/lifecycle_observe.py 2>>"$LOG" || fail "scp lifecycle_observe.py"
  ./tools/vm-pair scp a "$P/lifecycle_owner.py" /tmp/pl006/lifecycle_owner.py 2>>"$LOG" || fail "scp lifecycle_owner.py"
  out=$(g pl006-mount); printf '%s\n' "$out" | tee -a "$LOG" >> "$P/mounts.txt"
  [ "$(field "$out" PL006_OBSERVE_ADMISSION)" = yes ] && [ "$(field "$out" PL006_SUBMIT_ADMISSION)" = yes ] \
    || fail "the edited modules are not what python imports"
}

wait_es(){
  for i in $(seq 1 40); do ssht 'echo ok' | grep -q '^ok$' && break; sleep 5; done
  for i in $(seq 1 40); do ssht 'pgrep -x emulationstatio[n] >/dev/null && echo up' | grep -q up && break; sleep 3; done
  g idle | tee -a "$LOG"
}
reboot_guest(){ # the rules' serial reboot, then a new boot id and a small uptime
  local b0 b1="" up
  b0=$(ssht 'cat /proc/sys/kernel/random/boot_id')
  ./tools/vm-serial --socket "$SER" --timeout 8 sh 'sync; reboot' >>"$LOG" 2>&1
  sleep 20
  for i in $(seq 1 60); do b1=$(ssht 'cat /proc/sys/kernel/random/boot_id'); [ -n "$b1" ] && [ "$b1" != "$b0" ] && break; sleep 5; done
  [ -n "$b1" ] && [ "$b1" != "$b0" ] || fail "reboot: the guest did not come back with a new boot id"
  wait_es
  up=$(ssht 'cut -d. -f1 /proc/uptime'); say "rebooted: boot $b0 -> $b1, uptime ${up}s"
  [ "${up:-999}" -lt 400 ] || fail "uptime $up after the reboot; not the new boot"
  sleep 15; dismiss
}

# --- preflight -----------------------------------------------------------------
for pf in /tmp/rocknix-qemu.pid /tmp/rocknix-qemu-b.pid; do
  if [ -f "$pf" ] && kill -0 "$(cat "$pf")" 2>/dev/null; then
    refuse "a vm-pair guest is running (pidfile $pf); stop it with tools/vm-pair down first"
  fi
done
pgrep -f 'make docker-[A-Z]' >/dev/null && say "WARNING: a docker device build is running; the guest may be what the OOM killer takes first"

# --- one guest from build 29 ---------------------------------------------------
say "boot guest a (vm-pair reimage a: one guest from the image)"
./tools/vm-pair reimage a "$IMG" >>"$LOG" 2>&1 || fail "vm-pair reimage a"
for i in $(seq 1 40); do ssht 'echo ok' | grep -q '^ok$' && break; sleep 10; done
ID=$(ssha 'grep ^BUILD_ID= /etc/os-release | cut -d\" -f2'); say "BUILD_ID $ID"
[ "${ID:0:10}" = ab3dc40407 ] || fail "wrong build: '$ID'"
ssha "mkdir -p $GD && chmod 700 $GD" || fail "guest dir"
./tools/vm-pair scp a "$P/guest.sh" "$GD/guest.sh" 2>>"$LOG" || fail "scp guest.sh"
wait_es
g env | mask | tee -a "$LOG" > "$P/env-first-boot.txt"
grep -q 'PROXY_ACTIVE=active' "$P/env-first-boot.txt" && say "note: the offline proxy is already on at first boot"
say "setup: #1518's dummy NES ROM and ES Debug logging (essway stopped), then a reboot so ES lists the ROM"
g launch-setup | mask | tee -a "$LOG"
reboot_guest
say "the edited lifecycle modules over the image's"; patch_modules
g env | mask | tee -a "$LOG" > "$P/env-setup.txt"
WEBKEY=$(field "$(g webkey)" WEBKEY_ROW); DOWNS=$([ "${WEBKEY:-0}" -gt 0 ] && echo 4 || echo 3)
say "RETROACHIEVEMENTS SETTINGS: WEB API KEY row compiled in: $WEBKEY -> HARDCORE MODE is $DOWNS rows below the first"
{ printf '%s\n' wake dismiss-dialogs 'key ret' 'wait-for-change 30 1' settle 'key x' 'wait-for-change 30 1' settle \
    'key down' 'wait-for-change 30 1' 'key down' 'wait-for-change 30 1' settle 'key x' 'wait-for-change 30 1' settle 'shot ra-settings'
  for i in $(seq 1 "$DOWNS"); do printf '%s\n' 'key down' 'wait-for-change 30 1'; done
  printf '%s\n' settle 'shot on-hardcore' 'key x' 'wait-for-change 30 1' settle 'shot toggled' \
    'key z' 'wait-for-change 30 1' settle dismiss-dialogs 'shot carousel'; } > "$P/hardcore-toggle.steps"
HC_WRITER=ui

offline_net(){ g offline-net | mask >> "$LOG"; }
offline_net
LANADDR=$(field "$(g offline-net)" LAN_ADDRESS); say "offline: default route removed, LAN address $LANADDR, resolver 127.0.0.1"
case "$LANADDR" in 10.0.2.*) ;; *) say "WARNING: lan_address is $LANADDR; with the proxy on, serve would contend for 127.0.0.1:8080" ;; esac

signin(){ # <label>: one sign-in the way ES starts it; prints and records admitted|refused|serve-failed|unclear
  local label=$1 out c
  offline_net
  out=$(g signin-begin | mask); printf '%s\n' "$out" > "$P/signin-$label.txt"
  if [ "$(field "$out" SERVE_STATUS)" != waiting ]; then
    c=serve-failed
  else
    out=$(g signin-open | mask); printf '%s\n' "$out" >> "$P/signin-$label.txt"
    sleep 3; shot "signin-$label-open"
    if [ "$(field "$out" OPEN_RC)" = 0 ] && [ "$(field "$out" OWNER_DIR)" = yes ] \
       && { [ "$(field "$out" WINDOW_PROCS)" -ge 1 ] 2>/dev/null || [ "$(field "$out" BROWSER)" = running ]; }; then
      c=admitted
    elif [ "$(field "$out" OPEN_RC)" != 0 ] && [ "$(field "$out" OWNER_DIR)" = no ] && [ "$(field "$out" WINDOW_PROCS)" = 0 ]; then
      c=refused
    else
      c=unclear
    fi
  fi
  { echo "--- state with the window $c"; g state | mask; } >> "$P/signin-$label.txt"
  if [ "$c" = admitted ]; then
    { echo "--- close (ES's) and cancel"; g signin-end | mask; } >> "$P/signin-$label.txt"
    sleep 2; shot "signin-$label-closed"
  else
    { echo "--- cancel"; g signin-cancel | mask; } >> "$P/signin-$label.txt"
  fi
  { echo "--- state after"; g state | mask; } >> "$P/signin-$label.txt"
  cat "$P/signin-$label.txt" >> "$LOG"
  class "$label" "$c"
}

hardcore_to(){ # <label> <0|1>: HARDCORE MODE as ES changes it, read back from system.cfg
  local label=$1 want=$2 got
  if [ "$HC_WRITER" = ui ]; then
    g idle >> "$LOG"
    ./tools/vm-visual-qa --monitor "$MON" run "$P/hardcore-toggle.steps" --outdir "$P/frames-$label" >>"$LOG" 2>&1
    got=$(field "$(g hardcore)" HARDCORE)
    if [ "$got" != "$want" ]; then
      say "$label: the HARDCORE MODE walk left hardcore=$got, wanted $want; set_setting from here on (named in verdict)"
      HC_WRITER=set_setting
    fi
  fi
  [ "$HC_WRITER" = set_setting ] && got=$(field "$(g hardcore-set "$want")" HARDCORE)
  say "$label: hardcore=$got (writer: $HC_WRITER)"
  [ "$got" = "$want" ] || fail "$label: could not set hardcore=$want"
  { echo "--- state after $label"; g state | mask; } | tee -a "$LOG" > "$P/after-$label.txt"
}

launch(){ # <label>: ES's launch through its API, then the exit hotkey's kill
  local label=$1 out c
  dismiss; g idle >> "$LOG"
  { echo "--- tickets before"; g tickets | mask; } > "$P/launch-$label.txt"
  out=$(g launch "$ROM" | mask); printf '%s\n' "$out" >> "$P/launch-$label.txt"
  sleep 3; shot "launch-$label"
  case "$(field "$out" LAUNCH_SEEN)" in
    retroarch) c=admitted ;;
    refusal-file|refusal-journal) c=refused ;;
    *) [ "$(field "$out" EXEC_LOG)" = written ] && c=admitted-no-retroarch || c=unclear ;;
  esac
  { echo "--- tickets while running"; g tickets | mask; echo "--- state"; g state | mask
    echo "--- end the game"; g endgame | mask; echo "--- tickets after"; g tickets | mask; } >> "$P/launch-$label.txt"
  cat "$P/launch-$label.txt" >> "$LOG"
  class "$label" "$c"
}

# --- phase 1: the sign-ins ------------------------------------------------------
flags(){ # <label>: the three keys exactly as written, then the lifecycle's runtime and the journal
  { echo "--- flags at $1"
    ssha "grep -E '^global[.]retroachievements[.](hardcore|offlineproxy|offlineproxy[.]hardcore_was)=' /storage/.config/system/configs/system.cfg; echo HARDCORE_KEY_LINES=\$(grep -c '^global[.]retroachievements[.]hardcore=' /storage/.config/system/configs/system.cfg)"
    echo "--- /run/raofflineproxy-lifecycle"; ssha 'ls -la /run/raofflineproxy-lifecycle /run/raofflineproxy-lifecycle/owners 2>&1 | head -30'
    echo "--- /run/cloud_oauth"; ssha 'ls -la /run/cloud_oauth /run/cloud_oauth/lifecycle 2>&1 | head -30; for f in /run/cloud_oauth/lifecycle/*.json; do [ -f "$f" ] && { echo "== $f"; head -c 1500 "$f"; echo; }; done'
    echo "--- journal: lifecycle, browser, cloud_oauth, tracebacks (this boot, last 60)"
    ssha "journalctl -b --no-pager -o short-monotonic 2>/dev/null | grep -i -E 'raofflineproxy|lifecycle|browser|cloud_oauth|cloud-signin|Traceback|Error|refus' | tail -60"
    echo "--- cloud_oauth's state files"; ssha 'for f in /run/cloud_oauth/*.log /run/cloud_oauth/*.json; do [ -f "$f" ] && { echo "== $f"; tail -c 2000 "$f"; echo; }; done'
  } | mask >> "$P/diag-$1.txt"
}

say "S1: first sign-in of the boot (hardcore 0)"; signin S1
say "S2: control, a second sign-in with nothing changed"; signin S2
say "H1: HARDCORE MODE 0 -> 1"; hardcore_to H1 1
say "S3: sign-in after the change (the finding: refused)"; flags S3-before; signin S3; flags S3-after
say "H2: HARDCORE MODE 1 -> 0, back to what S2 recorded"; hardcore_to H2 0
say "S4: sign-in with the value restored"; signin S4
say "H3: HARDCORE MODE 0 -> 1 again"; hardcore_to H3 1
say "S5: sign-in after the second change"; flags S5-before; signin S5; flags S5-after

# --- order (b): sign-in (S4), HARDCORE change (H3), launch, launch ------------
say "order (b), L1: launch after a sign-in and a HARDCORE MODE change"; launch L1
say "order (b), L2: a second launch"; launch L2

flags pre-reboot
say "reboot"
reboot_guest
say "the edited lifecycle modules again (a reboot drops the mounts)"; patch_modules
flags post-reboot
offline_net
say "S6: sign-in after the reboot"; flags S6-before; signin S6; flags S6-after
HC_NOW=$(field "$(g hardcore)" HARDCORE); HC_NEXT=$([ "$HC_NOW" = 1 ] && echo 0 || echo 1)
say "H5: HARDCORE MODE $HC_NOW -> $HC_NEXT after the reboot"; hardcore_to H5 "$HC_NEXT"
say "S8: sign-in after the change, after the reboot"; flags S8-before; signin S8; flags S8-after
HC_NOW=$(field "$(g hardcore)" HARDCORE); HC_NEXT=$([ "$HC_NOW" = 1 ] && echo 0 || echo 1)
say "H6: HARDCORE MODE $HC_NOW -> $HC_NEXT, so the toggle follows a sign-in and a change"; hardcore_to H6 "$HC_NEXT"

# --- order (a): offline achievements on, then off, HARDCORE change, launch ----
say "order (a): OFFLINE ACHIEVEMENTS on (ES's toggle), the precondition for turning it off"
OUT=$(g toggle enable | mask); printf '%s\n' "$OUT" | tee -a "$LOG" > "$P/toggle-enable.txt"
EN=$(field "$OUT" TOGGLE_OUTCOME)
say "order (a): OFFLINE ACHIEVEMENTS off"
OUT=$(g toggle disable | mask); printf '%s\n' "$OUT" | tee -a "$LOG" > "$P/toggle-disable.txt"
DIS=$(field "$OUT" TOGGLE_OUTCOME)
class toggle-enable "${EN:-none}"; class toggle-disable "${DIS:-none}"
HC_NOW=$(field "$(g hardcore)" HARDCORE)
HC_NEXT=$([ "$HC_NOW" = 1 ] && echo 0 || echo 1)
say "H4: HARDCORE MODE $HC_NOW -> $HC_NEXT after the toggle"; hardcore_to H4 "$HC_NEXT"
say "order (a), L3: launch"; launch L3
say "order (a), L4: a second launch"; launch L4
say "S7 (extra): sign-in after the toggle and the HARDCORE change"; flags S7-before; signin S7; flags S7-after

{ g env; echo "--- journal, lifecycle and window units"
  ssha "journalctl -b --no-pager -u 'raofflineproxy-browser-owner@*' -u 'cloud-signin-window@*' -u raofflineproxy-lifecycle-owner | tail -60"
  echo "--- journal, runemu"; ssha "journalctl -b --no-pager -t runemu | tail -20"; } \
  | mask > "$P/final.txt"
./tools/vm-pair down >>"$LOG" 2>&1

# --- verdict -----------------------------------------------------------------
c(){ awk -v k="$1" '$1==k{print $2}' "$P/classes.txt" | tail -1; }
{
  echo "PL-006 on ab3dc40407 build 29 (BUILD_ID $ID), edited lifecycle_observe and lifecycle_owner mounted; HARDCORE MODE writer: $HC_WRITER"
  ok=1
  for k in S1 S2 S3 S4 S5 S6 S8 S7; do echo "  $k: $(c $k)"; [ "$(c $k)" = admitted ] || ok=0; done
  echo "  toggle on after a sign-in and a change (H6): $(c toggle-enable); off: $(c toggle-disable)"
  case "$(c toggle-enable)" in enabled|ENABLED|0|ok|admitted) ;; *) ok=0 ;; esac
  echo "launches (runemu.sh admission): L1 $(c L1), L2 $(c L2), L3 $(c L3), L4 $(c L4)"
  if [ "$ok" = 1 ]; then
    echo "VERDICT: PASS -- every sign-in after a HARDCORE MODE change was admitted (S3, S5 before the reboot; S8 after it), and the toggle after a sign-in and a change."
  else
    echo "VERDICT: FAIL -- read the classes above against signin-*.txt and toggle-*.txt."
  fi
} | tee -a "$LOG" > "$P/verdict.txt"
say "done"; echo 0 > "$P/rc"
