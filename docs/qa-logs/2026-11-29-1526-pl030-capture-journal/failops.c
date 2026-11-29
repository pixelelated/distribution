/* #1526 PL-030 test shim: an append-open of a path containing "/.ops." fails
 * with ENOSPC, as on a full card; every other open goes through. bash opens a
 * `>>` redirection with the exported open, so a preload reaches it. */
#define _GNU_SOURCE
#include <dlfcn.h>
#include <errno.h>
#include <fcntl.h>
#include <stdarg.h>
#include <string.h>
static int refuse(const char *p, int flags) { return p && strstr(p, "/.ops.") && (flags & O_APPEND); }
#define WRAP(name, ...) \
int name(const char *p, int flags, ...) { \
    static int (*real)(const char *, int, ...); mode_t m = 0; \
    if (flags & (O_CREAT | O_TMPFILE)) { va_list a; va_start(a, flags); m = va_arg(a, mode_t); va_end(a); } \
    if (!real) real = dlsym(RTLD_NEXT, #name); \
    if (refuse(p, flags)) { errno = ENOSPC; return -1; } \
    return real(p, flags, m); }
WRAP(open)
WRAP(open64)
int openat(int d, const char *p, int flags, ...) {
    static int (*real)(int, const char *, int, ...); mode_t m = 0;
    if (flags & (O_CREAT | O_TMPFILE)) { va_list a; va_start(a, flags); m = va_arg(a, mode_t); va_end(a); }
    if (!real) real = dlsym(RTLD_NEXT, "openat");
    if (refuse(p, flags)) { errno = ENOSPC; return -1; }
    return real(d, p, flags, m);
}
