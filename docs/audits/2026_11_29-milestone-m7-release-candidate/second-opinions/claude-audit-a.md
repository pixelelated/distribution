# Second opinion, refutation pass: call A

## 1. New findings

### G-01: Drift in the offline-achievements gate may also refuse game launches; nobody read or ran it
- **Severity:** High if launch admission uses the same terminal test; otherwise the retrospective's sentence is wrong.
- **Where:** 03 § 3.1 ("admits three clients ... any drift wedges every client until a reboot"), § 3.7 and 04 ("four clients"); 02 rows F-D3c-01, N-1, F-D8-08, F-D8b-01; index F-E4a-07, F-E5c-05.
- **What:** The retrospective says the launch lifecycle sits behind the same gate and that drift wedges every client. The verification shows drift refusing only the toggle and the sign-in. The launch is shown refused only "during an offline-toggle transition". Drift followed by a launch was neither read nor queued for the VM.
- **Failure scenario:** The player turns OFFLINE ACHIEVEMENTS off (RESTORED recorded), turns HARDCORE MODE on, and launches a game. F-E4a-07's title implies the two settings are meant to exclude each other, so this is the ordinary order for a hardcore player. If admission treats the drifted record as unfinished, the launch is refused after `runemu.sh:60` has claimed its ticket, and every later launch is refused until reboot.
- **Evidence:** `lifecycle_owner.py:336-340` refuses on a non-terminal previous operation; `lifecycle_observe.py:242-258` makes ENABLED, RESTORED and BROWSER_DONE non-terminal on drift. Launch admission that checks only for an in-flight owner would refute this; no row says which it is. The client count differs between § 3.1 (three) and § 3.7 (four), so the client set was not enumerated from code. F-E5c-05 (unread) says ES's `set()` silently refuses three keys while its toggle guard is held; if that guard follows the same state, the settings menu drops writes while wedged.
- **Fix:** Add "then launch a game" to the owed N-1 run, in both orders. In code, record the terminal phase when the operation completes instead of re-deriving it from live values, and add a verb that clears a finished-but-drifted record.
- **Confidence:** High that it is untested; low on the outcome.

### G-02: The match confirmation is counted as the last safeguard in two rows, and a third row shows its count is wrong when the removal is large
- **Severity:** High
- **Where:** F-D6-02 ("the preview's count is confirmed by the player before apply"), F-D6a-02 ("the last safeguard"), F-D6a-03, the batch D lead on `--max-delete`; index F-E3b-14, F-E5a-11, F-E2c-05.
- **What:** F-D6a-03 makes the dialog read 1 for any system of 1,000 files or more. The two narrowings that lean on the dialog did not discount for that. Fixing the count alone also removes an accidental brake.
- **Failure scenario:**
  - (a) A fresh folder holds `BIOS/README.txt`, and three systems of 1,234, 250 and 40 files are selected. The dialog shows 1, 250 and 40. The player confirms; the two small systems are deleted in full, and the large one loses one file and reports YOUR CLOUD WOULDN'T TAKE THE FILES. Each retry deletes one more file.
  - (b) After F-D6a-03 is fixed alone, the same confirmation deletes all 1,524.
  - (c) The cap is hit by construction on every large removal. If the image's rclone does not exit at the cap, the run hangs outside `bounded_content_rclone`.
- **Evidence:** `:772` and `:1015-1018` as quoted. A second, independent count shown in the dialog would refute (a); the F-D6a-03 row says the plan and dialog both say REMOVE 1 FILE. F-E3b-14 (unread) says the dialog grows without bound. F-E5a-11 (unread) says an unreadable removed count reads as zero.
- **Fix:** Land the F-D6a-02 and F-D6-02 guard fixes before or with the count fix. Use `rclone size --json`. Put the remove branch under the bounded wrapper. Show a total in the dialog's headline.
- **Confidence:** High for (a) and (b); (c) waits on the VM run.

