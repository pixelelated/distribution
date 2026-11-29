# #1526 PL-048 and PL-052: the boot's settings check takes the copy the interface would, and reads comments as nothing

**Can this be done on the VM?** Yes. `chksysconfig verify` and `backup` are shell functions. They act on files under one folder, and the build host can create every state they meet: a cut live file, a whole `.tmp`, a record, a comment line, and a rename that fails. The functions are lifted out of the script the way `tools/last-good-scripts-test` lifts them. They are run with the image's own applets first on `PATH`: busybox `tr head wc cmp tail mv cat rm sed awk stat chmod`, and the image's GNU grep (`inputs.txt`). A boot of the rebuilt image will tick the checkboxes on #1526. Nothing ran on a handheld or in a person's cloud.

**Where it ran.** The build host, 2026-11-29 at 15:08 UTC. The fix is `53f7c884af` on `feature/m7-audit-fixes-20261129`.

| Case | The round's `chksysconfig` | The fix |
| --- | --- | --- |
| PL-048 1: live file cut after an `=` (still passes `valid()`), the start of a whole `.tmp`, beside an older record | `.tmp` swept; the keys past the cut are lost | the `.tmp` is put in place, and the log says so |
| PL-048 2: live file cut mid-key, the start of a whole `.tmp`, beside a good record | the record is restored and the `.tmp` swept | the `.tmp`, as the interface's `chooseConfig` takes it |
| PL-048 3: empty live file, a whole `.tmp`, a good record | the record | the `.tmp`, as the interface takes it |
| PL-048 4: a damaged live file that is not the `.tmp`'s start | the record | the record (unchanged) |
| PL-048 5: a live file ending in a line end, which a longer `.tmp` begins with | the live file | the live file (unchanged: a cut at a line end cannot be told from a shorter file) |
| PL-048 6: the `.tmp` cannot be moved into place, beside a good record | `.tmp` lost: the restore wrote through it and `put()` removed it | the `.tmp` is kept; no restore writes through it |
| PL-064 (unchanged): cut live file, no record, a whole `.tmp` | the `.tmp` | the `.tmp` |
| PL-052 1: `system.cfg` with a comment and an indented line, beside an older record | the older record is restored over the session's settings | left as it is |
| PL-052 2: the shutdown's backup of that file | refused | recorded |
| PL-052 3 (unchanged): a kept line with no `=` | the record is restored | the record is restored |

The round's script gets 6 of 10 wrong (`old.txt`); the fix gets 0 of 10 (`new.txt`).

**The rest of the suite.** `tools/last-good-scripts-test` carries the same cases in section y4. On the fix branch it passed 1307 checks with 0 failures, at 15:06 UTC. One existing case had asserted the boot's old order: a cut prefix of the `.tmp` beside a good record took the record, which disagrees with the interface. That case now uses a damaged live file that is not the `.tmp`'s start, and the interface's order is asserted alongside it.

**What the fix does not do.** The boot, the shell's writers and the interface still have three separate tests of whether a file is usable:

- The boot's `valid()` requires the hostname line, text bytes, and `key=value` on every kept line.
- The interface's `isUsableKeyValues` needs one `key=value` line.
- The shell's `settings_base` asks only for a final line end.

The fix makes the boot agree with the interface wherever the boot could otherwise destroy a copy the interface would choose. It does not merge the three tests into one. That merge is the remaining part of PL-048's acceptance ("one definition") and stays open on #1526.
