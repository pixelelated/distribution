# The release audit's punch list (#1526), the items' text and their Phase 7 rows

Extracted from `05-punch-list.md` at a1a8883a4d on `next`.

## PL-001: The on-screen keyboard's ENTER kills the sign-in window; DEL closes the keyboard

- **Severity:** Critical
- **Source Finding:** F-D3-01 (gpt) = F-D3a-01 (claude); #1522
- **What:** `osk_type()` delivers synthetic keys through `gtk_main_do_event`, the toplevel's `on_key` handler sees them first, and ENTER re-presses itself until the stack ends; BackSpace hides the keyboard instead of deleting.
- **Where:** `projects/ROCKNIX/packages/network/cloud-signin-window/sources/cloud-signin-window.c:146-166,1164-1173,1531`
- **Acceptance:** The fix (`54c1e5c318`, an `injecting` flag around `osk_type()`'s whole delivery, which every synthetic key passes) is built into an image; on the VM, ENTER on the keyboard submits once and the window lives, DEL deletes one character and the keyboard stays, every other key the keyboard can send is typed once; a walk over the keyboard is added to the visual-QA walks so the path has a frame (es-ui-style-guide.md § flow evidence).

## High Priority

## PL-002: MATCH removes folders that are not systems: themes, bezels, music, and the BIOS folder

- **Severity:** High
- **Source Finding:** G-03 (claude refutation) with F-D6-01 (gpt) = F-D6a-01 (claude)
- **What:** The local enumerators skip only savefiles, savestates, screenshots and backup; SELECT ALL stores every scanned row, and MATCH plans `remove` for any stored name the cloud lacks. The backup never uploads those folders, so after SELECT ALL a MATCH deletes the player's installed themes and bezels; a `bios` selection meets the rule-3 gap.
- **Where:** `projects/ROCKNIX/packages/network/rclone/sources/cloud_content_restore:39,726-782,1015-1027,1160-1168,1380-1409`; ES `GuiMenu.cpp` `cloudContentSystemPicker`, `cloudOpenMatch`
- **Acceptance:** MATCH, restore and `--set-systems` accept only names the device's system list knows, and `bios` only as its own tier; a VM run that ticks SELECT ALL with `themes` and `bezels` present and runs MATCH against a cloud without them plans no removal of either; the same with a copied-up `ROMs/savefiles`.

## PL-003: CREATE FOLDERS' own `BIOS/README.txt` defeats the empty-cloud safeguard

- **Severity:** High
- **Source Finding:** F-D6a-02 (claude); G-02 (claude refutation)
- **What:** `cloud_root_populated` passes on any file under `BIOS/` and on an empty `ROMs/<sys>` folder; the setup's seeded README makes a fresh folder count as populated, and MATCH plans removal of every selected system.
- **Where:** `projects/ROCKNIX/packages/network/rclone/sources/cloud_content_restore:698-704`; `cloud_setup --seed-folders`
- **Acceptance:** Rule 3 counts only real content files (no README, no empty folders); a VM run: CREATE FOLDERS with BIOS ticked, select a system with local files, MATCH, and the run refuses with the empty-cloud reason. Lands with or before the count fix (G-02).

## PL-004: Dolphin refuses every GameCube and Wii launch on a raw memory card the old launcher left

- **Severity:** High
- **Source Finding:** F-D2b-01 (claude); G-09
- **What:** `dolphin-save-paths` refuses any managed path that is a real file; a card Dolphin wrote into the config folder (upstream links a card only if one already exists under roms/bios) stays real, and `plan()` checks every GC card whatever the system, so Wii launches stop too.
- **Where:** `dolphin-save-paths:149-191,240-286`; upstream `start_dolphin_gc.sh:93-110`
- **Acceptance:** A raw card left in the config folder is adopted (moved to `roms/bios/GC/`, the original kept under a second name until the move verifies) instead of refused; `tools/vm-upgrade-rehearsal` seeds a raw card and checks the next GC and Wii launch starts and the card's bytes are intact; F-D2b-03's leftover stage is cleaned or adopted at the next run.

## PL-005: DuckStation's RK3566 config link is gone, so every RK3566 build fails

- **Severity:** High
- **Source Finding:** F-D2b-02 (claude)
- **What:** `c2a5f85c93` (#1462) deleted the fork's `config/RK3566` directory without restoring upstream's `config/RK3566 -> InputPlumber` link; the recipe's `cp -a ${PKG_DIR}/config/${DEVICE}/*` fails under `set -e`.
- **Where:** `projects/ROCKNIX/packages/emulators/standalone/duckstation-sa/config/`, `package.mk:32`; `config/path:4`
- **Acceptance:** `config/RK3566` is the link upstream has; `git diff upstream/next -- projects/ROCKNIX/packages/emulators/standalone/duckstation-sa/config` is empty; a check (or a one-package RK3566 build) runs `makeinstall_target` for every device's config directory.

## PL-006: After a sign-in or a toggle, a HARDCORE MODE change refuses every later sign-in and toggle until reboot

- **Severity:** High
- **Source Finding:** N-1 (orchestrator) with F-D3c-01 (claude)
- **What:** The terminal test compares the live flags with the recorded ones; a later HARDCORE change makes the last finished operation non-terminal for good, so `submit()` returns 75 to the next sign-in and to the toggle.
- **Where:** `raofflineproxy` patches 024-039: `lifecycle_observe.py:242-258`, `lifecycle_owner.py:336-340`; `browser_client.py:149-158`
- **Acceptance:** A finished operation stays terminal when the flags change afterwards (the terminal phase is recorded at completion, not re-derived), and a stale record cannot refuse a new operation; the N-1 run passes: every sign-in after a HARDCORE change is admitted, the toggle too, before and after a reboot.

## PL-007: The CREATE IT offer always fails

- **Severity:** High
- **Source Finding:** N-3 (VM-script agent, orchestrator-confirmed)
- **What:** ES's offer runs `cloud_setup --seed-folders saves` with one argument; `cloud_setup` requires the categories and the validation context's config id and exits 2, so the player reads COULDN'T CREATE IT. CHECK YOUR CONNECTION every time.
- **Where:** ES `es-app/src/CloudOffer.cpp:37`; `cloud_setup:778-790`
- **Acceptance:** The offer passes the selection and the config id as GuiMenu's CREATE FOLDERS does; on the VM the offer creates the saves folder and reads DONE; a test runs every ES call of `cloud_setup` against its argument check.

## PL-008: The phone keyboard doubles or drops characters of a provider password without showing it

- **Severity:** High
- **Source Finding:** F-D6-05 + F-D6-08 (gpt) = F-D6c-01 (claude); G-07
- **What:** One failed probe resets `sent` and re-sends the whole box; a failed POST still advances `sent`. Both happen in a masked field.
- **Where:** `cloud_oauth` page script `poll()`, `deliver()`, `send()` (~1459-1492, ~1850-1857)
- **Acceptance:** Delivery batches are numbered and the device applies each once; the probe reports the count applied; the page says when delivery failed; a test drives a dropped probe, a dropped POST and a lost reply, and the field holds the box exactly.

## PL-009: The phone keyboard carries the provider password and the PIN over plain HTTP on the LAN

- **Severity:** High
- **Source Finding:** F-D6c-02, F-D6d-01 (claude); D-NET-012
- **What:** Served on the device's Wi-Fi address without TLS; the PIN is in the page and the path; F-D6d-05: any LAN host's ten bad requests lock the page; F-D6c-18: three of four pages are English only.
- **Where:** `cloud_oauth:871,1287,1312-1315,1413,1459-1469,3033,3111-3146,3393`
- **Acceptance:** D-NET-012 is decided by Max (keep with the trade recorded, self-signed TLS, or no phone page) and the code matches the decision; the PIN lockout no longer counts a browser's `/favicon.ico` or any request without a PIN-shaped path; the PIN and done pages carry French (D-UI-051).

## PL-010: The hasher and the scraper delete themselves while a static pointer still names them

- **Severity:** High
- **Source Finding:** F-E2b-01 (claude), with F-E4-01 (gpt)
- **What:** `ThreadedHasher::start()` saves settings and reads `mTotal` after its threads may have deleted it, then installs a dangling `mInstance`; `ThreadedScraper::stop()` writes through `mInstance` after `run()` may have deleted it.
- **Where:** ES `es-app/src/ThreadedHasher.cpp:120-126,244-253,362-384`; `es-app/src/scrapers/ThreadedScraper.cpp:242-251,325-338`
- **Acceptance:** Each worker's lifetime is owned by one coordinator: the instance is installed before any thread starts and cleared only after every thread has joined, atomically; an ASan unit test races a one-game lookup pass against `start()` and a CANCEL against a finishing scrape.

## PL-011: A launch's permission to play through a send leaks into the next launch

- **Severity:** High
- **Source Finding:** F-E1c-01 (claude), with F-E1-01 (gpt)
- **What:** `sPlayThroughSend` is set before the branches that may not launch and cleared only by the one that does; a refused or declined launch (a BIOS or format warning answered NO) leaves it set, and the next launch skips the end-of-game gate while a sync, including the startup restore, runs.
- **Where:** ES `es-app/src/FileData.cpp:854,904-908,990,1105,1113,1128,1190`; `ViewController.cpp:498-537`
- **Acceptance:** The permission is bound to the one launch and job it was given for and cleared on every path that does not launch; a test declines a BIOS warning after a deferred launch and the next launch waits for a running sync.

## PL-012: Backing out while the offline setting is checked loses INDEX NEW GAMES AT STARTUP

- **Severity:** High
- **Source Finding:** F-E4-02 (gpt)
- **What:** The confirmation promises it, but the setter runs in the page's own refresher, behind `life.expired()`; "Checking..." lasts up to about 20 s.
- **Where:** ES `es-app/src/guis/GuiRetroAchievementsSettings.cpp` `offlineTogglePump`, `openOfflineAchievements`
- **Acceptance:** The consequence is applied by the process-wide completion for the original enable; a VM walk confirms TURN ON, presses BACK during "Checking...", and reads the index setting on.

## PL-013: The exit hotkey lost upstream's force-quit of a hung game

- **Severity:** High
- **Source Finding:** G-12 (claude refutation): F-D8-15 (gpt) + F-D8c-04 (claude)
- **What:** Upstream added a fallback for unnamed games and `( sleep 5; kill -9 ... ) &` (`0bf9356953`); the fork's `execute_kill` ends at `killall`, and merge `f207c4ccd3` kept the fork's side.
- **Where:** `projects/ROCKNIX/packages/sysutils/system-utils/sources/scripts/input_sense:179-226`; upstream `:194-230`
- **Acceptance:** Upstream's escalation is back with the fork's 3 s debounce kept; the emulator-exit test exits a game that ignores SIGTERM within about 5 s.

## PL-014: An upstream `ROCKNIX_BACKUP.zip` uploads to the cloud unsanitized

- **Severity:** High
- **Source Finding:** F-D8-06 (gpt); batch I (I2)
- **What:** The settings phase uploads every root archive that passes `archive_whole`; a legacy zip (system.cfg, es_*.cfg, RetroArch and Bluetooth keys) uploads whenever a dated archive also sits at the root.
- **Where:** `projects/ROCKNIX/packages/network/rclone/sources/cloud_backup:2183-2216`; `backuptool:159-171,1814-1832`
- **Acceptance:** Only archives this build wrote and stripped are uploaded; anything else at the root is moved aside, never sent; a VM run with a seeded legacy zip beside a dated archive uploads only the dated one.

## PL-015: A one-component saves folder on a bucket remote reads as empty, and the exit backups then overwrite the cloud's saves

- **Severity:** High
- **Source Finding:** F-D7-07 (gpt); batch H (H5)
- **What:** The setter accepts `mybucket`; the restore lists inside the bucket for itself and says "Nothing to restore yet."; the startup send and every exit backup (copy, no `--update` on S3) then replace the cloud's differing saves, with the replaced copies sent to a separate `<bucket>-replaced` bucket whose creation is unverified.
- **Where:** `cloud_setup:403-520`; `projects/ROCKNIX/packages/network/rclone/sources/cloud_restore:821-831,1712-1749`; `cloud_backup:1811-1893`
- **Acceptance:** The setter refuses a one-level saves folder on a bucket remote (or the restore reads it correctly); `rclone-cloud-sync.md:256` matches the code; a VM run with MinIO and `SAVES_REMOTE=mybucket` restores the cloud's saves.

## PL-016: A changed games card stops cloud sync for good, with no way out on the device

- **Severity:** High
- **Source Finding:** F-D7a-02 (claude)
- **What:** `cloud_saves_root check` refuses a changed card and only `accept` clears it; no interface row calls it, and the card says to try again, which never works.
- **Where:** `cloud_saves_root:132-201`; `cloud_restore:1648`, `cloud_backup:1606`; ES CloudText
- **Acceptance:** The refusal offers an on-device choice that keeps what D-CLOUD-054 protects (an empty new card in front of a full cloud is shown as such and never mirrored), with its own words for a changed card; a VM run swaps the saves card's identity and recovers from the interface.

## PL-017: The Steam client extractor demands one exact archive while the download follows Valve's moving channel

- **Severity:** High
- **Source Finding:** F-D9b-02 (claude); G-03 of #596 (deferred to #563)
- **What:** `EXPECTED` pins 55 members, their count, and fixed zip attributes; the manifest names whatever archive is current.
- **Where:** `projects/ROCKNIX/packages/virtual/emulators/sources/Install Steam.sh:1212-1268,2216-2253,2459-2522`
- **Acceptance:** The extractor validates structure (confined paths, entry types, size bounds, the core ELFs) and keeps the manifest's sha256; a fixture archive with an extra member and one with a changed attribute both install, and a path-escaping member is refused.

## PL-018: The first Steam install on a fresh device refuses its own plan after FEX creates `.local/share`

- **Severity:** High
- **Source Finding:** F-D9-02 (gpt)
- **What:** Link mode requires the re-inspected Steam-root plan to equal the preflight's; FEX preparation creates `/storage/.local/share` in between.
- **Where:** `Install Steam.sh` `steam_root_layout`, `parents`, `ensure_fex_rootfs`, `link_steam_library`
- **Acceptance:** Installer-owned ancestor creation is allowed (or the Steam root is created before FEX); a fresh-guest run of the installer's plan and link steps with a stubbed download passes first time.

## PL-019: Media downloads skip peer verification, and ScreenScraper's media URLs may carry the player's password

- **Severity:** High
- **Source Finding:** F-E4b-02 (claude), F-E5b-06 (claude); D-NET-017
- **What:** Every media download sets `allowUnverifiedPeer`; ScreenScraper's documented API echoes the developer pair and `ssid`/`sspassword` in media URLs (not verified offline; ES masks this URL in its own log).
- **Where:** ES `es-app/src/scrapers/Scraper.cpp:532,550`; `HttpReq.cpp:192-203`; `ScreenScraper.cpp:722-928`
- **Acceptance:** One recorded scrape (QA account, sentinel values) shows whether media URLs carry credentials; if they do, verification stays on for ScreenScraper's media hosts (or the credentials are stripped) and D-NET-017 gains a row saying so.

## Medium Priority

## PL-020: A failed `git status` reads as a clean tree

- **Severity:** Medium
- **Source Finding:** F-D1-01 (gpt)
- **What:** A failed `git status` reads as a clean tree.
- **Where:** `config/build-identity:37`
- **Acceptance:** Check the status call; refuse on failure. A test or VM run that fails against the round's code and passes with the fix.

## PL-021: `BUILDER_VERSION` records the mirror digest even when `DOCKER_IMAGE` is overridden

- **Severity:** Medium
- **Source Finding:** F-D1-04 (gpt) + F-D1-02 (claude)
- **What:** `BUILDER_VERSION` records the mirror digest even when `DOCKER_IMAGE` is overridden.
- **Where:** `Makefile:148-150,218`; `scripts/image:168`
- **Acceptance:** Record the digest of the image that ran. A test or VM run that fails against the round's code and passes with the fix.

## PL-022: imgui fetched with `curl` at configure time, unhashed, past the no-download guard

- **Severity:** Medium
- **Source Finding:** F-D2-03 (gpt) + F-D2a-01 (claude)
- **What:** imgui fetched with `curl` at configure time, unhashed, past the no-download guard.
- **Where:** `apps/mangohud/package.mk:66-68`
- **Acceptance:** A cached imgui source with `PKG_SHA256`. A test or VM run that fails against the round's code and passes with the fix.

## PL-023: A stage left by a SIGKILL during the first-run copy refuses every later launch

- **Severity:** Medium
- **Source Finding:** F-D2b-03 (claude)
- **What:** A stage left by a SIGKILL during the first-run copy refuses every later launch.
- **Where:** `dolphin-save-paths:156-158,228-238`
- **Acceptance:** Adopt or remove a stale stage at the next run. A test or VM run that fails against the round's code and passes with the fix.

## PL-024: The device advertises root SSH and SFTP on the LAN even with SSH off

- **Severity:** Medium
- **Source Finding:** F-D2d-02 (claude)
- **What:** The device advertises root SSH and SFTP on the LAN even with SSH off.
- **Where:** `packages/network/avahi/package.mk:74-82`; `distributions/ROCKNIX/options:87`
- **Acceptance:** Publish the service files only while SSH is on. A test or VM run that fails against the round's code and passes with the fix.

## PL-025: A failed or interrupted owner start leaves a SUBMITTED operation that refuses until reboot

- **Severity:** Medium
- **Source Finding:** F-D3-02 (gpt)
- **What:** A failed or interrupted owner start leaves a SUBMITTED operation that refuses until reboot.
- **Where:** `lifecycle_owner.py:362-377`
- **Acceptance:** Mark a failed start terminal under the lock, after proving the owner cannot act. A test or VM run that fails against the round's code and passes with the fix.

## PL-026: A ZIP entry is extracted to RAM-backed `/tmp` with no size bound (#629's trade)

- **Severity:** Medium
- **Source Finding:** F-D3-08 (gpt) + F-D3b-04 (claude)
- **What:** A ZIP entry is extracted to RAM-backed `/tmp` with no size bound (#629's trade).
- **Where:** proxy patch 022
- **Acceptance:** A size cap or a `/storage` scratch directory. A test or VM run that fails against the round's code and passes with the fix.

## PL-027: A failed top-up is not retried at the next connection, though its card says it will be

- **Severity:** Medium
- **Source Finding:** F-D4-02 (gpt)
- **What:** A failed top-up is not retried at the next connection, though its card says it will be.
- **Where:** `raofflineproxy-ctl:2124,2153`
- **Acceptance:** A failure marker the gate reads, with a backoff. A test or VM run that fails against the round's code and passes with the fix.

## PL-028: `revoke_close` does not retry a show timeout and fails when the helper already exited

- **Severity:** Medium
- **Source Finding:** F-D4-05 (gpt) + F-D4a-07 (claude)
- **What:** `revoke_close` does not retry a show timeout and fails when the helper already exited.
- **Where:** proxy patch 033
- **Acceptance:** Retry the read; an exited helper is stopped. A test or VM run that fails against the round's code and passes with the fix.

## PL-029: Deadlines on `date +%s` in the top-up, `cloud_backup` and `cloud_restore` break on a clock step at the link's return

- **Severity:** Medium
- **Source Finding:** F-D4-10 (gpt) + F-D4c-17 (claude); F-D5a-14, F-D7a-04 (claude)
- **What:** Deadlines on `date +%s` in the top-up, `cloud_backup` and `cloud_restore` break on a clock step at the link's return.
- **Where:** `raofflineproxy-ctl:363,1031-1035`; `cloud_backup:8,281-293,360,1403`; `cloud_restore:8,268-280,347,1442`
- **Acceptance:** Measure elapsed time from `/proc/uptime`. A test or VM run that fails against the round's code and passes with the fix.

## PL-030: Failed journal writes read as a successful capture

- **Severity:** Medium
- **Source Finding:** F-D5-07 (gpt)
- **What:** Failed journal writes read as a successful capture.
- **Where:** `cloud_capture:762,959-961,1511`
- **Acceptance:** Check every journal write and fail the run. A test or VM run that fails against the round's code and passes with the fix.

## PL-031: A folder of rotated archives reads COMPLETED, and a refused backuptool's reason is discarded

- **Severity:** Medium
- **Source Finding:** F-D5-09 (gpt); F-E3-09 (gpt) + F-E3b-13 (claude)
- **What:** A folder of rotated archives reads COMPLETED, and a refused backuptool's reason is discarded.
- **Where:** `projects/ROCKNIX/packages/network/rclone/sources/cloud_backup:1991,2106-2115`; ES `GuiMenu.cpp:5298`
- **Acceptance:** Test the archive list, not the folder; pass backuptool's `>>> why` through. A test or VM run that fails against the round's code and passes with the fix.

## PL-032: The upload marker is not bound to the account, and trusts memory when the cloud copy is gone

- **Severity:** Medium
- **Source Finding:** F-D5-10 (gpt)
- **What:** The upload marker is not bound to the account, and trusts memory when the cloud copy is gone.
- **Where:** `projects/ROCKNIX/packages/network/rclone/sources/cloud_backup:2087-2124`
- **Acceptance:** Check the remote copy exists before skipping. A test or VM run that fails against the round's code and passes with the fix.

## PL-033: The duplicate cleanup keeps the first assignment where `source` used the last

- **Severity:** Medium
- **Source Finding:** F-D5-12 (gpt) + F-D5a-15 (claude)
- **What:** The duplicate cleanup keeps the first assignment where `source` used the last.
- **Where:** `projects/ROCKNIX/packages/network/rclone/sources/cloud_sync_cleanup_duplicates.sh:3`; `cloud_backup:1244,1292`
- **Acceptance:** Keep the last occurrence. A test or VM run that fails against the round's code and passes with the fix.

## PL-034: A conf with `SAVES_REMOTE="/"` cannot be loaded or rewritten by the profile store

- **Severity:** Medium
- **Source Finding:** F-D5-13 (gpt) + F-D5b-08 (claude)
- **What:** A conf with `SAVES_REMOTE="/"` cannot be loaded or rewritten by the profile store.
- **Where:** `projects/ROCKNIX/packages/network/rclone/sources/cloud_connection_profiles.py:76-78,143-159`
- **Acceptance:** Validate only new paths; load legacy roots tolerantly. A test or VM run that fails against the round's code and passes with the fix.

## PL-035: No default route means "no network", so a LAN-only remote is never tried

- **Severity:** Medium
- **Source Finding:** F-D5-14 (gpt) + F-D5a-12 (claude)
- **What:** No default route means "no network", so a LAN-only remote is never tried.
- **Where:** `projects/ROCKNIX/packages/network/rclone/sources/cloud_backup:538-552,2408`
- **Acceptance:** Probe the remote's own route. A test or VM run that fails against the round's code and passes with the fix.

## PL-036: A replaced save is kept for one cycle only, in the cloud and in local storage

- **Severity:** Medium
- **Source Finding:** F-D5a-06, F-D7a-09 (claude)
- **What:** A replaced save is kept for one cycle only, in the cloud and in local storage.
- **Where:** `projects/ROCKNIX/packages/network/rclone/sources/cloud_backup:1564-1577,1866-1893`; `cloud_restore:1607-1621,1872-1882`
- **Acceptance:** Keep replaced folders by age or count until #22/#317; record the decision. A test or VM run that fails against the round's code and passes with the fix.

## PL-037: The seal stage keeps a copy of every claimed save that nothing reads, cloud sync on or off

- **Severity:** Medium
- **Source Finding:** F-D5b-01 (claude); D-CLOUD-110
- **What:** The seal stage keeps a copy of every claimed save that nothing reads, cloud sync on or off.
- **Where:** `cloud_capture:1648-1686`
- **Acceptance:** Do not seal until a reader ships (D-CLOUD-110), with a free-space floor. A test or VM run that fails against the round's code and passes with the fix.

## PL-038: A per-system listing that fails with entries is planned as `remove`

- **Severity:** Medium
- **Source Finding:** F-D6-02 (gpt); G-06
- **What:** A per-system listing that fails with entries is planned as `remove`.
- **Where:** `projects/ROCKNIX/packages/network/rclone/sources/cloud_content_restore:734-781`
- **Acceptance:** One present/absent/unknown listing helper (G-06). A test or VM run that fails against the round's code and passes with the fix.

## PL-039: MATCH removes the six media folders ROM transfers never upload (an external scraper's layout)

- **Severity:** Medium
- **Source Finding:** F-D6-03 (gpt) = F-D6a-04 (claude)
- **What:** MATCH removes the six media folders ROM transfers never upload (an external scraper's layout).
- **Where:** `projects/ROCKNIX/packages/network/rclone/sources/cloud_content_restore:675-683,1240-1247`
- **Acceptance:** Build the match's excludes from `MEDIA_DIRS`; add `magazines` there. A test or VM run that fails against the round's code and passes with the fix.

## PL-040: A selected system with no local folder is reported as already matching

- **Severity:** Medium
- **Source Finding:** F-D6-06 (gpt)
- **What:** A selected system with no local folder is reported as already matching.
- **Where:** `projects/ROCKNIX/packages/network/rclone/sources/cloud_content_restore:732`
- **Acceptance:** Say the folder is missing. A test or VM run that fails against the round's code and passes with the fix.

## PL-041: A failed BIOS listing reads as no BIOS, and the restore reports success

- **Severity:** Medium
- **Source Finding:** F-D6-09 (gpt)
- **What:** A failed BIOS listing reads as no BIOS, and the restore reports success.
- **Where:** `projects/ROCKNIX/packages/network/rclone/sources/cloud_content_restore` `exists_remote`, `:1418`
- **Acceptance:** Use the listing helper; a failed listing fails. A test or VM run that fails against the round's code and passes with the fix.

## PL-042: The transfer keeps its whole progress stream on tmpfs

- **Severity:** Medium
- **Source Finding:** F-D6-11 (gpt) + F-D6a-19 (claude)
- **What:** The transfer keeps its whole progress stream on tmpfs.
- **Where:** `projects/ROCKNIX/packages/network/rclone/sources/cloud_content_transfer:93,118-121`
- **Acceptance:** A rolling trace. A test or VM run that fails against the round's code and passes with the fix.

## PL-043: The scan reports cloud BIOS files the restore never brings

- **Severity:** Medium
- **Source Finding:** F-D6-14 (gpt) + F-D6a-08 (claude)
- **What:** The scan reports cloud BIOS files the restore never brings.
- **Where:** `projects/ROCKNIX/packages/network/rclone/sources/cloud_content_restore:1278,1297,1539`
- **Acceptance:** Filter the BIOS lines like the transfer. A test or VM run that fails against the round's code and passes with the fix.

## PL-044: The plan's file count reads 1 for 1,000 files or more, and the cap then reads as YOUR CLOUD WOULDN'T TAKE THE FILES

- **Severity:** Medium
- **Source Finding:** F-D6a-03 (claude)
- **What:** The plan's file count reads 1 for 1,000 files or more, and the cap then reads as YOUR CLOUD WOULDN'T TAKE THE FILES.
- **Where:** `projects/ROCKNIX/packages/network/rclone/sources/cloud_content_restore:769-773,1015-1018`
- **Acceptance:** `rclone size --json`; land after PL for F-D6a-02 (G-02). A test or VM run that fails against the round's code and passes with the fix.

## PL-045: `redact_credentials` leaves the tail of an unquoted value with a space, quote, `&` or `;`

- **Severity:** Medium
- **Source Finding:** F-D7-03 (gpt) + F-D7c-01 (claude)
- **What:** `redact_credentials` leaves the tail of an unquoted value with a space, quote, `&` or `;`.
- **Where:** `projects/ROCKNIX/packages/rocknix/profile.d/001-functions:109-112`
- **Acceptance:** Rest-of-line redaction for key=value lines, a separate rule for command lines; one shared vector list with ES's `maskSecrets`. A test or VM run that fails against the round's code and passes with the fix.

## PL-046: A fresh install's first deliberate `BACKUPMETHOD=sync` is reverted once

- **Severity:** Medium
- **Source Finding:** F-D7-16 (gpt) + F-D7b-04 (claude)
- **What:** A fresh install's first deliberate `BACKUPMETHOD=sync` is reverted once.
- **Where:** `projects/ROCKNIX/packages/network/rclone/sources/cloud_sync_helper:567-578`
- **Acceptance:** Set the marker when the conf already says copy. A test or VM run that fails against the round's code and passes with the fix.

## PL-047: The setters accept a saves folder nested in the settings folder (or the reverse)

- **Severity:** Medium
- **Source Finding:** F-D7b-11 (claude)
- **What:** The setters accept a saves folder nested in the settings folder (or the reverse).
- **Where:** `cloud_setup:654-678`
- **Acceptance:** A nesting check, as the comment claims. A test or VM run that fails against the round's code and passes with the fix.

## PL-048: The boot check deletes a whole `.tmp` beside a cut live file

- **Severity:** Medium
- **Source Finding:** F-D8-03 (gpt)
- **What:** The boot check deletes a whole `.tmp` beside a cut live file.
- **Where:** `chksysconfig:57-63,265-275`
- **Acceptance:** One definition of a whole `system.cfg` for boot, shell and ES (F-D8a-02, F-D8a-08). A test or VM run that fails against the round's code and passes with the fix.

## PL-049: The pre-restore copy and the mark are not flushed before extraction

- **Severity:** Medium
- **Source Finding:** F-D8-04 (gpt) = F-D8a-01 (claude)
- **What:** The pre-restore copy and the mark are not flushed before extraction.
- **Where:** `backuptool:655-656,1614-1618,1679-1680,1759`
- **Acceptance:** fsync the two files and their directories. A test or VM run that fails against the round's code and passes with the fix.

## PL-050: A launch refused after its ticket is claimed blocks every later launch until reboot

- **Severity:** Medium
- **Source Finding:** F-D8-08 (gpt) = F-D8b-01 (claude)
- **What:** A launch refused after its ticket is claimed blocks every later launch until reboot.
- **Where:** `runemu.sh:60-75`; `game_retirement:282-309,516-519`
- **Acceptance:** Authorize after the lifecycle checks; a terminal cancel for a claimed, unlaunched ticket. A test or VM run that fails against the round's code and passes with the fix.

## PL-051: The evidence bundle copies cloud cache data (saves) into a bundle meant for someone else

- **Severity:** Medium
- **Source Finding:** F-D8-10 (gpt)
- **What:** The evidence bundle copies cloud cache data (saves) into a bundle meant for someone else.
- **Where:** `rocknix-evidence` collect
- **Acceptance:** Exclude the cloud cache. A test or VM run that fails against the round's code and passes with the fix.

## PL-052: `valid()` refuses a `system.cfg` with a comment or indented line, and the next boot rolls the session back

- **Severity:** Medium
- **Source Finding:** F-D8a-02 (claude)
- **What:** `valid()` refuses a `system.cfg` with a comment or indented line, and the next boot rolls the session back.
- **Where:** `chksysconfig:62`; `autostart/001-setup:26-34`
- **Acceptance:** Judge validity after the same strip `sort_settings` does. A test or VM run that fails against the round's code and passes with the fix.

## PL-053: `wifictl connect` deletes the saved profile before the attempt

- **Severity:** Medium
- **Source Finding:** F-D8c-02 (claude)
- **What:** `wifictl connect` deletes the saved profile before the attempt.
- **Where:** `wifictl:172-180`
- **Acceptance:** Keep the profile until the new activation succeeds; delete only a profile this run created. A test or VM run that fails against the round's code and passes with the fix.

## PL-054: A 120 s uninterruptible stall reboots H700 and RK devices, leaving no trace on three RK families

- **Severity:** Medium
- **Source Finding:** F-D8c-03 (claude)
- **What:** A 120 s uninterruptible stall reboots H700 and RK devices, leaving no trace on three RK families.
- **Where:** `hang-policy.conf`; D-SYS-003
- **Acceptance:** Raise `hung_task_timeout_secs` or drop `hung_task_panic`; correct `handheld-evidence.md:63-67`. A test or VM run that fails against the round's code and passes with the fix.

## PL-055: A committed FEX journal that fails re-validation refuses every later install

- **Severity:** Medium
- **Source Finding:** F-D9-01 (gpt) = F-D9a-03 (claude)
- **What:** A committed FEX journal that fails re-validation refuses every later install.
- **Where:** `Install Steam.sh:590-715,737,746-748`
- **Acceptance:** fsync the committed tree; on a re-validation failure after a clean commit, offer the clean re-stage. A test or VM run that fails against the round's code and passes with the fix.

## PL-056: A lone `state.tmp` breaks the runtime recovery on every later run

- **Severity:** Medium
- **Source Finding:** F-D9-03 (gpt) + F-D9b-04 (claude)
- **What:** A lone `state.tmp` breaks the runtime recovery on every later run.
- **Where:** `Install Steam.sh:896-902,930-939`
- **Acceptance:** Mirror the FEX recovery. A test or VM run that fails against the round's code and passes with the fix.

## PL-057: `build_distro` prunes `target/` before `scripts/image` can refuse an identity reuse

- **Severity:** Medium
- **Source Finding:** F-D9-06 (gpt) + F-D9c-02 (claude)
- **What:** `build_distro` prunes `target/` before `scripts/image` can refuse an identity reuse.
- **Where:** `scripts/build_distro:81-84`; `scripts/image:78-82`
- **Acceptance:** Check before pruning. A test or VM run that fails against the round's code and passes with the fix.

## PL-058: One 900 s clock covers download and extraction; no progress is shown

- **Severity:** Medium
- **Source Finding:** F-D9a-01, F-D9a-04 (claude)
- **What:** One 900 s clock covers download and extraction; no progress is shown.
- **Where:** `Install Steam.sh:286-293,493-519`
- **Acceptance:** A stall timeout on growth, a separate extraction bound, a progress line. A test or VM run that fails against the round's code and passes with the fix.

## PL-059: A hard interruption during the client download leaves a start record nothing retires

- **Severity:** Medium
- **Source Finding:** F-D9b-01 (claude)
- **What:** A hard interruption during the client download leaves a start record nothing retires.
- **Where:** `Install Steam.sh:2340-2369,2442-2446,2681-2684`
- **Acceptance:** Record pid, start time and boot id; retire a record whose process is gone. A test or VM run that fails against the round's code and passes with the fix.

## PL-060: A tier change keeps the last system's label, so a settings failure is blamed on a system

- **Severity:** Medium
- **Source Finding:** F-E1-03 (gpt) + F-E1b-01 (claude)
- **What:** A tier change keeps the last system's label, so a settings failure is blamed on a system.
- **Where:** ES `CloudTransferJob.cpp:285-337`
- **Acceptance:** Clear the unit label on Tier. A test or VM run that fails against the round's code and passes with the fix.

## PL-061: One helper call under a 3 s timeout decides an UNKNOWN retirement, and every later launch is refused

- **Severity:** Medium
- **Source Finding:** F-E1c-02 (claude)
- **What:** One helper call under a 3 s timeout decides an UNKNOWN retirement, and every later launch is refused.
- **Where:** ES `FileData.cpp:1278`; `LaunchRetirement.cpp:198,357-360`
- **Acceptance:** Measure the helper at exit on the VM; then decide (a register row) whether a read-only re-observation is allowed. A test or VM run that fails against the round's code and passes with the fix.

## PL-062: The rescan compares only the start folder's mtime; a ROM added in a subfolder is missed

- **Severity:** Medium
- **Source Finding:** F-E2-08 (gpt) + F-E2b-04 (claude)
- **What:** The rescan compares only the start folder's mtime; a ROM added in a subfolder is missed.
- **Where:** ES `SystemData.cpp:378-388`
- **Acceptance:** A recursive fingerprint. A test or VM run that fails against the round's code and passes with the fix.

## PL-063: The hash library fetch blocks the interface for up to about 40 s at the link's return (#300)

- **Severity:** Medium
- **Source Finding:** F-E2-09 (gpt) + F-E2b-06 (claude)
- **What:** The hash library fetch blocks the interface for up to about 40 s at the link's return (#300).
- **Where:** ES `ThreadedHasher.cpp:51`; `SystemData.cpp:1098`
- **Acceptance:** Fetch on a worker (#300). A test or VM run that fails against the round's code and passes with the fix.

## PL-064: A network saved under another profile name fails to join by SSID

- **Severity:** Medium
- **Source Finding:** F-E2-13 (gpt) + F-E2b-07 (claude)
- **What:** A network saved under another profile name fails to join by SSID.
- **Where:** ES `WifiText.cpp:233-260`
- **Acceptance:** Return the matching profile's name. A test or VM run that fails against the round's code and passes with the fix.

## PL-065: Unbounded Python reads on every return to the cloud page

- **Severity:** Medium
- **Source Finding:** F-E3-06 (gpt) + F-E3b-05, F-E3c-06 (claude)
- **What:** Unbounded Python reads on every return to the cloud page.
- **Where:** ES `GuiMenu.cpp:5766,5776,7657-7666`
- **Acceptance:** A worker and a cache. A test or VM run that fails against the round's code and passes with the fix.

## PL-066: CONTINUE with nothing ticked wipes the remembered selection and reads COMPLETED

- **Severity:** Medium
- **Source Finding:** F-E3-10 (gpt) + F-E3b-09 (claude)
- **What:** CONTINUE with nothing ticked wipes the remembered selection and reads COMPLETED.
- **Where:** ES `GuiMenu.cpp:4733-4746`; `cloud_content_backup:551-555`
- **Acceptance:** Build CONTINUE only when something is ticked. A test or VM run that fails against the round's code and passes with the fix.

## PL-067: Failures show a raw `>>> why` or a tool's last line, unlocalized

- **Severity:** Medium
- **Source Finding:** F-E3-13 (gpt) + F-E3a-03 (claude)
- **What:** Failures show a raw `>>> why` or a tool's last line, unlocalized.
- **Where:** ES `GuiMenu.cpp:390`
- **Acceptance:** Localize the why; fall back to the fail text. A test or VM run that fails against the round's code and passes with the fix.

## PL-068: The protocol-shape table is a hand copy that cannot fail on a new emitter

- **Severity:** Medium
- **Source Finding:** F-E5-05 (gpt) + F-E5a-03 (claude)
- **What:** The protocol-shape table is a hand copy that cannot fail on a new emitter.
- **Where:** ES `CloudTextTests.cpp:632+`
- **Acceptance:** Generate it from the scripts. A test or VM run that fails against the round's code and passes with the fix.

## PL-069: Three ES tests that cannot fail on the defect they guard (cache flag ignored, launch never asserted, captures copied)

- **Severity:** Medium
- **Source Finding:** F-E7-04, F-E7-05, F-E7-06 (gpt) + F-E7a-02..04 (claude)
- **What:** Three ES tests that cannot fail on the defect they guard (cache flag ignored, launch never asserted, captures copied).
- **Where:** ES `tests/cloud-gated-row.py:54`, `launch-capture-gate.py:60-71`, `cloud-oauth-lifetime.py:166-169`
- **Acceptance:** Make each fail against the old code first. A test or VM run that fails against the round's code and passes with the fix.

## PL-070: WebKit's sandbox is compiled out, the window runs as root, and non-gesture navigation skips the host check

- **Severity:** Medium
- **Source Finding:** G-10: F-D1-10 (both), F-D3-03, F-D3a-02, F-D3a-06
- **What:** WebKit's sandbox is compiled out, the window runs as root, and non-gesture navigation skips the host check.
- **Where:** `packages/web/webkitgtk/package.mk:94`; `cloud-signin-window@.service`; `cloud-signin-window.c:1350-1400`
- **Acceptance:** Run the window unprivileged and filter non-gesture main-frame navigation, or record the trade-off. A test or VM run that fails against the round's code and passes with the fix.

## PL-071: Turning offline achievements off undoes a HARDCORE MODE ON made while it was on

- **Severity:** Medium
- **Source Finding:** N-4 (batch G)
- **What:** Turning offline achievements off undoes a HARDCORE MODE ON made while it was on.
- **Where:** `lifecycle_systemd.py:510-512`
- **Acceptance:** Keep a hardcore value the player changed since the enable; D-RA-002 gains the case. A test or VM run that fails against the round's code and passes with the fix.

## Low Priority / Improvements

## PL-072: Correct the rule files and comments that describe what the code does not do

- **Severity:** Low
- **Source Finding:** rules and comments (rule drift found by this audit)
- **What:** `rclone-cloud-sync.md:130-131` (retired Tools symlinks), `:256` (a one-level refusal that does not exist), `:770-772` (MinIO's `cat` of a missing key, refuted on the VM); `handheld-evidence.md:63-67` (a hung-task reboot SM8550 and RK3326 never do); the sign-in window's header (`cloud-signin-window.c:17-19`); `MaskSecretsTests.cpp:25`; `GuiMenu.cpp:5291-5294`; the dead Tools entries in `misc/modules/sources/gamelist.xml:63-85`; `.gitignore`'s `seats/*.diff` pattern, which misses `seats/full/`.
- **Where:** see What
- **Acceptance:** Each named line matches the code, or the code changes to match it.

## PL-073: Upstream-fit items before any PR is cut

- **Severity:** Low
- **Source Finding:** P-01 and the seats' upstream-fit sections
- **What:** doctest's missing `LICENSE.txt` (P-01); our name and wordmark under `#if defined(ROCKNIX)` (F-E4b-01, F-E5b-01); the ES recipe's custody route (F-D8-07); decision IDs and issue numbers in shipped comments (both seats).
- **Where:** see What
- **Acceptance:** Each is answered in the PR series' map before its PR is cut (`docs/pr-series/map.txt`).

## PL-074: Sweep the remaining seat items by area

- **Severity:** Low
- **Source Finding:** the verified Lows (02 § Verification, batches K, L, M) and the 1,158 unverified Medium and Low seat items
- **What:** About 100 verified Lows (each with its line and one-line fix in 02) and the seats' unverified Mediums and Lows (02 § Findings index), the way #308 swept the September audit's.
- **Where:** see What
- **Acceptance:** A follow-up issue lists them by area with a disposition for each; none blocks the call.


## Phase 7 resolution gate

Read from commands on 2026-11-29 (`git log --grep` over `ab3dc40407..feature/m7-audit-fixes-20261129` and the ES `3582ac97ce..m7/audit-fixes-es-20261129`, and the QA logs that name each item). An item stays Open until its acceptance is met on the rebuilt image; "fixed" names the commits, not a tick.

| PL | Outcome | Evidence |
| --- | --- | --- |
| PL-001 | Open | Fixed by `54c1e5c318` (#1522), in no image yet. The keyboard walk is owed. |
| PL-002 | Open | Fixed, in no image yet. Commits naming it: `581145018d`, `86e700b7ae`. QA log: `2026-11-29-1526-pl002-match`. |
| PL-003 | Open | Fixed, in no image yet. Commits naming it: `86e700b7ae`. QA log: `2026-11-29-1526-pl002-match`. |
| PL-004 | Open | Fixed, in no image yet. Commits naming it: `63cb4bdd3f`. QA log: `2026-11-29-1526-pl004-dolphin-card`. |
| PL-005 | Open | Fixed, in no image yet. Commits naming it: `9838a3a0b2`. |
| PL-006 | Open | Fixed, in no image yet. Commits naming it: `3dd7196865`, `8c2a48184b`. QA log: `2026-11-29-1526-pl006-admission`. |
| PL-007 | Open | Fixed, in no image yet. Commits naming it: ES `3eb03111b`. |
| PL-008 | Open | Fixed, in no image yet. Commits naming it: `598ebe888f`. QA log: `2026-11-29-1526-pl008-009-phone-delivery`. |
| PL-009 | Open | Fixed, in no image yet. Commits naming it: `a29c434cf9`, `2b2ffea653`. QA log: `2026-11-29-1526-pl008-009-phone-delivery`. |
| PL-010 | Open | Fixed, in no image yet. Commits naming it: ES `4f37b275e`, `48cbcab42`; the ASan/TSan race test ES `5a3c434a5` and the stop-flag fix it found ES `d708f2097` (branch `m7/pl010-asan-race`, to merge once es-syntax-check runs on build 30's tree). QA log: `2026-11-30-1526-pl010-asan-race`. |
| PL-011 | Open | Fixed, in no image yet. Commits naming it: ES `3edf0bcfc`. |
| PL-012 | Open | Fixed, in no image yet. Commits naming it: ES `94acd05ca`. |
| PL-013 | Open | Fixed, in no image yet. Commits naming it: `6c7e8ebe51`, `1897cf2a43`. QA log: `2026-11-29-1526-pl013-exit-hotkey`. |
| PL-014 | Open | Fixed, in no image yet. Commits naming it: `432fdd044d`. QA log: `2026-11-29-1526-pl014-settings-upload`. |
| PL-015 | Open | Fixed, in no image yet. Commits naming it: `212fed3ff5`; ES `62863458e`. QA log: `2026-11-29-1526-pl015-bucket-saves`. |
| PL-016 | Open | Fixed, in no image yet. Commits naming it: `b9f2a42528`; ES `1fa1c97d6`. QA log: `2026-11-29-1526-pl016-saves-card`. |
| PL-017 | Open | Fixed, in no image yet. Commits naming it: `6bf2398fa5`, `ff34eb1e49`. QA log: `2026-11-29-1526-pl017-steam-extract`. |
| PL-018 | Open | Fixed, in no image yet. Commits naming it: `a49d9212a9`. QA log: `2026-11-29-1526-pl018-steam-root`. |
| PL-019 | Open | Fixed, in no image yet. Commits naming it: ES `126f9bcb7`. QA log: `2026-11-29-1526-pl019-media-credentials`. |
| PL-020 | Open | Fixed, in no image yet. Commits naming it: `dfb55d9c5e`. QA log: `2026-11-29-1526-pl020-057-build-identity`. |
| PL-021 | Open | Fixed, in no image yet. Commits naming it: `dd19dc34a7`. |
| PL-022 | Open | Fixed, in no image yet. Commits naming it: `9a05aa9888`. QA log: `2026-11-29-1526-pl022-mangohud-sources`. |
| PL-023 | Open | Fixed by `63cb4bdd3f`, merged by `fd3fdab21e`, which names it; in no image yet. QA log `2026-11-29-1526-pl004-dolphin-card`. |
| PL-024 | Open | Fixed, in no image yet. Commits naming it: `fff98aafd8`. QA log: `2026-11-29-1526-pl024-ssh-mdns`. |
| PL-025 | Open | Fixed, in no image yet. Commits naming it: `c8b4eec48d`. QA log: `2026-11-29-1526-pl025-028-050-071-launch-ra`. |
| PL-026 | Open | Fixed, in no image yet. Commits naming it: `4d062da570`. QA log: `2026-11-29-1526-pl025-028-050-071-launch-ra`. |
| PL-027 | Open | Fixed, in no image yet. Commits naming it: `2fef925c20`. QA log: `2026-11-29-1526-pl025-028-050-071-launch-ra`. |
| PL-028 | Open | Fixed, in no image yet. Commits naming it: `252a813cee`. QA log: `2026-11-29-1526-pl025-028-050-071-launch-ra`. |
| PL-029 | Open | Fixed, in no image yet. Commits naming it: `902ce6a999`, `e56ceff0df`. QA log: `2026-11-29-1526-pl029-035-cloud-saves`. |
| PL-030 | Open | Fixed, in no image yet. Commits naming it: `8c0d480e5d`. QA log: `2026-11-29-1526-pl030-capture-journal`. |
| PL-031 | Open | Fixed, in no image yet. The ES half (the reason passed through) by ES `1fa1c97d6`; the distribution half (the archive list, not the folder) by `432fdd044d`, PL-014's commit, which does not name it; its case `ea2fa7520f` fails on the round. QA log: `2026-11-29-1526-pl031-rotated-archives`. |
| PL-032 | Open | Fixed, in no image yet. Commits naming it: `170f570d4a`. QA log: `2026-11-29-1526-pl029-035-cloud-saves`. |
| PL-033 | Open | Fixed, in no image yet. Commits naming it: `bb837cd544`. QA log: `2026-11-29-1526-pl029-035-cloud-saves`. |
| PL-034 | Open | Fixed, in no image yet. Commits naming it: `a29c434cf9`. QA log: `2026-11-29-1526-pl029-035-cloud-saves`. |
| PL-035 | Open | Fixed, in no image yet. Commits naming it: `ea268c8d5b`. QA log: `2026-11-29-1526-pl029-035-cloud-saves`. |
| PL-036 | Open | Fixed, in no image yet. Commits naming it: `effa9c61f7`. QA logs: `2026-11-29-1526-pl036-042-053`, `2026-11-29-1526-pl037-capture-copy`. |
| PL-037 | Open | Fixed, in no image yet. Commits naming it: `8af9bd4a9d`, `88572c9f51`. QA logs: `2026-11-29-1526-pl037-capture-copy`, `2026-11-29-1526-pl036-042-053`. |
| PL-038 | Open | Fixed, in no image yet. Commits naming it: `86e700b7ae`. QA log: `2026-11-29-1526-pl002-match`. |
| PL-039 | Open | Fixed, in no image yet. Commits naming it: `4260f1c848`. QA log: `2026-11-29-1526-pl039-media-folders`. |
| PL-040 | Open | Fixed, in no image yet. Commits naming it: `7acab3db42`, `1e9d681030`. QA logs: `2026-11-29-1526-pl040-041-043-content`, `2026-11-29-1526-pl045-redaction`. |
| PL-041 | Open | Fixed, in no image yet. Commits naming it: `1e9d681030`. QA log: `2026-11-29-1526-pl040-041-043-content`. |
| PL-042 | Open | Fixed, in no image yet. Commits naming it: `1e42e0ef48`. QA logs: `2026-11-29-1526-pl036-042-053`, `2026-11-29-1526-pl037-capture-copy`. |
| PL-043 | Open | Fixed, in no image yet. Commits naming it: `1e9d681030`. QA log: `2026-11-29-1526-pl040-041-043-content`. |
| PL-044 | Open | Fixed, in no image yet. Commits naming it: `86e700b7ae`. QA log: `2026-11-29-1526-pl002-match`. |
| PL-045 | Open | Fixed, in no image yet. Commits naming it: `7acab3db42`. QA log: `2026-11-29-1526-pl045-redaction`. |
| PL-046 | Open | Fixed, in no image yet. Commits naming it: `041f0fca2f`. QA log: `2026-11-29-1526-pl046-sync-choice`. |
| PL-047 | Open | Fixed, in no image yet. Commits naming it: `ba669cfd60`; ES `63d506388`. QA log: `2026-11-29-1526-pl047-nested-folders`. |
| PL-048 | Open | Fixed, in no image yet. Commits naming it: `dd19dc34a7`, `53f7c884af`. QA log: `2026-11-29-1526-pl048-052-boot-check`. |
| PL-049 | Open | Fixed, in no image yet. Commits naming it: `c41cc7c813`, `770ee5db1d`. QA log: `2026-11-29-1526-pl049-restore-flush`. |
| PL-050 | Open | Fixed, in no image yet. Commits naming it: `d013c77747`. QA log: `2026-11-29-1526-pl025-028-050-071-launch-ra`. |
| PL-051 | Open | Fixed, in no image yet. Commits naming it: `c41cc7c813`. |
| PL-052 | Open | Fixed, in no image yet. Commits naming it: `53f7c884af`. QA log: `2026-11-29-1526-pl048-052-boot-check`. |
| PL-053 | Open | Fixed, in no image yet. Commits naming it: `97996b9d84`, `2bff4c70ce`. QA logs: `2026-11-29-1526-pl036-042-053`, `2026-11-29-1526-pl037-capture-copy`. |
| PL-054 | Open | Fixed, in no image yet. Commits naming it: `515fd4d0f0`. QA log: `2026-11-29-1526-pl054-hang-policy`. |
| PL-055 | Open | Fixed, in no image yet. Commits naming it: `24dc965a78`. QA log: `2026-11-29-1526-pl055-059-steam`. |
| PL-056 | Open | Fixed, in no image yet. Commits naming it: `da991f2b45`. QA log: `2026-11-29-1526-pl055-059-steam`. |
| PL-057 | Open | Fixed, in no image yet. Commits naming it: `05b5d82851`. QA log: `2026-11-29-1526-pl020-057-build-identity`. |
| PL-058 | Open | Fixed, in no image yet. Commits naming it: `a4522e5c85`. QA log: `2026-11-29-1526-pl055-059-steam`. |
| PL-059 | Open | Fixed, in no image yet. Commits naming it: `6bf2398fa5`. QA log: `2026-11-29-1526-pl055-059-steam`. |
| PL-060 | Open | Fixed, in no image yet. Commits naming it: ES `9d7cefa6b`. QA log: `2026-11-29-1526-pl060-069-es`. |
| PL-061 | Open | Fixed, in no image yet. Commits naming it: ES `87ba812fc` (D-SYS-015). QA log: `2026-11-29-1526-pl061-retirement-reobserve`. |
| PL-062 | Open | Fixed, in no image yet. Commits naming it: ES `a321d8186`. QA log: `2026-11-29-1526-pl060-069-es`. |
| PL-063 | Open | Fixed, in no image yet. Commits naming it: ES `012fe9693`. QA log: `2026-11-29-1526-pl060-069-es`. |
| PL-064 | Open | Fixed, in no image yet. Commits naming it: ES `3f8310c83`. QA logs: `2026-11-29-1526-pl048-052-boot-check`, `2026-11-29-1526-pl060-069-es`, `2026-11-29-1526-pl064-wifi-typed-join`. |
| PL-065 | Open | Fixed, in no image yet. Commits naming it: ES `3d8a35d0c`. QA log: `2026-11-29-1526-pl060-069-es`. |
| PL-066 | Open | Fixed, in no image yet. Commits naming it: ES `bb07a6409`. |
| PL-067 | Open | Fixed, in no image yet. Commits naming it: ES `5023f970e`, `f0b65bede`. QA log: `2026-11-29-1526-pl060-069-es`. |
| PL-068 | Open | Fixed, in no image yet. Commits naming it: ES `5023f970e`. QA log: `2026-11-29-1526-pl060-069-es`. |
| PL-069 | Open | Fixed, in no image yet. Commits naming it: ES `b54d91144`. QA log: `2026-11-29-1526-pl060-069-es`. |
| PL-070 | Deferred | #1531, the owner's decision D-NET-020: the sign-in window ships in 0.0.1 as it is, and its hardening goes into the next release. |
| PL-071 | Open | Fixed, in no image yet. Commits naming it: `c0fc1885a3`. QA log: `2026-11-29-1526-pl025-028-050-071-launch-ra`. |
| PL-072 | Open | Fixed, in no image yet. Commits naming it: `6d2adc15ed` (the sign-in header; the two retired Tools entries and their icons); ES `681ee2ad4` (GuiMenu's two backuptool comments, MaskSecretsTests' quoting comment); the rule lines (`rclone-cloud-sync.md` Tools and MinIO, `handheld-evidence.md` hung tasks) and `.gitignore`'s full packets on `next` in the commit that carries this row. `rclone-cloud-sync.md`'s one-level refusal line was already corrected by PL-015's fix. |
| PL-073 | Deferred | #322, the PR series: its acceptance is an answer in `docs/pr-series/map.txt` before each PR is cut; the four items are carried there (comment 7265059627). None changes the candidate. |
| PL-074 | Resolved | #1534 lists the 1,210 remaining seat items by area, each with a disposition (covered 72, fixed-by 6, refuted 12, upstream-fit 8, verified-low 94, to-verify 1,018); the rows are `pl074-items.tsv` beside this file, `ae9bebd51a`. None blocks the call. |
