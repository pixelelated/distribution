# #1526 PL-029, PL-032, PL-033, PL-034 and PL-035: cloud saves Mediums

**Can this be done on the VM?** Yes. Each test runs the scripts whole under bwrap, with the image's busybox, bash and rclone 1.75.2. The harness is shims for `date`, `ip`, `ping` and a recording rclone, built at run time. The VM steps below are owed with the rebuilt image. Nothing ran on a handheld or in a person's cloud.

**The fixes.** By an agent, on `feature/m7-mediums-cloud-saves`, to be merged:

| Item | Commit | What changed |
| --- | --- | --- |
| PL-029 | `e56ceff0df` | deadlines, timers and logged durations come from `/proc/uptime`, not the wall clock (bash's `SECONDS` follows the wall clock too); stamps stay on the wall clock |
| PL-032 | `170f570d4a` | a matching upload marker skips the upload only when `rclone size` finds each archive in the cloud at the size sent |
| PL-033 | `bb837cd544` | both scripts read the conf with later duplicate assignments dropped, so the FIRST assignment is in force whether or not the cleanup runs, as every other reader already has it (D-CLOUD-149) |
| PL-034 | `a29c434cf9` | a saves `"/"` already in force loads and is kept; only a changed path is checked; choosing `"/"` anew is still refused |
| PL-035 | `ea268c8d5b` | with no default route, a run asks for a route to the connection's own host (from rclone.conf, through alias and crypt) before it answers "not online" |

Rerun by OS coordination on 2026-11-29 between 21:33 and 21:34 UTC (the output files' times). `OLD=1` takes the scripts from the base, `041f0fca2f`:

| Test | The fix (`pl0NN-fix.txt`) | The base (`pl0NN-base.txt`) |
| --- | --- | --- |
| PL-029: the wall clock steps 10 h forward, or back, during a run | 8 passed | 2 passed, 6 failed |
| PL-032: the cloud copy deleted, a relink, a short copy, a failed listing | 6 passed | 2 passed, 4 failed |
| PL-033: `SAVES_REMOTE` written twice, cleanup absent, failing or present | 7 passed | 3 passed, 4 failed |
| PL-034: load, project, setup-info, folder-context, select, controls | 13 passed | 4 passed, 6 failed |
| PL-035: a WebDAV NAS with no gateway, and three controls | 9 passed | 4 passed, 5 failed |

**PL-033 departs from the punch list's wording.** The acceptance says to keep the last assignment. D-CLOUD-149 settled the first, and every other reader takes the first. Keeping the last would reverse that row and change five readers, so the fix keeps the first, which the decided row already requires.

**PL-035 changes what a LAN-only player sees.** A device on a LAN with no gateway used to get SKIPPED - YOU'RE NOT ONLINE for its NAS. It now runs. A failure says "COULDN'T REACH YOUR CLOUD - CHECK YOUR SIGN-IN" or "YOUR CLOUD STOPPED ANSWERING"; both are already in `CloudText::whySentences`.

**The suite.** PL-029 changes how case h's deadline is read, so the suite's fixture moves with it: `SYNC_DEADLINE` is set from `/proc/uptime`. That edit lands with the merge. The agent's own full runs differed from the base only in those two checks.

**Owed on the rebuilt image** (the agent's steps):
- **PL-029:** a 10 h clock step during an automatic run.
- **PL-032:** the archive deleted from the QA backend, then a second settings backup.
- **PL-033:** a duplicate `SAVES_REMOTE` with a failing cleanup bind-mounted.
- **PL-034:** `SAVES_REMOTE="/"` with no profile store, and a frame of SET CLOUD FOLDER LOCATIONS showing CLOUD ROOT (/).
- **PL-035:** the guest's default route removed, keeping 10.0.2.0/24.

**Not covered, same shape.**
- `cloud_net_ready` still gates the startup sync on a default route, so a LAN-only NAS gets no startup sync.
- `cloud_saves_root`'s card wait and `cloud_oauth`'s deadlines still read the wall clock.
- An empty `SAVES_REMOTE` still maps to the default folder in the profile store.
