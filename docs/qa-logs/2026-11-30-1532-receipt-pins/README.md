# #1532: device-build checks the ES recipe's receipt pins before a launch

**Can this be done on the VM?** It needs no guest. This is a build-host tool, proven on the build host against the commits it judges.

**The defect.** Build 30's first launch (run `20261130T002310Z-0b52cbb0`) stopped four seconds in. Route 18's recipe (`ab9b0ec123`) pinned route 17's receipts. `configure_package` refused, and `genbuildplan.py` dropped EmulationStation as "not valid". `pkgcheck` and the dry run had both passed, because step 3 compared only the tar's sha256.

**The change.** `tools/device-build`:
- `receipt_pins()` reads `configure_package`'s `receipt_name` / `expected_receipt_sha256` pairs.
- `check_receipt_pins()` reads each receipt from the commit being built, and refuses a missing one, a pin that differs from its bytes, or a recipe with no pins.
- Step 3 calls it on the custody route, after the tar's check. A recipe that clones EmulationStation from git never reaches it.

**The proof** (`proof.txt`). The module was loaded without running `main`, because the dry run refuses while build 30 is running (step 0):

| Commit | Result |
| --- | --- |
| `ab9b0ec123`, route 18 with route 17's pins | REFUSED: `SOURCE-ACTIVATION.json ... is f6388888374d2ce0..., the recipe pins 410db048f77138a5...` |
| `e0ed92c019`, the fix | PASS, 5 pins |
| `ab3dc40407`, route 17 | PASS, 5 pins |
| `bcc866f1f3`, a git-pinned ES | the git route; the check is not reached |
| a recipe with no pins | REFUSED |

**Owed:** the issue's dry-run checkboxes, run once no build is in flight. The next device dry run (H700 at `e0ed92c019`) exercises the passing case.
