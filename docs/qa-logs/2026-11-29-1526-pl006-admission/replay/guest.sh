#!/bin/bash
# Guest half of the N-1 proof (vm-owed/n-1-signin-after-hardcore/run.sh), and
# of G-05 (vm-owed/g-05-after-osk-crash/run.sh uses its own copy). Lives in
# /storage/vm-owed-n1/ on a disposable GENERIC_X64 QA guest, so it survives the
# proof's reboots. Prints KEY=value lines; the host masks every line before it
# reaches a file. Reads no credential file.
#
#   guest.sh env                     settings, proxy, routes, ES strings
#   guest.sh offline-net             no default route; TEST-NET-1 routed; resolver black hole
#   guest.sh launch-setup            #1518's dummy NES ROM + ES Debug log (essway stopped)
#   guest.sh signin-begin            ES's cloudOAuthStart (GuiMenu.cpp:8045-8056) + its info poll
#   guest.sh signin-open             ES's openCloudSignIn (ApiSystem.cpp:571-575), then the state
#   guest.sh signin-end              ES's waitCloudSignIn close (ApiSystem.cpp:603) + cancel (GuiMenu.cpp:6714)
#   guest.sh signin-cancel           the cancel alone, after a refused open
#   guest.sh state                   the lifecycle's own records and observation
#   guest.sh hardcore                the key's value in system.cfg
#   guest.sh hardcore-set <0|1>      set_setting (the fallback writer, named in README)
#   guest.sh toggle <enable|disable> ES's OFFLINE ACHIEVEMENTS submit + readback (OfflineToggleObservation.h:230-275)
#   guest.sh webkey                  is the WEB API KEY row compiled in (RA settings row count)
#   guest.sh idle                    wait for /isIdle (D-QA-057)
#   guest.sh launch <rom>            ES's launch through its API (HttpServerThread.cpp:599-626)
#   guest.sh endgame                 the exit hotkey's own execute_kill (input_sense:179)
#   guest.sh tickets                 /run/es-game-retirement, what a launch left
#   guest.sh crash-watch             G-05: window, key log, journal, leftovers, proxy port
#   guest.sh direct-window           G-05's fallback: F-D3-01's direct launch
# set -u removed 2026-11-29: the image's get_setting reads ${3} unguarded (001-functions:131), so every get_setting/set_setting call died under set -u and read empty (N-1 attempt 1)
. /etc/profile >/dev/null 2>&1
LC=/run/raofflineproxy-lifecycle
LINK=/run/cloud_oauth/lifecycle/managed.json
WIN=/usr/bin/cloud-signin-window
BOOT=$(cat /proc/sys/kernel/random/boot_id)

window_procs() { # argv[0] exactly the helper, as cloud_oauth's own reader does
    local d n=0
    for d in /proc/[0-9]*; do
        [ "$(tr '\0' '\n' < "$d/cmdline" 2>/dev/null | head -1)" = "$WIN" ] && n=$((n + 1))
    done
    echo "$n"
}
observe() { # <id>: the module's own read-only observation, one JSON line
    [ -n "$1" ] && /usr/bin/raofflineproxy-lifecycle operation --operation "$1" --boot "$BOOT" 2>&1 | head -3
}
active_id() { jq -r 'select(.boot == "'"$BOOT"'") | .id' "$LC/active-owner.json" 2>/dev/null; }
link_field() { jq -r ".$1" "$LINK" 2>/dev/null; }
info_field() { /usr/bin/cloud_oauth info 2>/dev/null | sed -n "s/^$1=//p"; }

