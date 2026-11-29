# Second opinion, refutation pass: M7 release candidate audit (#555), call B

## 1. New findings

See call A.

## 2. Refutation of our findings

Where I differ most:

- **F-D8-08 / F-D8b-01:** your retrospective says a drifted gate wedges the launch lifecycle too. If so, the N-1 sequence stops every game launch until reboot, not just a sign-in.
- **F-D8c-03:** a hung-task panic is a power cut the software triggers itself. It supplies the "needs power loss" condition you used to discount other rows.
- **F-D8-06:** an unsanitized archive uploads on the ordinary upgrade path. That conflicts with the summary's sentence that nothing sends a credential off the device by default.
- **F-D7a-02, F-E2b-01, F-E1c-02:** each was re-graded down without a rarity argument in the row.
- **F-D8-02, F-E6-01:** graded higher than your own standard supports.

### dist-07

**F-D7-02: agree at Medium, on one condition.**
- By the standard you used for F-D7-05, F-D7-09 and F-D8-01 (hand edit only, so Low), this is Low unless something other than root at a shell can write `cloud_sync.conf`.
- The row rules out one writer: this build's backup does not archive the file (F-D5-03, `backuptool:270-330`). It does not say restore refuses a `cloud_sync.conf` member in an archive this build did not make.
- Two such archives appear in the packet: the legacy `ROCKNIX_BACKUP.zip` (F-D8-06, F-D7-13), and a member with a `./` prefix that F-D8a-06 says slips the exclusion patterns.
- If restore can land the file, Medium is right or low. If it cannot, this is Low.
- Fix: "refuse `$` references" leaves F-D5a-05 / F-D7a-08 open, because `RCLONE_OUTER` is executed and needs no `$`. The key allowlist closes both.
- The row says the image's busybox awk was not run, so acceptance by `conf_valid` on the device is not shown.

**F-D7-03, F-D7c-01: Medium is not shown either way.**
- The row says the tail "reaches the support bundle and launch logs" but names no producer that writes a `wifi.key=` or `root.password=` line through this filter.
- For F-E6-01 you narrowed because no logged producer was found. Here reach is asserted without one.
- If the bundle passes `system.cfg` through this filter, the trigger is any passphrase containing a space, `&`, `;` or a quote. That is common, and it is High.
- If the only reach is a command line in `exec.log`, Medium holds.
- Fix: rest-of-line redaction suits `key=value` file lines but destroys command lines. The two shapes need two rules.
- ES's `maskSecrets` has the same tail defect (F-E6-01). The two maskers are another drifting pair your § 3.1 does not list. Give them one shared vector list.

**F-D7-06: agree at High; widen; do not count it as standing before the run.**
- The function-level reading was re-read. The reach ("CREATE FOLDERS and the opening scan would refuse") is conditional in the row.
- Widen to every bucket backend. Fable's F-D7b-07 says "bucket remotes". An empty, successful `cat` of a missing key is how rclone behaves wherever there are no real directories (my knowledge, not the packet's).
- The mirror image on FTP is filed three times and unverified: F-D7a-10, F-D7c-06 and F-D6b-08 (an absent folder reads as a failure). If this is High for S3 users, those need the same check for FTP users.
- Fix: do not treat "empty read" as "absent". That fails open on a zero-byte marker. Test existence with a listing of the exact key.
- Bookkeeping: both seats found this (GPT F-D7-06, Fable F-D7b-07). The scorecard credits two cross-seat items; this is a third.

**F-D7-07: Medium is not supported; likely High.**
- The row stops at the message "Nothing to restore yet". It does not say what happens next.
- On this same configuration F-D5a-11 says the `-replaced` sibling is a different bucket, and F-D5a-20 says a root-level backup runs with no kept copy.
- So: a second device is told the cloud is empty, the player starts fresh, and the exit backup writes over the cloud's saves with no kept copy.
- If the backup overwrites differing cloud files, that is loss of cloud saves and belongs at High. If it skips or refuses, Medium holds. Trace the backup side.
- "A legal, preserved input": preserved from what? If upstream's shipped default folder is one component, every upgrading user on a bucket backend is on this path. Check upstream's default.