### G-03: The reserved-name list is described three ways and none covers Rule 2, so the trigger may need no unusual cloud layout
- **Severity:** High if the local enumerators list these folders.
- **Where:** F-D6-01 row ("only the local side skips four names"; Rule 2 names savefiles, savestates, screenshots, backup, bezels, themes, music); 03 § 3.1 (five names: savefiles, savestates, screenshots, backup, bios); index F-E3b-20.
- **What:** The row says four names, the retrospective lists five, Rule 2 lists seven. Neither description of the local list includes bezels, themes or music, and the four-name version cannot include bios. F-D6-01's trigger was graded as needing a copied-up `roms` folder.
- **Failure scenario:** SELECT ALL, then MATCH against a cloud library with no `ROMs/themes`. `remove` is planned for the local `themes` folder with no special cloud layout. If `bios` is not among the four, the same press plans removal of the device's BIOS folder, because the cloud keeps BIOS under `BIOS/`.
- **Evidence:** The count mismatch between 02 and 03. Local enumerators that list only known systems would refute it. F-E3b-20's title ("systems the scan marked as ones this device cannot run") suggests unknown folders are listed, not dropped.
- **Fix:** For anything that deletes, accept only names the device's own system list knows. A list of names to refuse will drift again.
- **Confidence:** Medium. The packet does not name the four.

### G-04: The config put-back cannot work in the steady state, and the validator fix is incomplete as written
- **Severity:** Medium
- **Where:** F-D5-03, F-D5-04, F-D7-02, F-D7-04, F-D7b-01 rows; index F-D5a-05, F-D7a-08, F-D5a-07, F-D7a-07.
- **What:**
  1. F-D7b-01's row says every completed run deletes `.bak` (`cloud_backup:927`, `cloud_restore:920`). F-D5-04's put-back is `cp -f "${conf}.bak" … && mv -f …` with no failure branch. If nothing refuses on an absent `.bak`, a config that fails validation is sourced on every device that has ever completed a run. The trigger is then not "a failed cp/mv".
  2. A stricter validator plus "refuse when the restore fails" leaves an upgraded device with a customised config refusing every run. It has no `.bak` and no on-device remedy.
  3. F-D5a-05 and F-D7a-08 (unread) say the grammar lets the config set a variable the script executes (`RCLONE_OUTER`) and `$0`. Then "refuse `$` references" alone leaves that open. By the proof's own mechanics, "refuse keys outside the documented set" alone leaves the arithmetic route open if two documented free-text keys can hold `$` and `(`. The row offers the two as alternatives.
- **Failure scenario:** After the fix round, a public-ROCKNIX adopter with one extra line in `cloud_sync.conf` gets every sync refused and is told to edit a file.
- **Evidence:** The rows quoted. An explicit refusal when `.bak` is missing would refute point 1; no row mentions one.
- **Fix:** Apply both restrictions. Integer-check every variable at the point it reaches arithmetic. Give the interface a row that rewrites the config from defaults.
- **Confidence:** Medium on point 1 (not shown either way); high on point 3's logic if the two index rows hold.

### G-05: The Critical's proof does not record what the crash leaves behind
- **Severity:** Medium; High if the gate is left non-terminal.
- **Where:** F-D3-01's VM row ("the window process gone, the carousel back"); 04's risk table ("the phone route works"); N-1; index F-D3c-04, F-D6-10, F-D6c-04, F-D6-18, F-D3a-08.
- **What:** The window dies inside a browser-pause operation. The proof does not say whether that operation reached a terminal phase, whether the proxy resumed, whether `rclone authorize` is still running, or whether a second sign-in opens.
- **Failure scenario:** One ENTER on the on-screen keyboard. If the operation is left FAILED or open, F-D3c-04 (unread) says nothing clears it. The phone route types into the same on-device window and passes the same gate (`cloud_oauth:1064-1081`), so no sign-in route works until reboot.
- **Evidence:** The proof row. The mitigation "the phone route works" has no evidence row. Any web-process crash reaches the same state after #1522 is fixed (F-D3a-08: no handler for a dead web process).
- **Fix:** Re-run the existing proof and record the recovery status, a second sign-in attempt, the proxy state and the leftover processes.
- **Confidence:** High that it is unrecorded; low on what the state is.

