#!/bin/bash
# #1526 PL-022: run a mangohud recipe's pre_configure_target over the pinned mangohud source, the way
# scripts/build would reach it, and print the subprojects it left. Usage: stage.sh <package.mk> <out dir>
MK="$1"; OUT="$2"; S=/workspace/tmp/rocknix-session/pl-022
rm -rf "$OUT"; mkdir -p "$OUT" || exit 2
tar -xzf /workspace/cache/rocknix-sources/mangohud/mangohud-992103e4fb744897826de04ea00a2f71e7018214.tar.gz -C "$OUT" || exit 2
PKG_BUILD=$(ls -d "$OUT"/MangoHud-*); [ -n "$PKG_BUILD" ] || exit 2
PKG_DIR=/workspace/repos/rocknix.worktrees/m7-audit-fixes-20261129/projects/ROCKNIX/packages/apps/mangohud
SOURCES=$S/sources
die() { echo "DIE: $*" >&2; exit 1; }
fn=$(awk '/^pre_configure_target\(\) *\{/{p=1} p{print} p&&/^\}/{exit}' "$MK")
eval "$fn" || exit 2
pre_configure_target > "$OUT/log" 2>&1; rc=$?
echo "rc=$rc"
for d in imgui-1.91.6 implot-0.16 spdlog-1.14.1; do
  [ -f "$PKG_BUILD/subprojects/$d/meson.build" ] && echo "ok   $d/meson.build" || echo "MISSING $d/meson.build"
done
ls "$PKG_BUILD/subprojects/packagecache" 2>/dev/null | tr '\n' ' '; echo