**F-D7a-02: re-grade to High.**
- Your trigger is "a two-card device whose second card is replaced". On two-slot handhelds, replacing the games card is ordinary use.
- Two unverified items give triggers with no card change at all:
  - F-D7a-15: the `dev:` identity is valid for one boot, but the record outlives it.
  - F-D7a-11: the first record can be made on the wrong card. F-D7c-09 and F-D7c-10 describe the boot-time card wait that would cause it.
- The outcome is sync stopped for good on a console-first device, with a "try again" that never works.
- Fix: the accept row must keep whatever D-CLOUD-054 protects. The packet does not say what that is; an empty new card in front of a full cloud is the obvious case. A bare "accept" button followed by a mirror-mode backup would be worse than the refusal.

### dist-08

**F-D8-02: re-grade to Low.**
- It needs two hand edits (SETTINGS_BACKUPS and a custom LOCATIONS) plus a snapshot in the old folder.
- You graded single hand edits Low throughout.
- The default-path version of the same exposure is F-D8a-09: pre-restore copies holding every password stay on the removable games card. It was filed Medium and never read. It deserves the look this row got.

**F-D8-03: agree at Medium; the precondition is asserted, not shown.**
- "Needs an old-writer cut" requires that no current writer edits `system.cfg` in place. The row does not show that.
- F-D7-21 and F-D7c-11 concern current shell writers. On five device families a hung-task panic (F-D8c-03) cuts writes without a power loss.
- Fix: "stop deleting the `.tmp`" makes F-E6a-09 reachable (a stale `path.tmp` outranks a newer whole record, with no age test).
- Boot and ES need one rule: adopt a `.tmp` only if it validates as whole and the live file does not.
- F-D8-03, F-D8a-02 and F-D8a-08 are three definitions of a whole `system.cfg`. Fix them as one predicate.

**F-D8-04, F-D8a-01: agree at Medium; the window is understated.**
- The window is not the seconds of extraction. It lasts until writeback reaches the games card, which can be tens of seconds after the copy returns.
- A forced power-off during a restore that looks stuck is a realistic trigger. So is the hang policy.
- F-D8a-04 (after a failed revert, the retry re-bases on the half-restored tree) is the next step of this same scenario and is unverified. Together they lose the original settings.
- Fix: flush the snapshot and the mark themselves, not a global `sync`. On a slow card with a backlog, a global `sync` is the kind of long uninterruptible wait F-D8c-03 turns into a panic.

**F-D8-06: re-grade to High.**
- The row needs no hand edit, no shell and no crafted file. It needs a device that once ran upstream's backup tool.
- For a diff going upstream, that is upstream's user base. The archive is unsanitized and uploads silently.
- The summary says nothing verified sends a credential off the device by default. This row, which the orchestrator re-read, says otherwise. One of the two must change.
- The destination is the owner's own cloud. That weighs against Critical, not against High.
- The agent's broader lead (any unmatched root archive uploads every run) is unconfirmed, and Fable's F-D8a-11 says the same.
- Fix collision with F-D5-09: if unrecognised archives stop uploading and "no uploadable archive" becomes a failure, a device holding only the legacy zip fails its settings phase on every run. Decide both together.

**F-D8-08, F-D8b-01: Medium rests on a narrow trigger your retrospective contradicts.**
- The row's trigger is "a launch during an offline-toggle transition".
- Retrospective § 3.1 says the gate admits the launch lifecycle, and that "any drift wedges every client until a reboot".
- If the launch is refused whenever the previous operation is non-terminal, the sequence is: toggle or sign in, change HARDCORE MODE, launch a game. The launch is refused, the ticket sticks, and every launch shows RESTART THE DEVICE until reboot.
- That is High, and it is worse than N-1 as written.
- If the lifecycle lock is busy only during a live transition, Medium holds and § 3.1's sentence is wrong.
- Add "launch a game" to N-1's VM run. Check the F-D3-02 state the same way.
- The packet counts the gate's clients as three (§ 3.1) and four (§ 3.7, 04).
- Fix: reordering authorize and the lock does not cover F-E1c-02, which reaches the same stuck ticket by another door. F-D8b-02 says the helper records UNKNOWN when the scope is demonstrably empty. A "scope is empty, so retire" verb heals both.

