# Retrospective -- the audit of the fixes to #1526

What the 198 findings, read together, say about the fix round, beyond any one item. Each pattern names its instances by finding id and the fix round's commit that closes it.

## 3.1 Four shapes that recur

### A removal that comes before what it guards is safe

The same defect four times, in four subsystems: a step that ends the old state ran before the new state was proven or flushed.

| Where | Before | Fix |
| --- | --- | --- |
| `wifictl` (PL-053; C-DIST4-02 = G-DIST1-06) | deleted the saved profile, then renamed the new one; a failed rename left the only working profile under a temporary name for the next sweep to delete | rename first, by UUID, then delete (`90aee23f37`) |
| `dolphin-save-paths` (PL-004; G-DIST1-04) | a resumed adoption removed the original before the canonical card was flushed | `durable()` before the unlink (`50f5675542`) |
| `backuptool` (PL-049; C-DIST6-08 and the grader's outside finding) | the restore mark went before the tree was synced, and a failure after the mark's rename left it over an untouched tree | sync first; a mark this run made goes with the failure (`a851deda02`) |
| `cloud_saves_root accept` (PL-016; C-DIST3-17) | marker and record by rename with no sync between | sync between (`268891b419`) |

D-CLOUD-078 already says the old state is replaced only after a positive check. These four show that a check of the bytes is not the whole check: the flush that makes them survive a power cut is part of it. This is the third or more instance of one shape, so § 3.6 recommends it as a rule line.

### "Cannot tell" read as a definite answer

| Where | What was read | Fix |
| --- | --- | --- |
| `cloud_saves_root first-run` (C-DIST2-05) | a fault read as "not a first run", so a sync could mirror | exit 2, and the runs copy on it (`d3a92fdcf5`) |
| `has_route_to_remote` (PL-035; C-DIST2-03) | a host name read as "a route of its own" | answer 2, used only to go on (`af53340e4d`) |
| `bucket_dir_listed` (PL-015; C-DIST3-06) | a refused bucket list read as "cannot tell" when the folder itself could be asked | ask the folder (`3b247925d4`) |
| `game_retirement clear` (#1535) | a moment's lock contention read as an unresolved ticket | wait briefly, then read (`a89da1aad3`) |

`engineering-practices.md` § Guards must fail closed already covers this. These are the rule known and not applied under the round's pace, so the remedy is the tests that now exercise each "cannot tell", not new prose.

### A fix at the named site, its siblings left

- PL-029 moved `cloud_backup`'s stall timer to `/proc/uptime`. `e56ceff0df` left `raofflineproxy-ctl`'s top-up budget "for their batch" (C-DIST2-01, agent A), and `cloud_content_transfer`'s guard was never named (C-DIST2-02, `114018c370`).
- PL-053's sweep covered the network being joined, not the others (C-DIST4-10, `078e701666`).
- PL-016's copy guarded one direction (C-DIST3-01, `c628a84eef`).
- PL-035's route check and PL-015's bucket check each live in two scripts, `cloud_backup` and `cloud_restore`. Each fix was carried to both, and the new cases lift both copies.

### Proofs that could not fail

- **PL-016's script half had no suite case.** Its proof was a VM session (C-DIST2-05 and C-DIST3-01 went unseen). Fixed: suite section `ao`.
- **PL-029's only case passed on the round.** The failing proof was a session script (C-DIST6-15). Fixed: section `as`, which fails on `ab3dc40407`.
- **PL-007, PL-011, PL-012 and PL-066 were proven by syntax checks only** (C-ES1-01, the only High gap). PL-011 now has a host test, `tests/launch-play-through.py`, which fails on `c2b04fb0e`. The four walks run on the final image (`docs/qa-logs/2026-11-30-1526-image-proofs/PLAN.md`).
- **PL-004's acceptance names `tools/vm-upgrade-rehearsal`.** That tool cannot launch Dolphin on an image that ships none (C-DIST7-03); the acceptance is amended to the host harness.

## 3.2 Cross-system interactions

- **The quit hotkey and the services around a game.** `input_sense`'s kill set took the retirement that runs after the game (C-DIST4-01, agent C). Gamepad calibration's registration made the hotkey `killall python3`, the offline-achievements proxy included (#1538, agent A). The same hotkey's 5-second `kill -9` used PIDs captured at the press (C-DIST4-03, G-DIST1-07, agent C).
- **EmulationStation and the retirement helper.** ES's two `clear` calls at one exit raced each other (#1535, `a89da1aad3`).
- **The suite's own fixtures and the code they model.** Build 30's two apparent regressions (P-1, P-2) were the tests' own (`00-running-log.md`). So were the seven failures of the fix round's first suite run: a stand-in NetworkManager's argument parsing, a stand-in with no UUIDs, and a fixture declaring one system beside a cloud holding another (`ee4ba88e3b`, friction 2026-11-30).

## 3.3 The record

- **A commit message claims more than its code does.** `e7545eaeed` says `--set-systems` refuses an unknown system; it does not (G-DIST1-05).
- **A Phase 7 row reads "fixed" while its commit says part was left** (PL-029, C-DIST2-01).
- **Acceptance text contradicts a decided row or a deliberate change.** PL-033 against D-CLOUD-149; PL-010 asks for a join upstream never does (G-ES1-01); PL-005 asks for an empty diff it cannot have; PL-004 names a tool that cannot run Dolphin; PL-006's first clause is not what patch 040 implements; PL-014 and PL-059 match neither acceptance as delivered.
- **A comment repeats a seat's false premise** (`cloud_setup:405-406`, PL-047; corrected in `98f9df40fe`).

Each goes into the punch list as a record item: the acceptance amended, or a row written.

## 3.4 Two deliberate holds that did not end

The round chose refusal as the safe side twice where the refusal never ends:
- an ownerless Steam download record, which refused Install Steam on every run, restarts included;
- an identical Dolphin card in two places, which refused every launch until the player found a file manager.

Both are reversed by register rows (D-SYS-017, D-SYS-016). A hold is safe only when something the player can do ends it.

## 3.5 What survived reading, in numbers

Of 198 findings: 75 confirmed (the 4 Highs and 71 graded), 72 partly, 33 duplicates and 18 refuted. Distinct defects that stand, by item (`04-analysis.md`'s scorecard counts the record items too, so its totals are larger):
- **4 items hold a High.** Three are the proof gap C-ES1-01 (PL-007, PL-011, PL-012, with PL-066 in part); the fourth is G-DIST1-01's MATCH (PL-003), the only code defect graded High.
- **15 items hold a Medium.**
- **43 items hold only Lows.**

## 3.6 Instruction-file recommendations

- **Add to `engineering-practices.md` § Fail gracefully (D-CLOUD-078's line):** "the positive check before the old state goes includes the flush: a removal or rename that ends the old state comes after the sync of what replaces it". Four instances in § 3.1, with the earlier blindspots of the same shape.
- **No new rule for "cannot tell".** The rule exists and was bypassed under load. The guard is the cases that now exercise each third answer.
- **Add a test-writing trap to `engineering-practices.md`:** `"${*##pattern}"` strips each argument before joining them; take the last word of `all="$*"`. One instance so far, but it silently made a correct fix look broken. A work-log line now; promote on the second instance.
