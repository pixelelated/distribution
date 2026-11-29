# Retrospective — the M7 release candidate, everything of ours going upstream, across the epics

**Auditor:** Code Auditor skill, milestone tier (orchestrator: Claude Opus 5.5; the seats: GPT-6 Astra and Fable 5.2, D-QA-048)
**Date:** 2026-11-29
**Subject:** the distribution's upstream-bound diff (`0f4806b59b..ab3dc40407`) and the EmulationStation fork's (`1e0e53678..3582ac97ce`), read as 16 packets
**Spec:** the rule files embedded in each packet and `docs/decision-register.md`; scope in `01-research-notes.md` § 1.1

---

## Running Notes

What follows is only what survived the orchestrator's reading in `02-forward-audit.md` § Verification, grouped across the epics. An id in this file names a verified item; its grade and evidence are in 02. The seats' Medium and Low items are not used here except where a verified item points at them.

### 3.1 Architectural coherence

- **One safety idea, several copies, drifting apart.** The same guard is written separately in several scripts, and the copies disagree:
  - The config validator `conf_valid` is byte-identical in `cloud_backup`, `cloud_restore` and `cloud_sync_helper`. All three accept a value that runs through bash arithmetic (F-D5-03, F-D7-02), and all three source the refused file when restoring the good copy fails (F-D5-04, F-D7-04). One fix, three places.
  - The "did the listing succeed" test is strict in `list_content_dirs` and loose in the match's per-system listing (F-D6-02) and in `cloud_root_populated` (F-D6a-02).
  - The reserved-name list (savefiles, savestates, screenshots, backup, bios) exists only in the two local enumerators. Names from the cloud, from arguments and from the stored selection are never checked (F-D6-01, F-D6a-01).
  - The restore copy excludes the setup's `README.txt` and the match's sync path does not (batch D lead). This is #308 F-CS-30's drift a second time.
  - `cloud_backup` resolves its helpers with `readlink -f` at two sites and with bare `BASH_SOURCE` at three (F-D5-08).
- **Success reported over a no-op, again.** `engineering-practices.md` § Success reported over a no-op (P-04, September) names this shape, and it recurs in new code:
  - a capture whose journal writes failed reports success (F-D5-07);
  - a settings folder holding only rotated archives reads COMPLETED (F-D5-09);
  - `--set-systems` prints OK over an unchecked write (F-D6-07);
  - a failed BIOS listing reads as "no BIOS" (F-D6-09);
  - the proxy refresh counts a game done when its unlocks were never fetched (F-D4d-01);
  - the bootloader install reports "completed" with a payload missing (F-D1-02).