**F-D8a-02: narrow.**
- On the hand-edit path alone this is Low by your standard.
- Medium or higher depends on "no writer emits such a line". F-D7-21 (settings writers let a value create additional records), unverified, contradicts that.
- A second record without `=` fails `valid()` with no hand edit. Then every shutdown backup refuses and each boot rolls the session back. Check F-D7-21 before settling this.
- The row says both that `sort_settings` strips such lines at every boot and that the next boot restores the record. Which runs first decides whether anything is lost. The row does not say.

**F-D8c-02: agree at Medium.**
- Fix: "modify in place and `up`" moves the loss rather than removing it. A mistyped key then overwrites the working secret. Keep the old profile untouched until the new activation succeeds; your second clause ("delete only a profile this run created") is the right half.
- F-E5-01 is the root of N-2. If N-2 confirms, raise F-E5-01 with it.

**F-D8c-03: re-grade to High on the devices that have the detector.**
- "Plausible, uncommon" is not argued. The fork adds the workloads that produce long uninterruptible waits on slow cards: multi-gigabyte content restores, snapshot copies and installer extraction.
- The project already judged slow-card stalls real enough to disable `RebootWatchdogSec` (D-SYS-002).
- A panic does not sync. On H700 and the RK boards it is the power cut you used to discount F-D8-04 and F-D8-03, and on PCs the Steam rows.
- On RK3399, RK3566 and RK3576 it leaves no trace, so the player sees an unexplained reboot in the middle of a write.

### dist-09

No Steam row has runtime evidence, and no device was touched.

**F-D9-02: cannot settle.**
- Medium depends on how often `/storage/.local/share` is missing. If a fresh image lacks it, every first install fails once, which is High.
- "A re-run passes" omits the cost. F-D9a-01's row says a failure deletes `data/`, so the re-run repeats the whole download under the 900 s clock.

**F-D9a-01: Medium is not supported without one number.**
- State the RootFS size and the sustained rate that 900 s minus extraction time requires.
- If that rate is above what a handheld on home Wi-Fi gets, the failure is certain on every attempt for those players. It is also a regression from upstream, which had no clock. That is High.
- F-D9a-11 notes the retry advice cannot work for a fixed failure.

**F-D9b-01: agree at Medium; widen the trigger and correct the fix.**
- F-D9a-04 says the fetcher's output is hidden. A screen with no progress invites a forced power-off inside the window.
- A managed-launch stop that escalates to SIGKILL is another trigger.
- Fix: pid and start time do not identify a process across a reboot. Add the boot id. A record from another boot is dead by definition.

**F-D9b-02: agree at High.**
- The row does not say what the "fixed attributes" at `:2503` are. If they include sizes, the extractor may already reject today's beta archive. Compare `EXPECTED` with the live manifest on the host before release.
- Fix: set equality is at present the only pin on what gets extracted and run. Before relaxing it, verify the archive against the digest the manifest states. F-D9b-10 says the runtime and Proton archives have no digest check.

### EmulationStation

**F-E1c-01: Medium is conditional on a fact the row omits.**
- The row does not say what the gate at `:1190` guards.
- If the leaked flag only lets a launch proceed past a send, the harm is copy-only, and Medium or Low is right.
- If it also skips the gate while a receiving sync runs, the game can start on a save a restore is about to replace, then write over it at exit. That is save loss.
- The second leak path, answering NO to a BIOS warning, is reached from the menus.
- Fix: bind the answer to the one job it was given for, not just to `LaunchGameOptions`. That also closes F-E1-01.

**F-E1c-02: disagree with the re-grade.**
- The trigger sits on the most common path in the product, a normal game exit.
- Its probability is "unmeasured" by your own row. The consequence is every later launch refused until reboot.
- An unmeasured rate on the commonest path should not be resolved downward. Measure the helper under exit-time I/O load on the slowest target, or keep High.
- D-WORKFLOW-243 forbids a retry of `consume`. It does not forbid a read-only "is the scope empty" check after the timeout (F-D8b-02).

**F-E2b-01: re-grade to High.**
- The row gives no rarity argument. The trigger is automatic and daily. F-E1a-13 says `lookupDue` is true at every boot where the clock starts behind the stamp, which is the no-RTC case.
- The race window is two atomic file writes. A lookup of one or two games would usually finish inside it.
- The outcome is a use-after-free, a double delete, or a dangling `mInstance` that makes rescans, indexing and menus refuse for the session.
- What would bring it down is a showing that small lookup-only passes are rare. The row does not make it.
- The fix belongs to the whole self-deleting worker pattern (F-E4-01, F-E2b-10), not one class.

