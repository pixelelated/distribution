# #1526 PL-037: no copy of a claimed save on the card

**Can this be done on the VM?** Yes, and it was done on the build host. `tools/last-good-scripts-test` A58 runs `cloud_capture` whole in its bwrap sandbox, with jq and the stage's own collection. Two inert shims stand in for two hard-to-make conditions, each live only while its `/ctl` marker exists:
- `sha256sum` grows the save under every read, a writer that never stops;
- `df` reports a card nearly full.

Both are synthetic inputs. The card's real space on a rebuilt image is the last proof. Nothing ran on a handheld or in a person's cloud.

**The fix.** `8af9bd4a9d` on `feature/m7-audit-fixes-20261129`.
- The seal's copy into `stage/` is off: `CLOUD_CAPTURE_SEAL_COPY` defaults to 0. A save is hashed where it lies (`stable_hash`), and recorded only when its size and time held still across the read, retried three times as the seal was.
- The stage's collection takes the copies earlier builds left, claimed or not, past the ten-minute grace.
- When a reader of the stage ships (#22's push, D-CLOUD-110), `CLOUD_CAPTURE_SEAL_COPY=1` brings the copy back with a free-space floor: a copy that would leave under 64 MiB free is not made, and the save is hashed where it lies and recorded all the same.

**Nothing reads the stage today.** The coordinator's grep, before the fix was committed:
- No distribution script outside `cloud_capture` names `cloud_capture/stage` or `STAGE_REF`. The one other `stage` hit is the Steam installer's own `stage()` method.
- EmulationStation's only mention is a comment in `SaveStateBookkeeper.cpp`, which records the same grep: no transfer script reads `/stage`.

| | The control (`BASE_REF=8c0d480e5d --old`) | The fix |
| --- | --- | --- |
| An exit capture | the stage holds a copy of the save | the live file's sha256 recorded, no copy |
| An earlier build's copy, older than ten minutes, while the save's entry still claims it | **kept** | collected |
| A save that changes under every read in place (the shim fires only when `sha256sum` reads a save under `/storage/roms`) | recorded (`the entry now 238a5ba51e0d`): the old code hashed its copy, so the shim never fired | not recorded; the log says it changed while it was being hashed |
| The copy on, a card under the floor | a copy made | no copy; the save recorded |
| A58's collection (G2-A-06) | the claimed version copied | an unclaimed old seal goes, a fresh one stays, nothing copied |
| The whole suite | 1319 PASS, 9 FAIL, rc 1 at 23:27:10 UTC | 1328 PASS, 0 FAIL, rc 0 at 23:17:39 UTC |

Batch 5 ran both. The control's other four failures are PL-036, PL-042 and PL-053 (`../2026-11-29-1526-pl036-042-053/`).

**The torn read, without the copy.** The old seal guarded a torn read through its copy: it compared the save's size and time around the copy, then hashed the copy. The new code keeps that guard for the read in place, comparing size and time around the hash. The torn-read case proves the new guard only. The control's failure there shows that the old code never hashed the live file, so the shim never fired. It does not show a gap in the old guard, which a real writer during the copy would have tripped.

**One case was rewritten** (friction-log 23:08 UTC). In batch 4, the case for an earlier build's copy passed on the old code. That case changed Game.srm before the capture that collects, so the claim had moved off the copy and the old code collected it too. The case now changes another game's save, then checks that Game.srm's entry still claims the copy when it is collected. Batch 5 is the rerun.

**The floor case read a save as unchanged on the merged head** (friction-log 23:37 UTC). After the rewrite, the entry stays at "save number four" (41 bytes), and the floor case wrote "save number seven" at 41 bytes too. Two saves of one size written in one second are read as unchanged, so nothing was recorded. Batch 5 passed by timing. Batch 6 failed the case on the merged head and on its control alike, because both carry this code. `88572c9f51` gives the floor case a 56-byte save; the section's Game.srm saves are now 9, 16, 26, 41, 29 and 56 bytes. Batch 7 is the rerun.

**Already written.** Every copy the old code made, under `/storage/.cache/cloud_sync/stage/`. They are read by nothing, and the new collection takes them once they are past ten minutes old. A device keeps them until its first capture after the update, then sheds them. Manifest entries keep their shape, and a recorded sha256 means the same bytes as before.

**Behaviour to know.**
- The stage's collection stops sparing a claimed copy, so a reader added later must turn the copy back on in the same change.
- With the copy on, the floor reads `df -Pk` on the stage's filesystem; a figure that cannot be read counts as under the floor.

**Owed on the rebuilt image.** A game's exit on the VM with `stage/` read before and after: no new copies, and an old one gone after the first capture.