### G-06: The fail-closed listing fixes need a three-state answer
- **Severity:** Medium
- **Where:** F-D6-02, F-D6-09, F-D6a-02, F-D7-06 rows (`rclone-cloud-sync.md:770-772`: MinIO's `cat` of a missing key exits 0 empty); index F-D6b-08, F-D7a-10, F-D7c-06, F-D7b-07.
- **What:** "Absent" arrives three ways: exit 3 or 4, exit 0 with no output on MinIO, and a plain error on FTP (three unread Fable rows). The fixes are written as "a listing that failed is a failure".
- **Failure scenario:** On FTP, a ROMS AND BIOS restore fails whole whenever `BIOS/` does not exist. On S3, if F-D7-06 is fixed by reading an empty `cat` as "no marker", a marker that exists but read empty is taken as absent, and setup seeds over a folder whose layout it could not read.
- **Evidence:** The rows quoted. A helper that already separates absent from unreadable per backend would refute it; the retrospective says the listing tests are separate copies.
- **Fix:** One helper returning present, absent or unknown, deciding absence by listing the parent, used at every site.
- **Confidence:** Medium. The FTP rows are unread titles.

### G-07: F-D6-08's fix turns lost characters into doubled ones
- **Severity:** Medium
- **Where:** F-D6-05 and F-D6-08 rows; index F-D6-17, F-D6d-19.
- **What:** "Advance `sent` on an acknowledged response" re-sends any POST the device applied but whose reply was lost. That is F-D6-05's symptom by another route.
- **Failure scenario:** The reply to one keystroke batch drops. The page re-sends it and the masked password field holds the characters twice.
- **Evidence:** The protocol appends keystrokes (`sent` holds a prefix; "the next delivery sends only the suffix"). A sequence number the device already de-duplicates on would refute it; the rows show none.
- **Fix:** Number each batch and have the device drop repeats, and have the probe return the count the device applied. The two cited sites are about 380 lines apart, and F-D6d-19 names a fallback page; check whether it carries its own copy.
- **Confidence:** Medium.

### G-08: The fork fills the storage its own writers do not survive running out of
- **Severity:** Medium
- **Where:** F-D5b-01, F-D5-07, F-D6-07 rows; index F-D5b-04 and F-D5b-11 (a boot `--full` pass), F-D7a-13, F-D8a-09, F-D8b-16, F-D8c-18, F-D9b-07, F-D5-15, F-D6-11, F-D7-19, F-D3-08.
- **What:** Each "needs a full card" row was weighed as an outside event. The diff adds stores with no bound, among them a copy of every tracked save that nothing reads.
- **Failure scenario:** First boot after the update on a nearly full `/storage`. The boot pass seals a copy of the saves tree, the filesystem fills, the capture's journal writes fail and it reports success (F-D5-07).
- **Evidence:** The F-D5b-01 row: "Nothing reads `stage/` or writes `pub`"; only a 256 MiB warning. A free-space floor before sealing would refute it; none is cited.
- **Fix:** Do not seal until a reader ships. Add a free-space floor. Check the writes.
- **Confidence:** Medium.

### G-09: The adopt fix for F-D2b-01 may run every upstream Dolphin device through an unread copy path
- **Severity:** Medium
- **Where:** F-D2b-01 row; index F-D2b-03, F-D2b-06 (same sub-packet).
- **What:** If "adopt" replaces "refuse", the first launch after the update performs a copy-and-link on every device with a real card. F-D2b-03 says an interrupted first-run copy blocks every later launch. F-D2b-06 says seeding cannot complete on a filesystem that rejects the `renameat2` flags. Neither was read.
- **Failure scenario:** The adopt runs on a games card whose filesystem rejects the flags. Seeding fails and every launch is refused, which is the state the fix was meant to remove.
- **Evidence:** Titles only; they do not name the script. If they belong to another launcher, this falls.
- **Fix:** Read both rows before choosing adopt. Keep the original card under a second name. Seed a raw card on each filesystem type in the upgrade rehearsal.
- **Confidence:** Low to medium.

### G-10: The sign-in window renders third-party pages with no sandbox, behind an allow-list both seats say fails open
- **Severity:** Medium
- **Where:** Index gpt F-D1-10, claude F-D1-10 and F-D3a-10 (sandbox); gpt F-D3-03, claude F-D3a-02 and F-D3a-06 (allow-list); F-D4d-15.
- **What:** Both seats found both halves independently, each at Medium, so neither was read. F-D3a-06 says a page on an unlisted host "can be shown but not operated", so the allow-list does not limit what is rendered.
- **Failure scenario:** A redirect or script on a provider page takes the window to another host. A WebKit renderer fault then runs with whatever the window's unit can reach, including `rclone.conf`.
- **Evidence:** Titles only. A register row accepting the trade would answer it; 04 names D-NET-012 as the only open release decision.
- **Fix:** Read the two pairs. Then either restore the sandbox or record the decision.
- **Confidence:** Medium that both hold (two seats); low on reach.

### G-11: "0 credential-shaped lines" is listed as a strength, and two index rows contradict it
- **Severity:** Medium if the login is the fork's and in the upstream-bound diff.
- **Where:** 04 § Strengths; index F-D8c-06 ("A ScreenScraper developer login is hard-coded in the recipe"), F-E5a-27 ("A test literal is split to get past the repository's secret scan"); F-E4b-02 row.
- **What:** Either the scan's shape misses the login in the recipe, or F-D8c-06 is wrong. One read of one line settles it; it was not read.
- **Failure scenario:** The PR series publishes the developer login.
- **Evidence:** The two titles; the F-E4b-02 row accepts that developer credentials ride in media URLs. The line being upstream's own, unchanged context would refute it.
- **Fix:** Read the recipe line. If it is ours, move it to build-time input.
- **Confidence:** Low. Titles only.

### G-12: Rows narrowed by "needs power loss" share a trigger the diff makes more frequent
- **Severity:** Medium
- **Where:** F-D8-03, F-D8-04, F-D8a-01, F-D9-01, F-D9b-01, F-D8-09 rows; F-D8c-03 row; index gpt F-D8-15 and claude F-D8c-04, F-E2c-05, F-E1a-04; the `--max-delete` lead.
- **What:** Both seats say the exit hotkey lost its bounded kill. F-D8c-03 (verified) panics and reboots after a 120-second stall on five device families. Unread rows describe pages that refuse every button for a whole run and an unbounded interface block. Each of these ends in the power button or an unclean reboot.
- **Failure scenario:** A hung emulator cannot be exited, so the player holds power during a settings write or a restore.
- **Evidence:** As cited. F-D8-15 and F-D8c-04 being wrong would weaken it; they agree across seats and were not read.
- **Fix:** Read that pair first. Add the missing `sync` and fsync fixes whatever the grade.
- **Confidence:** Medium.

### G-13: Relaxing the Steam client pin (F-D9b-02) removes the only shape check on fetched code
- **Severity:** Medium
- **Where:** F-D9b-02 row; index F-D9b-10 ("Runtime and Proton archives are executed without digest verification, over wget").
- **What:** The fix replaces set equality with structural checks. The row does not say what authenticates the archive the live manifest names.
- **Failure scenario:** A substituted archive that is structurally valid is extracted and run.
- **Evidence:** A verified digest from an authenticated manifest would refute it; the row is silent, and the sibling row says other archives have none.
- **Fix:** Verify the manifest's digest before relaxing the member check.
- **Confidence:** Low.

### G-14: Choosing what to verify by seat severity left the conservative seat's data-loss and security rows unread
- **Severity:** Medium (method)
- **Where:** 02's index counts; 04's summary sentence on saves.
- **What:** GPT filed 66 of 207 findings at Critical or High (32%); Fable filed 37 of 1,054 (3.5%). The kill pass therefore sampled one seat about nine times as heavily as the other.
  - Fable has 18 Medium rows in category Data loss; 16 have no verified counterpart. Those touching saves or save states: F-D5a-06, F-D7a-09 ("a known window in which a newer local save is replaced and kept for one cycle only"), F-E2a-09, F-E2a-10, F-D5b-03, F-D5b-06.
  - Pairs found independently by both seats at Medium were also unread. Examples: masking of angle-bracketed passwords (gpt F-E6-02, claude F-E5a-01); duplicate-key cleanup flipping the value in force (gpt F-D5-12, claude F-D5a-15); build-identity reuse evidence pruned (gpt F-D9-06, claude F-D9c-02).
  - Thirteen rows across both seats put deadlines on the wall clock on devices whose clock steps (for example gpt F-D5-20, F-D8-16; claude F-D5a-14, F-D7a-04). The retrospective does not name the pattern.
- **Failure scenario:** "Nothing verified deletes a player's game saves" is true because the rows that say otherwise sat below the threshold.
- **Evidence:** The index.
- **Fix:** Read Medium rows in Data loss and Security, and every cross-seat pair, before the summary sentence is relied on.
- **Confidence:** High on the counts.

## 2. Refutation of our findings

**F-D1-01:** Agree, with Medium as the ceiling. The row covers the failed-status half only. Claude F-D1-03's other half (a release identity issued from a dirty tree) and claude F-D1-01 (the seat packets under `seats/full/` make the audited tree read dirty) are not addressed, and they bear on the identity of the builds this audit cites.

**F-D1-02:** Re-grade to Low. The script warns before it prints "completed", only the VM image reaches it, and a missing payload stops the next QA step. That is the profile of rows you graded Low. A publishing path that never boots the artifact would make this wrong; the row does not show one. Keep the one-line fix.

**F-D2b-01:** Agree High; widen.
- "Upstream fit" understates it. The M7 image ships this script to the fork's own SM8550 users, and the row says the Nova already runs it. Nobody checked whether that device refuses now.
- The row asserts Wii launches are refused but cites only upstream's GameCube card logic. If the managed set includes a directory stock Dolphin creates on first run, exposure is every earlier Dolphin user.
- The fix hazard is G-09.

**F-D2b-02:** Narrow. The defect is real and the fix is one line.
- The grade is inconsistent with F-D8-07 ("Low (image); blocks a PR"), which is the same class: a build that cannot complete outside the fork's three targets.
- The risk table says "a build failure, caught by the first RK3566 build". That holds only if recipe functions stop on a failed `cp`. If they do not, it is a silent omission of DuckStation's config on RK3566 images, which is worse and which no build catches. The row does not say.
- Check that the link's target (`config/InputPlumber`) exists in the round.

**F-D3-01:** Agree Critical. Four gaps:
- The after-state is unrecorded (G-05).
- "The phone route works" has no evidence row. That route is the one F-D6-05/08 corrupts and F-D6c-02 sends in cleartext.
- The fix must cover every synthetic key `on_key` binds while the keyboard shows, not only Return and BackSpace.
- The packet shows no walk past the first ENTER on a pad-only device, so the fix exposes a flow that has never run. Its unread rows come first: F-D3-03, F-D3-07, F-D3a-04, F-D3a-05, F-D3a-08.

**F-D3-02:** Not accepted as graded. The evidence is line numbers in `023-explicit-toggle-backend.patch`, graded before batch C built the applied tree. You disagreed with F-D3d-01 for this exact reason. The index shows later patches rework recovery and admission: F-D3d-08 cites 027's recovery of an operation that never recorded an original, and F-D4a-16 cites 039's refused-at-admission end state. A later patch that makes a failed start terminal would make this false, and the row does not rule it out. Medium fits if it survives a re-read on the applied tree.

**F-D3c-01:** Re-grade to High. It is the same terminal test, trigger and until-reboot outcome as N-1. The toggle sits on the same menu as HARDCORE MODE, so this client meets the drift more often than a sign-in does. The row also names a trigger that needs no player action (a proxy restart). One defect should carry one severity.

**F-D4-02:** Agree Medium. Two cautions:
- "Touch the mark on success" removes the only throttle on a failing top-up; on a flapping link every return starts another attempt against RetroAchievements. Use the failure marker with a backoff.
- The row does not say whether the gate at `:2124` also governs the after-index top-up at the next boot. If it does not, the false sentence corrects itself at reboot.

**F-D4d-01:** Re-grade to Low. The row says "`ctl refresh` only, no ES caller" and "the harm is a false done". Shell-only reach made F-D5-01, F-D8-10 and F-D8-12 Low. Medium needs a unit, timer or script that calls it, and the row names none. It rests on the agent's citations alone.

**F-D5-03:** Re-grade to Low on the row's own threat model; the fix is wrong as written.
- "Only a hand edit as root reaches it" is the reasoning that made F-D5-01 Low. Whoever can write that file can already run commands.
- Medium needs a writer that is not root at a shell, such as a folder name taken from a cloud listing through a setter that skips the saves setter's checks (F-D7b-11, unread). None was read.
- The fix needs both restrictions, not either (G-04).
- The proof ran on host bash against an extracted validator. The device's accept and refuse set is unknown in both directions until it runs on the image's awk.

**F-D5-04:** The grade contradicts F-D7-04 (same code, Low). Which is right depends on whether an absent `.bak` reaches the same line (G-04). If it does, this outranks F-D5-03, because the validator is then advisory on every device that has completed a run. If a missing `.bak` refuses, both are Low.

**F-D5-07:** Agree Medium; widen. The row checks two journal writes. The same full filesystem hits the seal copy and the manifest publish in the same run, and the row does not say those are checked. It also does not say where `${OPS}` lives; if on tmpfs, the unbounded traces both seats list can fill it.

**F-D5-09:** Agree Medium. Both seats say the interface discards backuptool's reason on a cloud settings backup (F-E3-09, F-E3b-13). If a refused backuptool run is followed by this phase, the player sees COMPLETED for a backup never made, and that is High. The fix must share one definition of "an uploadable archive" with F-D8-06's fix, the collection at `:2106-2115` and the marker.

**F-D5-10:** Widen. The marker also trusts local memory when the archive is deleted or moved in the cloud, which D-CLOUD-175 invites; the device then says "nothing to send" indefinitely. The fix is not simple: the only identity the index shows is `config_id` over raw `rclone.conf` bytes, which changes at every token refresh (F-D5c-06), and the connection's name does not change on a relink. Check that the remote copy exists instead.

**F-D5b-01:** Agree Medium; widen; use a different fix. The row says nothing reads `stage/`. The store therefore has no reader with cloud on either, and "seal only when a cloud toggle is on" keeps dead weight for cloud users. Do not seal until a reader ships. The upgrade boot is G-08. The code facts rest on the agent; the orchestrator re-read the register rows only.

**F-D6-01:** Agree High; widen.
- The local trigger is G-03.
- The backup direction is missing. `--selected` reads the same stored names, so a reserved name uploads the backups folder into the content tier. F-D8a-09 says that folder holds pre-restore copies with every password, and the content tier is the one people share.

**F-D6-02:** Agree Medium for the exact claim. The narrowing counts the dialog at full weight (G-02), and the fix needs G-06.

**F-D6-03:** Narrow.
- The row proves the two lists differ. It does not show that anything in the image creates `screenshots`, `fanart`, `boxart`, `wheel`, `mix` or `maps` inside a system folder. If only outside tools do, this is Medium by your own yardstick.
- If ES's scraper does write them, the trigger is wider than the risk table says: a ROM-only backup never uploads them, so the cloud lacks them after every device-made backup.
- The row does not show whether the remove branch (`:1015-1018`) applies any exclude list. If it does not, removing a system also takes images, videos and gamelist.xml.

**F-D6-05:** Re-grade to High (one defect with F-D6-08 and F-D6c-01). The text is a provider password in a masked box, masked again in the provider's field. The player cannot see doubling or loss, so "recoverable by clearing the field" assumes knowledge they do not have. The result is a wrong password submitted to the provider, repeatedly. The trigger is one failed fetch in a session of minutes over the handheld's Wi-Fi; no device was touched, so that rate is unmeasured, not low. Probes that retry before the catch would make this wrong, and the row's quote rules that out.

**F-D6-06:** Agree Medium.

**F-D6-08:** As F-D6-05. The fix as written creates duplicates (G-07).

**F-D6-09:** Agree Medium. `exists_remote` is a helper and the row covers one caller; every other caller inherits both the fault and the fix. See G-06 for FTP.

**F-D6a-01:** As F-D6-01.

**F-D6a-02:** Re-grade to High.
- Impact: every file of every selected system. That is at least F-D6-03's impact, which you hold at High.
- Trigger: the product's own CREATE FOLDERS with BIOS ticked defeats rule 3, on the path D-CLOUD-175 sends users down.
- The row's only brake is the dialog (G-02).
- ES not offering MATCH against a folder whose scan found no systems would make this wrong. The row does not say.

**F-D6a-03:** Agree on the mechanism; Medium undercounts it.
- It corrupts the safeguard two other rows rely on (G-02).
- The cap is hit by construction, so the `--max-delete` lead is the normal case for large removals. If the image's rclone does not exit at the cap, this is High.
- Each retry deletes one more file.
- One parse site was verified; whether the sync branch or other scripts read `rclone size` the same way is not recorded.
- Fix order matters (G-02 (b)).

**F-D6c-01:** As F-D6-05.

**F-D6c-02:** Re-grade to High until D-NET-012 is decided.
- A credential in cleartext on a menu path is the top class on the brief's scale. Needing an observer on the network takes it down one step, not two.
- The password is the provider account's, not a storage token.
- "Opt-in" is weak. Your own mitigation for the Critical sends players to this route.
- "Disclosed" and "masked" are agent citations. The disclosure text is not quoted, and F-D6c-18 says three of four pages are English-only.
- The decision as framed covers confidentiality only. The same observer reads the PIN and can post keystrokes into the sign-in window, and F-D6d-05 lets any LAN host end the session with ten bad requests.

**F-D6d-01:** As F-D6c-02.

**N-1:** Agree High. ES telling the proxy about a hardcore change, so the record follows, would make it false; nothing in the row shows that, and F-D3c-01's reading of the same test makes it unlikely. Widen per G-01: the owed run must include a launch. The player-facing words are untraced.

**Graded too low:**
- **F-D6-04 (Low):** The grade holds only while the scrub rules stay unchanged. This audit recommends changing redaction rules (F-D7-03; F-D6b-10 unread). Once a cloud-log rule changes, every device stamped by a build of record skips it. Version the stamp in the same round.
- **F-D5-08, F-D5a-01, F-D7a-01 (Low):** The grade is fine. The fix names three sites in `cloud_backup`; the index lists the same lookup in four other places (F-D5b-07, F-D5c-10, F-D6a-27, F-D7b-13).
- **F-D3c-02 (Low):** Conditional. If offline on with hardcore on is neither accepted state, and F-E4a-07 holds, the refusal survives a reboot. I cannot tell from the packet.

## 3. What I could not judge from the packet

- **My own blind pass.** I hold only the index titles, not the diff. Where I cite an unread seat row, I cite its title.
- **F-D3-02.** Whether it survives the applied patch stack.
- **F-D5-04 / F-D7-04.** Whether an absent `.bak` reaches the `source` line.
- **F-D6-01.** Which four names the local enumerators skip, and whether they list folders that are not known systems.
- **G-01.** Whether launch admission uses the drift test.
- **F-D2b-02.** Whether recipe functions stop on a failed `cp`.
- **F-D6-03.** Whether any shipped writer creates the unprotected media folders, and whether the remove branch applies excludes.
- **F-D6-01 (match and in-folder saves).** The row says only extension-matched saves are protected. The packet does not say whether any system keeps progress inside its content folder under other names. If one does, a match deletes it inside the confirmed count.
- **F-D4d-01.** Whether `ctl refresh` has any caller in the image.
- **F-D6c-02.** The disclosure text at `:1312-1315`.
- **F-D6a-03 and the `--max-delete` lead.** The image's rclone 1.76.0 was not run.
- **Depth of the re-read for batches D, E and F.** The orchestrator's spot-checks are stamped 09:03 to 09:04 and the packet was hashed at 09:10:57. For F-D4d-01, and for the code behind F-D5b-01, F-D6c-02 and F-D6d-01, the spot-check lists name no code line, so those rows rest on the agents.