# #1526 PL-006: a HARDCORE MODE change no longer refuses the next sign-in or toggle

**Can this be done on the VM?** Yes. The sign-in window, the HARDCORE MODE row and the offline-achievements toggle all run on a GENERIC_X64 guest, and its default route is removed, so nothing leaves the host. The changed modules were compiled on the guest by its own Python and bind-mounted over the image's `.pyc` files. That is a synthetic input: the open checkbox on #1526 stays open until a rebuilt image shows the same without the mount. Nothing ran on a handheld or in a person's cloud.

**The fix** is patch 040 on `feature/m7-audit-fixes-20261129` (`8c2a48184b`). An admission (`submit()`, `legacy_stop_absent()`) no longer compares the live flags with the ones the previous operation recorded. The output the interface parses is unchanged. `tools/patch-replay` applies all 37 patches, and the build's own unpack yields the tested modules byte for byte (`lifecycle_observe` `390145a53b995519`, `lifecycle_owner` `3f3028c03c8d8e01`).

## The N-1 replay (`replay/`), build 29, 13:38 to 13:48 UTC

This is the release audit's N-1 sequence, with three steps added after the reboot: H5, a HARDCORE change; S8, a sign-in; H6, a change made just before the toggle. Every sign-in was admitted, including S3 and S5 after a change and S8 after a change following the reboot. The enable after a sign-in and a change finished `enabled`. The control is the same replay on the image's modules, from 12:50 to 12:58 UTC the same day (`docs/audits/2026_11_29-milestone-m7-release-candidate/`, N-1): it refused S3 and S5. The HARDCORE MODE changes went through the interface's own row until one walk missed. From then on the runner used `set_setting`, as the verdict says.

## The lifecycle test (`lifecycle-test/`), build 29, 13:48 to 13:50 UTC

`tools/raofflineproxy-lifecycle-test` has a new PL-006 case. It changes HARDCORE MODE after the finished #1467 disable, submits an enable, and requires it to be admitted and to finish. A disable and the old value then put the guest back as the case found it.
- **Control** (the image's modules): that check fails with `submit rc 75`, and the other 22 pass.
- **Fixed** (the changed modules, after a reboot): 23 of 23 pass.

The test is committed on the fix branch (`3dd7196865`) and on next, as the round's copy with #1503's failure lines and this case (#1527).

Sign-in frames from the replay are not filed here, because a frame can show an account name. The verdicts rest on process and file state, recorded in `signin-*.txt`.