case "${1:-}" in
env)
    echo "BOOT=$BOOT UPTIME=$(cut -d' ' -f1 /proc/uptime)"
    echo "HARDCORE=$(get_setting global.retroachievements.hardcore) OFFLINEPROXY=$(get_setting global.retroachievements.offlineproxy) HARDCORE_WAS=$(get_setting global.retroachievements.offlineproxy.hardcore_was)"
    echo "PROXY_ACTIVE=$(systemctl is-active raofflineproxy.service) PROXY_MARKER=$([ -e /storage/.cache/services/raofflineproxy.conf ] && echo present || echo absent)"
    echo "RA_ENABLED=$(get_setting global.retroachievements) RA_USER_SET=$([ -n "$(get_setting global.retroachievements.username)" ] && echo yes || echo no)"
    echo "SYNC_STARTUP=$(get_setting cloudsaves.startup) SYNC_GAMEEXIT=$(get_setting cloudsaves.gameexit)"
    echo "SIGNIN_TEMPLATE_SHA256=$(sha256sum /usr/lib/systemd/system/cloud-signin-window@.service | cut -c1-64)"
    echo "NSSWITCH_HOSTS=$(grep '^hosts' /etc/nsswitch.conf 2>/dev/null | tr -s ' ')"
    echo "--- ip route"; ip route
    echo "--- recovery-status"; /usr/bin/raofflineproxy-lifecycle recovery-status 2>&1 | head -3
    ;;
offline-net)
    # The provider's page must not load (nothing outside the host), while the
    # host's QA side (10.0.2.2, on-link) and ssh stay up. TEST-NET-1 alone is
    # routed so cloud_oauth's lan_address() (a UDP connect to 192.0.2.1)
    # answers the LAN address, as on a handheld on Wi-Fi: with no route at all
    # it binds 127.0.0.1:8080, the port the offline proxy holds. The resolver
    # override is the one generic-x64-vm-testing.md names, undone at boot.
    dev=$(ip -4 route show default | awk '{for(i=1;i<NF;i++) if($i=="dev"){print $(i+1); exit}}')
    gw=$(ip -4 route show default | awk '{for(i=1;i<NF;i++) if($i=="via"){print $(i+1); exit}}')
    [ -n "$dev" ] || dev=eth0; [ -n "$gw" ] || gw=10.0.2.2
    while ip -4 route show default | grep -q .; do ip route del default || break; done
    ip route replace 192.0.2.0/24 via "$gw" dev "$dev"
    rm -f /run/rocknix/resolv.conf && printf 'nameserver 127.0.0.1\n' > /run/rocknix/resolv.conf
    echo "DEFAULT_ROUTES=$(ip -4 route show default | grep -c .) LAN_ADDRESS=$(python3 -c 'import socket;s=socket.socket(socket.AF_INET,socket.SOCK_DGRAM);s.connect(("192.0.2.1",9));print(s.getsockname()[0])' 2>&1)"
    echo "RESOLVER=$(head -1 /etc/resolv.conf)"
    echo "--- ip route"; ip route
    ;;
launch-setup)
    # The ROM #1518's proof used (run-case.sh:31): 40976 zero bytes with an
    # iNES magic, in the nes system. ES's Info lines need Debug=true, written
    # with essway stopped; the run reboots afterwards so ES lists the ROM.
    mkdir -p /storage/roms/nes
    head -c 40976 /dev/zero > /storage/roms/nes/Bootgame.nes
    printf 'NES\032' | dd of=/storage/roms/nes/Bootgame.nes conv=notrunc 2>/dev/null
    systemctl stop essway
    E=/storage/.config/emulationstation/es_settings.cfg
    grep -q 'name="Debug"' "$E" || sed -i 's#</config>#<bool name="Debug" value="true" />\n</config>#' "$E"
    sync
    echo "ROM_BYTES=$(wc -c < /storage/roms/nes/Bootgame.nes) DEBUG_LINE=$(grep -c 'name="Debug" value="true"' "$E")"
    ;;
