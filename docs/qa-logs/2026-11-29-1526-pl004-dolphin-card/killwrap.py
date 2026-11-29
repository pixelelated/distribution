"""Run dolphin-save-paths and die abruptly before its Nth state-changing call.

Test-only. Usage: python3 -I -S -B killwrap.py <script> <N> <script args...>
os._exit(137) runs no finally block and no cleanup, like SIGKILL or a power
cut between two system calls. Nothing in the product script is changed.
"""
import os
import sys

script, limit = sys.argv[1], int(sys.argv[2])
sys.argv = [script, *sys.argv[3:]]
_write = os.write
count = 0


def guard(name, function):
    def wrapped(*args, **kwargs):
        global count
        count += 1
        if count == limit:
            shown = " ".join(str(a) for a in args if not isinstance(a, (bytes, memoryview, bytearray)))
            _write(2, ("KILLED before event %d: %s %s\n" % (count, name, shown)).encode())
            os._exit(137)
        return function(*args, **kwargs)
    return wrapped


for name in ("mkdir", "rmdir", "unlink", "symlink", "write", "fsync", "sendfile", "copy_file_range",
             "chmod", "utime", "replace", "rename"):
    if hasattr(os, name):
        setattr(os, name, guard("os." + name, getattr(os, name)))

namespace = {"__name__": "dolphin_save_paths_under_test", "__file__": script}
with open(script, "rb") as stream:
    exec(compile(stream.read(), script, "exec"), namespace)
namespace["rename"] = guard("renameat2", namespace["rename"])
code = namespace["main"]()
_write(2, ("COMPLETED after %d events\n" % count).encode())
sys.exit(code)