**F-E4-02: disagree with the re-grade as argued.**
- Medium fits only if "Checking..." is too short to back out of.
- The packet's own bounds say otherwise: a 3 s start timeout (F-D3-02) and a 17.5 s give-up (F-D3c-11).
- Backing out after confirming is what players do. The promise is then broken silently and the toggle shows ON.
- "The row stays visible" is weak mitigation. F-E4a-05 says the parent's index rows go stale after the child page changes the switch.
- The impact is small. By the brief's rubric it is still a silent failure on a common path.
- Fix: write the setting at confirmation and revert on failure, outside the page's lifetime.

**F-E4b-02: agree at Medium; the fixes are not both real.**
- "Strip them" is likely not possible, since the credentials are what authorises the media request.
- "Keep verification" reverses D-NET-017 for the default scraper. On a device with an unset clock, F-E5b-07 applies. F-E4b-10 says a certificate failure on a media file is recorded as done. Together they give a scrape that reports completion with no media.
- State why D-NET-017 waived verification before choosing.

**F-E6-01: re-grade to Low as filed; the real item is elsewhere.**
- With no logged producer, this is the same class as F-E7-01, which you graded Low.
- The masker shape with a likely producer is F-E6a-01 with F-E5a-05: an unmatched quote before the secret, such as a Wi-Fi name containing an apostrophe.
- If the Wi-Fi connect command is one that `runSystemCommand` logs, a common network name puts the passphrase in the log. Verify that one.

### Graded Low or disagreed, and too low

- **F-D9-01 (Low):** "re-running the installer recovers" is contradicted by F-D9a-03 (a "committed" journal that fails re-validation refuses every later install). That is the state a power cut in this window leaves. The orchestrator did not re-read this row.
- **F-D8-10 (Low):** "root at a shell only" is circular for a support tool whose only use is at a shell and whose product is sent to a stranger. With F-D5b-01 the bundle carries a copy of every tracked save, and F-D8b-16 says there is no free-space floor. Medium.
- **F-D7-08 (Low):** "ES signals the whole session" covers runs ES started. F-D5c-07 and F-D6a-11 say a stopped unit does not stop the run, and `102-cloud-saves` is not ES's.
- **F-D8-01 (Low):** correct for the quoting bypass. The default-path variant is unread: F-D8a-07 (`es_settings.cfg` guarded by three hard-coded keys) with F-E4a-11 (three new stored credentials, not shown to be left out of backups). Read both before the summary's credential sentence stands.
- **Strengths, "0 credential-shaped lines":** F-D8c-06 says a ScreenScraper developer login is hard-coded in the recipe. F-E5a-27 says a test literal was split to get past the secret scan. Either the scan misses these or the seat is wrong. For an upstream-bound diff that needs an answer.

## 3. What I could not judge from the packet

- **The launch lifecycle and a drifted gate.** The packet states both readings. It decides F-D8-08 and N-1's true size.
- **F-D7-06 at runtime,** and why "a different path works".
- **F-D7-07.** What the backup does after a false "nothing to restore", and what upstream's default folder was.
- **F-D7-03.** Which producers put credential lines through `redact_credentials`, and whether the bundle includes `system.cfg`.
- **F-D7a-02.** How the card identity is formed and when it falls back to `dev:`.
- **F-D7-02.** Whether restore can write `cloud_sync.conf`.
- **F-D8-03 and F-D8a-02.** Which current writers of `system.cfg` write in place, and the boot order of `sort_settings` and `chksysconfig`.
- **F-D9-02 and F-D9a-01.** Whether a fresh image has `/storage/.local/share`, the RootFS size, and extraction time on the target.
- **F-D9b-02.** What the fixed attributes are, and whether the installer accepts today's archive.
- **F-E1c-02.** The helper's time at game exit on H700.
- **F-E2b-01.** How many games a typical lookup-only pass holds.
- **F-E4-02.** How long "Checking..." lasts.
- **Rows resting on an agent's citation alone.** F-D7-03, F-D7-07, F-D8-02, F-D8-04, F-D9-02, F-D9a-01, F-D9b-01, F-E1c-02 and F-E4-02 were not re-read by the orchestrator, according to the sections that list the spot-checks. For F-D7a-02 the listed re-read covers the register row only. I judged these on the agents' summaries.