signin-begin)
    # ES (GuiMenu.cpp:8045-8053): cancel the previous attempt, then
    # setsid sh -c '/usr/bin/cloud_oauth serve '<backend>' --name '<remote>'
    # --label '<label>' --timeout 900 >/dev/null 2>&1' </dev/null >/dev/null 2>&1 &
    # then poll `cloud_oauth info` (60 x 0.5 s) until STATUS=waiting.
    # `signin-begin debug` (G-05 only) exports CLOUD_SIGNIN_DEBUG=1 into the
    # serve's environment, which the window inherits through the lifecycle's
    # descriptor: it logs each key event to window.log and changes nothing else.
    /usr/bin/cloud_oauth cancel >/dev/null 2>&1
    [ "${2:-}" = debug ] && export CLOUD_SIGNIN_DEBUG=1
    setsid sh -c '/usr/bin/cloud_oauth serve "$0" --name "$1" --label "$2" --timeout 900 >/dev/null 2>&1' \
        dropbox qa-n1-dropbox Dropbox </dev/null >/dev/null 2>&1 &
    st=""
    for i in $(seq 1 60); do
        st=$(info_field STATUS)
        [ "$st" = waiting ] && [ -n "$(info_field URL)" ] && break
        sleep 0.5
    done
    echo "SERVE_STATUS=$st"
    /usr/bin/cloud_oauth info 2>&1 | grep -E '^(STATUS|ON_DEVICE|BROWSER|EXIT_HINT|ADDRESS)='
    ;;
signin-open)
    t0=$(date +%s.%N)
    /usr/bin/cloud_oauth open >/dev/null 2>&1; rc=$?
    t1=$(date +%s.%N)
    sleep 2
    id=$(link_field id)
    echo "OPEN_RC=$rc OPEN_SECONDS=$(awk -v a="$t0" -v b="$t1" 'BEGIN{printf "%.1f", b-a}')"
    echo "TICKET_ID=$id TICKET_CANCELLED=$(link_field cancelled)"
    echo "OWNER_DIR=$([ -n "$id" ] && [ -d "$LC/owners/$id" ] && echo yes || echo no)"
    echo "WINDOW_PROCS=$(window_procs) BROWSER=$(info_field BROWSER) STATUS=$(info_field STATUS)"
    echo "UNITS=$(systemctl list-units --all --no-legend 'cloud-signin-window@*' 'raofflineproxy-browser-owner@*' 2>/dev/null | awk '{print $1":"$3":"$4}' | tr '\n' ' ')"
    echo "--- cloud_sync.log, cloud_oauth's last lines"
    grep 'cloud_oauth' /var/log/cloud_sync.log 2>/dev/null | tail -4
    ;;
signin-end)
    # What ES runs once the window is gone (ApiSystem::waitCloudSignIn), then
    # the cancel it runs when the sign-in page is left.
    id=$(link_field id)
    /usr/bin/cloud_oauth close >/dev/null 2>&1; echo "CLOSE_RC=$?"
    term=""
    for i in $(seq 1 60); do
        o=$(observe "$id")
        term=$(printf '%s\n' "$o" | jq -r '.terminal' 2>/dev/null)
        [ "$term" = true ] && break
        sleep 1
    done
    echo "OP_TERMINAL_AFTER_CLOSE=$term"
    echo "OP=$(observe "$id")"
    /usr/bin/cloud_oauth cancel >/dev/null 2>&1; echo "CANCEL_RC=$?"
    echo "WINDOW_PROCS=$(window_procs) LEFT_AUTHORIZE=$(pgrep -f 'rclone authoriz[e]' | wc -l) LEFT_SERVE=$(pgrep -f 'cloud_oaut[h] serve' | wc -l)"
    ;;
signin-cancel)
    # A refused open leaves nothing for `close`; ES's next step is the cancel.
    /usr/bin/cloud_oauth cancel >/dev/null 2>&1; echo "CANCEL_RC=$?"
    echo "WINDOW_PROCS=$(window_procs) LEFT_AUTHORIZE=$(pgrep -f 'rclone authoriz[e]' | wc -l) LEFT_SERVE=$(pgrep -f 'cloud_oaut[h] serve' | wc -l)"
    ;;
