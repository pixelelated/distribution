# #1526 PL-025, PL-026, PL-027, PL-028, PL-050 and PL-071: launch tickets and offline achievements

**Can this be done on the VM?** The logic can, and it was proven on the build host. `tools/last-good-scripts-test` sections ai to an run the real code:
- the real `game_retirement` and the head of `runemu.sh` (section ai);
- the ctl against the pinned, patched client on the virtual clock (section aj);
- the patched client's own functions (`hash_candidates_for_manual_cache`, `SystemdAdapter.commit_disabled`, `submit`/`observe`/`process_owner`, `revoke_close`).

Only systemd's answers, the cgroup root, `manager()` and the native hash are stood in, and each section says which. The guest runs are owed on the rebuilt image, with the steps in the agent's report (below). Nothing ran on a handheld or in a person's cloud.

**The fixes.** By an agent on `feature/m7-mediums-launch-ra`, cut from the fix branch at `4260f1c848`. Each commit message carries the defect, the fix, the test, the old and new results and the `Already written:` line.

| Item | Commit | The change |
| --- | --- | --- |
| PL-050 | `d013c77747` | `runemu.sh` claims its ticket after admission, and every refusal before the game starts calls the new `game_retirement cancel`. It ends a ticket only when nothing entered it. `retire` answers NOT_STARTED on the same proof, and a failed `begin` takes back what it made. |
| PL-027 | `2fef925c20` | The ctl's `topup-retry` counts top-ups that did not finish. A link's return with nothing played still runs an owed attempt once its backoff has passed: 30 minutes, then 1, 2 and at most 4 hours. |
| PL-026 | `4d062da570` | Proxy patch 041: a single-ROM ZIP's entry is unpacked into `/tmp` only when it fits in half of the free space, and on a RAM filesystem also in half of MemAvailable. A larger entry is a hash failure, skipped. |
| PL-071 | `c0fc1885a3` | Proxy patch 042 and `raofflineproxy-lifecycle-settings commit-off`: turning offline achievements off keeps a HARDCORE MODE ON chosen while they were on (D-RA-058). |
| PL-025 | `c8b4eec48d` | Proxy patch 043: an operation whose owner never started ends REFUSED (`start`), only on proof the owner cannot act. A late owner reads the ended state under its lock and does nothing. |
| PL-028 | `252a813cee` | Proxy patch 044: a sign-in window's close goes on to its retried readback when the helper already exited or never attached. The unit must still read empty before anything is restored. |

**The runs.** The agent's runs, re-read by OS coordination after both had ended (the times are the output files'):

| | The control (`BASE_REF=4260f1c848 --old`) | The fix |
| --- | --- | --- |
| Sections ai to an | 15 FAIL: ai 3, aj 4, ak 2, al 1, am 3, an 2. Each is a case the fix exists for. | 30 PASS |
| The whole suite | 1331 PASS, 15 FAIL (`final-old.out`, 22:59:59 UTC) | 1346 PASS, 0 FAIL, PASSED (`final-fix.out`, 22:50:30 UTC) |

**After the merge** (`62f4d5c5dd`):
- Batch 6 on the merged head passed sections ai to an. Its one failure was PL-037's floor case, a same-size save flake fixed by `88572c9f51`.
- Batch 7 on the fix branch's head `ea2fa7520f` ran the whole suite: 1360 PASS, 0 FAIL, rc 0, rc file 23:57:35 UTC. All 30 of these sections' checks passed.

The guard cases pass on both:
- ai: C, D and E;
- aj: a finished run owes nothing;
- ak: a 1 MiB entry is hashed;
- al: an untouched hardcore comes back;
- am: the queued job and the held lock;
- an: the deadline read and a foreign process.

Patch replay applies every patch on GENERIC_X64 (and on H700 for 044). The section lines from both runs are in this folder.

**Behaviour to know.**
- **PL-050:** the interface still reads a refused launch as not retired, because its `finish` fails; the next launch's `clear` now answers CLEAR. The ES side of that is PL-061's, which an agent is working on.
- **PL-026 gives up** a single-ROM ZIP bigger than half the free RAM (a large DS ROM, a zipped disc image). The scan skips it where it was attempted before. The cost per ZIP is one statvfs and two short `/proc` reads. Not measured on a device.
- **PL-071** cannot restore a HARDCORE MODE ON that a disable already turned off before this fix: nothing recorded it. Turning hardcore on and off again while offline achievements are on reads as untouched (D-RA-058).
- **PL-027:** a record that cannot be read owes one attempt. The stamp a failed top-up left before this fix is read as owed once.

**Owed on the rebuilt image** (the agent's VM steps, carried into #1526's report):
- PL-050: a launch during an offline achievements change, then a launch after it.
- PL-027: a failed top-up, then the link's return with nothing played.
- PL-071: the toggle with HARDCORE MODE turned on between.
- PL-025: the owner unit masked for one toggle.
- PL-028: a sign-in window closed after its helper exited.
- `tools/emulator-exit-test` and `tools/time-to-play` on the image.
