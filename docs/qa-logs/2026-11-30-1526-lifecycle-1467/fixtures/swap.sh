#!/bin/bash
# Guest side, #1526/#1467: bind a set of proxy modules and scripts over the
# image's, or take those binds off again. QA guest only.
#   swap.sh on <dir>    <dir> holds *.py (compiled here) and bin/<script>
#   swap.sh off
#   swap.sh show
set -o pipefail
pkg=/usr/lib/python3.14/site-packages/raofflineproxy
modules="lifecycle_observe lifecycle_owner lifecycle_systemd lifecycle_browser rom_browser"
scripts="/usr/bin/raofflineproxy-ctl /usr/libexec/raofflineproxy-lifecycle-settings"
targets() { for m in $modules; do echo "$pkg/$m.pyc"; done; for s in $scripts; do echo "$s"; done; }
mounted() { awk -v t="$1" '$5 == t { found = 1 } END { exit !found }' /proc/self/mountinfo; }
private() {
    python3 - "$1" <<'PY'
import ctypes, os, sys
libc = ctypes.CDLL(None, use_errno=True)
MS_PRIVATE = 1 << 18
if libc.mount(None, sys.argv[1].encode(), None, MS_PRIVATE, None) != 0:
    raise SystemExit('private %s: %s' % (sys.argv[1], os.strerror(ctypes.get_errno())))
PY
}
case "${1:-}" in
    on)
        dir=${2:?dir}
        [ -f /run/qa1467-swap ] && { echo "already swapped"; exit 1; }
        for t in $(targets); do mounted "$t" && { echo "already a mount: $t"; exit 1; }; done
        mkdir -p "$dir/pyc" || exit 1
        for m in $modules; do
            # The image's py_compile writes beside the source whatever cfile
            # says; take the path it returns.
            out=$(cd "$dir" && python3 -c 'import py_compile, sys; print(py_compile.compile(sys.argv[1], doraise=True))' "$m.py") &&
                [ -f "$dir/$out" ] && mv -f "$dir/$out" "$dir/pyc/$m.pyc" || exit 1
        done
        : > /run/qa1467-swap || exit 1
        for m in $modules; do
            echo "$pkg/$m.pyc" >> /run/qa1467-swap
            mount --bind "$dir/pyc/$m.pyc" "$pkg/$m.pyc" && private "$pkg/$m.pyc" || exit 1
        done
        for s in $scripts; do
            src="$dir/bin/${s##*/}"
            echo "$s" >> /run/qa1467-swap
            chmod 755 "$src" && mount --bind "$src" "$s" && private "$s" || exit 1
        done
        for m in $modules; do cmp -s "$dir/pyc/$m.pyc" "$pkg/$m.pyc" || { echo "not in place: $m"; exit 1; }; done
        for s in $scripts; do cmp -s "$dir/bin/${s##*/}" "$s" || { echo "not in place: $s"; exit 1; }; done
        python3 -c 'import raofflineproxy.lifecycle_owner, raofflineproxy.lifecycle_observe, raofflineproxy.lifecycle_systemd' || exit 1
        echo "swapped: $(wc -l < /run/qa1467-swap) binds"
        ;;
    off)
        [ -f /run/qa1467-swap ] || { echo "nothing swapped"; exit 0; }
        while read -r t; do
            if mounted "$t"; then umount "$t" || exit 1; fi
            mounted "$t" && { echo "still a mount: $t"; exit 1; }
        done < /run/qa1467-swap
        rm -f /run/qa1467-swap
        echo "unswapped"
        ;;
    show)
        for t in $(targets); do printf '%s %s %s\n' "$(mounted "$t" && echo bound || echo image)" "$(sha256sum "$t" | cut -c1-16)" "$t"; done
        ;;
    *) echo "usage: swap.sh on <dir> | off | show" >&2; exit 64 ;;
esac