crash-watch)
    # After the keyboard's enter (G-05): the window, its key log, the crash's
    # trace in the journal, leftovers, and whether the proxy listens again.
    echo "WINDOW_PROCS=$(window_procs) BROWSER=$(info_field BROWSER) STATUS=$(info_field STATUS)"
    echo "KEY_LINES=$(grep -c 'key ' /var/run/cloud_oauth/window.log 2>/dev/null) RETURN_LINES=$(grep -c 'key ? (65293)' /var/run/cloud_oauth/window.log 2>/dev/null)"
    echo "LEFT_AUTHORIZE=$(pgrep -f 'rclone authoriz[e]' | wc -l) LEFT_SERVE=$(pgrep -f 'cloud_oaut[h] serve' | wc -l) LEFT_OAUTH=$(pgrep -f 'cloud_oaut[h]' | wc -l)"
    echo "PROXY_ACTIVE=$(systemctl is-active raofflineproxy.service) PROXY_LISTENING=$(awk 'NR>1 && $2=="0100007F:1F90" && $4=="0A"{f=1} END{print f?"yes":"no"}' /proc/net/tcp)"
    echo "--- window.log tail (key lines collapsed)"
    grep -v 'key ' /var/run/cloud_oauth/window.log 2>/dev/null | tail -12
    echo "--- journal: crash, core, helper unit"
    journalctl -b --no-pager 2>/dev/null | grep -i -E 'segfault|SIGSEGV|core dump|dumped core|cloud-signin-window@|stack' | tail -12
    ;;