- **The offline-achievements gate admits two clients by its terminal test, and has no way back.** `submit()` serves the toggle and every cloud sign-in (`BrowserLease`, whether or not offline achievements were ever on). Its terminal test compares the live flags with those recorded when the last operation finished, so a later write to one of them leaves that operation unfinished for good:
  - **a HARDCORE MODE change after a sign-in** refuses every later sign-in until reboot (N-1, proved on the VM: S3 and S5 refused, S4 admitted with the value set back);
  - the same after a toggle, for the toggle (F-D3c-01, by reading; the VM's toggle-off right after an enable ended "busy", so it did not exercise it);
  - an owner that never starts (F-D3-02, on the final patch stack).

  Game launches are **not** behind the terminal test: `runemu.sh` checks the admission lock and `transition.json` only, and the VM admitted every launch after a drift (G-01 refuted). A launch refused during a live transition, which includes a sign-in window open with offline achievements on, still leaves a ticket that refuses every later launch (F-D8-08). And one sign-in after a reboot was refused in the N-1 run with no operation on record (N-5). Neither a six-step diagnosis nor an exact replay reproduced it, so it is a watch item (§ 3.8).
- **Self-deleting workers reached through a raw instance pointer.** `ThreadedHasher` (F-E2b-01) and `ThreadedScraper` (F-E4-01) delete themselves at the end of `run()` while a static pointer still names them. The pattern is upstream's. The fork's code made it reachable: a `saveFile()` before the pointer is installed, and a CANCEL that calls `stop()` through it.
- **Taking upstream back by hand loses pieces.** Two merges or take-backs dropped something upstream had: the exit hotkey's force-quit (merge `f207c4ccd3` kept the fork's `input_sense` over upstream's `0bf9356953`, G-12) and DuckStation's RK3566 link (`c2a5f85c93` deleted the fork's directory without restoring upstream's link, F-D2b-02). Neither failed a build here: the one is a runtime path, the other a device we do not build.
- **A contract changed without its callers.** `cloud_setup --seed-folders` gained its three-argument contract in `0282367b4a`; two ES callers pass three, `CloudOffer.cpp` still passes one, and the CREATE IT offer has never worked since (N-3, proved on the VM). The same shape outside the product: the rehearsal tool changed on the round and on `next` separately, and each copy failed on the other's fix (#1524); the shell's `redact_credentials` and ES's `maskSecrets` share a defect neither copy's tests cover (F-D7-03, F-E6a-01).
- **The launch gate carries an answer in a static.** `sPlayThroughSend` is set before the branches that may not launch and is cleared only by the one that does. Two paths leak it into the next launch (F-E1c-01: the refusal after "DIDN'T STOP IN TIME", and the relaunch's second `checkLaunchOptions`).

### 3.2 Project conformance

| Rule | Held | Broken (verified) |
| --- | --- | --- |
| `engineering-practices.md` § Guards must fail closed | `list_content_dirs` refuses a failed listing that returned output; the saves-root guard refuses a changed card | F-D1-01, F-D6-02, F-D6a-02, F-D6-09 |
| `engineering-practices.md` § Success reported over a no-op | `cloud_capture`'s retire path refuses what it cannot record | F-D5-07, F-D5-09, F-D6-07, F-D4d-01, F-D1-02 |
| `es-player-text.md` § Outcome vocabulary | every card ends in one of the three words | F-D6a-03 (YOUR CLOUD WOULDN'T TAKE THE FILES for a miscounted plan), F-D4-02 (IT'LL TRY AGAIN NEXT TIME YOU'RE CONNECTED, untrue until a game is played) |
| `upgrade-and-install.md` § Every change lands on devices that already have state | `post-update` removes only the Tools symlinks we installed | F-D2b-01 (Dolphin refuses the raw memory card upstream's launcher left) |
| `least-surprise.md` | the startup-game notice (#1518) | F-E4-02 (BACK loses a consequence the confirmation promised), F-D6-03 (match removes scraped artwork), F-D7a-02 (a refusal with no on-device way out) |
| `fork-workflow.md` (upstream fit) | the pre-push guard; the wordlist (0 hits in the packets) | F-D2b-02 (#1462's take-back left no RK3566 link), F-E4b-01 and F-E5b-01 (our name and wordmark under `#if defined(ROCKNIX)`), F-D8-07 (the ES custody route), P-01 (doctest's licence file) |
| `es-ui-style-guide.md` § Keep the flow and its visual evidence together | the startup-game frames (#1518) | F-D3-01: no walk covers the sign-in window's on-screen keyboard, and the crash shipped in every build since 2026-08-31 |
| `handheld-evidence.md`, `rclone-cloud-sync.md` (the rules themselves) | -- | `handheld-evidence.md:63-67` promises a hung-task reboot that SM8550 and RK3326 never perform (no `CONFIG_DETECT_HUNG_TASK`); `rclone-cloud-sync.md:130-131` still describes the retired Tools symlinks |
| `engineering-practices.md` § A suite is not wired in until it has been seen to FAIL | the rehearsal tool's checks (each copy did fail, on a real difference) | F-E5-05 (a hand-copied protocol table), F-E7-04 (a cache double that ignores the flag), F-E7-05 (a launch never asserted), F-E7-06 (captures copied before the call) |

### 3.3 Spec fidelity

The spec here is the decision register. Where a row and the code disagree after this reading:

- **D-CLOUD-110 (the seal stage shrinks to one cache):** not implemented. `cloud_capture` keeps a sealed copy of every claimed save, on devices with cloud sync off as well (F-D5b-01).
- **D-NET-012 (does the phone page stay on plain HTTP?):** still an open question. The release would ship the trade-off undecided (F-D6c-02, F-D6d-01). September's audit (F-RS-01) asked for the row.
- **D-CLOUD-175 (users populate their cloud folders themselves):** the code still assumes a library laid out the way the retired migration made it. A copied-up `roms` folder brings reserved names (F-D6-01). A freshly created folder's `BIOS/README.txt` passes the "cloud holds something" test, so a match against it plans removals (F-D6a-02).
- **D-CLOUD-054 (a changed saves card refuses until `cloud_setup --accept-saves-root`):** held as decided. But the way out is a shell command on a console-first device (F-D7a-02). The decision predates the rule that the interface owns every flow.
- **D-SYS-003 (a hung task panics and reboots):** held. D-SYS-002 turned `RebootWatchdogSec` off for the slow-card risk, and D-SYS-003 never weighed that risk (F-D8c-03). On RK3399, RK3566 and RK3576 the panic leaves no pstore trace (`CONFIG_PSTORE_RAM` unset), which defeats the file's stated purpose.
- **D-NET-017 (peer verification waived for media downloads only):** held as written. But ScreenScraper's media URLs carry the developer and user credentials (F-E4b-02).
- **D-WORKFLOW-243 (no retry for launch retirement):** held. The cost (F-E1c-02) depends on how often the helper overruns three seconds on a normal exit, which is unmeasured.
- **D-WORKFLOW-144, D-WORKFLOW-145 (the name and the wordmark):** held in our image. They are an upstream-fit note only (F-E4b-01, F-E5b-01).
- **D-CLOUD-078 (3) (one replaced-saves record at rest):** held, and at odds with `rclone-cloud-sync.md`'s "never auto-delete the conflict loser" while D-CLOUD-103's wizard is not in the candidate: a save replaced in a two-device hand-off is kept one cycle (F-D5a-06, F-D7a-09).
- **D-RA-002 (offline ON forces HARDCORE off):** held; it does not cover HARDCORE turned on afterwards, which the interface allows and the disable then undoes (N-4).
- **D-NET-017 (media downloads skip peer verification):** held; if ScreenScraper's media URLs carry the player's credentials, as its API documents, the decision exposes them on a hostile network (F-E4b-02, conditional).
- **D-UI-051 (every fork string in English and French):** broken by the phone keyboard's PIN and done pages (F-D6c-18) and RESET BATTERY FUEL GAUGE (batch M).

### 3.4 Platform architecture conformance

- **The build set covers three targets, and the diff reaches all of upstream's.** F-D2b-02 breaks every RK3566 build: `duckstation-sa`'s `cp -a ${PKG_DIR}/config/RK3566/*` has nothing to copy. Nothing caught it because no RK3566 image is built here. The upstream PR series inherits that blind spot for every device we only read.
- **A fetched dependency pinned against a moving source.** The Steam client extractor demands one exact archive while the download follows Valve's publicbeta manifest (F-D9b-02). October's audit recorded the shape (G-03) and deferred it to #563. It is High here because the failure is certain once Valve's list changes, and it lands on every fresh install.
- **The hang policy is image-wide, and the kernels it depends on are not.** The hung-task detector is built on H700, RK3399, RK3566, RK3576 and the PCs, not on SM8550 or RK3326 (F-D8c-03).

### 3.5 Cross-system interaction audit

#### Interaction: the offline-achievements toggle × the cloud sign-in window × hardcore mode

The browser pause goes through the toggle's `submit()`. After a sign-in, a HARDCORE MODE change leaves the recorded values behind the live ones, and the next sign-in is refused until the value goes back or the device restarts (N-1, **proved on the VM**: S3 and S5 refused, S4 admitted). Launches are unaffected (the VM admitted all four). The toggle's own case (F-D3c-01) is the same test by reading. One sign-in after a reboot was refused in that run with nothing on record and did not reproduce (N-5, a watch item, § 3.8).

#### Interaction: the launch lifecycle × the offline toggle's transition

`runemu.sh` authorizes the ticket before the lifecycle lock. A launch during a toggle transition is refused with a ticket that nothing clears. THE GAME MAY STILL BE RUNNING. RESTART THE DEVICE... then shows until reboot (F-D8-08, F-D8b-01).

#### Interaction: the launch gate × the end-of-game sync

A launch that played through a send carries that permission into the next launch (F-E1c-01, now High): answering NO to a BIOS or format warning is enough, and the next launch then skips the end-of-game gate while any sync runs, including the startup restore that replaces saves. A sync started inside the deferred launch's window is not rechecked (F-E1-01, narrowed).

#### Interaction: content match × the scraper's media

Match calls only `--match`, so it is ROM-only. It protects images, videos, manuals, magazines, media and gamelist.xml. It removes the scraped folders the list misses (screenshots, fanart, boxart, wheel, mix, maps) whenever the cloud lacks them (F-D6-03). Nothing in the image writes those six, so only an external scraper's layout is exposed (Medium after 4.6). The wider defect is MATCH's selection: SELECT ALL stores themes, bezels and music, and MATCH removes them (G-03, High).

#### Interaction: content match × the setup's seeded folders

A fresh `/pixelelated` folder from CREATE FOLDERS holds `BIOS/README.txt`, which passes rule 3. A match against it with systems selected plans removal of every selected system. The confirmation, which lists each system and size, is the last guard (F-D6a-02). Separately, the plan's count reads `1` for 1,000 files or more (F-D6a-03).

#### Interaction: settings backup × the cloud

Only `ARCHIVED_*` is quarantined. An upstream `ROCKNIX_BACKUP.zip` (unsanitized) beside a dated archive uploads to the owner's cloud (F-D8-06, narrowed).

#### Interaction: the Wi-Fi settings × saved profiles

ENABLE WI-FI and the restore relink go through `wifictl connect`, which deletes the saved profile before the attempt (F-D8c-02). The keyed half is inherited from upstream. N-2 (an open network's join keeps the previous key, and the next toggle deletes the open profile) is one VM run from settled.

#### Interaction: the daily hash lookup × the settings save

The lookup-only pass saves the settings before installing its instance pointer. A pass of one or two games can finish in between (F-E2b-01).

### 3.6 What's missing?

- **A walk over the sign-in window's on-screen keyboard.** The crash lived three months without one (F-D3-01, #1522).
- **CREATE FOLDERS on S3/MinIO at the default path** had never run (F-D7-06). Run at 4.6, it works in all three shapes; the rule file's MinIO statement it rested on is stale.
- **A match over 1,000 files or more** (F-D6a-03) had never run. At 4.6 the image's rclone planned 1 for 1,234; `--max-delete` exits at the cap.
- **A simulated Wi-Fi radio on the VM.** The GENERIC_X64 kernel has no `mac80211_hwsim`, so N-2 and the Wi-Fi profile findings are read, not run.
- **Tests that cannot fail on the defect they guard** (F-E5-05, F-E7-04, F-E7-05, F-E7-06): each passes against the bug it names.
- **An upgrade-rehearsal seed for a raw Dolphin memory card** (F-D2b-01). `upgrade-and-install.md` asks for the migrated piece to be seeded.
- **An RK3566 build, or any check of upstream's devices beyond our three** (F-D2b-02).
- **The register row D-NET-012 asks for** (F-D6c-02).
- **doctest's `LICENSE.txt`** beside the vendored header (P-01).

### 3.6.5 Audit-prescription verification

- **#596 (October):** all six fixes are present in the round by content. PL-001 and PL-002 (`9aaaaa0f64`) and PL-003 (`6616cc36cb`) are ancestors. PL-004 and PL-006 (`d9054efc46`) are not ancestors, but their lines are in the round (`cheevos_dolphin.sh` identical; `Install Steam.sh` runs `/usr/bin/python3 -I -S -B`). PL-005's ES fix (`16dbac5211`) is an ancestor of `3582ac97ce`. Its deferred G-03 (the Steam archive pin) is now F-D9b-02, High, and is still open in #563. G-23/24 (slow links) are behind F-D9a-01.
- **#307 (September):** PL-001's rule, that a failed listing is a failure, holds in `list_content_dirs`. It does not hold in the match's per-system listing (F-D6-02) or in `cloud_root_populated` (F-D6a-02). #308's F-CS-30 README drift recurs in the match path. F-RS-01's requested register row for the phone page's plain HTTP was never written (D-NET-012 open).

### 3.7 Retrospective checkpoint

#### Architectural Assessment

Coherent at the level of contracts: three outcome words, one lock, one stage. Incoherent at the level of copies: each guard was written more than once, and the copies drift. Most verified defects are a copy that missed a fix its sibling got.

#### Cornerstone Alignment

The fail-closed and no-op-success rules are the ones broken most. Each has a September rule, which the new code did not follow.

#### Cross-System Interactions

The offline-achievements gate is the hot spot: the toggle and every cloud sign-in share one terminal test that a later HARDCORE change defeats, with no recovery short of setting the value back or a reboot. Launches stand apart (VM).

#### Spec Drift

One decision not implemented (D-CLOUD-110). One release trade-off undecided (D-NET-012). D-CLOUD-175's manual population is not reflected in the content scripts' assumptions. The rule files describe four things the code does not do (`rclone-cloud-sync.md:130-131,256,770-772`; `handheld-evidence.md:63-67`).

#### Missing Artifacts

The keyboard walk, the Dolphin upgrade seed, an RK3566 build check, a simulated Wi-Fi radio, D-NET-012's row and doctest's licence. The MinIO and large-library runs were made at 4.6.

### 3.8 What the second opinion changed (Phase 4.6)

The refutation pass (`04-analysis.md` § Second opinion) moved the picture in three ways:

- **Up.** Twelve items rose to High on the seats' arguments, each settled against the source or on the VM. Among them: the phone keyboard's delivery, the hasher race, the launch gate's leaked permission, the offline page's lost promise, the exit hotkey's lost force-quit, the upstream archive's upload, the bucket saves folder, the saves-root refusal and the first Steam install. One new High came from the orchestrator's own reading: the CREATE IT offer (N-3, proved on the VM). N-5, a sign-in refused once after a reboot, did not reproduce in seven further tries and is kept as a watch item.
- **Down or out.** F-D6-03 to Medium (nothing in the image writes those folders); F-D7-06 refuted on the VM in all three S3 shapes; G-01 (launches wedged by drift) refuted on the VM; G-05 (the crash leaves the gate stuck) refuted on the VM.
- **Wider.** The method finding G-14 was right: choosing by seat severity read GPT's rows about nine times as often as Fable's. Reading every Medium row in Data loss and Security and every pair both seats filed added two save-retention gaps (F-D5a-06, F-D7a-09), the avahi advertisement (F-D2d-02) and the Mediums batch M kept (26 pairs and 3 wall-clock rows, a few already on the list), and raised nothing above Medium on its own.

The cross-epic shape is unchanged and sharper: copies drift (now including a caller left behind by a contract change, and a test tool split across two branches); success is reported over a no-op; and one admission test is defeated by a player's ordinary setting change.

