# Forward audit -- the fixes to #1526

**Auditor:** Code Auditor skill (OS work coordination)
**Date:** 2026-11-30
**Subject:** the fixes since the audited round: distribution `ab3dc40407..7be4c16e28`, ES `3582ac97ce..c2b04fb0e`
**Spec:** `seats/punch-list-items.md` (#1526's items and their Phase 7 rows)

---

## Findings index (the seats' own severities; unverified until § Verification)

Generated from the 13 seat outputs (`/workspace/tmp/rocknix-session/audit-fixes/findings.tsv`): 198 findings, 4 High, 76 Medium, 117 Low. Every call: `outcome=success`, identity PASS, effort PASS.

| packet | id | sev | category | item | title |
|---|---|---|---|---|---|
| fx-dist-01f-claude | C-DIST1-01 | Medium | Correctness | PL-006 | An admission still re-derives "finished" from live state; only the flag comparison is gone |
| fx-dist-01f-claude | C-DIST1-02 | Low | Correctness | PL-006 | The public observation of a finished operation stays `pending` for good after a HARDCORE change |
| fx-dist-01f-claude | C-DIST1-03 | Medium | Correctness | PL-001 | The `injecting` flag covers only the synchronous delivery of a key |
| fx-dist-01f-claude | C-DIST1-04 | Medium | Upgrade path | PL-004 | A card in both places, even byte-identical, still refuses every GameCube and Wii launch |
| fx-dist-01f-claude | C-DIST1-05 | Low | Upgrade path | PL-004, PL-023 | Three leftover states still end in a both-system refusal that names a hidden file |
| fx-dist-01f-claude | C-DIST1-06 | Low | Data loss | PL-004 | The read-back that licenses removing the original is served from the page cache, and the copy has no bound |
| fx-dist-01f-claude | C-DIST1-07 | Medium | Test gap | PL-071 | PL-071's other half is asserted by the patch and not shown |
| fx-dist-01f-claude | C-DIST1-08 | Low | Correctness | PL-071 | HARDCORE turned ON and then OFF while offline achievements were on comes back ON at the disable |
| fx-dist-01f-claude | C-DIST1-09 | Medium | Correctness | PL-025 | The second admission site does not end an operation whose owner never started |
| fx-dist-01f-claude | C-DIST1-10 | Low | Concurrency | PL-025 | `owner_unit()` derives the owner's unit a second way, from `observe`'s `action` |
| fx-dist-01f-claude | C-DIST1-11 | Low | Build/packaging | PL-022 | The wrap check proves one file name and the unpack uses another |
| fx-dist-01f-claude | C-DIST1-12 | Low | Build/packaging | PL-021 | `BUILDER_VERSION` now holds two kinds of identifier, and nothing proves the change |
| fx-dist-01f-claude | C-DIST1-13 | Low | Build/packaging | PL-020 | A failed status leaves a clean-looking `BUILD_VERSION` behind for a caller that ignores the return |
| fx-dist-01f-claude | C-DIST1-14 | Low | Concurrency | PL-024 | The mDNS reload is a raw SIGHUP with no ordering against the daemon's start |
| fx-dist-01f-claude | C-DIST1-15 | Low | Resource | PL-026 | The ZIP bound is a moving one, taken per entry with no reservation |
| fx-dist-01f-claude | C-DIST1-16 | Low | Upgrade path | PL-072 | The two Tools entries leave the image; the packet does not show them leaving a device that already has them |
| fx-dist-01f-claude | C-DIST1-17 | Low | Upstream fit | PL-073 (deferred) | Every fix adds issue numbers and decision IDs to shipped comments |
| fx-dist-01f-claude | C-DIST1-18 | Low | Test gap | PL-005, PL-021 (and PL-001's o | No test is in this packet, and two items name none anywhere |
| fx-dist-02f-claude | C-DIST2-01 | Medium | Correctness | PL-029 | The top-up's deadlines, named by PL-029, are unchanged |
| fx-dist-02f-claude | C-DIST2-02 | Medium | Correctness | PL-029 (sibling) | The content transfers' stall timer still runs on `SECONDS` |
| fx-dist-02f-claude | C-DIST2-03 | Medium | Player text | PL-035 | A named host counts as "a route of the connection's own" on any non-default route |
| fx-dist-02f-claude | C-DIST2-04 | Medium | Upgrade path | PL-033 | PL-033 implements the opposite of its acceptance, and the trace for devices that ran on the last value is missing |
| fx-dist-02f-claude | C-DIST2-05 | Medium | Data loss | PL-016 | The first-run guard fails open |
| fx-dist-02f-claude | C-DIST2-06 | Medium | Security | PL-014 | PL-014 stops new uploads only; the proof of stripping is a file name |
| fx-dist-02f-claude | C-DIST2-07 | Low | Correctness | PL-002 | Only MATCH is held to the device's system list |
| fx-dist-02f-claude | C-DIST2-08 | Low | Player text | PL-040 (interaction with PL-00 | BIOS that MATCH leaves alone is reported as matching |
| fx-dist-02f-claude | C-DIST2-09 | Low | Correctness | PL-043 | The scan no longer drops `BIOS/README.txt` itself |
| fx-dist-02f-claude | C-DIST2-10 | Low | Resource | PL-003 | Rule 3 now makes one listing per cloud system folder, with errors swallowed and no bound |
| fx-dist-02f-claude | C-DIST2-11 | Low | Correctness | PL-027 | The top-up's count covers only attempts that pass the probe |
| fx-dist-02f-claude | C-DIST2-12 | Low | Correctness | PL-028 | The stop at the foot of the readback loop runs on every path that reaches it |
| fx-dist-02f-claude | C-DIST2-13 | Low | Correctness | PL-071 | A HARDCORE change that ends at OFF is still undone |
| fx-dist-02f-claude | C-DIST2-14 | Low | Correctness | PL-015 | A one-part saves folder now needs permission to list the remote's root |
| fx-dist-02f-claude | C-DIST2-15 | Low | Data loss | PL-036 | Ten folders are kept by name, so a folder named under a stale clock goes first |
| fx-dist-02f-claude | C-DIST2-16 | Low | Upgrade path | PL-034 (sibling) | An empty saves pointer is still read as the default folder while the scripts run it at the root |
| fx-dist-02f-claude | C-DIST2-17 | Low | Correctness | PL-035 (sibling) | The content scripts still decide "no network" their own way |
| fx-dist-02f-claude | C-DIST2-18 | Low | Convention | PL-039 | `MEDIA_DIRS` and the setup note's name remain hand copies |
| fx-dist-03f-claude | C-DIST3-01 | Medium | Data loss | PL-016 | The first-run copy is used up by whichever run finishes first, so a second sync backup mirrors the new card over the cloud |
| fx-dist-03f-claude | C-DIST3-02 | Medium (High if the window rewrites the record on a focus change) | Correctness | PL-008 | A "moved" answer re-types the whole box, which is only safe if the field record changes at page loads and nowhere else |
| fx-dist-03f-claude | C-DIST3-03 | Medium | Upgrade path | PL-033 | PL-033 is resolved in the opposite direction to its acceptance, and a device that ran on the last assignment changes folder at upd |
| fx-dist-03f-claude | C-DIST3-04 | Medium | Correctness | PL-035 | For a remote named by host name, any non-default route counts as "a route of the connection's own" |
| fx-dist-03f-claude | C-DIST3-05 | Medium | Upgrade path | PL-047 | The nesting check is forward-only; folders already nested keep losing settings archives |
| fx-dist-03f-claude | C-DIST3-06 | Medium | Correctness | PL-015 | A one-part folder is now found by listing the remote's root, which a bucket-scoped key may not do |
| fx-dist-03f-claude | C-DIST3-07 | Low | Correctness | PL-047 | `folders_nested` says "not nested" when either folder is the remote's root, and compares case exactly |
| fx-dist-03f-claude | C-DIST3-08 | Low | Security | PL-045 | The redaction still shows the tail of a value that contains `&name=`, and of a `key=value` that is not at the start of its line |
| fx-dist-03f-claude | C-DIST3-09 | Low | Correctness | PL-015 | The bucket refusal has false positives, an unbounded call, and possibly a trailing-slash bypass |
| fx-dist-03f-claude | C-DIST3-10 | Low | Correctness | PL-009 | `phone_failure` indexes `GENERIC_FAILURE` by language where the old code had an English fallback |
| fx-dist-03f-claude | C-DIST3-11 | Low | Test gap | PL-009 | The French pages are made by exact string replacement, which fails silently, and nothing here checks the fragments |
| fx-dist-03f-claude | C-DIST3-12 | Low | Player text | PL-008 | An answer the page cannot parse is retried at every probe, under the "connection" message |
| fx-dist-03f-claude | C-DIST3-13 | Low | Concurrency | PL-008 | The status probe now waits on the input lock, and one batch may hold it for up to 999,999 deletions |
| fx-dist-03f-claude | C-DIST3-14 | Low | Correctness | PL-008 | A touchpad click is not held back when the typing before it was lost |
| fx-dist-03f-claude | C-DIST3-15 | Low | Player text | PL-009 | A non-digit path now gets an empty 404, and digit strings of any length from 1 to 16 still count |
| fx-dist-03f-claude | C-DIST3-16 | Low | Data loss | PL-049 | Two of PL-049's four cited sites have no hunk, and a failed directory flush after the rename leaves the copy behind |
| fx-dist-03f-claude | C-DIST3-17 | Low | Data loss | PL-016 | `accept` writes the marker and the record without the flush PL-049 added next door |
| fx-dist-03f-claude | C-DIST3-18 | Low | Resource | PL-036 | Ten replaced folders are kept by count alone |
| fx-dist-03f-claude | C-DIST3-19 | Low | Convention | none (bears on PL-073) | The fixes add issue numbers and decision IDs to shipped comments, and one comment is separated from its function |
| fx-dist-04f-claude | C-DIST4-01 | Medium | Concurrency | PL-013 | The hotkey's fallback set is the launcher's own helpers once the game has gone |
| fx-dist-04f-claude | C-DIST4-02 | Medium | Data loss | PL-053 | `wifictl` can delete the profile that just connected |
| fx-dist-04f-claude | C-DIST4-03 | Medium | Data loss | PL-013 | A fixed 5 s SIGKILL cannot tell "hung" from "still saving" |
| fx-dist-04f-claude | C-DIST4-04 | Low | Correctness | PL-050 | Only three exits of `runemu.sh` cancel the ticket |
| fx-dist-04f-claude | C-DIST4-05 | Low | Data loss | PL-048 | A `.tmp` beside a cut live file is still swept when the cut is not mid-line |
| fx-dist-04f-claude | C-DIST4-06 | Low | Correctness | PL-052 | `valid()` no longer judges lines outside a-z/0-9, including high-byte fill |
| fx-dist-04f-claude | C-DIST4-07 | Low | Data loss | PL-048 | A kept `.tmp` beside a cut live file that passes `valid()` is not protected |
| fx-dist-04f-claude | C-DIST4-08 | Low | Correctness | PL-050 | `begin`'s take-back covers Python exceptions and one file name only |
| fx-dist-04f-claude | C-DIST4-09 | Low | Security | PL-051 | The evidence bundle still copies the cloud cache's top-level files, and no run is named |
| fx-dist-04f-claude | C-DIST4-10 | Low | Security | PL-053 | A killed attempt's profile for another network stays, with the typed key |
| fx-dist-04f-claude | C-DIST4-11 | Low | Correctness | PL-013 (F-D8-16) | The debounce still runs on the wall clock |
| fx-dist-04f-claude | C-DIST4-12 | Low | Documentation | PL-054 | `hang-policy.conf` promises a trace in the case where the journal cannot be written |
| fx-dist-04f-claude | C-DIST4-13 | Low | Build/packaging | PL-048, PL-052 | New commands in the boot check, with no dependency or shim shown |
| fx-dist-04f-claude | C-DIST4-14 | Low | Documentation | PL-010 | The ES pin's receipts and PL-010's Phase 7 row disagree |
| fx-dist-05f-claude | C-DIST5-01 | Medium | Upgrade path | PL-059 | A start record the earlier installer wrote is still held on every run, with no way out |
| fx-dist-05f-claude | C-DIST5-02 | Low | Correctness | PL-059 | The recorded pid and start time never retire anything; an interruption in the same boot still needs a restart |
| fx-dist-05f-claude | C-DIST5-03 | Medium | Correctness | PL-017 | Backslash-named members are still an exact pin, so one renamed library stops every fresh install |
| fx-dist-05f-claude | C-DIST5-04 | Low | Upgrade path | PL-055 | A committed FEX journal from the round's code still refuses for good when the live bytes differ, even with nothing to retain |
| fx-dist-05f-claude | C-DIST5-05 | Low | Correctness | PL-055 | The committed branch gained a refusal on the previous copies that `clean()` itself may trip |
| fx-dist-05f-claude | C-DIST5-06 | Low | Test gap | PL-013 | Scenario E prints the elapsed time but does not assert it |
| fx-dist-05f-claude | C-DIST5-07 | Medium | Test gap | PL-013 | Scenario E does not check what the retirement recorded after the SIGKILL, or that the next game starts |
| fx-dist-05f-claude | C-DIST5-08 | Low | Test gap | PL-008 | No test delivers two copies of one batch at the same time |
| fx-dist-05f-claude | C-DIST5-09 | Low | Test gap | PL-008 | The fixed-side delivery tests depend on an abbreviated historical commit being in the local object store |
| fx-dist-05f-claude | C-DIST5-10 | Low | Test gap | PL-057 | PL-057's test supplies the image's name and the build variables itself |
| fx-dist-05f-claude | C-DIST5-11 | Low | Correctness | PL-058 | The extraction bound and the "Unpacking" line hang on a literal folder name, and nothing notices if it never appears |
| fx-dist-05f-claude | C-DIST5-12 | Low | Security | none (the #1506 change riding  | `launch_failed` masks a credential only up to the first space |
| fx-dist-05f-claude | C-DIST5-13 | Low | Build/packaging | PL-055 | The FEX helper loads `ctypes` at module scope, so recovery and every fetch depend on it |
| fx-dist-05f-claude | C-DIST5-14 | Low | Upstream fit | PL-073 | The fixes add issue numbers and audit IDs to shipped comments, which PL-073 already lists to remove |
| fx-dist-06f-claude | C-DIST6-01 | Medium | Test gap | PL-050 | PL-050 case C is refused for the caller's identity, not for the entry record, and no cancel ever succeeds |
| fx-dist-06f-claude | C-DIST6-02 | Medium | Test gap (failure mode: data loss) | PL-039 | PL-039 pins that MATCH deletes a nested `maps/` folder, but never shows a backup uploads one |
| fx-dist-06f-claude | C-DIST6-03 | Medium | Test gap | PL-002 | PL-002's system list in every fixture is a typed one-line file, not the image's |
| fx-dist-06f-claude | C-DIST6-04 | Medium | Test gap | PL-030 | PL-030 injects the failure at `open`, where a full card fails at the write |
| fx-dist-06f-claude | C-DIST6-05 | Medium | Data loss | PL-048 | A live file cut exactly on a line end still loses its whole `.tmp`, and the case pins it |
| fx-dist-06f-claude | C-DIST6-06 | Low | Security | PL-051 | PL-051's case accepts a size rule where the acceptance says exclude |
| fx-dist-06f-claude | C-DIST6-07 | Low | Test gap | PL-042 | The PL-042 bound passes with no trace seen, and "whole" means "over 1,000,000 bytes" |
| fx-dist-06f-claude | C-DIST6-08 | Low | Test gap | PL-049 | PL-049 asserts presence before extraction, not the order its title claims, and one restore path |
| fx-dist-06f-claude | C-DIST6-09 | Low | Convention | none (touches PL-050, PL-071,  | New sections run device shell under the host's tools, not the image's busybox |
| fx-dist-06f-claude | C-DIST6-10 | Low | Test gap | PL-008 | The PL-008 harness is a second copy of the device, and its field model applies a batch the fake device refused |
| fx-dist-06f-claude | C-DIST6-11 | Low | Test gap | PL-037 | PL-037 never shows the copy being made and kept when it is on |
| fx-dist-06f-claude | C-DIST6-12 | Low | Test gap | PL-053 | PL-053's shim cannot show a failed attempt's own profile being removed, or an active leftover being spared |
| fx-dist-06f-claude | C-DIST6-13 | Low | Test gap | PL-027 | PL-027's backoff has no lower bound after one failure, and one failure reason |
| fx-dist-06f-claude | C-DIST6-14 | Low | Correctness | PL-071 | PL-071 cannot tell hardcore turned on and off again from hardcore untouched |
| fx-dist-06f-claude | C-DIST6-15 | Low | Test gap | PL-029 | The only PL-029 change here passes with either clock |
| fx-dist-06f-claude | C-DIST6-16 | Low | Test gap | PL-050 | Section ai's wrapper replaces the helper's entry block, and three checks pass on a crash |
| fx-dist-06f-claude | C-DIST6-17 | Low | Build/packaging | PL-021 | `BUILDER_VERSION` holds a registry digest for the pinned image and a local image id for any other |
| fx-dist-06f-claude | C-DIST6-18 | Low | Test gap | PL-026 | PL-026's memory bound is tested only through a stand-in |
| fx-dist-06f-claude | C-DIST6-19 | Low | Test gap | PL-048, PL-052 | "One definition of a whole system.cfg" is asserted in case titles, not by shared vectors |
| fx-dist-07f-claude | C-DIST7-01 | Medium | Test gap | PL-006 | The PL-006 case exercises one combination of the acceptance's matrix |
| fx-dist-07f-claude | C-DIST7-02 | Medium | Test gap | PL-006 | The case shows admission, not that the finished operation "stays terminal" |
| fx-dist-07f-claude | C-DIST7-03 | Medium | Test gap | PL-004 | The rehearsal gained no raw-card seed, which PL-004's acceptance names |
| fx-dist-07f-claude | C-DIST7-04 | Medium | Test gap | none (#1518) | "Its old command was not started at the first boot" passes when the command was started and has already ended |
| fx-dist-07f-claude | C-DIST7-05 | Medium | Test gap | none (#1455 criterion 3) | The record and marker "left untouched" checks are read before the backup that would touch them |
| fx-dist-07f-claude | C-DIST7-06 | Medium | Test gap | none (#1455 criterion 3) | "New default save rules merged" counts the line and does not place it |
| fx-dist-07f-claude | C-DIST7-07 | Low | Upgrade path | none (#1524) | `cut -f1-3` hides the new column instead of asserting it, and drops a fourth without a reason |
| fx-dist-07f-claude | C-DIST7-08 | Low | Test gap | none (#1455 criterion 3) | The seeded migration record does not describe the guest it sits on |
| fx-dist-07f-claude | C-DIST7-09 | Low | Upgrade path | none (#1455 criterion 3) | The soundenable migration is rehearsed once, though its old keys are kept for every later update |
| fx-dist-07f-claude | C-DIST7-10 | Low | Test gap | none (#1518) | The boot-game seal is checked by a prefix the old command also has, with no next boot, and the kept-lines snapshot precedes it |
| fx-dist-07f-claude | C-DIST7-11 | Low | Test gap | none | `discrim` reports a seed that did not hold as a NOTE |
| fx-dist-07f-claude | C-DIST7-12 | Low | Test gap | none | A seeded renamed key is echoed, not checked |
| fx-dist-07f-claude | C-DIST7-13 | Low | Test gap | none | "Saves backup completes" is an exit code with the output thrown away |
| fx-dist-07f-claude | C-DIST7-14 | Low | Test gap | PL-006 | The PL-006 case's restore is unverified and unguarded |
| fx-dist-07f-claude | C-DIST7-15 | Low | Convention | none (#1526, #1527 as cited) | The superseded root is spelled through a variable so the lint does not see it |
| fx-es-01f-claude | C-ES1-01 | Medium | Test gap | PL-007, PL-011, PL-012, PL-066 | Three High items are closed with no test or walk their acceptance names |
| fx-es-01f-claude | C-ES1-02 | Medium | Concurrency | PL-065 | The connections page can take a changed state as its baseline and never refresh |
| fx-es-01f-claude | C-ES1-03 | Medium | Resource | PL-065 (new calls arrive with  | One of PL-065's three sites has no hunk, and the fixes add blocking script calls to the interface thread |
| fx-es-01f-claude | C-ES1-04 | Medium | Player text | PL-007, PL-016 | The CREATE IT offer and the USE THIS CARD dialog discard the script's reason and guess one |
| fx-es-01f-claude | C-ES1-05 | Medium | Player text | PL-067 | A translated maintenance why loses "what is in place and how to recover" |
| fx-es-01f-claude | C-ES1-06 | Low | Correctness | PL-016 | The card dialog trusts a count whose exit status it never reads |
| fx-es-01f-claude | C-ES1-07 | Low | Player text | PL-016 | The fix line can send the player to a row that is not there |
| fx-es-01f-claude | C-ES1-08 | Low | Correctness | PL-062 | The racy-stamp rule measures from the start of the read, not from each stamp |
| fx-es-01f-claude | C-ES1-09 | Low | Security | PL-019 | TLS verification for media now depends on what the log mask recognizes |
| fx-es-01f-claude | C-ES1-10 | Low | Correctness | PL-031 | A backuptool failure now always reports the SETTINGS tier as exit 1 |
| fx-es-01f-claude | C-ES1-11 | Low | Correctness | PL-061 | The consume window leaves 750 ms of slack over the timeout it retries after |
| fx-es-01f-claude | C-ES1-12 | Low | Resource | PL-063 | The worker fetch leaves a library copy and a second plan on the interface thread, and shows nothing while it runs |
| fx-es-01f-claude | C-ES1-13 | Low | Concurrency | PL-010 | A failed thread start leaves the hasher "running" until restart, and the scraper got the cleanup the hasher did not |
| fx-es-01f-claude | C-ES1-14 | Low | Resource | PL-012 | The index-row list grows every time the RetroAchievements page opens |
| fx-es-01f-claude | C-ES1-15 | Low | Upgrade path | PL-066 | A selection the round's CONTINUE already emptied is still on the device |
| fx-es-01f-claude | C-ES1-16 | Low | Test gap | PL-065, PL-015, PL-047 | Two new hand copies of script facts, the shape PL-068 was raised against |
| fx-es-01f-claude | C-ES1-17 | Low | Correctness | PL-011 | The play-through permission is bound to the launch, not to the job |
| fx-es-01f-claude | C-ES1-18 | Low | Upstream fit | PL-073 (deferred); none | Audit numbers in shipped comments grow, bare PL numbers collide, and the new toast is off-shape |
| fx-es-02f-claude | C-ES2-01 | Medium | Concurrency | PL-063 | The hasher's fetch window is tested against the harness's own `isRunning()`, and `checkCloseIfRunning` is never called |
| fx-es-02f-claude | C-ES2-02 | Medium | Test gap | PL-065 (the same shape as PL-0 | The connections-page harness never closes the page while its read is in flight, and its `close()` frees nothing |
| fx-es-02f-claude | C-ES2-03 | Medium | Test gap | PL-068 | The emitter reader silently skips forms its docstring says fail the case |
| fx-es-02f-claude | C-ES2-04 | Medium | Security | PL-019 | The PL-019 case tests the log mask, not the download |
| fx-es-02f-claude | C-ES2-05 | Medium | Test gap | PL-062 | No test drives the code that decides which folders are stamped |
| fx-es-02f-claude | C-ES2-06 | Medium | Build/packaging | none (it bears on PL-060's evi | `jobs-tests` did not link for a span of commits and nothing noticed |
| fx-es-02f-claude | C-ES2-07 | Low | Test gap | PL-065 | The list of files that decides the hub's staleness is replaced by the harness's own |
| fx-es-02f-claude | C-ES2-08 | Low | Test gap | PL-060 | No case for a why that follows the last tier line |
| fx-es-02f-claude | C-ES2-09 | Low | Test gap | PL-062 | The racy-stamp window's width is not pinned, and one second is not a FAT tick |
| fx-es-02f-claude | C-ES2-10 | Low | Correctness | PL-064 | Two profiles for one SSID still yield a name that is no profile |
| fx-es-02f-claude | C-ES2-11 | Low | Test gap | PL-068 | The emitter test's floors are weaker than they read |
| fx-es-02f-claude | C-ES2-12 | Low | Player text | PL-016, PL-068 | A French sentence hard-codes a menu path nothing binds to the menu, and nothing here ties a known why to a translation |
| fx-es-02f-claude | C-ES2-13 | Low | Convention | PL-060 | `JobsTests.cpp` defines its own `GuiCloudTransfer` to read private state |
| fx-es-03f-claude | C-ES3-01 | Medium | Concurrency | PL-010 | The lifetime test pins "cleared before the delete, never joined", not the acceptance's "cleared only after every thread has joined |
| fx-es-03f-claude | C-ES3-02 | Medium | Test gap | PL-010 | Forced schedule (a) never holds the fixed code, and "installed before any thread starts" is not forced anywhere |
| fx-es-03f-claude | C-ES3-03 | Medium | Test gap | PL-010 | The ThreadSanitizer half is skipped with PASS and exit 0 |
| fx-es-03f-claude | C-ES3-04 | Low | Test gap | PL-010 | No case asserts that a CANCEL met a live run; plain timing sends it at `start()`, not at the finish |
| fx-es-03f-claude | C-ES3-05 | Low | Test gap | PL-010 | Forced (b) is x86_64 and glibc only and keyed on a log prefix; elsewhere it FAILs instead of CANNOT RUN |
| fx-es-03f-claude | C-ES3-06 | Low | Test gap | PL-010 | The control's "must FAIL" does not separate the defect from a harness mismatch |
| fx-es-03f-claude | C-ES3-07 | Medium | Test gap | PL-061 | A sanitizer report or crash in the shipped retirement code exits as CANNOT RUN, and UBSan reports never fail |
| fx-es-03f-claude | C-ES3-08 | Medium | Test gap | PL-061 | The test cannot show that a real `consume` is safe to ask again after being killed at 3 s |
| fx-es-03f-claude | C-ES3-09 | Low | Convention | PL-061 | The late path is decided by the host's `/usr/bin/timeout`, not the device's |
| fx-es-03f-claude | C-ES3-10 | Low | Test gap | PL-061 | Smaller gaps in the retirement cases |
| fx-es-03f-claude | C-ES3-11 | Medium | Test gap | PL-069 | No managed case covers a capture that never ends |
| fx-es-03f-claude | C-ES3-12 | Low | Test gap | PL-069 | "Managed, a quick capture: the launch goes on after it" does not assert "after" |
| fx-es-03f-claude | C-ES3-13 | Low | Player text | PL-067 | In French the player loses the recovery sentence the English player keeps |
| fx-es-03f-claude | C-ES3-14 | Low | Test gap | PL-067 | The test stops at the empty string, and the table is a one-entry stand-in |
| fx-dist-01-gpt | G-DIST1-01 | High | Data loss | PL-003 | The population safeguard checks the wrong content set |
| fx-dist-01-gpt | G-DIST1-02 | High | Data loss | PL-047 | Retained root paths bypass the saves/settings nesting check |
| fx-dist-01-gpt | G-DIST1-03 | High | Correctness | PL-008 | The first typing batch binds to whichever page exists when it arrives |
| fx-dist-01-gpt | G-DIST1-04 | High | Data loss | PL-004 | Resumed Dolphin adoption can remove the original before publication is durable |
| fx-dist-01-gpt | G-DIST1-05 | Medium | Correctness | PL-002 | Only MATCH enforces the device’s known-system list |
| fx-dist-01-gpt | G-DIST1-06 | Medium | Upgrade path | PL-053 | A successful temporary Wi-Fi profile can be deleted as an abandoned failure |
| fx-dist-01-gpt | G-DIST1-07 | Medium | Concurrency | PL-013 | Delayed force-quit signals are not bound to process identity |
| fx-dist-01-gpt | G-DIST1-08 | Medium | Build/packaging | PL-021 | Builder provenance can still name an image that did not run |
| fx-dist-01-gpt | G-DIST1-09 | Medium | Correctness | PL-032 | Aggregate remote bytes do not prove each settings archive is whole |
| fx-dist-01-gpt | G-DIST1-10 | Medium | Security | PL-045 | A query-looking substring still exposes a credential tail |
| fx-dist-01-gpt | G-DIST1-11 | Medium | Correctness | PL-029 | The touched content inactivity guard still uses wall time |
| fx-dist-01-gpt | G-DIST1-12 | Medium | Correctness | PL-008 | Eviction makes an already-applied first batch eligible for replay |
| fx-dist-01-gpt | G-DIST1-13 | Medium | Correctness | PL-038 | Filtering README output hides a contradictory failed listing |
| fx-dist-01-gpt | G-DIST1-14 | Medium | Correctness | PL-035 | Usable link-local routes are rejected before endpoint routing is checked |
| fx-dist-01-gpt | G-DIST1-15 | Low | Convention | PL-033 | PL-033’s implementation and acceptance require opposite values |
| fx-dist-01-gpt | G-DIST1-16 | Medium | Security | PL-051 | The evidence collector still admits arbitrary small cache files |
| fx-dist-01-gpt | G-DIST1-17 | Low | Player text | PL-040 | Preserved BIOS files are reported as already matching an absent cloud |
| fx-dist-01-gpt | G-DIST1-18 | Medium | Test gap | none | The packet cannot substantiate the required test and image gates |
| fx-dist-01-gpt | G-DIST1-19 | Low | Upgrade path | PL-014 | Rejected legacy settings archives are not moved aside |
| fx-dist-02-gpt | G-DIST2-01 | Medium | Upgrade path | PL-059 | Old interrupted Steam downloads remain wedged after upgrade and reboot |
| fx-dist-02-gpt | G-DIST2-02 | Medium | Test gap | PL-013 | The hung-game test can pass without a hung game or its claimed deadline |
| fx-dist-02-gpt | G-DIST2-03 | Medium | Test gap | PL-029 | The uptime regression check accepts the old immediate-timeout behavior |
| fx-dist-02-gpt | G-DIST2-04 | Medium | Test gap | PL-049 | The restore-flush test checks membership, not publication ordering |
| fx-dist-02-gpt | G-DIST2-05 | Medium | Test gap | PL-050 | The entered-ticket cancellation case uses the wrong claimant |
| fx-dist-02-gpt | G-DIST2-06 | Low | Test gap | PL-021 | The builder-identity stub cannot bind the recorded ID to the image run |
| fx-dist-02-gpt | G-DIST2-07 | Medium | Test gap | none | A late process snapshot cannot prove an old boot command never ran |
| fx-dist-02-gpt | G-DIST2-08 | Low | Test gap | PL-053 | The Wi-Fi failure fixture excludes failure after profile creation |
| fx-es-01-gpt | G-ES1-01 | Medium | Resource | PL-010 | Lifetime repair does not implement the required coordinator-and-join ownership |
| fx-es-01-gpt | G-ES1-02 | Medium | Concurrency | PL-011 | Play-through permission still authorizes an unspecified job |
| fx-es-01-gpt | G-ES1-03 | Medium | Correctness | PL-062 | A late directory stamp can be mistaken for clock skew and miss a FAT change |
| fx-es-01-gpt | G-ES1-04 | Medium | Concurrency | PL-063 | Separate fetching and generation atomics permit a stuck running state |
| fx-es-01-gpt | G-ES1-05 | Medium | Correctness | PL-065 | The first asynchronous snapshot can conceal a connection change |
| fx-es-01-gpt | G-ES1-06 | Medium | Correctness | PL-016 | Saves-card recovery adds blocking helper calls to the interface thread |
| fx-es-01-gpt | G-ES1-07 | Low | Correctness | PL-031 | The settings composition discards backuptool’s distinct failure status |
| fx-es-01-gpt | G-ES1-08 | Medium | Test gap | PL-019 | The credential-media test passes with verification disabled |
| fx-es-01-gpt | G-ES1-09 | Medium | Test gap | PL-068 | Protocol extraction silently ignores new wrapper emissions |

## Verification (Phase 4.5: every High, read against the fix branch)

| Finding | Seat's grade | Verdict | Final | What the code shows |
| --- | --- | --- | --- | --- |
| G-DIST1-01 (PL-003) cloud_root_populated counts any ROMs/ folder | High | **confirmed** | High | `cloud_content_restore` `cloud_root_populated()`: the loop reads every `lsf --dirs-only ROMs/` name and returns 0 on any file but README.txt; no `drop_tier_owned`, no `supported_systems`. A cloud holding only ROMs/themes from an older SELECT ALL backup reads as populated, and a MATCH then plans the removal of every selected system it lacks. The BIOS half (`lsf --files-only`, no `-R`) only makes a nested-only BIOS cloud read as empty, which refuses: Low. Fix: skip tier-owned names, count recursive BIOS. |
| G-DIST1-02 (PL-047) folders_nested strips a root to "" | High | **confirmed** | Medium | `cloud_setup` `folders_nested()`: `a="${a#/}"; b="${b#/}"; [ -n "$a" ] && [ -n "$b" ] \|\| return 1`, so a retained `SAVES_REMOTE="/"` (kept loadable by PL-034) passes any settings folder. Harm needs that legacy root and a mirror-mode saves phase with --delete-excluded. Fix: an empty (root) path is an ancestor of everything. |
| G-DIST1-03 (PL-008) the first batch binds to the epoch at delivery | High | **confirmed** | Medium | `cloud_oauth` `deliver_batch()`: `if epoch is None or (record and epoch != record["epoch"])`. The first batch creates the record with whatever field record exists when it arrives, and typing checks only `input_alive`. A page change between the phone's keystrokes and the first POST puts the text in the new page's field: a narrow window, text in a visible field, no stored loss. Fix: a probe-issued field token in every batch. |
| G-DIST1-04 (PL-004) the resumed adoption removes the original before the canonical is durable | High | **confirmed** | Medium | `dolphin-save-paths` `adopt()`: on resume (`kind(canonical) != "absent"`) `copy_card` and its `sync(canonical.parent)` are skipped, then `kept.unlink(); sync(source.parent)`. A kill between the publication and its directory sync, a resume, and a power loss before the canonical folder flushes lose the card. Fix: fsync the canonical file and sync its folder before removing the original, on both paths. |

## Verification (Phase 4.5): the 47 code Mediums, read against the fix branch

Graded at `e7545eaeed` (distribution) and `c2b04fb0e` (EmulationStation) by a read-only grading agent; its rows are in `verification/mediums-graded.tsv`, one per finding with the decisive line quoted. A grader's verdict is a lead. The rows below that block were re-read by OS coordination at 05:26 UTC on 2026-11-30, and the lines quoted are from that reading.

| Verdict | Rows |
| --- | ---: |
| confirmed | 23 |
| partly | 16 |
| duplicate-of | 7 |
| refuted | 1 |

None is Critical or High. Without duplicates, 18 are Medium and 22 Low.

### Blocking

- **PL-053, C-DIST4-02 = G-DIST1-06: `wifictl` deletes the profile that just connected.** `connection delete id "${SSID}"` runs before `connection modify id "${tmp}" connection.id "${SSID}" ... || final="${tmp}"` (`wifictl:208-209`), and a later run's sweep (`:170-174`) deletes a `${SSID}.wifictl-<pid>` whose pid is no longer wifictl. Confirmed by both seats and by OS coordination before this pass. Fix: address profiles by UUID, rename before deleting the old profile, and adopt an active or ever-activated leftover rather than sweep it.
- **PL-016, C-DIST3-01: the first-run copy protects one run, not the card.** `cloud_saves_root record` ends with `# A run completed on this card: the first run after an accept is done.` and `rm -f "${FIRST_RUN}"` (`:216-217`). `cloud_backup` calls `record` after any completed saves run (`:2097-2101`), the exit sync's `--recent` copy included. So with `BACKUPMETHOD=sync` (not the default, which is `copy` in `cloud_sync.conf.defaults:109`, but an option upgraded devices keep), a player who accepts an empty card, plays one game, and presses BACK UP SAVES TO THE CLOUD has the card mirrored over the cloud: every cloud save the card lacks moves to `<SAVES_REMOTE>-replaced`. That is what PL-016's acceptance says never happens, and what the dialog says (`GuiMenu.cpp:5950`, "YOUR CLOUD KEEPS ITS SAVES, AND THEY COME TO THIS CARD WHEN YOU RESTORE OR SYNC."). The grader proposed clearing the marker after a completed restore. That is not enough on a card that already had saves: after a restore copy, a `RESTOREMETHOD=sync` run would still remove the card's saves the cloud never had. **Fix: clear the marker only once a backup and a restore have each completed on the card**, so both trees have been joined before either method may delete.

### Not blocking, OS coordination's call

- **PL-048, C-DIST6-05.** `chksysconfig`'s `cut_start_of` treats a live file that ends in a line end as complete (`:98`), and `last-good-scripts-test:9355` holds that. A pre-#102 writer killed exactly at a line end, on the image before this one, leaves a prefix the boot keeps while sweeping the `.tmp`. The interface's `liveCut` (`AtomicFileUtil.cpp:335`) makes the same choice, so the two agree. It needs a torn write on a line boundary in the previous image that survives to the first boot of this one. Follow-up with its own issue.

### Where the code or the record contradicts a seat

- **PL-033 (C-DIST2-04, C-DIST3-03).** The trace is not missing: `bb837cd544` carries its Already written line, and the first-assignment rule is D-CLOUD-149's. The item's acceptance text is what is wrong; it is amended in the punch list.
- **PL-047 (C-DIST3-05).** No saves run uses `--delete-excluded`; `cloud_backup:1495` strips it. The fix's comment at `cloud_setup:405-406` repeats the seat's premise and is corrected in the fix round.
- **PL-063 (C-ES2-01, G-ES1-04).** Refuted: `isRunning()` counts the fetch (`ThreadedHasher.h:29`), the plan is remade after it (`ThreadedHasher.cpp:373-377`), and every start and stop runs on the interface thread.
- **PL-013 (C-DIST4-01).** Worse than the seat said: ES's D-SYS-015 retry is a read-only `consume`, so a retirement killed by the second press is never recovered, and launches stay refused until a restart.
- **The record, three places.** `e7545eaeed`'s message says `--set-systems` refuses an unknown system; it does not (`cloud_content_restore:1486`), and `match_run`'s filter (`:999-1009`) is what dropped the test's made-up system (G-DIST1-05). PL-029's Phase 7 row says fixed, but `e56ceff0df` left `raofflineproxy-ctl`'s top-up budget (`:1042`, `:2140`) "for their batch" and nothing touched it since (C-DIST2-01). PL-010's acceptance asks for the instance to be cleared only after every thread has joined; the shipped code clears it before the last worker's `delete this` and never joins, as upstream never joins (G-ES1-01).

### Not settled by reading

- **PL-001, C-DIST1-03.** `on_key` ignores the `send_event` mark `osk_type` sets; whether this build's WebKitGTK re-dispatches an unhandled key is unseen. The keyboard walk owed for PL-001 presses ENTER and DEL with no field focused.
- **PL-006, C-DIST1-01.** Any proxy stop or restart leaves the last ENABLED operation unfinished. One concrete trigger was found outside the 47 (below).
- **PL-015, C-DIST3-06.** Depends on whether the provider lets a bucket-scoped key list every bucket.

### Outside the 47

`GPcal.sh:12` runs `set_kill set "python3"`, so quitting gamepad calibration runs `killall python3`, which stops the offline-achievements proxy (`/usr/bin/python3 -m raofflineproxy.main`); since PL-013 a `kill -9` follows five seconds later. Its own issue.

## Verification (Phase 4.5): the remaining 147, read against the fix branch

Two read-only grading agents, at the same heads; rows in `verification/rest-testgaps-graded.tsv` (the 30 remaining Mediums, 29 of them test gaps, with the 35 test-gap Lows) and `verification/lows-code-graded.tsv` (the 82 code Lows). OS coordination re-read the blocking row's record at 05:48 UTC.

| Pass | Rows | confirmed | partly | duplicate | refuted |
| --- | ---: | ---: | ---: | ---: | ---: |
| test gaps | 65 | 22 | 32 | 9 | 2 |
| code Lows | 82 | 26 | 24 | 17 | 15 |

Without duplicates: the test gaps are 1 High, 2 Medium and 53 Low; the code Lows are 65 Low, none raised once read.

### Blocking

- **C-ES1-01 (High as a gap): PL-007, PL-011, PL-012, and PL-066 in part, have no proof that can fail on the round.** Their Phase 7 rows (`05-punch-list.md` lines 1606, 1610, 1611, 1665) name only an ES commit, and each commit's proof is `tools/es-syntax-check: PASS` with the VM walk owed; a syntax check passes on the round's code too. The worst untested failure is PL-011's: the next game starts on a save a running restore is about to replace. The walks are already planned on the final image (`docs/qa-logs/2026-11-30-1526-image-proofs/PLAN.md`, rows PL-007, PL-011, PL-012, PL-066); they run with frames before the call, and PL-011's flag gets a host test.

### Folded into the blocking fixes

- **C-DIST3-17 (PL-016):** `accept` writes the marker and then the record with no sync between, so a power cut can keep the record and lose the marker.
- **C-DIST4-10 (PL-053):** the wifictl sweep matches only the network being joined, so a killed attempt for another network keeps its typed key, autoconnectable.
- **C-DIST2-10 (PL-003):** the populated check listed every `ROMs/<sys>` folder; it now lists only declared systems, which also bounds its cost.

### Close to blocking, graded follow-up

- **C-DIST6-15 = G-DIST2-03 (PL-029):** the suite's only PL-029 case passes on the round (`902ce6a999` says so); the proof that fails on the round is a session script outside the tree. It becomes a committed case.
- **C-DIST7-03 (PL-004):** the acceptance names `tools/vm-upgrade-rehearsal`, which cannot launch Dolphin on an image that ships none; the proof is the host harness. The acceptance is amended.
- **C-DIST7-02 (PL-006):** with C-DIST1-01, the terminal state is still re-derived outside admission; a register row or an amended acceptance.

### Where the code contradicts a seat

Seventeen rows are refuted (C-DIST1-07, C-DIST3-02, and the fifteen code Lows the second grader names). Four re-argue decided rows: D-CLOUD-200 (ten replaced folders, counted by name), D-SYS-015 (the consume window), D-RA-058 (HARDCORE on, then off), and D-WORKFLOW-243 (a managed launch refused while a capture runs).

### The record

- PL-010's Phase 7 row still reads "to merge"; `c2b04fb0e` holds the race test and the stop flags.
- PL-059's same-boot hold and PL-014's "left in place" are deliberate but match neither acceptance and have no register row.
- `770ee5db1d` says a failed flush leaves no restore mark; a failed folder flush after the rename leaves one (`backuptool:1644`, `:1649`; C-DIST6-08), and `backuptool:1775` removes the mark before `:1788` syncs the extracted tree.
- PL-005's acceptance asks for an empty diff against upstream that cannot hold beside the fork's own DuckStation lines; PL-004's names a tool that cannot launch Dolphin.
- `vm-upgrade-rehearsal`'s comment says it keeps the provider and `cut -f1-3` drops it; its #1518 boot-game check (`:305`) cannot fail; `raofflineproxy-ctl:2113` says the backoff is at most four times and the cap is eight.

### Not settled by reading

C-DIST1-14 (avahi's SIGHUP window), C-DIST3-09 (whether a crypt or alias remote over a bucket reports `BucketBased`), C-DIST3-13 (a probe behind a long paste), C-ES1-11 (killing a helper stuck in I/O), C-DIST1-06 (a card's bytes after fsync), C-ES2-03 (the emitter test, which needs an ES build root), C-DIST7-11 (whether ES rewrites `system.cfg` when it stops). Each row names what would settle it.