direct-window)
    # G-05's fallback only, F-D3-01's launch: a local test page on
    # 127.0.0.1:8765 (the window always permits localhost), the helper started
    # directly with the sway session's environment -- no cloud_oauth, no
    # BrowserLease, no lifecycle owner.
    mkdir -p /tmp/osk /var/run/cloud_oauth && mv /tmp/index.html /tmp/osk/ 2>/dev/null
    ( cd /tmp/osk && nohup python3 -m http.server 8765 --bind 127.0.0.1 >/tmp/osk-http.log 2>&1 & )
    sleep 2
    sess=$(for u in /run/user/* /var/run/*; do for d in "$u"/wayland-*; do case "$d" in *.lock) ;; *) [ -e "$d" ] && { echo "$u $(basename "$d")"; exit 0; }; esac; done; done)
    set -- $sess
    XDG_RUNTIME_DIR=$1 WAYLAND_DISPLAY=$2 GDK_BACKEND=wayland CLOUD_SIGNIN_DEBUG=1 \
        nohup "$WIN" 'http://127.0.0.1:8765/' '127.0.0.1' --exit-hint '' >/var/run/cloud_oauth/window.log 2>&1 &
    echo "DIRECT_WINDOW_PID=$! SESSION=$sess"
    ;;
state)
    id=$(active_id)
    echo "HARDCORE=$(get_setting global.retroachievements.hardcore) OFFLINEPROXY=$(get_setting global.retroachievements.offlineproxy) PROXY_ACTIVE=$(systemctl is-active raofflineproxy.service)"
    echo "ACTIVE_OWNER=$id OWNER_PHASE=$(jq -r '.phase' "$LC/owners/$id/state.json" 2>/dev/null) OWNER_MODE=$(jq -r '.request.mode' "$LC/owners/$id/state.json" 2>/dev/null)"
    echo "OWNER_PREFERENCE=$(jq -c '.preference // .disabled_values // .enabled_values' "$LC/owners/$id/state.json" 2>/dev/null)"
    echo "OP=$(observe "$id")"
    echo "OWNERS=$(ls "$LC/owners" 2>/dev/null | tr '\n' ' ')"
    # No lock probe here: a momentary exclusive flock on admission.lock would
    # itself refuse a launch that took its shared lock in that instant.
    echo "TRANSITION=$([ -e "$LC/transition.json" ] && echo present || echo absent)"
    echo "BROWSER_PERMIT=$(jq -r '.permit' "$LC/owners/$id/browser.json" 2>/dev/null) LINK_ID=$(link_field id) LINK_CANCELLED=$(link_field cancelled)"
    echo "RECOVERY=$(/usr/bin/raofflineproxy-lifecycle recovery-status 2>&1 | head -1)"
    ;;
hardcore)
    echo "HARDCORE=$(get_setting global.retroachievements.hardcore)"
    ;;
hardcore-set)
    set_setting global.retroachievements.hardcore "$2"
    echo "HARDCORE=$(get_setting global.retroachievements.hardcore)"
    ;;
toggle)
    # ES: raofflineproxy-ctl toggle <action> --operation <id> --boot <boot>,
    # then raofflineproxy-ctl operation ... until terminal within 20 s.
    id=$(python3 -c 'import secrets; print(secrets.token_hex(16))')
    /usr/bin/raofflineproxy-ctl toggle "$2" --operation "$id" --boot "$BOOT" > /tmp/vmowed-toggle.out 2>&1; rc=$?
    echo "TOGGLE_ACTION=$2 TOGGLE_ID=$id TOGGLE_SUBMIT_RC=$rc"
    head -3 /tmp/vmowed-toggle.out
    term=""
    for i in $(seq 1 36); do
        o=$(/usr/bin/raofflineproxy-ctl operation --operation "$id" --boot "$BOOT" 2>&1 | head -1)
        term=$(printf '%s\n' "$o" | jq -r '.terminal' 2>/dev/null)
        [ "$term" = true ] && break
        sleep 0.5
    done
    echo "TOGGLE_TERMINAL=$term TOGGLE_OUTCOME=$(printf '%s\n' "$o" | jq -r '.outcome' 2>/dev/null)"
    echo "TOGGLE_OP=$o"
    echo "HARDCORE=$(get_setting global.retroachievements.hardcore) OFFLINEPROXY=$(get_setting global.retroachievements.offlineproxy) PROXY_ACTIVE=$(systemctl is-active raofflineproxy.service)"
    ;;
webkey)
    echo "WEBKEY_ROW=$(grep -c 'WEB API KEY' /usr/bin/emulationstation)"
    ;;
idle)
    for i in $(seq 1 90); do
        curl -s --max-time 2 http://127.0.0.1:1234/isIdle | grep -q true && { echo "IDLE_AFTER=${i}s"; exit 0; }
        sleep 1
    done
    echo "IDLE_AFTER=never"
    ;;
launch)
    # ES's own launch (ViewController::launch -> FileData::launchGame ->
    # LaunchRetirement ticket -> runemu.sh), asked through its API.
    rom=$2
    rm -f /var/log/exec.log /tmp/launch_error.log /var/log/es_launch_stderr.log
    j0=$(date '+%Y-%m-%d %H:%M:%S')
    code=$(curl -s -o /dev/null -w '%{http_code}' --max-time 5 -X POST --data "$rom" http://127.0.0.1:1234/launch)
    echo "LAUNCH_HTTP=$code"
    seen=no
    for i in $(seq 1 60); do
        pgrep -af 'retroarc[h]' | grep -qF "$rom" && { seen=retroarch; break; }
        [ -s /tmp/launch_error.log ] && { seen=refusal-file; break; }
        journalctl -t runemu --since "$j0" --no-pager 2>/dev/null | grep -q 'admission refused' && { seen=refusal-journal; break; }
        sleep 0.5
    done
    sleep 2
    echo "LAUNCH_SEEN=$seen RETROARCH_UP=$(pgrep -af 'retroarc[h]' | grep -cF "$rom") RUNEMU_UP=$(pgrep -f 'runem[u].sh' | wc -l)"
    echo "EXEC_LOG=$([ -s /var/log/exec.log ] && echo written || echo none) LAUNCH_ERROR=$(head -1 /tmp/launch_error.log 2>/dev/null)"
    echo "--- runemu journal"; journalctl -t runemu --since "$j0" --no-pager 2>/dev/null | tail -4
    echo "--- runemu stderr"; tail -4 /var/log/es_launch_stderr.log 2>/dev/null
    echo "--- es_log managed launch"; grep -E 'managed launch|retirement' /var/log/es_log.txt 2>/dev/null | tail -4
    ;;
endgame)
    t=$(date '+%Y-%m-%d %H:%M:%S')
    eval "$(sed -n "/^execute_kill()/,/^}/p" /usr/bin/input_sense)"
    execute_kill
    for i in $(seq 1 60); do
        [ "$(pgrep -f 'retroarc[h]' | wc -l)" = 0 ] && [ "$(pgrep -f 'runem[u].sh' | wc -l)" = 0 ] && break
        sleep 0.5
    done
    if [ "$(pgrep -f 'retroarc[h]' | wc -l)" != 0 ]; then
        # execute_kill found no /tmp/.process-kill-data: TERM RetroArch by pid.
        echo "ENDGAME_FALLBACK=term-by-pid"
        for p in $(pgrep -f '^/usr/bin/retroarc[h]'); do kill -TERM "$p"; done
        for i in $(seq 1 30); do [ "$(pgrep -f 'retroarc[h]|runem[u].sh' | wc -l)" = 0 ] && break; sleep 0.5; done
    fi
    sleep 3
    echo "GAME_GONE=$([ "$(pgrep -f 'retroarc[h]|runem[u].sh' | wc -l)" = 0 ] && echo yes || echo no)"
    echo "--- es_log managed launch"; grep -E 'managed launch|retirement' /var/log/es_log.txt 2>/dev/null | tail -3
    ;;
tickets)
    echo "TICKET_FILES=$(find /run/es-game-retirement -type f 2>/dev/null | tr '\n' ' ')"
    for f in $(find /run/es-game-retirement -type f -name '*.json' 2>/dev/null); do
        echo "--- $f"; head -c 600 "$f"; echo
    done
    ;;
pl006-mount)
    # #1526 PL-006: the edited lifecycle_observe and lifecycle_owner, compiled
    # here by the guest's own python and bind-mounted over the files this
    # image actually imports (it ships compiled modules only). /tmp/pl006 holds
    # the two .py files the host copied; a reboot drops the mounts and /tmp.
    for m in lifecycle_observe lifecycle_owner; do
        f=$(python3 -I -c "import importlib.util as u; print(u.find_spec('raofflineproxy.$m').origin)") || { echo "PL006_FIND_$m=failed"; exit 1; }
        [ -n "$f" ] && [ -f "$f" ] || { echo "PL006_FIND_$m=missing"; exit 1; }
        while grep -q " $f " /proc/mounts; do umount "$f" || break; done
        echo "PL006_IMAGE_$m=$f $(sha256sum "$f" | cut -c1-16)"
        python3 -I -c "import py_compile; py_compile.compile('/tmp/pl006/$m.py', cfile='/tmp/pl006/$m.pyc', dfile='$f', doraise=True)" || { echo "PL006_COMPILE_$m=failed"; exit 1; }
        mount --bind "/tmp/pl006/$m.pyc" "$f" || { echo "PL006_MOUNT_$m=failed"; exit 1; }
        echo "PL006_MOUNTED_$m=$(sha256sum "$f" | cut -c1-16)"
    done
    python3 -I -c "import inspect, raofflineproxy.lifecycle_observe as o; print('PL006_OBSERVE_ADMISSION=' + ('yes' if 'admission' in inspect.signature(o.observe).parameters else 'no'))"
    python3 -I -c "import raofflineproxy.lifecycle_owner as w; print('PL006_SUBMIT_ADMISSION=' + ('yes' if 'admission' in repr(w.submit.__code__.co_consts) + repr(w.submit.__code__.co_names) else 'no'))"
    echo "PL006_PROXY_PROCS=$(pgrep -f 'python3.*raofflineproxy' | wc -l)"
    ;;
*)
    echo "usage: see the header" >&2; exit 64 ;;
esac
