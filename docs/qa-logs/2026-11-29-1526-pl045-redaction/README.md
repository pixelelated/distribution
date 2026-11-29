# #1526 PL-045: a credential value with a space, a quote, & or ; is redacted whole

**Can this be done on the VM?** Yes. `redact_credentials` is a shell function run by the image's busybox `sed`. It is lifted out of `001-functions` and fed text lines on the build host, with that busybox first on `PATH`. No guest is needed, because the function reads only its input. Nothing ran on a handheld or in a person's cloud.

**Where it ran.** The build host, 2026-11-29 from 14:45 to 14:51 UTC. The image busybox comes from build 29's GENERIC_X64 build root; its path is in `inputs.sha256`. The fix is `7acab3db42` on `feature/m7-audit-fixes-20261129`.

`test.sh` builds ten vectors at run time from parts, so no line of it is shaped like a credential. It runs the function from the file it is given. The vectors are:

- a value with a space;
- a value with a quote;
- a value with `&` and `;`;
- an indented `export` line;
- a URL whose value ends at the next parameter;
- a `--password` argument;
- a quoted value;
- an empty value;
- a line that only looks like a key;
- `devpassword=...&softname=`, the `&name=` exclusion.

| | The round's function | The fix |
| --- | --- | --- |
| Vectors wrong | 4 of 10 (`old.txt`) | 0 of 10 (`new.txt`) |
| The four the round got wrong | the tail of a value after its first space, quote, `&` or `;` was printed | redacted to the end of the line |

The outputs are filtered with the masking `sed` from `engineering-practices.md` before they were written here. Each `WRONG` line therefore shows where the value leaked, and not the vector's text.

**The rest of the suite.** `tools/last-good-scripts-test` passed in full on the fix branch at `65f1a1ab0f`: 1299 PASS, 0 FAIL. That includes #307 PL-040's case, which needs a value to end at the `&` that starts a URL's next parameter. The first cut of this rule failed that case, and that failure is why the `&name=` exclusion exists.

**Still open on #1526.**

- One vector list shared with the interface's `maskSecrets`, so the two redactors are judged by the same cases.
- The rebuilt image, before PL-045's checkbox is ticked from it.
