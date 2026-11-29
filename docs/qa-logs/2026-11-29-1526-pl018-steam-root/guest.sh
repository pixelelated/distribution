#!/bin/bash
# #1526 PL-018, the guest half: the installer's own steam_root_layout (extracted from the
# edited Install Steam.sh, identical in the image's), its plan, verify and link steps in the
# old order (FEX's /storage/.local/share/fex-emu made between verify and link) and the new
# (link, then FEX's folder). Only what this script made is removed afterwards.
set -u
F=/tmp/pl018/install-steam.sh
STEAM=/storage/.local/share/Steam; STEAM_GAMES_ROOT=/storage/games-internal/roms/steam
eval "$(awk '/^steam_root_layout\(\) \{/{on=1} on{print} on && /^PY_STEAM_ROOT$/{getline; print; exit}' "$F")" || { echo "EXTRACT=failed"; exit 1; }
declare -F steam_root_layout >/dev/null || { echo "EXTRACT=missing"; exit 1; }
state(){ echo "STATE_$1 share=$([ -d /storage/.local/share ] && echo present || echo absent) steam=$([ -L "$STEAM" ] && echo "link->$(readlink "$STEAM")" || { [ -e "$STEAM" ] && echo other || echo absent; }) library=$([ -d "$STEAM_GAMES_ROOT" ] && echo present || echo absent)"; }
undo(){ # remove only what the steps here create, and only when this run found them absent
  [ -L "$STEAM" ] && rm -f "$STEAM"
  rmdir /storage/.local/share/fex-emu /storage/.local/share 2>/dev/null
  [ "$LIB_WAS" = absent ] && rmdir "$STEAM_GAMES_ROOT" 2>/dev/null; true; }
state start
[ -d /storage/.local/share ] && { echo "FRESH=no (/storage/.local/share exists; not a fresh device's layout)"; exit 1; }
[ -e "$STEAM" ] && { echo "FRESH=no ($STEAM exists)"; exit 1; }
LIB_WAS=$([ -d "$STEAM_GAMES_ROOT" ] && echo present || echo absent); echo "FRESH=yes library_was=$LIB_WAS"
run_order(){ # <old|new>
  local plan rc
  plan=$(steam_root_layout inspect 2>&1) || { echo "ORDER_$1 inspect failed: $plan"; return 1; }
  STEAM_ROOT_PLAN=$plan steam_root_layout verify 2>&1 | sed "s/^/ORDER_$1 verify: /"; rc=${PIPESTATUS[0]}; echo "ORDER_$1 VERIFY_RC=$rc"
  if [ "$1" = old ]; then
    mkdir -p /storage/.local/share/fex-emu; echo "ORDER_$1 made /storage/.local/share/fex-emu (what FEX's preparation makes)"
    STEAM_ROOT_PLAN=$plan steam_root_layout link 2>&1 | sed "s/^/ORDER_$1 link: /"; rc=${PIPESTATUS[0]}
  else
    STEAM_ROOT_PLAN=$plan steam_root_layout link 2>&1 | sed "s/^/ORDER_$1 link: /"; rc=${PIPESTATUS[0]}
    mkdir -p /storage/.local/share/fex-emu; echo "ORDER_$1 made /storage/.local/share/fex-emu after the link"
  fi
  echo "ORDER_$1 LINK_RC=$rc"; state "after_$1"
}
run_order old; undo; state after_undo
run_order new; undo; state end
