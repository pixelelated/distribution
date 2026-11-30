# #1526: build 30's lifecycle failure (#1467's retry answered busy)

Packet for the lifecycle failure in build 30's standard run (`e0ed92c019`, 2026-11-30 03:44 UTC), and for the fix in `aa898f1ec3` on `feature/m7-lifecycle-1467`.

**Can this be done on the VM?** Yes. Everything here ran on QA guest a, GENERIC_X64 build 30, against `tools/vm-qa --skip-up --only lifecycle`. Nothing ran on a handheld or in anyone's cloud.

## What failed, and why

`#1467: a later disable commits and restores hardcore once writes are possible` failed with the operation `busy` (`runs/build30-standard-0344.lifecycle.log`). The PL-006 enable after it was answered busy too.

The disable's owner takes the admission lease exclusively (`StopLease.acquire`), and the service holds it shared for its own work. At every start its ConnectivityMonitor runs a forced probe under the lease. That probe is up to three attempts a second apart, each with a 3 s bounded name lookup (`network.py`), and it repeats every 15 s. RESTORED waits for the restored service's readiness, and the monitor's first probe starts there. The retry was submitted 0.29 s after RESTORED and met that probe (`build30-failing-boot/operations.txt`: RESTORED's last event 65.035, the retry 65.324). The restored service wrote `online_state.json`, which that probe writes, at 23:16:56 guest time. The cleanup's disable at 65.98 found the lease free.

This is not patches 040-044. None of them touches the service's admitted work or the owner's lease, and #1503's run 17 on build 23 (`5bd8ad6dc0`) failed the same check the same way before any of them existed (`docs/qa-logs/2026-11-27-1503-lifecycle/`). The round passed by timing. With the probe held longer on purpose, the round's own test on the round's modules failed the same checks (below).

The 04:19 rerun's "a pending lifecycle owner holds this guest until a reboot" is a second defect, in the PL-006 case (`3dd7196865`). The case calls `set_setting` in the test's own shell. `wait_lock` arms its own EXIT trap there, so the test's `cleanup` never ran: no run with the case printed `RESTORED`, the PL-006 proof's fixed run included. The case's back disable also records the HARDCORE MODE the case chose, which PL-071 keeps ON. Setting the old value back afterwards makes that record differ from the flags. `ctl operation`, which the test's guard reads, then calls the finished disable pending, and the guard refused the guest. The product's own admission has ignored that difference since PL-006: on the stuck guest, `ctl enable` then `ctl disable` were both admitted and finished (04:26 UTC).

## Runs

| Run | Tree | Condition | Result |
| --- | --- | --- | --- |
| `b30-run1..3` | build 30 (`e0ed92c019`) | reboot before each | PASS x3: the race did not recur. No `RESTORED` line; `b30-run1.after.txt` is the guest it left |
| `ctl-b30-slowdns-oldtest` | build 30 | resolver that never answers | FAIL: PL-013's lock release, F-RA-18 answered 75 |
| `ctl-round-slowdns-roundtest` | round (`ab3dc40407`), round's 5 modules and 2 scripts bound over the image's | same | FAIL the same checks |
| `fix-slowdns-1`, `-2` | fix, earlier drafts | same | drafts: a toggle before the boot-started service was ready; then the start limit (both fixed) |
| `fix-slowdns-3b`, `-4-bootenabled` | fix | same, service off / on at boot | PASS, 12-16 busy answers waited out per toggle |
| `final-slowdns` | fix, comments differ from commit | same | PASS 24 |
| `ctl-foreign-holder-3` | fix | a foreign shared holder for the whole run | FAIL `enable starts the installed unit (rc 75)` after 37 busy answers naming it; guest restored |
| `ctl-foreign-holder`, `-2` | fix | void: the holder expired before the run; the fixture's lock was mode 0644 | not evidence |
| `ctl-trap-guard` | fix with one `set_setting` unwrapped (`fixtures/constructed-trap-test.diff`) | reboot | FAIL `the cleanup is still the EXIT trap`; guest restored |
| `commit-run1..3` | the commit's bytes, sha256 `9f32ff7f` | reboot before each | PASS 24 and `RESTORED` each |
| `commit-run4-noreboot` | the commit's bytes | straight after run 3 | CANNOT RUN: the unit started 4 times in five minutes; guest untouched |

The slow resolver is `/storage/.config/resolv.conf` holding `nameserver 10.0.2.200`, which nothing answers (`generic-x64-vm-testing.md` § Lagging the guest's resolver). The service's probe then held the lease 13 s, read from `/proc/locks`. The override was removed afterwards. The round's modules were built from the pinned tarball and `ab3dc40407`'s 36 patches. The same procedure with `7be4c16e28`'s 41 patches reproduces build 30's five changed modules byte for byte. They were compiled by the guest's Python and bound privately over the image's `.pyc` (`fixtures/swap.sh`), then unbound, with the image's hashes read back.

## Seen along the way, not fixed here

- **A toggle during the service's startup is refused.** The service binds its port and then runs its startup probe. Only then does it publish `service.json` ready. An owner that reads readiness before then ends REFUSED; on a fresh `/run` the failure is `FileNotFoundError`. A player who turns OFFLINE ACHIEVEMENTS off seconds after booting with it on sees "THE CHANGE COULDN'T START. TRY AGAIN."; with a resolver that does not answer, the window is 13 s or more. `fixtures/initial-probe.py` shows the same reads succeed once the service is ready.
- **A busy toggle names the wrong reason.** The interface says "GAMES ARE STILL GETTING READY FOR OFFLINE PLAY. TRY AGAIN WHEN THAT FINISHES." (`GuiRetroAchievementsSettings.cpp`, ES `4222e085fe`). When the holder is the service's connectivity probe, no games are getting ready. The probe runs at every start and every 15 s, holding 11 s or more of each 26 s when the resolver does not answer.
- **A stop during the startup probe exits 1.** With a resolver that does not answer, a stop during that probe took 14 s and exited 1 ("proxy worker did not finish; storage remains open"), leaving the unit failed. Boot's reconcile met this once.
- **Every run is at the start limit.** The unit allows five starts in five minutes (#308 F-RA-20), and a lifecycle run uses four. A guest booted with the service on uses all five.
