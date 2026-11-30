# Punch List — the M7 release candidate audit (#555)

**Generated:** 2026-11-29  
**Source Audit:** `docs/audits/2026_11_29-milestone-m7-release-candidate/04-analysis.md`  
**Punch-list issue (Phase 6):** #1526  
**Total Items:** 74 (Critical: 1, High: 18, Medium: 52, Low: 3)

---

## Instructions for Executing Agent

Each item is a discrete fix, verified on the VM where the code allows it, on `feature/m7-audit-fixes-20261129` (the round `build/m7-rc-round-20261125` stays frozen). A fix that changes the build sends the set back to release step 2: a new head, a cold build of every image from it, and the VM proofs again before any device sees it. Read the item's evidence in `02-forward-audit.md` § Verification before changing code: the line numbers are the round's (`ab3dc40407`, ES `3582ac97ce`). Every change cites its PL id and the audit issue.

The order inside a group matters where an item says so (G-02: the match's safeguards before its count).

---

## Critical Priority

## PL-001: The on-screen keyboard's ENTER kills the sign-in window; DEL closes the keyboard

- **Severity:** Critical
- **Category:** Interaction Defect
- **Source Finding:** F-D3-01 (gpt) = F-D3a-01 (claude); #1522
- **Owner area:** sign-in window
- **What:** `osk_type()` delivers synthetic keys through `gtk_main_do_event`, the toplevel's `on_key` handler sees them first, and ENTER re-presses itself until the stack ends; BackSpace hides the keyboard instead of deleting.
- **Where:** `projects/ROCKNIX/packages/network/cloud-signin-window/sources/cloud-signin-window.c:146-166,1164-1173,1531`
- **Why:** A crash on the common path for typing a sign-in on the handheld, in every build since 2026-08-31.
- **Evidence:** VM, build 29: 4,768 Return events in one millisecond and the window gone (`docs/qa-logs/2026-11-29-signin-osk-enter/run-2/`); again through `cloud_oauth` (G-05: 4,758; the lifecycle recovered, a second sign-in opened).
- **Acceptance:** The fix (`54c1e5c318`, an `injecting` flag around `osk_type()`'s whole delivery, which every synthetic key passes) is built into an image; on the VM, ENTER on the keyboard submits once and the window lives, DEL deletes one character and the keyboard stays, every other key the keyboard can send is typed once; a walk over the keyboard is added to the visual-QA walks so the path has a frame (es-ui-style-guide.md § flow evidence).

## High Priority

## PL-002: MATCH removes folders that are not systems: themes, bezels, music, and the BIOS folder

- **Severity:** High
- **Category:** Interaction Defect
- **Source Finding:** G-03 (claude refutation) with F-D6-01 (gpt) = F-D6a-01 (claude)
- **Owner area:** cloud content (match)
- **What:** The local enumerators skip only savefiles, savestates, screenshots and backup; SELECT ALL stores every scanned row, and MATCH plans `remove` for any stored name the cloud lacks. The backup never uploads those folders, so after SELECT ALL a MATCH deletes the player's installed themes and bezels; a `bios` selection meets the rule-3 gap.
- **Where:** `projects/ROCKNIX/packages/network/rclone/sources/cloud_content_restore:39,726-782,1015-1027,1160-1168,1380-1409`; ES `GuiMenu.cpp` `cloudContentSystemPicker`, `cloudOpenMatch`
- **Why:** Deletion of a player's own data behind a confirmation whose list reads like systems.
- **Evidence:** Batch H (H1), source traced from the picker to the delete; F-D6-01 confirmed in the first pass.
- **Acceptance:** MATCH, restore and `--set-systems` accept only names the device's system list knows, and `bios` only as its own tier; a VM run that ticks SELECT ALL with `themes` and `bezels` present and runs MATCH against a cloud without them plans no removal of either; the same with a copied-up `ROMs/savefiles`.

## PL-003: CREATE FOLDERS' own `BIOS/README.txt` defeats the empty-cloud safeguard

- **Severity:** High
- **Category:** Interaction Defect
- **Source Finding:** F-D6a-02 (claude); G-02 (claude refutation)
- **Owner area:** cloud content (match)
- **What:** `cloud_root_populated` passes on any file under `BIOS/` and on an empty `ROMs/<sys>` folder; the setup's seeded README makes a fresh folder count as populated, and MATCH plans removal of every selected system.
- **Where:** `projects/ROCKNIX/packages/network/rclone/sources/cloud_content_restore:698-704`; `cloud_setup --seed-folders`
- **Why:** Rule 3 exists to stop exactly this; the remaining guard is a dialog whose count is wrong for large systems (PL for F-D6a-03).
- **Evidence:** Batch D; confirmed by reading; G-02's interplay confirmed with the VM count (1,234 files plan as 1).
- **Acceptance:** Rule 3 counts only real content files (no README, no empty folders); a VM run: CREATE FOLDERS with BIOS ticked, select a system with local files, MATCH, and the run refuses with the empty-cloud reason. Lands with or before the count fix (G-02).

## PL-004: Dolphin refuses every GameCube and Wii launch on a raw memory card the old launcher left

- **Severity:** High
- **Category:** Upgrade Path
- **Source Finding:** F-D2b-01 (claude); G-09
- **Owner area:** emulators (Dolphin)
- **What:** `dolphin-save-paths` refuses any managed path that is a real file; a card Dolphin wrote into the config folder (upstream links a card only if one already exists under roms/bios) stays real, and `plan()` checks every GC card whatever the system, so Wii launches stop too.
- **Where:** `dolphin-save-paths:149-191,240-286`; upstream `start_dolphin_gc.sh:93-110`
- **Why:** Every Dolphin launch refused after an update until files are moved by hand; the Nova runs this script, and upstream's Dolphin devices would.
- **Evidence:** Batch J (J3) against the pinned Dolphin source and upstream's launcher.
- **Acceptance:** A raw card left in the config folder is adopted (moved to `roms/bios/GC/`, the original kept under a second name until the move verifies) instead of refused; `tools/vm-upgrade-rehearsal` seeds a raw card and checks the next GC and Wii launch starts and the card's bytes are intact; F-D2b-03's leftover stage is cleaned or adopted at the next run.
  - *Amended 2026-11-30 by the audit of the fixes (#1537, C-DIST7-03, PL-104): the image this is proven on ships no Dolphin, so `tools/vm-upgrade-rehearsal` cannot launch a GC or Wii game. The proof is the host harness `docs/qa-logs/2026-11-29-1526-pl004-dolphin-card/harness.py` run against the shipped script on each candidate, and the launch on a device that ships Dolphin (the Nova) is an open item to test. An identical card in both places is adopted, not refused (D-SYS-016).*

## PL-005: DuckStation's RK3566 config link is gone, so every RK3566 build fails

- **Severity:** High
- **Category:** Upstream Fit
- **Source Finding:** F-D2b-02 (claude)
- **Owner area:** emulators (DuckStation)
- **What:** `c2a5f85c93` (#1462) deleted the fork's `config/RK3566` directory without restoring upstream's `config/RK3566 -> InputPlumber` link; the recipe's `cp -a ${PKG_DIR}/config/${DEVICE}/*` fails under `set -e`.
- **Where:** `projects/ROCKNIX/packages/emulators/standalone/duckstation-sa/config/`, `package.mk:32`; `config/path:4`
- **Why:** The upstream PR would break a whole device family's build.
- **Evidence:** Batch J (J2): no `config/RK3566` in the round; upstream has the link; the other three deletions against the merge base are deliberate.
- **Acceptance:** `config/RK3566` is the link upstream has; `git diff upstream/next -- projects/ROCKNIX/packages/emulators/standalone/duckstation-sa/config` is empty; a check (or a one-package RK3566 build) runs `makeinstall_target` for every device's config directory.
  - *Amended 2026-11-30 by the audit of the fixes (#1537, PL-206): the diff against upstream cannot be empty beside the fork's own DuckStation settings lines; the check is that `config/RK3566` is upstream's link and the fork's lines are the only difference, named in the commit.*

## PL-006: After a sign-in or a toggle, a HARDCORE MODE change refuses every later sign-in and toggle until reboot

- **Severity:** High
- **Category:** Interaction Defect
- **Source Finding:** N-1 (orchestrator) with F-D3c-01 (claude)
- **Owner area:** offline achievements lifecycle
- **What:** The terminal test compares the live flags with the recorded ones; a later HARDCORE change makes the last finished operation non-terminal for good, so `submit()` returns 75 to the next sign-in and to the toggle.
- **Where:** `raofflineproxy` patches 024-039: `lifecycle_observe.py:242-258`, `lifecycle_owner.py:336-340`; `browser_client.py:149-158`
- **Why:** An ordinary sequence (sign in, change HARDCORE MODE, sign in again) leaves cloud sign-in unusable on the device.
- **Evidence:** VM (N-1 attempt 2): S3 and S5 refused, S4 admitted; launches admitted throughout (G-01 refuted).
- **Acceptance:** A finished operation stays terminal when the flags change afterwards (the terminal phase is recorded at completion, not re-derived), and a stale record cannot refuse a new operation; the N-1 run passes: every sign-in after a HARDCORE change is admitted, the toggle too, before and after a reboot.
  - *Amended 2026-11-30 by the audit of the fixes (#1537, C-DIST1-01, C-DIST7-02): the terminal phase is recorded at completion under `operation.lock` and read from that record by every reader once the owner is gone (fix round `6b1aa74346`); the interface's parser half is #1542.*

## PL-007: The CREATE IT offer always fails

- **Severity:** High
- **Category:** Code Quality
- **Source Finding:** N-3 (VM-script agent, orchestrator-confirmed)
- **Owner area:** cloud setup (interface)
- **What:** ES's offer runs `cloud_setup --seed-folders saves` with one argument; `cloud_setup` requires the categories and the validation context's config id and exits 2, so the player reads COULDN'T CREATE IT. CHECK YOUR CONNECTION every time.
- **Where:** ES `es-app/src/CloudOffer.cpp:37`; `cloud_setup:778-790`
- **Why:** A feature that has never worked since the three-argument contract (`0282367b4a`), with a wrong reason.
- **Evidence:** VM: exit 2 with the argument refusal; the control with three arguments refuses on the id instead.
- **Acceptance:** The offer passes the selection and the config id as GuiMenu's CREATE FOLDERS does; on the VM the offer creates the saves folder and reads DONE; a test runs every ES call of `cloud_setup` against its argument check.

## PL-008: The phone keyboard doubles or drops characters of a provider password without showing it

- **Severity:** High
- **Category:** Code Quality
- **Source Finding:** F-D6-05 + F-D6-08 (gpt) = F-D6c-01 (claude); G-07
- **Owner area:** sign-in (phone keyboard)
- **What:** One failed probe resets `sent` and re-sends the whole box; a failed POST still advances `sent`. Both happen in a masked field.
- **Where:** `cloud_oauth` page script `poll()`, `deliver()`, `send()` (~1459-1492, ~1850-1857)
- **Why:** A wrong password reaches the provider repeatedly on flaky Wi-Fi, and the player cannot see why.
- **Evidence:** First pass (F-D6-05, F-D6-08) and both refutations; G-07's fix hazard confirmed by reading.
- **Acceptance:** Delivery batches are numbered and the device applies each once; the probe reports the count applied; the page says when delivery failed; a test drives a dropped probe, a dropped POST and a lost reply, and the field holds the box exactly.

## PL-009: The phone keyboard carries the provider password and the PIN over plain HTTP on the LAN

- **Severity:** High
- **Category:** Security
- **Source Finding:** F-D6c-02, F-D6d-01 (claude); D-NET-012
- **Owner area:** sign-in (phone keyboard)
- **What:** Served on the device's Wi-Fi address without TLS; the PIN is in the page and the path; F-D6d-05: any LAN host's ten bad requests lock the page; F-D6c-18: three of four pages are English only.
- **Where:** `cloud_oauth:871,1287,1312-1315,1413,1459-1469,3033,3111-3146,3393`
- **Why:** A provider password in cleartext on an offered route; the trade-off was never decided (D-NET-012 open since the September audit).
- **Evidence:** Batches E and I; disclosure text quoted; D-NET-012 under Open decisions.
- **Acceptance:** D-NET-012 is decided by Max (keep with the trade recorded, self-signed TLS, or no phone page) and the code matches the decision; the PIN lockout no longer counts a browser's `/favicon.ico` or any request without a PIN-shaped path; the PIN and done pages carry French (D-UI-051).

## PL-010: The hasher and the scraper delete themselves while a static pointer still names them

- **Severity:** High
- **Category:** Concurrency
- **Source Finding:** F-E2b-01 (claude), with F-E4-01 (gpt)
- **Owner area:** EmulationStation workers
- **What:** `ThreadedHasher::start()` saves settings and reads `mTotal` after its threads may have deleted it, then installs a dangling `mInstance`; `ThreadedScraper::stop()` writes through `mInstance` after `run()` may have deleted it.
- **Where:** ES `es-app/src/ThreadedHasher.cpp:120-126,244-253,362-384`; `es-app/src/scrapers/ThreadedScraper.cpp:242-251,325-338`
- **Why:** A use-after-free on a daily automatic pass; a dangling instance makes rescans, startup indexing and menus refuse for the session.
- **Evidence:** Orchestrator read of both lifecycles; batch I (I7).
- **Acceptance:** Each worker's lifetime is owned by one coordinator: the instance is installed before any thread starts and cleared only after every thread has joined, atomically; an ASan unit test races a one-game lookup pass against `start()` and a CANCEL against a finishing scrape.
  - *Amended 2026-11-30 by the audit of the fixes (#1537, G-ES1-01): upstream's workers are detached and never joined, and the fix keeps that; the instance is installed before any thread starts and cleared by the last worker as its run ends, before its `delete this`. The race test checks the thread count rather than a join (`docs/qa-logs/2026-11-30-1526-pl010-asan-race/`).*

## PL-011: A launch's permission to play through a send leaks into the next launch

- **Severity:** High
- **Category:** Interaction Defect
- **Source Finding:** F-E1c-01 (claude), with F-E1-01 (gpt)
- **Owner area:** EmulationStation launch gate
- **What:** `sPlayThroughSend` is set before the branches that may not launch and cleared only by the one that does; a refused or declined launch (a BIOS or format warning answered NO) leaves it set, and the next launch skips the end-of-game gate while a sync, including the startup restore, runs.
- **Where:** ES `es-app/src/FileData.cpp:854,904-908,990,1105,1113,1128,1190`; `ViewController.cpp:498-537`
- **Why:** A game can start on a save a running restore is about to replace.
- **Evidence:** Batch G (G4).
- **Acceptance:** The permission is bound to the one launch and job it was given for and cleared on every path that does not launch; a test declines a BIOS warning after a deferred launch and the next launch waits for a running sync.

## PL-012: Backing out while the offline setting is checked loses INDEX NEW GAMES AT STARTUP

- **Severity:** High
- **Category:** Acceptance Criteria Gap
- **Source Finding:** F-E4-02 (gpt)
- **Owner area:** offline achievements page
- **What:** The confirmation promises it, but the setter runs in the page's own refresher, behind `life.expired()`; "Checking..." lasts up to about 20 s.
- **Where:** ES `es-app/src/guis/GuiRetroAchievementsSettings.cpp` `offlineTogglePump`, `openOfflineAchievements`
- **Why:** A promise made at confirmation broken silently on a normal key press.
- **Evidence:** First pass; batch G (G5) for the duration.
- **Acceptance:** The consequence is applied by the process-wide completion for the original enable; a VM walk confirms TURN ON, presses BACK during "Checking...", and reads the index setting on.

## PL-013: The exit hotkey lost upstream's force-quit of a hung game

- **Severity:** High
- **Category:** Code Quality
- **Source Finding:** G-12 (claude refutation): F-D8-15 (gpt) + F-D8c-04 (claude)
- **Owner area:** exit hotkey
- **What:** Upstream added a fallback for unnamed games and `( sleep 5; kill -9 ... ) &` (`0bf9356953`); the fork's `execute_kill` ends at `killall`, and merge `f207c4ccd3` kept the fork's side.
- **Where:** `projects/ROCKNIX/packages/sysutils/system-utils/sources/scripts/input_sense:179-226`; upstream `:194-230`
- **Why:** A hung emulator can no longer be left with the hotkey; the player holds the power button.
- **Evidence:** Batch I (I8); both files read.
- **Acceptance:** Upstream's escalation is back with the fork's 3 s debounce kept; the emulator-exit test exits a game that ignores SIGTERM within about 5 s.

## PL-014: An upstream `ROCKNIX_BACKUP.zip` uploads to the cloud unsanitized

- **Severity:** High
- **Category:** Security
- **Source Finding:** F-D8-06 (gpt); batch I (I2)
- **Owner area:** settings backup
- **What:** The settings phase uploads every root archive that passes `archive_whole`; a legacy zip (system.cfg, es_*.cfg, RetroArch and Bluetooth keys) uploads whenever a dated archive also sits at the root.
- **Where:** `projects/ROCKNIX/packages/network/rclone/sources/cloud_backup:2183-2216`; `backuptool:159-171,1814-1832`
- **Why:** Credentials reach the owner's cloud on the adoption path the fork invites (ROCKNIX to pixelelated); upstream already uploads it, the fork's promise is not to.
- **Evidence:** Batch I (I2) with upstream's `cloud_backup` and `backuptool` read.
- **Acceptance:** Only archives this build wrote and stripped are uploaded; anything else at the root is moved aside, never sent; a VM run with a seeded legacy zip beside a dated archive uploads only the dated one.
  - *Amended 2026-11-30 by the audit of the fixes (#1537, PL-206): archives the old code uploaded stay where they are in the owner's cloud, not moved aside: moving them is a change in the owner's cloud the round chose not to make (`432fdd044d`'s Already written line). Only new uploads are restricted.*

## PL-015: A one-component saves folder on a bucket remote reads as empty, and the exit backups then overwrite the cloud's saves

- **Severity:** High
- **Category:** Spec Drift
- **Source Finding:** F-D7-07 (gpt); batch H (H5)
- **Owner area:** cloud saves
- **What:** The setter accepts `mybucket`; the restore lists inside the bucket for itself and says "Nothing to restore yet."; the startup send and every exit backup (copy, no `--update` on S3) then replace the cloud's differing saves, with the replaced copies sent to a separate `<bucket>-replaced` bucket whose creation is unverified.
- **Where:** `cloud_setup:403-520`; `projects/ROCKNIX/packages/network/rclone/sources/cloud_restore:821-831,1712-1749`; `cloud_backup:1811-1893`
- **Why:** Saves lost from the cloud on a configuration the interface accepts; `rclone-cloud-sync.md:256` says the setter refuses it.
- **Evidence:** Batch H (H5).
- **Acceptance:** The setter refuses a one-level saves folder on a bucket remote (or the restore reads it correctly); `rclone-cloud-sync.md:256` matches the code; a VM run with MinIO and `SAVES_REMOTE=mybucket` restores the cloud's saves.

## PL-016: A changed games card stops cloud sync for good, with no way out on the device

- **Severity:** High
- **Category:** Least Surprise
- **Source Finding:** F-D7a-02 (claude)
- **Owner area:** cloud saves (two-card devices)
- **What:** `cloud_saves_root check` refuses a changed card and only `accept` clears it; no interface row calls it, and the card says to try again, which never works.
- **Where:** `cloud_saves_root:132-201`; `cloud_restore:1648`, `cloud_backup:1606`; ES CloudText
- **Why:** Replacing the second card on a two-slot device is ordinary; sync then stops until a shell command (D-CLOUD-054).
- **Evidence:** Batch E.
- **Acceptance:** The refusal offers an on-device choice that keeps what D-CLOUD-054 protects (an empty new card in front of a full cloud is shown as such and never mirrored), with its own words for a changed card; a VM run swaps the saves card's identity and recovers from the interface.

## PL-017: The Steam client extractor demands one exact archive while the download follows Valve's moving channel

- **Severity:** High
- **Category:** Upgrade Path
- **Source Finding:** F-D9b-02 (claude); G-03 of #596 (deferred to #563)
- **Owner area:** Steam installer
- **What:** `EXPECTED` pins 55 members, their count, and fixed zip attributes; the manifest names whatever archive is current.
- **Where:** `projects/ROCKNIX/packages/virtual/emulators/sources/Install Steam.sh:1212-1268,2216-2253,2459-2522`
- **Why:** Every fresh Steam install fails once Valve changes the file list, until an OS update.
- **Evidence:** Batch F; batch J (J4) for the attributes and the manifest's sha256.
- **Acceptance:** The extractor validates structure (confined paths, entry types, size bounds, the core ELFs) and keeps the manifest's sha256; a fixture archive with an extra member and one with a changed attribute both install, and a path-escaping member is refused.

## PL-018: The first Steam install on a fresh device refuses its own plan after FEX creates `.local/share`

- **Severity:** High
- **Category:** Code Quality
- **Source Finding:** F-D9-02 (gpt)
- **Owner area:** Steam installer
- **What:** Link mode requires the re-inspected Steam-root plan to equal the preflight's; FEX preparation creates `/storage/.local/share` in between.
- **Where:** `Install Steam.sh` `steam_root_layout`, `parents`, `ensure_fex_rootfs`, `link_steam_library`
- **Why:** Every first install on a fresh device fails after the long download (the folder is absent on a fresh guest).
- **Evidence:** Fresh build-29 guest: `/storage/.local` present, `/storage/.local/share` absent.
- **Acceptance:** Installer-owned ancestor creation is allowed (or the Steam root is created before FEX); a fresh-guest run of the installer's plan and link steps with a stubbed download passes first time.

## PL-019: Media downloads skip peer verification, and ScreenScraper's media URLs may carry the player's password

- **Severity:** High
- **Category:** Security
- **Source Finding:** F-E4b-02 (claude), F-E5b-06 (claude); D-NET-017
- **Owner area:** scraper
- **What:** Every media download sets `allowUnverifiedPeer`; ScreenScraper's documented API echoes the developer pair and `ssid`/`sspassword` in media URLs (not verified offline; ES masks this URL in its own log).
- **Where:** ES `es-app/src/scrapers/Scraper.cpp:532,550`; `HttpReq.cpp:192-203`; `ScreenScraper.cpp:722-928`
- **Why:** If the URLs carry credentials, an attacker on hostile Wi-Fi reads them during a scrape. Conditional High.
- **Evidence:** Batches F, I (I5), L.
- **Acceptance:** One recorded scrape (QA account, sentinel values) shows whether media URLs carry credentials; if they do, verification stays on for ScreenScraper's media hosts (or the credentials are stripped) and D-NET-017 gains a row saying so.

## Medium Priority

## PL-020: A failed `git status` reads as a clean tree

- **Severity:** Medium
- **Category:** Code Quality
- **Source Finding:** F-D1-01 (gpt)
- **Owner area:** build identity
- **What:** A failed `git status` reads as a clean tree.
- **Where:** `config/build-identity:37`
- **Why:** Verified at Phase 4.5 or 4.6; real, and narrower or more recoverable than High.
- **Evidence:** 02-forward-audit.md § Verification (the row for the source finding).
- **Acceptance:** Check the status call; refuse on failure. A test or VM run that fails against the round's code and passes with the fix.

## PL-021: `BUILDER_VERSION` records the mirror digest even when `DOCKER_IMAGE` is overridden

- **Severity:** Medium
- **Category:** Code Quality
- **Source Finding:** F-D1-04 (gpt) + F-D1-02 (claude)
- **Owner area:** build
- **What:** `BUILDER_VERSION` records the mirror digest even when `DOCKER_IMAGE` is overridden.
- **Where:** `Makefile:148-150,218`; `scripts/image:168`
- **Why:** Verified at Phase 4.5 or 4.6; real, and narrower or more recoverable than High.
- **Evidence:** 02-forward-audit.md § Verification (the row for the source finding).
- **Acceptance:** Record the digest of the image that ran. A test or VM run that fails against the round's code and passes with the fix.

## PL-022: imgui fetched with `curl` at configure time, unhashed, past the no-download guard

- **Severity:** Medium
- **Category:** Code Quality
- **Source Finding:** F-D2-03 (gpt) + F-D2a-01 (claude)
- **Owner area:** build (mangohud)
- **What:** imgui fetched with `curl` at configure time, unhashed, past the no-download guard.
- **Where:** `apps/mangohud/package.mk:66-68`
- **Why:** Verified at Phase 4.5 or 4.6; real, and narrower or more recoverable than High.
- **Evidence:** 02-forward-audit.md § Verification (the row for the source finding).
- **Acceptance:** A cached imgui source with `PKG_SHA256`. A test or VM run that fails against the round's code and passes with the fix.

## PL-023: A stage left by a SIGKILL during the first-run copy refuses every later launch

- **Severity:** Medium
- **Category:** Code Quality
- **Source Finding:** F-D2b-03 (claude)
- **Owner area:** emulators (Dolphin)
- **What:** A stage left by a SIGKILL during the first-run copy refuses every later launch.
- **Where:** `dolphin-save-paths:156-158,228-238`
- **Why:** Verified at Phase 4.5 or 4.6; real, and narrower or more recoverable than High.
- **Evidence:** 02-forward-audit.md § Verification (the row for the source finding).
- **Acceptance:** Adopt or remove a stale stage at the next run. A test or VM run that fails against the round's code and passes with the fix.

## PL-024: The device advertises root SSH and SFTP on the LAN even with SSH off

- **Severity:** Medium
- **Category:** Code Quality
- **Source Finding:** F-D2d-02 (claude)
- **Owner area:** network (avahi)
- **What:** The device advertises root SSH and SFTP on the LAN even with SSH off.
- **Where:** `packages/network/avahi/package.mk:74-82`; `distributions/ROCKNIX/options:87`
- **Why:** Verified at Phase 4.5 or 4.6; real, and narrower or more recoverable than High.
- **Evidence:** 02-forward-audit.md § Verification (the row for the source finding).
- **Acceptance:** Publish the service files only while SSH is on. A test or VM run that fails against the round's code and passes with the fix.

## PL-025: A failed or interrupted owner start leaves a SUBMITTED operation that refuses until reboot

- **Severity:** Medium
- **Category:** Code Quality
- **Source Finding:** F-D3-02 (gpt)
- **Owner area:** offline achievements lifecycle
- **What:** A failed or interrupted owner start leaves a SUBMITTED operation that refuses until reboot.
- **Where:** `lifecycle_owner.py:362-377`
- **Why:** Verified at Phase 4.5 or 4.6; real, and narrower or more recoverable than High.
- **Evidence:** 02-forward-audit.md § Verification (the row for the source finding).
- **Acceptance:** Mark a failed start terminal under the lock, after proving the owner cannot act. A test or VM run that fails against the round's code and passes with the fix.

## PL-026: A ZIP entry is extracted to RAM-backed `/tmp` with no size bound (#629's trade)

- **Severity:** Medium
- **Category:** Code Quality
- **Source Finding:** F-D3-08 (gpt) + F-D3b-04 (claude)
- **Owner area:** offline achievements proxy
- **What:** A ZIP entry is extracted to RAM-backed `/tmp` with no size bound (#629's trade).
- **Where:** proxy patch 022
- **Why:** Verified at Phase 4.5 or 4.6; real, and narrower or more recoverable than High.
- **Evidence:** 02-forward-audit.md § Verification (the row for the source finding).
- **Acceptance:** A size cap or a `/storage` scratch directory. A test or VM run that fails against the round's code and passes with the fix.

## PL-027: A failed top-up is not retried at the next connection, though its card says it will be

- **Severity:** Medium
- **Category:** Code Quality
- **Source Finding:** F-D4-02 (gpt)
- **Owner area:** offline achievements top-up
- **What:** A failed top-up is not retried at the next connection, though its card says it will be.
- **Where:** `raofflineproxy-ctl:2124,2153`
- **Why:** Verified at Phase 4.5 or 4.6; real, and narrower or more recoverable than High.
- **Evidence:** 02-forward-audit.md § Verification (the row for the source finding).
- **Acceptance:** A failure marker the gate reads, with a backoff. A test or VM run that fails against the round's code and passes with the fix.

## PL-028: `revoke_close` does not retry a show timeout and fails when the helper already exited

- **Severity:** Medium
- **Category:** Code Quality
- **Source Finding:** F-D4-05 (gpt) + F-D4a-07 (claude)
- **Owner area:** offline achievements lifecycle
- **What:** `revoke_close` does not retry a show timeout and fails when the helper already exited.
- **Where:** proxy patch 033
- **Why:** Verified at Phase 4.5 or 4.6; real, and narrower or more recoverable than High.
- **Evidence:** 02-forward-audit.md § Verification (the row for the source finding).
- **Acceptance:** Retry the read; an exited helper is stopped. A test or VM run that fails against the round's code and passes with the fix.

## PL-029: Deadlines on `date +%s` in the top-up, `cloud_backup` and `cloud_restore` break on a clock step at the link's return

- **Severity:** Medium
- **Category:** Code Quality
- **Source Finding:** F-D4-10 (gpt) + F-D4c-17 (claude); F-D5a-14, F-D7a-04 (claude)
- **Owner area:** wall clock
- **What:** Deadlines on `date +%s` in the top-up, `cloud_backup` and `cloud_restore` break on a clock step at the link's return.
- **Where:** `raofflineproxy-ctl:363,1031-1035`; `cloud_backup:8,281-293,360,1403`; `cloud_restore:8,268-280,347,1442`
- **Why:** Verified at Phase 4.5 or 4.6; real, and narrower or more recoverable than High.
- **Evidence:** 02-forward-audit.md § Verification (the row for the source finding).
- **Acceptance:** Measure elapsed time from `/proc/uptime`. A test or VM run that fails against the round's code and passes with the fix.
  - *Amended 2026-11-30 by the audit of the fixes (#1537, C-DIST2-01, C-DIST2-02, C-DIST6-15): the round's fix left `raofflineproxy-ctl`'s top-up budget and `cloud_content_transfer`'s guard on the wall clock; both read `/proc/uptime` since the fix round (`a9b6acef7f`, `114018c370`), and the clock-step case that fails on the round's code is suite section `as`.*

## PL-030: Failed journal writes read as a successful capture

- **Severity:** Medium
- **Category:** Code Quality
- **Source Finding:** F-D5-07 (gpt)
- **Owner area:** cloud capture
- **What:** Failed journal writes read as a successful capture.
- **Where:** `cloud_capture:762,959-961,1511`
- **Why:** Verified at Phase 4.5 or 4.6; real, and narrower or more recoverable than High.
- **Evidence:** 02-forward-audit.md § Verification (the row for the source finding).
- **Acceptance:** Check every journal write and fail the run. A test or VM run that fails against the round's code and passes with the fix.

## PL-031: A folder of rotated archives reads COMPLETED, and a refused backuptool's reason is discarded

- **Severity:** Medium
- **Category:** Code Quality
- **Source Finding:** F-D5-09 (gpt); F-E3-09 (gpt) + F-E3b-13 (claude)
- **Owner area:** settings backup
- **What:** A folder of rotated archives reads COMPLETED, and a refused backuptool's reason is discarded.
- **Where:** `projects/ROCKNIX/packages/network/rclone/sources/cloud_backup:1991,2106-2115`; ES `GuiMenu.cpp:5298`
- **Why:** Verified at Phase 4.5 or 4.6; real, and narrower or more recoverable than High.
- **Evidence:** 02-forward-audit.md § Verification (the row for the source finding).
- **Acceptance:** Test the archive list, not the folder; pass backuptool's `>>> why` through. A test or VM run that fails against the round's code and passes with the fix.

## PL-032: The upload marker is not bound to the account, and trusts memory when the cloud copy is gone

- **Severity:** Medium
- **Category:** Code Quality
- **Source Finding:** F-D5-10 (gpt)
- **Owner area:** settings backup
- **What:** The upload marker is not bound to the account, and trusts memory when the cloud copy is gone.
- **Where:** `projects/ROCKNIX/packages/network/rclone/sources/cloud_backup:2087-2124`
- **Why:** Verified at Phase 4.5 or 4.6; real, and narrower or more recoverable than High.
- **Evidence:** 02-forward-audit.md § Verification (the row for the source finding).
- **Acceptance:** Check the remote copy exists before skipping. A test or VM run that fails against the round's code and passes with the fix.

## PL-033: The duplicate cleanup keeps the first assignment where `source` used the last

- **Severity:** Medium
- **Category:** Code Quality
- **Source Finding:** F-D5-12 (gpt) + F-D5a-15 (claude)
- **Owner area:** cloud config
- **What:** The duplicate cleanup keeps the first assignment where `source` used the last.
- **Where:** `projects/ROCKNIX/packages/network/rclone/sources/cloud_sync_cleanup_duplicates.sh:3`; `cloud_backup:1244,1292`
- **Why:** Verified at Phase 4.5 or 4.6; real, and narrower or more recoverable than High.
- **Evidence:** 02-forward-audit.md § Verification (the row for the source finding).
- **Acceptance:** Keep the last occurrence. A test or VM run that fails against the round's code and passes with the fix.
  - *Amended 2026-11-30 by the audit of the fixes (#1537, C-DIST2-04): the first occurrence is kept, D-CLOUD-149's rule that every reader shares; `bb837cd544` carries the Already written line for a device that ran on the last.*

## PL-034: A conf with `SAVES_REMOTE="/"` cannot be loaded or rewritten by the profile store

- **Severity:** Medium
- **Category:** Code Quality
- **Source Finding:** F-D5-13 (gpt) + F-D5b-08 (claude)
- **Owner area:** cloud config
- **What:** A conf with `SAVES_REMOTE="/"` cannot be loaded or rewritten by the profile store.
- **Where:** `projects/ROCKNIX/packages/network/rclone/sources/cloud_connection_profiles.py:76-78,143-159`
- **Why:** Verified at Phase 4.5 or 4.6; real, and narrower or more recoverable than High.
- **Evidence:** 02-forward-audit.md § Verification (the row for the source finding).
- **Acceptance:** Validate only new paths; load legacy roots tolerantly. A test or VM run that fails against the round's code and passes with the fix.

## PL-035: No default route means "no network", so a LAN-only remote is never tried

- **Severity:** Medium
- **Category:** Code Quality
- **Source Finding:** F-D5-14 (gpt) + F-D5a-12 (claude)
- **Owner area:** cloud network
- **What:** No default route means "no network", so a LAN-only remote is never tried.
- **Where:** `projects/ROCKNIX/packages/network/rclone/sources/cloud_backup:538-552,2408`
- **Why:** Verified at Phase 4.5 or 4.6; real, and narrower or more recoverable than High.
- **Evidence:** 02-forward-audit.md § Verification (the row for the source finding).
- **Acceptance:** Probe the remote's own route. A test or VM run that fails against the round's code and passes with the fix.

## PL-036: A replaced save is kept for one cycle only, in the cloud and in local storage

- **Severity:** Medium
- **Category:** Code Quality
- **Source Finding:** F-D5a-06, F-D7a-09 (claude)
- **Owner area:** cloud saves
- **What:** A replaced save is kept for one cycle only, in the cloud and in local storage.
- **Where:** `projects/ROCKNIX/packages/network/rclone/sources/cloud_backup:1564-1577,1866-1893`; `cloud_restore:1607-1621,1872-1882`
- **Why:** Verified at Phase 4.5 or 4.6; real, and narrower or more recoverable than High.
- **Evidence:** 02-forward-audit.md § Verification (the row for the source finding).
- **Acceptance:** Keep replaced folders by age or count until #22/#317; record the decision. A test or VM run that fails against the round's code and passes with the fix.

## PL-037: The seal stage keeps a copy of every claimed save that nothing reads, cloud sync on or off

- **Severity:** Medium
- **Category:** Code Quality
- **Source Finding:** F-D5b-01 (claude); D-CLOUD-110
- **Owner area:** cloud capture
- **What:** The seal stage keeps a copy of every claimed save that nothing reads, cloud sync on or off.
- **Where:** `cloud_capture:1648-1686`
- **Why:** Verified at Phase 4.5 or 4.6; real, and narrower or more recoverable than High.
- **Evidence:** 02-forward-audit.md § Verification (the row for the source finding).
- **Acceptance:** Do not seal until a reader ships (D-CLOUD-110), with a free-space floor. A test or VM run that fails against the round's code and passes with the fix.

## PL-038: A per-system listing that fails with entries is planned as `remove`

- **Severity:** Medium
- **Category:** Code Quality
- **Source Finding:** F-D6-02 (gpt); G-06
- **Owner area:** cloud content (match)
- **What:** A per-system listing that fails with entries is planned as `remove`.
- **Where:** `projects/ROCKNIX/packages/network/rclone/sources/cloud_content_restore:734-781`
- **Why:** Verified at Phase 4.5 or 4.6; real, and narrower or more recoverable than High.
- **Evidence:** 02-forward-audit.md § Verification (the row for the source finding).
- **Acceptance:** One present/absent/unknown listing helper (G-06). A test or VM run that fails against the round's code and passes with the fix.

## PL-039: MATCH removes the six media folders ROM transfers never upload (an external scraper's layout)

- **Severity:** Medium
- **Category:** Code Quality
- **Source Finding:** F-D6-03 (gpt) = F-D6a-04 (claude)
- **Owner area:** cloud content (match)
- **What:** MATCH removes the six media folders ROM transfers never upload (an external scraper's layout).
- **Where:** `projects/ROCKNIX/packages/network/rclone/sources/cloud_content_restore:675-683,1240-1247`
- **Why:** Verified at Phase 4.5 or 4.6; real, and narrower or more recoverable than High.
- **Evidence:** 02-forward-audit.md § Verification (the row for the source finding).
- **Acceptance:** Build the match's excludes from `MEDIA_DIRS`; add `magazines` there. A test or VM run that fails against the round's code and passes with the fix.

## PL-040: A selected system with no local folder is reported as already matching

- **Severity:** Medium
- **Category:** Code Quality
- **Source Finding:** F-D6-06 (gpt)
- **Owner area:** cloud content (match)
- **What:** A selected system with no local folder is reported as already matching.
- **Where:** `projects/ROCKNIX/packages/network/rclone/sources/cloud_content_restore:732`
- **Why:** Verified at Phase 4.5 or 4.6; real, and narrower or more recoverable than High.
- **Evidence:** 02-forward-audit.md § Verification (the row for the source finding).
- **Acceptance:** Say the folder is missing. A test or VM run that fails against the round's code and passes with the fix.

## PL-041: A failed BIOS listing reads as no BIOS, and the restore reports success

- **Severity:** Medium
- **Category:** Code Quality
- **Source Finding:** F-D6-09 (gpt)
- **Owner area:** cloud content
- **What:** A failed BIOS listing reads as no BIOS, and the restore reports success.
- **Where:** `projects/ROCKNIX/packages/network/rclone/sources/cloud_content_restore` `exists_remote`, `:1418`
- **Why:** Verified at Phase 4.5 or 4.6; real, and narrower or more recoverable than High.
- **Evidence:** 02-forward-audit.md § Verification (the row for the source finding).
- **Acceptance:** Use the listing helper; a failed listing fails. A test or VM run that fails against the round's code and passes with the fix.

## PL-042: The transfer keeps its whole progress stream on tmpfs

- **Severity:** Medium
- **Category:** Code Quality
- **Source Finding:** F-D6-11 (gpt) + F-D6a-19 (claude)
- **Owner area:** cloud content
- **What:** The transfer keeps its whole progress stream on tmpfs.
- **Where:** `projects/ROCKNIX/packages/network/rclone/sources/cloud_content_transfer:93,118-121`
- **Why:** Verified at Phase 4.5 or 4.6; real, and narrower or more recoverable than High.
- **Evidence:** 02-forward-audit.md § Verification (the row for the source finding).
- **Acceptance:** A rolling trace. A test or VM run that fails against the round's code and passes with the fix.

## PL-043: The scan reports cloud BIOS files the restore never brings

- **Severity:** Medium
- **Category:** Code Quality
- **Source Finding:** F-D6-14 (gpt) + F-D6a-08 (claude)
- **Owner area:** cloud content (scan)
- **What:** The scan reports cloud BIOS files the restore never brings.
- **Where:** `projects/ROCKNIX/packages/network/rclone/sources/cloud_content_restore:1278,1297,1539`
- **Why:** Verified at Phase 4.5 or 4.6; real, and narrower or more recoverable than High.
- **Evidence:** 02-forward-audit.md § Verification (the row for the source finding).
- **Acceptance:** Filter the BIOS lines like the transfer. A test or VM run that fails against the round's code and passes with the fix.

## PL-044: The plan's file count reads 1 for 1,000 files or more, and the cap then reads as YOUR CLOUD WOULDN'T TAKE THE FILES

- **Severity:** Medium
- **Category:** Code Quality
- **Source Finding:** F-D6a-03 (claude)
- **Owner area:** cloud content (match)
- **What:** The plan's file count reads 1 for 1,000 files or more, and the cap then reads as YOUR CLOUD WOULDN'T TAKE THE FILES.
- **Where:** `projects/ROCKNIX/packages/network/rclone/sources/cloud_content_restore:769-773,1015-1018`
- **Why:** Verified at Phase 4.5 or 4.6; real, and narrower or more recoverable than High.
- **Evidence:** 02-forward-audit.md § Verification (the row for the source finding).
- **Acceptance:** `rclone size --json`; land after PL for F-D6a-02 (G-02). A test or VM run that fails against the round's code and passes with the fix.

## PL-045: `redact_credentials` leaves the tail of an unquoted value with a space, quote, `&` or `;`

- **Severity:** Medium
- **Category:** Code Quality
- **Source Finding:** F-D7-03 (gpt) + F-D7c-01 (claude)
- **Owner area:** log redaction
- **What:** `redact_credentials` leaves the tail of an unquoted value with a space, quote, `&` or `;`.
- **Where:** `projects/ROCKNIX/packages/rocknix/profile.d/001-functions:109-112`
- **Why:** Verified at Phase 4.5 or 4.6; real, and narrower or more recoverable than High.
- **Evidence:** 02-forward-audit.md § Verification (the row for the source finding).
- **Acceptance:** Rest-of-line redaction for key=value lines, a separate rule for command lines; one shared vector list with ES's `maskSecrets`. A test or VM run that fails against the round's code and passes with the fix.

## PL-046: A fresh install's first deliberate `BACKUPMETHOD=sync` is reverted once

- **Severity:** Medium
- **Category:** Code Quality
- **Source Finding:** F-D7-16 (gpt) + F-D7b-04 (claude)
- **Owner area:** cloud config
- **What:** A fresh install's first deliberate `BACKUPMETHOD=sync` is reverted once.
- **Where:** `projects/ROCKNIX/packages/network/rclone/sources/cloud_sync_helper:567-578`
- **Why:** Verified at Phase 4.5 or 4.6; real, and narrower or more recoverable than High.
- **Evidence:** 02-forward-audit.md § Verification (the row for the source finding).
- **Acceptance:** Set the marker when the conf already says copy. A test or VM run that fails against the round's code and passes with the fix.

## PL-047: The setters accept a saves folder nested in the settings folder (or the reverse)

- **Severity:** Medium
- **Category:** Code Quality
- **Source Finding:** F-D7b-11 (claude)
- **Owner area:** cloud setup
- **What:** The setters accept a saves folder nested in the settings folder (or the reverse).
- **Where:** `cloud_setup:654-678`
- **Why:** Verified at Phase 4.5 or 4.6; real, and narrower or more recoverable than High.
- **Evidence:** 02-forward-audit.md § Verification (the row for the source finding).
- **Acceptance:** A nesting check, as the comment claims. A test or VM run that fails against the round's code and passes with the fix.

## PL-048: The boot check deletes a whole `.tmp` beside a cut live file

- **Severity:** Medium
- **Category:** Code Quality
- **Source Finding:** F-D8-03 (gpt)
- **Owner area:** settings files
- **What:** The boot check deletes a whole `.tmp` beside a cut live file.
- **Where:** `chksysconfig:57-63,265-275`
- **Why:** Verified at Phase 4.5 or 4.6; real, and narrower or more recoverable than High.
- **Evidence:** 02-forward-audit.md § Verification (the row for the source finding).
- **Acceptance:** One definition of a whole `system.cfg` for boot, shell and ES (F-D8a-02, F-D8a-08). A test or VM run that fails against the round's code and passes with the fix.

## PL-049: The pre-restore copy and the mark are not flushed before extraction

- **Severity:** Medium
- **Category:** Code Quality
- **Source Finding:** F-D8-04 (gpt) = F-D8a-01 (claude)
- **Owner area:** settings restore
- **What:** The pre-restore copy and the mark are not flushed before extraction.
- **Where:** `backuptool:655-656,1614-1618,1679-1680,1759`
- **Why:** Verified at Phase 4.5 or 4.6; real, and narrower or more recoverable than High.
- **Evidence:** 02-forward-audit.md § Verification (the row for the source finding).
- **Acceptance:** fsync the two files and their directories. A test or VM run that fails against the round's code and passes with the fix.

## PL-050: A launch refused after its ticket is claimed blocks every later launch until reboot

- **Severity:** Medium
- **Category:** Code Quality
- **Source Finding:** F-D8-08 (gpt) = F-D8b-01 (claude)
- **Owner area:** launch lifecycle
- **What:** A launch refused after its ticket is claimed blocks every later launch until reboot.
- **Where:** `runemu.sh:60-75`; `game_retirement:282-309,516-519`
- **Why:** Verified at Phase 4.5 or 4.6; real, and narrower or more recoverable than High.
- **Evidence:** 02-forward-audit.md § Verification (the row for the source finding).
- **Acceptance:** Authorize after the lifecycle checks; a terminal cancel for a claimed, unlaunched ticket. A test or VM run that fails against the round's code and passes with the fix.

## PL-051: The evidence bundle copies cloud cache data (saves) into a bundle meant for someone else

- **Severity:** Medium
- **Category:** Code Quality
- **Source Finding:** F-D8-10 (gpt)
- **Owner area:** support bundle
- **What:** The evidence bundle copies cloud cache data (saves) into a bundle meant for someone else.
- **Where:** `rocknix-evidence` collect
- **Why:** Verified at Phase 4.5 or 4.6; real, and narrower or more recoverable than High.
- **Evidence:** 02-forward-audit.md § Verification (the row for the source finding).
- **Acceptance:** Exclude the cloud cache. A test or VM run that fails against the round's code and passes with the fix.

## PL-052: `valid()` refuses a `system.cfg` with a comment or indented line, and the next boot rolls the session back

- **Severity:** Medium
- **Category:** Code Quality
- **Source Finding:** F-D8a-02 (claude)
- **Owner area:** settings files
- **What:** `valid()` refuses a `system.cfg` with a comment or indented line, and the next boot rolls the session back.
- **Where:** `chksysconfig:62`; `autostart/001-setup:26-34`
- **Why:** Verified at Phase 4.5 or 4.6; real, and narrower or more recoverable than High.
- **Evidence:** 02-forward-audit.md § Verification (the row for the source finding).
- **Acceptance:** Judge validity after the same strip `sort_settings` does. A test or VM run that fails against the round's code and passes with the fix.

## PL-053: `wifictl connect` deletes the saved profile before the attempt

- **Severity:** Medium
- **Category:** Code Quality
- **Source Finding:** F-D8c-02 (claude)
- **Owner area:** Wi-Fi (upstream's)
- **What:** `wifictl connect` deletes the saved profile before the attempt.
- **Where:** `wifictl:172-180`
- **Why:** Verified at Phase 4.5 or 4.6; real, and narrower or more recoverable than High.
- **Evidence:** 02-forward-audit.md § Verification (the row for the source finding).
- **Acceptance:** Keep the profile until the new activation succeeds; delete only a profile this run created. A test or VM run that fails against the round's code and passes with the fix.

## PL-054: A 120 s uninterruptible stall reboots H700 and RK devices, leaving no trace on three RK families

- **Severity:** Medium
- **Category:** Code Quality
- **Source Finding:** F-D8c-03 (claude)
- **Owner area:** hang policy
- **What:** A 120 s uninterruptible stall reboots H700 and RK devices, leaving no trace on three RK families.
- **Where:** `hang-policy.conf`; D-SYS-003
- **Why:** Verified at Phase 4.5 or 4.6; real, and narrower or more recoverable than High.
- **Evidence:** 02-forward-audit.md § Verification (the row for the source finding).
- **Acceptance:** Raise `hung_task_timeout_secs` or drop `hung_task_panic`; correct `handheld-evidence.md:63-67`. A test or VM run that fails against the round's code and passes with the fix.

## PL-055: A committed FEX journal that fails re-validation refuses every later install

- **Severity:** Medium
- **Category:** Code Quality
- **Source Finding:** F-D9-01 (gpt) = F-D9a-03 (claude)
- **Owner area:** Steam installer (FEX)
- **What:** A committed FEX journal that fails re-validation refuses every later install.
- **Where:** `Install Steam.sh:590-715,737,746-748`
- **Why:** Verified at Phase 4.5 or 4.6; real, and narrower or more recoverable than High.
- **Evidence:** 02-forward-audit.md § Verification (the row for the source finding).
- **Acceptance:** fsync the committed tree; on a re-validation failure after a clean commit, offer the clean re-stage. A test or VM run that fails against the round's code and passes with the fix.

## PL-056: A lone `state.tmp` breaks the runtime recovery on every later run

- **Severity:** Medium
- **Category:** Code Quality
- **Source Finding:** F-D9-03 (gpt) + F-D9b-04 (claude)
- **Owner area:** Steam installer (runtime)
- **What:** A lone `state.tmp` breaks the runtime recovery on every later run.
- **Where:** `Install Steam.sh:896-902,930-939`
- **Why:** Verified at Phase 4.5 or 4.6; real, and narrower or more recoverable than High.
- **Evidence:** 02-forward-audit.md § Verification (the row for the source finding).
- **Acceptance:** Mirror the FEX recovery. A test or VM run that fails against the round's code and passes with the fix.

## PL-057: `build_distro` prunes `target/` before `scripts/image` can refuse an identity reuse

- **Severity:** Medium
- **Category:** Code Quality
- **Source Finding:** F-D9-06 (gpt) + F-D9c-02 (claude)
- **Owner area:** build
- **What:** `build_distro` prunes `target/` before `scripts/image` can refuse an identity reuse.
- **Where:** `scripts/build_distro:81-84`; `scripts/image:78-82`
- **Why:** Verified at Phase 4.5 or 4.6; real, and narrower or more recoverable than High.
- **Evidence:** 02-forward-audit.md § Verification (the row for the source finding).
- **Acceptance:** Check before pruning. A test or VM run that fails against the round's code and passes with the fix.

## PL-058: One 900 s clock covers download and extraction; no progress is shown

- **Severity:** Medium
- **Category:** Code Quality
- **Source Finding:** F-D9a-01, F-D9a-04 (claude)
- **Owner area:** Steam installer (FEX)
- **What:** One 900 s clock covers download and extraction; no progress is shown.
- **Where:** `Install Steam.sh:286-293,493-519`
- **Why:** Verified at Phase 4.5 or 4.6; real, and narrower or more recoverable than High.
- **Evidence:** 02-forward-audit.md § Verification (the row for the source finding).
- **Acceptance:** A stall timeout on growth, a separate extraction bound, a progress line. A test or VM run that fails against the round's code and passes with the fix.

## PL-059: A hard interruption during the client download leaves a start record nothing retires

- **Severity:** Medium
- **Category:** Code Quality
- **Source Finding:** F-D9b-01 (claude)
- **Owner area:** Steam installer (client)
- **What:** A hard interruption during the client download leaves a start record nothing retires.
- **Where:** `Install Steam.sh:2340-2369,2442-2446,2681-2684`
- **Why:** Verified at Phase 4.5 or 4.6; real, and narrower or more recoverable than High.
- **Evidence:** 02-forward-audit.md § Verification (the row for the source finding).
- **Acceptance:** Record pid, start time and boot id; retire a record whose process is gone. A test or VM run that fails against the round's code and passes with the fix.
  - *Amended 2026-11-30 by the audit of the fixes (#1537, C-DIST5-01): in the same boot a gone owner does not prove its transfer is gone, so the player is told to restart (the October hold); a record from another boot, or one with no owner (written before PL-059, so by an earlier image), is retired (D-SYS-017).*

## PL-060: A tier change keeps the last system's label, so a settings failure is blamed on a system

- **Severity:** Medium
- **Category:** Code Quality
- **Source Finding:** F-E1-03 (gpt) + F-E1b-01 (claude)
- **Owner area:** transfer page
- **What:** A tier change keeps the last system's label, so a settings failure is blamed on a system.
- **Where:** ES `CloudTransferJob.cpp:285-337`
- **Why:** Verified at Phase 4.5 or 4.6; real, and narrower or more recoverable than High.
- **Evidence:** 02-forward-audit.md § Verification (the row for the source finding).
- **Acceptance:** Clear the unit label on Tier. A test or VM run that fails against the round's code and passes with the fix.

## PL-061: One helper call under a 3 s timeout decides an UNKNOWN retirement, and every later launch is refused

- **Severity:** Medium
- **Category:** Code Quality
- **Source Finding:** F-E1c-02 (claude)
- **Owner area:** launch retirement
- **What:** One helper call under a 3 s timeout decides an UNKNOWN retirement, and every later launch is refused.
- **Where:** ES `FileData.cpp:1278`; `LaunchRetirement.cpp:198,357-360`
- **Why:** Verified at Phase 4.5 or 4.6; real, and narrower or more recoverable than High.
- **Evidence:** 02-forward-audit.md § Verification (the row for the source finding).
- **Acceptance:** Measure the helper at exit on the VM; then decide (a register row) whether a read-only re-observation is allowed. A test or VM run that fails against the round's code and passes with the fix.

## PL-062: The rescan compares only the start folder's mtime; a ROM added in a subfolder is missed

- **Severity:** Medium
- **Category:** Code Quality
- **Source Finding:** F-E2-08 (gpt) + F-E2b-04 (claude)
- **Owner area:** game lists
- **What:** The rescan compares only the start folder's mtime; a ROM added in a subfolder is missed.
- **Where:** ES `SystemData.cpp:378-388`
- **Why:** Verified at Phase 4.5 or 4.6; real, and narrower or more recoverable than High.
- **Evidence:** 02-forward-audit.md § Verification (the row for the source finding).
- **Acceptance:** A recursive fingerprint. A test or VM run that fails against the round's code and passes with the fix.

## PL-063: The hash library fetch blocks the interface for up to about 40 s at the link's return (#300)

- **Severity:** Medium
- **Category:** Code Quality
- **Source Finding:** F-E2-09 (gpt) + F-E2b-06 (claude)
- **Owner area:** offline achievements (hashes)
- **What:** The hash library fetch blocks the interface for up to about 40 s at the link's return (#300).
- **Where:** ES `ThreadedHasher.cpp:51`; `SystemData.cpp:1098`
- **Why:** Verified at Phase 4.5 or 4.6; real, and narrower or more recoverable than High.
- **Evidence:** 02-forward-audit.md § Verification (the row for the source finding).
- **Acceptance:** Fetch on a worker (#300). A test or VM run that fails against the round's code and passes with the fix.

## PL-064: A network saved under another profile name fails to join by SSID

- **Severity:** Medium
- **Category:** Code Quality
- **Source Finding:** F-E2-13 (gpt) + F-E2b-07 (claude)
- **Owner area:** Wi-Fi page
- **What:** A network saved under another profile name fails to join by SSID.
- **Where:** ES `WifiText.cpp:233-260`
- **Why:** Verified at Phase 4.5 or 4.6; real, and narrower or more recoverable than High.
- **Evidence:** 02-forward-audit.md § Verification (the row for the source finding).
- **Acceptance:** Return the matching profile's name. A test or VM run that fails against the round's code and passes with the fix.

## PL-065: Unbounded Python reads on every return to the cloud page

- **Severity:** Medium
- **Category:** Code Quality
- **Source Finding:** F-E3-06 (gpt) + F-E3b-05, F-E3c-06 (claude)
- **Owner area:** cloud page
- **What:** Unbounded Python reads on every return to the cloud page.
- **Where:** ES `GuiMenu.cpp:5766,5776,7657-7666`
- **Why:** Verified at Phase 4.5 or 4.6; real, and narrower or more recoverable than High.
- **Evidence:** 02-forward-audit.md § Verification (the row for the source finding).
- **Acceptance:** A worker and a cache. A test or VM run that fails against the round's code and passes with the fix.

## PL-066: CONTINUE with nothing ticked wipes the remembered selection and reads COMPLETED

- **Severity:** Medium
- **Category:** Code Quality
- **Source Finding:** F-E3-10 (gpt) + F-E3b-09 (claude)
- **Owner area:** content picker
- **What:** CONTINUE with nothing ticked wipes the remembered selection and reads COMPLETED.
- **Where:** ES `GuiMenu.cpp:4733-4746`; `cloud_content_backup:551-555`
- **Why:** Verified at Phase 4.5 or 4.6; real, and narrower or more recoverable than High.
- **Evidence:** 02-forward-audit.md § Verification (the row for the source finding).
- **Acceptance:** Build CONTINUE only when something is ticked. A test or VM run that fails against the round's code and passes with the fix.

## PL-067: Failures show a raw `>>> why` or a tool's last line, unlocalized

- **Severity:** Medium
- **Category:** Code Quality
- **Source Finding:** F-E3-13 (gpt) + F-E3a-03 (claude)
- **Owner area:** maintenance page
- **What:** Failures show a raw `>>> why` or a tool's last line, unlocalized.
- **Where:** ES `GuiMenu.cpp:390`
- **Why:** Verified at Phase 4.5 or 4.6; real, and narrower or more recoverable than High.
- **Evidence:** 02-forward-audit.md § Verification (the row for the source finding).
- **Acceptance:** Localize the why; fall back to the fail text. A test or VM run that fails against the round's code and passes with the fix.

## PL-068: The protocol-shape table is a hand copy that cannot fail on a new emitter

- **Severity:** Medium
- **Category:** Code Quality
- **Source Finding:** F-E5-05 (gpt) + F-E5a-03 (claude)
- **Owner area:** tests
- **What:** The protocol-shape table is a hand copy that cannot fail on a new emitter.
- **Where:** ES `CloudTextTests.cpp:632+`
- **Why:** Verified at Phase 4.5 or 4.6; real, and narrower or more recoverable than High.
- **Evidence:** 02-forward-audit.md § Verification (the row for the source finding).
- **Acceptance:** Generate it from the scripts. A test or VM run that fails against the round's code and passes with the fix.

## PL-069: Three ES tests that cannot fail on the defect they guard (cache flag ignored, launch never asserted, captures copied)

- **Severity:** Medium
- **Category:** Code Quality
- **Source Finding:** F-E7-04, F-E7-05, F-E7-06 (gpt) + F-E7a-02..04 (claude)
- **Owner area:** tests
- **What:** Three ES tests that cannot fail on the defect they guard (cache flag ignored, launch never asserted, captures copied).
- **Where:** ES `tests/cloud-gated-row.py:54`, `launch-capture-gate.py:60-71`, `cloud-oauth-lifetime.py:166-169`
- **Why:** Verified at Phase 4.5 or 4.6; real, and narrower or more recoverable than High.
- **Evidence:** 02-forward-audit.md § Verification (the row for the source finding).
- **Acceptance:** Make each fail against the old code first. A test or VM run that fails against the round's code and passes with the fix.

## PL-070: WebKit's sandbox is compiled out, the window runs as root, and non-gesture navigation skips the host check

- **Severity:** Medium
- **Category:** Code Quality
- **Source Finding:** G-10: F-D1-10 (both), F-D3-03, F-D3a-02, F-D3a-06
- **Owner area:** sign-in window
- **What:** WebKit's sandbox is compiled out, the window runs as root, and non-gesture navigation skips the host check.
- **Where:** `packages/web/webkitgtk/package.mk:94`; `cloud-signin-window@.service`; `cloud-signin-window.c:1350-1400`
- **Why:** Verified at Phase 4.5 or 4.6; real, and narrower or more recoverable than High.
- **Evidence:** 02-forward-audit.md § Verification (the row for the source finding).
- **Acceptance:** Run the window unprivileged and filter non-gesture main-frame navigation, or record the trade-off. A test or VM run that fails against the round's code and passes with the fix.

## PL-071: Turning offline achievements off undoes a HARDCORE MODE ON made while it was on

- **Severity:** Medium
- **Category:** Code Quality
- **Source Finding:** N-4 (batch G)
- **Owner area:** offline achievements
- **What:** Turning offline achievements off undoes a HARDCORE MODE ON made while it was on.
- **Where:** `lifecycle_systemd.py:510-512`
- **Why:** Verified at Phase 4.5 or 4.6; real, and narrower or more recoverable than High.
- **Evidence:** 02-forward-audit.md § Verification (the row for the source finding).
- **Acceptance:** Keep a hardcore value the player changed since the enable; D-RA-002 gains the case. A test or VM run that fails against the round's code and passes with the fix.

## Low Priority / Improvements

## PL-072: Correct the rule files and comments that describe what the code does not do

- **Severity:** Low
- **Category:** Documentation Gap
- **Source Finding:** rules and comments (rule drift found by this audit)
- **Owner area:** documentation and sweep
- **What:** `rclone-cloud-sync.md:130-131` (retired Tools symlinks), `:256` (a one-level refusal that does not exist), `:770-772` (MinIO's `cat` of a missing key, refuted on the VM); `handheld-evidence.md:63-67` (a hung-task reboot SM8550 and RK3326 never do); the sign-in window's header (`cloud-signin-window.c:17-19`); `MaskSecretsTests.cpp:25`; `GuiMenu.cpp:5291-5294`; the dead Tools entries in `misc/modules/sources/gamelist.xml:63-85`; `.gitignore`'s `seats/*.diff` pattern, which misses `seats/full/`.
- **Where:** see What
- **Why:** Lows and drift: cheap now, expensive after the PR series is cut.
- **Evidence:** 02-forward-audit.md § Verification; 03-retrospective.md § 3.2.
- **Acceptance:** Each named line matches the code, or the code changes to match it.

## PL-073: Upstream-fit items before any PR is cut

- **Severity:** Low
- **Category:** Upstream Fit
- **Source Finding:** P-01 and the seats' upstream-fit sections
- **Owner area:** documentation and sweep
- **What:** doctest's missing `LICENSE.txt` (P-01); our name and wordmark under `#if defined(ROCKNIX)` (F-E4b-01, F-E5b-01); the ES recipe's custody route (F-D8-07); decision IDs and issue numbers in shipped comments (both seats).
- **Where:** see What
- **Why:** Lows and drift: cheap now, expensive after the PR series is cut.
- **Evidence:** 02-forward-audit.md § Verification; 03-retrospective.md § 3.2.
- **Acceptance:** Each is answered in the PR series' map before its PR is cut (`docs/pr-series/map.txt`).

## PL-074: Sweep the remaining seat items by area

- **Severity:** Low
- **Category:** Improvement
- **Source Finding:** the verified Lows (02 § Verification, batches K, L, M) and the 1,158 unverified Medium and Low seat items
- **Owner area:** documentation and sweep
- **What:** About 100 verified Lows (each with its line and one-line fix in 02) and the seats' unverified Mediums and Lows (02 § Findings index), the way #308 swept the September audit's.
- **Where:** see What
- **Why:** Lows and drift: cheap now, expensive after the PR series is cut.
- **Evidence:** 02-forward-audit.md § Verification; 03-retrospective.md § 3.2.
- **Acceptance:** A follow-up issue lists them by area with a disposition for each; none blocks the call.

## Pre-existing tracked scope (NOT punch items — exempt from Phase 7 gate)

- #563 — the ROCKNIX 20261001 foundation; October's G-03 (the Steam archive pin) and G-23/24 (slow links) were deferred there and are carried here as PL items because this audit re-verified them at a new severity.
- #300 — moving the hash library fetch off the interface thread (F-E2-09 points there).
- #22, #317 — the conflict model and the replaced-saves history (F-D5a-06, F-D7a-09 point there).
- #1524 — the rehearsal tool's two copies (found during this audit's step-3 work; its fix-branch criterion is open).
- D-NET-012 — the phone page's transport, put to Max on #316 (PL for F-D6c-02 carries the code side).

## Machine-readable index

```yaml
punch_index:

- id: PL-001
  severity: Critical
  category: Interaction Defect
  source_finding: "F-D3-01 (gpt) = F-D3a-01 (claude); #1522"
  owner_area: "sign-in window"
  where: "`projects/ROCKNIX/packages/network/cloud-signin-window/sources/cloud-signin-window.c:146-166,1164-1173,1531`"
  acceptance: "The fix (`54c1e5c318`, an `injecting` flag around `osk_type()`'s whole delivery, which every synthetic key passes) is built into an image; on the VM, ENTER on the keyboard submits once and the window lives, DEL deletes one character and the keyboard stays, every other key the keyboard can send is typed once; a walk over the keyboard is added to the visual-QA walks so the path has a frame (es-ui-style-guide.md § flow evidence)."
  outcome: open

- id: PL-002
  severity: High
  category: Interaction Defect
  source_finding: "G-03 (claude refutation) with F-D6-01 (gpt) = F-D6a-01 (claude)"
  owner_area: "cloud content (match)"
  where: "`projects/ROCKNIX/packages/network/rclone/sources/cloud_content_restore:39,726-782,1015-1027,1160-1168,1380-1409`"
  acceptance: "MATCH, restore and `--set-systems` accept only names the device's system list knows, and `bios` only as its own tier; a VM run that ticks SELECT ALL with `themes` and `bezels` present and runs MATCH against a cloud without them plans no removal of either; the same with a copied-up `ROMs/savefiles`."
  outcome: open

- id: PL-003
  severity: High
  category: Interaction Defect
  source_finding: "F-D6a-02 (claude); G-02 (claude refutation)"
  owner_area: "cloud content (match)"
  where: "`projects/ROCKNIX/packages/network/rclone/sources/cloud_content_restore:698-704`"
  acceptance: "Rule 3 counts only real content files (no README, no empty folders); a VM run: CREATE FOLDERS with BIOS ticked, select a system with local files, MATCH, and the run refuses with the empty-cloud reason. Lands with or before the count fix (G-02)."
  outcome: open

- id: PL-004
  severity: High
  category: Upgrade Path
  source_finding: "F-D2b-01 (claude); G-09"
  owner_area: "emulators (Dolphin)"
  where: "`dolphin-save-paths:149-191,240-286`"
  acceptance: "A raw card left in the config folder is adopted (moved to `roms/bios/GC/`, the original kept under a second name until the move verifies) instead of refused; `tools/vm-upgrade-rehearsal` seeds a raw card and checks the next GC and Wii launch starts and the card's bytes are intact; F-D2b-03's leftover stage is cleaned or adopted at the next run."
  outcome: open

- id: PL-005
  severity: High
  category: Upstream Fit
  source_finding: "F-D2b-02 (claude)"
  owner_area: "emulators (DuckStation)"
  where: "`projects/ROCKNIX/packages/emulators/standalone/duckstation-sa/config/`, `package.mk:32`"
  acceptance: "`config/RK3566` is the link upstream has; `git diff upstream/next -- projects/ROCKNIX/packages/emulators/standalone/duckstation-sa/config` is empty; a check (or a one-package RK3566 build) runs `makeinstall_target` for every device's config directory."
  outcome: open

- id: PL-006
  severity: High
  category: Interaction Defect
  source_finding: "N-1 (orchestrator) with F-D3c-01 (claude)"
  owner_area: "offline achievements lifecycle"
  where: "`raofflineproxy` patches 024-039: `lifecycle_observe.py:242-258`, `lifecycle_owner.py:336-340`"
  acceptance: "A finished operation stays terminal when the flags change afterwards (the terminal phase is recorded at completion, not re-derived), and a stale record cannot refuse a new operation; the N-1 run passes: every sign-in after a HARDCORE change is admitted, the toggle too, before and after a reboot."
  outcome: open

- id: PL-007
  severity: High
  category: Code Quality
  source_finding: "N-3 (VM-script agent, orchestrator-confirmed)"
  owner_area: "cloud setup (interface)"
  where: "ES `es-app/src/CloudOffer.cpp:37`"
  acceptance: "The offer passes the selection and the config id as GuiMenu's CREATE FOLDERS does; on the VM the offer creates the saves folder and reads DONE; a test runs every ES call of `cloud_setup` against its argument check."
  outcome: open

- id: PL-008
  severity: High
  category: Code Quality
  source_finding: "F-D6-05 + F-D6-08 (gpt) = F-D6c-01 (claude); G-07"
  owner_area: "sign-in (phone keyboard)"
  where: "`cloud_oauth` page script `poll()`, `deliver()`, `send()` (~1459-1492, ~1850-1857)"
  acceptance: "Delivery batches are numbered and the device applies each once; the probe reports the count applied; the page says when delivery failed; a test drives a dropped probe, a dropped POST and a lost reply, and the field holds the box exactly."
  outcome: open

- id: PL-009
  severity: High
  category: Security
  source_finding: "F-D6c-02, F-D6d-01 (claude); D-NET-012"
  owner_area: "sign-in (phone keyboard)"
  where: "`cloud_oauth:871,1287,1312-1315,1413,1459-1469,3033,3111-3146,3393`"
  acceptance: "D-NET-012 is decided by Max (keep with the trade recorded, self-signed TLS, or no phone page) and the code matches the decision; the PIN lockout no longer counts a browser's `/favicon.ico` or any request without a PIN-shaped path; the PIN and done pages carry French (D-UI-051)."
  outcome: open

- id: PL-010
  severity: High
  category: Concurrency
  source_finding: "F-E2b-01 (claude), with F-E4-01 (gpt)"
  owner_area: "EmulationStation workers"
  where: "ES `es-app/src/ThreadedHasher.cpp:120-126,244-253,362-384`"
  acceptance: "Each worker's lifetime is owned by one coordinator: the instance is installed before any thread starts and cleared only after every thread has joined, atomically; an ASan unit test races a one-game lookup pass against `start()` and a CANCEL against a finishing scrape."
  outcome: open

- id: PL-011
  severity: High
  category: Interaction Defect
  source_finding: "F-E1c-01 (claude), with F-E1-01 (gpt)"
  owner_area: "EmulationStation launch gate"
  where: "ES `es-app/src/FileData.cpp:854,904-908,990,1105,1113,1128,1190`"
  acceptance: "The permission is bound to the one launch and job it was given for and cleared on every path that does not launch; a test declines a BIOS warning after a deferred launch and the next launch waits for a running sync."
  outcome: open

- id: PL-012
  severity: High
  category: Acceptance Criteria Gap
  source_finding: "F-E4-02 (gpt)"
  owner_area: "offline achievements page"
  where: "ES `es-app/src/guis/GuiRetroAchievementsSettings.cpp` `offlineTogglePump`, `openOfflineAchievements`"
  acceptance: "The consequence is applied by the process-wide completion for the original enable; a VM walk confirms TURN ON, presses BACK during \"Checking...\", and reads the index setting on."
  outcome: open

- id: PL-013
  severity: High
  category: Code Quality
  source_finding: "G-12 (claude refutation): F-D8-15 (gpt) + F-D8c-04 (claude)"
  owner_area: "exit hotkey"
  where: "`projects/ROCKNIX/packages/sysutils/system-utils/sources/scripts/input_sense:179-226`"
  acceptance: "Upstream's escalation is back with the fork's 3 s debounce kept; the emulator-exit test exits a game that ignores SIGTERM within about 5 s."
  outcome: open

- id: PL-014
  severity: High
  category: Security
  source_finding: "F-D8-06 (gpt); batch I (I2)"
  owner_area: "settings backup"
  where: "`projects/ROCKNIX/packages/network/rclone/sources/cloud_backup:2183-2216`"
  acceptance: "Only archives this build wrote and stripped are uploaded; anything else at the root is moved aside, never sent; a VM run with a seeded legacy zip beside a dated archive uploads only the dated one."
  outcome: open

- id: PL-015
  severity: High
  category: Spec Drift
  source_finding: "F-D7-07 (gpt); batch H (H5)"
  owner_area: "cloud saves"
  where: "`cloud_setup:403-520`"
  acceptance: "The setter refuses a one-level saves folder on a bucket remote (or the restore reads it correctly); `rclone-cloud-sync.md:256` matches the code; a VM run with MinIO and `SAVES_REMOTE=mybucket` restores the cloud's saves."
  outcome: open

- id: PL-016
  severity: High
  category: Least Surprise
  source_finding: "F-D7a-02 (claude)"
  owner_area: "cloud saves (two-card devices)"
  where: "`cloud_saves_root:132-201`"
  acceptance: "The refusal offers an on-device choice that keeps what D-CLOUD-054 protects (an empty new card in front of a full cloud is shown as such and never mirrored), with its own words for a changed card; a VM run swaps the saves card's identity and recovers from the interface."
  outcome: open

- id: PL-017
  severity: High
  category: Upgrade Path
  source_finding: "F-D9b-02 (claude); G-03 of #596 (deferred to #563)"
  owner_area: "Steam installer"
  where: "`projects/ROCKNIX/packages/virtual/emulators/sources/Install Steam.sh:1212-1268,2216-2253,2459-2522`"
  acceptance: "The extractor validates structure (confined paths, entry types, size bounds, the core ELFs) and keeps the manifest's sha256; a fixture archive with an extra member and one with a changed attribute both install, and a path-escaping member is refused."
  outcome: open

- id: PL-018
  severity: High
  category: Code Quality
  source_finding: "F-D9-02 (gpt)"
  owner_area: "Steam installer"
  where: "`Install Steam.sh` `steam_root_layout`, `parents`, `ensure_fex_rootfs`, `link_steam_library`"
  acceptance: "Installer-owned ancestor creation is allowed (or the Steam root is created before FEX); a fresh-guest run of the installer's plan and link steps with a stubbed download passes first time."
  outcome: open

- id: PL-019
  severity: High
  category: Security
  source_finding: "F-E4b-02 (claude), F-E5b-06 (claude); D-NET-017"
  owner_area: "scraper"
  where: "ES `es-app/src/scrapers/Scraper.cpp:532,550`"
  acceptance: "One recorded scrape (QA account, sentinel values) shows whether media URLs carry credentials; if they do, verification stays on for ScreenScraper's media hosts (or the credentials are stripped) and D-NET-017 gains a row saying so."
  outcome: open

- id: PL-020
  severity: Medium
  category: Code Quality
  source_finding: "F-D1-01 (gpt)"
  owner_area: "build identity"
  where: "`config/build-identity:37`"
  acceptance: "Check the status call; refuse on failure. A test or VM run that fails against the round's code and passes with the fix."
  outcome: open

- id: PL-021
  severity: Medium
  category: Code Quality
  source_finding: "F-D1-04 (gpt) + F-D1-02 (claude)"
  owner_area: "build"
  where: "`Makefile:148-150,218`"
  acceptance: "Record the digest of the image that ran. A test or VM run that fails against the round's code and passes with the fix."
  outcome: open

- id: PL-022
  severity: Medium
  category: Code Quality
  source_finding: "F-D2-03 (gpt) + F-D2a-01 (claude)"
  owner_area: "build (mangohud)"
  where: "`apps/mangohud/package.mk:66-68`"
  acceptance: "A cached imgui source with `PKG_SHA256`. A test or VM run that fails against the round's code and passes with the fix."
  outcome: open

- id: PL-023
  severity: Medium
  category: Code Quality
  source_finding: "F-D2b-03 (claude)"
  owner_area: "emulators (Dolphin)"
  where: "`dolphin-save-paths:156-158,228-238`"
  acceptance: "Adopt or remove a stale stage at the next run. A test or VM run that fails against the round's code and passes with the fix."
  outcome: open

- id: PL-024
  severity: Medium
  category: Code Quality
  source_finding: "F-D2d-02 (claude)"
  owner_area: "network (avahi)"
  where: "`packages/network/avahi/package.mk:74-82`"
  acceptance: "Publish the service files only while SSH is on. A test or VM run that fails against the round's code and passes with the fix."
  outcome: open

- id: PL-025
  severity: Medium
  category: Code Quality
  source_finding: "F-D3-02 (gpt)"
  owner_area: "offline achievements lifecycle"
  where: "`lifecycle_owner.py:362-377`"
  acceptance: "Mark a failed start terminal under the lock, after proving the owner cannot act. A test or VM run that fails against the round's code and passes with the fix."
  outcome: open

- id: PL-026
  severity: Medium
  category: Code Quality
  source_finding: "F-D3-08 (gpt) + F-D3b-04 (claude)"
  owner_area: "offline achievements proxy"
  where: "proxy patch 022"
  acceptance: "A size cap or a `/storage` scratch directory. A test or VM run that fails against the round's code and passes with the fix."
  outcome: open

- id: PL-027
  severity: Medium
  category: Code Quality
  source_finding: "F-D4-02 (gpt)"
  owner_area: "offline achievements top-up"
  where: "`raofflineproxy-ctl:2124,2153`"
  acceptance: "A failure marker the gate reads, with a backoff. A test or VM run that fails against the round's code and passes with the fix."
  outcome: open

- id: PL-028
  severity: Medium
  category: Code Quality
  source_finding: "F-D4-05 (gpt) + F-D4a-07 (claude)"
  owner_area: "offline achievements lifecycle"
  where: "proxy patch 033"
  acceptance: "Retry the read; an exited helper is stopped. A test or VM run that fails against the round's code and passes with the fix."
  outcome: open

- id: PL-029
  severity: Medium
  category: Code Quality
  source_finding: "F-D4-10 (gpt) + F-D4c-17 (claude); F-D5a-14, F-D7a-04 (claude)"
  owner_area: "wall clock"
  where: "`raofflineproxy-ctl:363,1031-1035`"
  acceptance: "Measure elapsed time from `/proc/uptime`. A test or VM run that fails against the round's code and passes with the fix."
  outcome: open

- id: PL-030
  severity: Medium
  category: Code Quality
  source_finding: "F-D5-07 (gpt)"
  owner_area: "cloud capture"
  where: "`cloud_capture:762,959-961,1511`"
  acceptance: "Check every journal write and fail the run. A test or VM run that fails against the round's code and passes with the fix."
  outcome: open

- id: PL-031
  severity: Medium
  category: Code Quality
  source_finding: "F-D5-09 (gpt); F-E3-09 (gpt) + F-E3b-13 (claude)"
  owner_area: "settings backup"
  where: "`projects/ROCKNIX/packages/network/rclone/sources/cloud_backup:1991,2106-2115`"
  acceptance: "Test the archive list, not the folder; pass backuptool's `>>> why` through. A test or VM run that fails against the round's code and passes with the fix."
  outcome: open

- id: PL-032
  severity: Medium
  category: Code Quality
  source_finding: "F-D5-10 (gpt)"
  owner_area: "settings backup"
  where: "`projects/ROCKNIX/packages/network/rclone/sources/cloud_backup:2087-2124`"
  acceptance: "Check the remote copy exists before skipping. A test or VM run that fails against the round's code and passes with the fix."
  outcome: open

- id: PL-033
  severity: Medium
  category: Code Quality
  source_finding: "F-D5-12 (gpt) + F-D5a-15 (claude)"
  owner_area: "cloud config"
  where: "`projects/ROCKNIX/packages/network/rclone/sources/cloud_sync_cleanup_duplicates.sh:3`"
  acceptance: "Keep the last occurrence. A test or VM run that fails against the round's code and passes with the fix."
  outcome: open

- id: PL-034
  severity: Medium
  category: Code Quality
  source_finding: "F-D5-13 (gpt) + F-D5b-08 (claude)"
  owner_area: "cloud config"
  where: "`projects/ROCKNIX/packages/network/rclone/sources/cloud_connection_profiles.py:76-78,143-159`"
  acceptance: "Validate only new paths; load legacy roots tolerantly. A test or VM run that fails against the round's code and passes with the fix."
  outcome: open

- id: PL-035
  severity: Medium
  category: Code Quality
  source_finding: "F-D5-14 (gpt) + F-D5a-12 (claude)"
  owner_area: "cloud network"
  where: "`projects/ROCKNIX/packages/network/rclone/sources/cloud_backup:538-552,2408`"
  acceptance: "Probe the remote's own route. A test or VM run that fails against the round's code and passes with the fix."
  outcome: open

- id: PL-036
  severity: Medium
  category: Code Quality
  source_finding: "F-D5a-06, F-D7a-09 (claude)"
  owner_area: "cloud saves"
  where: "`projects/ROCKNIX/packages/network/rclone/sources/cloud_backup:1564-1577,1866-1893`"
  acceptance: "Keep replaced folders by age or count until #22/#317; record the decision. A test or VM run that fails against the round's code and passes with the fix."
  outcome: open

- id: PL-037
  severity: Medium
  category: Code Quality
  source_finding: "F-D5b-01 (claude); D-CLOUD-110"
  owner_area: "cloud capture"
  where: "`cloud_capture:1648-1686`"
  acceptance: "Do not seal until a reader ships (D-CLOUD-110), with a free-space floor. A test or VM run that fails against the round's code and passes with the fix."
  outcome: open

- id: PL-038
  severity: Medium
  category: Code Quality
  source_finding: "F-D6-02 (gpt); G-06"
  owner_area: "cloud content (match)"
  where: "`projects/ROCKNIX/packages/network/rclone/sources/cloud_content_restore:734-781`"
  acceptance: "One present/absent/unknown listing helper (G-06). A test or VM run that fails against the round's code and passes with the fix."
  outcome: open

- id: PL-039
  severity: Medium
  category: Code Quality
  source_finding: "F-D6-03 (gpt) = F-D6a-04 (claude)"
  owner_area: "cloud content (match)"
  where: "`projects/ROCKNIX/packages/network/rclone/sources/cloud_content_restore:675-683,1240-1247`"
  acceptance: "Build the match's excludes from `MEDIA_DIRS`; add `magazines` there. A test or VM run that fails against the round's code and passes with the fix."
  outcome: open

- id: PL-040
  severity: Medium
  category: Code Quality
  source_finding: "F-D6-06 (gpt)"
  owner_area: "cloud content (match)"
  where: "`projects/ROCKNIX/packages/network/rclone/sources/cloud_content_restore:732`"
  acceptance: "Say the folder is missing. A test or VM run that fails against the round's code and passes with the fix."
  outcome: open

- id: PL-041
  severity: Medium
  category: Code Quality
  source_finding: "F-D6-09 (gpt)"
  owner_area: "cloud content"
  where: "`projects/ROCKNIX/packages/network/rclone/sources/cloud_content_restore` `exists_remote`, `:1418`"
  acceptance: "Use the listing helper; a failed listing fails. A test or VM run that fails against the round's code and passes with the fix."
  outcome: open

- id: PL-042
  severity: Medium
  category: Code Quality
  source_finding: "F-D6-11 (gpt) + F-D6a-19 (claude)"
  owner_area: "cloud content"
  where: "`projects/ROCKNIX/packages/network/rclone/sources/cloud_content_transfer:93,118-121`"
  acceptance: "A rolling trace. A test or VM run that fails against the round's code and passes with the fix."
  outcome: open

- id: PL-043
  severity: Medium
  category: Code Quality
  source_finding: "F-D6-14 (gpt) + F-D6a-08 (claude)"
  owner_area: "cloud content (scan)"
  where: "`projects/ROCKNIX/packages/network/rclone/sources/cloud_content_restore:1278,1297,1539`"
  acceptance: "Filter the BIOS lines like the transfer. A test or VM run that fails against the round's code and passes with the fix."
  outcome: open

- id: PL-044
  severity: Medium
  category: Code Quality
  source_finding: "F-D6a-03 (claude)"
  owner_area: "cloud content (match)"
  where: "`projects/ROCKNIX/packages/network/rclone/sources/cloud_content_restore:769-773,1015-1018`"
  acceptance: "`rclone size --json`; land after PL for F-D6a-02 (G-02). A test or VM run that fails against the round's code and passes with the fix."
  outcome: open

- id: PL-045
  severity: Medium
  category: Code Quality
  source_finding: "F-D7-03 (gpt) + F-D7c-01 (claude)"
  owner_area: "log redaction"
  where: "`projects/ROCKNIX/packages/rocknix/profile.d/001-functions:109-112`"
  acceptance: "Rest-of-line redaction for key=value lines, a separate rule for command lines; one shared vector list with ES's `maskSecrets`. A test or VM run that fails against the round's code and passes with the fix."
  outcome: open

- id: PL-046
  severity: Medium
  category: Code Quality
  source_finding: "F-D7-16 (gpt) + F-D7b-04 (claude)"
  owner_area: "cloud config"
  where: "`projects/ROCKNIX/packages/network/rclone/sources/cloud_sync_helper:567-578`"
  acceptance: "Set the marker when the conf already says copy. A test or VM run that fails against the round's code and passes with the fix."
  outcome: open

- id: PL-047
  severity: Medium
  category: Code Quality
  source_finding: "F-D7b-11 (claude)"
  owner_area: "cloud setup"
  where: "`cloud_setup:654-678`"
  acceptance: "A nesting check, as the comment claims. A test or VM run that fails against the round's code and passes with the fix."
  outcome: open

- id: PL-048
  severity: Medium
  category: Code Quality
  source_finding: "F-D8-03 (gpt)"
  owner_area: "settings files"
  where: "`chksysconfig:57-63,265-275`"
  acceptance: "One definition of a whole `system.cfg` for boot, shell and ES (F-D8a-02, F-D8a-08). A test or VM run that fails against the round's code and passes with the fix."
  outcome: open

- id: PL-049
  severity: Medium
  category: Code Quality
  source_finding: "F-D8-04 (gpt) = F-D8a-01 (claude)"
  owner_area: "settings restore"
  where: "`backuptool:655-656,1614-1618,1679-1680,1759`"
  acceptance: "fsync the two files and their directories. A test or VM run that fails against the round's code and passes with the fix."
  outcome: open

- id: PL-050
  severity: Medium
  category: Code Quality
  source_finding: "F-D8-08 (gpt) = F-D8b-01 (claude)"
  owner_area: "launch lifecycle"
  where: "`runemu.sh:60-75`"
  acceptance: "Authorize after the lifecycle checks; a terminal cancel for a claimed, unlaunched ticket. A test or VM run that fails against the round's code and passes with the fix."
  outcome: open

- id: PL-051
  severity: Medium
  category: Code Quality
  source_finding: "F-D8-10 (gpt)"
  owner_area: "support bundle"
  where: "`rocknix-evidence` collect"
  acceptance: "Exclude the cloud cache. A test or VM run that fails against the round's code and passes with the fix."
  outcome: open

- id: PL-052
  severity: Medium
  category: Code Quality
  source_finding: "F-D8a-02 (claude)"
  owner_area: "settings files"
  where: "`chksysconfig:62`"
  acceptance: "Judge validity after the same strip `sort_settings` does. A test or VM run that fails against the round's code and passes with the fix."
  outcome: open

- id: PL-053
  severity: Medium
  category: Code Quality
  source_finding: "F-D8c-02 (claude)"
  owner_area: "Wi-Fi (upstream's)"
  where: "`wifictl:172-180`"
  acceptance: "Keep the profile until the new activation succeeds; delete only a profile this run created. A test or VM run that fails against the round's code and passes with the fix."
  outcome: open

- id: PL-054
  severity: Medium
  category: Code Quality
  source_finding: "F-D8c-03 (claude)"
  owner_area: "hang policy"
  where: "`hang-policy.conf`"
  acceptance: "Raise `hung_task_timeout_secs` or drop `hung_task_panic`; correct `handheld-evidence.md:63-67`. A test or VM run that fails against the round's code and passes with the fix."
  outcome: open

- id: PL-055
  severity: Medium
  category: Code Quality
  source_finding: "F-D9-01 (gpt) = F-D9a-03 (claude)"
  owner_area: "Steam installer (FEX)"
  where: "`Install Steam.sh:590-715,737,746-748`"
  acceptance: "fsync the committed tree; on a re-validation failure after a clean commit, offer the clean re-stage. A test or VM run that fails against the round's code and passes with the fix."
  outcome: open

- id: PL-056
  severity: Medium
  category: Code Quality
  source_finding: "F-D9-03 (gpt) + F-D9b-04 (claude)"
  owner_area: "Steam installer (runtime)"
  where: "`Install Steam.sh:896-902,930-939`"
  acceptance: "Mirror the FEX recovery. A test or VM run that fails against the round's code and passes with the fix."
  outcome: open

- id: PL-057
  severity: Medium
  category: Code Quality
  source_finding: "F-D9-06 (gpt) + F-D9c-02 (claude)"
  owner_area: "build"
  where: "`scripts/build_distro:81-84`"
  acceptance: "Check before pruning. A test or VM run that fails against the round's code and passes with the fix."
  outcome: open

- id: PL-058
  severity: Medium
  category: Code Quality
  source_finding: "F-D9a-01, F-D9a-04 (claude)"
  owner_area: "Steam installer (FEX)"
  where: "`Install Steam.sh:286-293,493-519`"
  acceptance: "A stall timeout on growth, a separate extraction bound, a progress line. A test or VM run that fails against the round's code and passes with the fix."
  outcome: open

- id: PL-059
  severity: Medium
  category: Code Quality
  source_finding: "F-D9b-01 (claude)"
  owner_area: "Steam installer (client)"
  where: "`Install Steam.sh:2340-2369,2442-2446,2681-2684`"
  acceptance: "Record pid, start time and boot id; retire a record whose process is gone. A test or VM run that fails against the round's code and passes with the fix."
  outcome: open

- id: PL-060
  severity: Medium
  category: Code Quality
  source_finding: "F-E1-03 (gpt) + F-E1b-01 (claude)"
  owner_area: "transfer page"
  where: "ES `CloudTransferJob.cpp:285-337`"
  acceptance: "Clear the unit label on Tier. A test or VM run that fails against the round's code and passes with the fix."
  outcome: open

- id: PL-061
  severity: Medium
  category: Code Quality
  source_finding: "F-E1c-02 (claude)"
  owner_area: "launch retirement"
  where: "ES `FileData.cpp:1278`"
  acceptance: "Measure the helper at exit on the VM; then decide (a register row) whether a read-only re-observation is allowed. A test or VM run that fails against the round's code and passes with the fix."
  outcome: open

- id: PL-062
  severity: Medium
  category: Code Quality
  source_finding: "F-E2-08 (gpt) + F-E2b-04 (claude)"
  owner_area: "game lists"
  where: "ES `SystemData.cpp:378-388`"
  acceptance: "A recursive fingerprint. A test or VM run that fails against the round's code and passes with the fix."
  outcome: open

- id: PL-063
  severity: Medium
  category: Code Quality
  source_finding: "F-E2-09 (gpt) + F-E2b-06 (claude)"
  owner_area: "offline achievements (hashes)"
  where: "ES `ThreadedHasher.cpp:51`"
  acceptance: "Fetch on a worker (#300). A test or VM run that fails against the round's code and passes with the fix."
  outcome: open

- id: PL-064
  severity: Medium
  category: Code Quality
  source_finding: "F-E2-13 (gpt) + F-E2b-07 (claude)"
  owner_area: "Wi-Fi page"
  where: "ES `WifiText.cpp:233-260`"
  acceptance: "Return the matching profile's name. A test or VM run that fails against the round's code and passes with the fix."
  outcome: open

- id: PL-065
  severity: Medium
  category: Code Quality
  source_finding: "F-E3-06 (gpt) + F-E3b-05, F-E3c-06 (claude)"
  owner_area: "cloud page"
  where: "ES `GuiMenu.cpp:5766,5776,7657-7666`"
  acceptance: "A worker and a cache. A test or VM run that fails against the round's code and passes with the fix."
  outcome: open

- id: PL-066
  severity: Medium
  category: Code Quality
  source_finding: "F-E3-10 (gpt) + F-E3b-09 (claude)"
  owner_area: "content picker"
  where: "ES `GuiMenu.cpp:4733-4746`"
  acceptance: "Build CONTINUE only when something is ticked. A test or VM run that fails against the round's code and passes with the fix."
  outcome: open

- id: PL-067
  severity: Medium
  category: Code Quality
  source_finding: "F-E3-13 (gpt) + F-E3a-03 (claude)"
  owner_area: "maintenance page"
  where: "ES `GuiMenu.cpp:390`"
  acceptance: "Localize the why; fall back to the fail text. A test or VM run that fails against the round's code and passes with the fix."
  outcome: open

- id: PL-068
  severity: Medium
  category: Code Quality
  source_finding: "F-E5-05 (gpt) + F-E5a-03 (claude)"
  owner_area: "tests"
  where: "ES `CloudTextTests.cpp:632+`"
  acceptance: "Generate it from the scripts. A test or VM run that fails against the round's code and passes with the fix."
  outcome: open

- id: PL-069
  severity: Medium
  category: Code Quality
  source_finding: "F-E7-04, F-E7-05, F-E7-06 (gpt) + F-E7a-02..04 (claude)"
  owner_area: "tests"
  where: "ES `tests/cloud-gated-row.py:54`, `launch-capture-gate.py:60-71`, `cloud-oauth-lifetime.py:166-169`"
  acceptance: "Make each fail against the old code first. A test or VM run that fails against the round's code and passes with the fix."
  outcome: open

- id: PL-070
  severity: Medium
  category: Code Quality
  source_finding: "G-10: F-D1-10 (both), F-D3-03, F-D3a-02, F-D3a-06"
  owner_area: "sign-in window"
  where: "`packages/web/webkitgtk/package.mk:94`"
  acceptance: "Run the window unprivileged and filter non-gesture main-frame navigation, or record the trade-off. A test or VM run that fails against the round's code and passes with the fix."
  outcome: deferred:#1531

- id: PL-071
  severity: Medium
  category: Code Quality
  source_finding: "N-4 (batch G)"
  owner_area: "offline achievements"
  where: "`lifecycle_systemd.py:510-512`"
  acceptance: "Keep a hardcore value the player changed since the enable; D-RA-002 gains the case. A test or VM run that fails against the round's code and passes with the fix."
  outcome: open

- id: PL-072
  severity: Low
  category: Documentation Gap
  source_finding: "rules and comments (rule drift found by this audit)"
  owner_area: "documentation and sweep"
  where: "see What"
  acceptance: "Each named line matches the code, or the code changes to match it."
  outcome: open

- id: PL-073
  severity: Low
  category: Upstream Fit
  source_finding: "P-01 and the seats' upstream-fit sections"
  owner_area: "documentation and sweep"
  where: "see What"
  acceptance: "Each is answered in the PR series' map before its PR is cut (`docs/pr-series/map.txt`)."
  outcome: deferred:#322

- id: PL-074
  severity: Low
  category: Improvement
  source_finding: "the verified Lows (02 § Verification, batches K, L, M) and the 1,158 unverified Medium and Low seat items"
  owner_area: "documentation and sweep"
  where: "see What"
  acceptance: "A follow-up issue lists them by area with a disposition for each; none blocks the call."
  outcome: resolved (#1534)
```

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
| PL-010 | Open | Fixed, in no image yet. Commits naming it: ES `4f37b275e`, `48cbcab42`; the ASan/TSan race test ES `5a3c434a5` and the stop-flag fix it found ES `d708f2097` (merged into `m7/audit-fixes-es-20261129` at `c2b04fb0e` after es-syntax-check passed on build 30's tree; 2026-11-30, #1537 C-DIST4-14). QA log: `2026-11-30-1526-pl010-asan-race`. |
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
| PL-029 | Open | Fixed, in no image yet. Commits naming it: `902ce6a999`, `e56ceff0df`. Its ctl and content-transfer halves were left by `e56ceff0df` and fixed in the audit of the fixes' round, `a9b6acef7f`, `114018c370` (#1537, 2026-11-30). QA log: `2026-11-29-1526-pl029-035-cloud-saves`. |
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
