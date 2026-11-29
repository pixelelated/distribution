# #1526 PL-008 and PL-009: the phone keyboard's typing arrives once, the PIN counts only PINs, and the pages speak French

**Can this be done on the VM?** The logic can, and was proven on the build host. `tools/cloud-input-test` runs `cloud_oauth`'s own HTTP handler on loopback and drives the phone page's real script under node; only the keyboard is faked. It drops a probe, drops a POST, loses a reply, races a late copy against its resend, reloads the page, refuses a stream, and checks the PIN gate and the French pages. A real phone on real Wi-Fi, the WebKit window and the uinput keyboard were not driven. The phone pages' frames in French are owed with the walks on the rebuilt image. Nothing ran on a handheld or in a person's cloud.

**The fix.** By an agent, on `feature/m7-pl008-phone-delivery`, to be merged:
- `598ebe888f`: typing goes in numbered batches, each applied once.
- `2b2ffea653`: only PIN-shaped attempts count; French on every phone page.

| Run (OS coordination, 2026-11-29; outputs written 14:50:06 and 14:50:41 UTC) | Result |
| --- | --- |
| The fix (`fix.txt`) | 45 tests, OK |
| The same tests over the round's `cloud_oauth` (`86ecf32061`, put in place for the run and restored; `control.txt`) | 14 failures: the six batch checks, the five delivery scenarios, the PIN gate's two, and the French pages |

The agent also ran mutation checks (each guard removed makes its test fail), and the full `tools/last-good-scripts-test` with its C4 and CF5 phone mocks updated to answer batches.

**Still open.**
- **D-NET-012:** the page stays plain HTTP on the LAN. It is the owner's decision, put to him with PL-070.
- **Not covered by this fix:** pointer moves, clicks and the wheel are still unnumbered, and named keys are not resent. If the caret moves between fields on one page, the phone's model goes stale.
