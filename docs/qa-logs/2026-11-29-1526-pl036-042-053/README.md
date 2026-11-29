# #1526 PL-036, PL-042 and PL-053: replaced saves kept, the content guard's trace bounded, a failed Wi-Fi connect keeps the network

**Can this be done on the VM?**
- **PL-036 and PL-042:** yes, and both were done on the build host. `tools/last-good-scripts-test` runs `cloud_backup`, `cloud_restore` and `cloud_content_transfer` whole in its bwrap sandbox, with the image's busybox applets. The cloud is a local rclone remote.
- **PL-053:** the logic, yes. The suite runs `wifictl connect` against a fake `nmcli` that keeps its profiles in a file, so a synthetic input stands in for NetworkManager. The real nmcli's behaviour (a connect given `name` reuses only a profile of exactly that name) was read from `do_device_wifi_connect` in `nmcli/devices.c`. Seeing it from a real nmcli needs a Wi-Fi radio on the guest, and it has none; #796 tracks that harness. Until it runs, PL-053 counts as proven against the stand-in only.

Nothing ran on a handheld or in a person's cloud.

**The fixes**, on `feature/m7-audit-fixes-20261129`:

| Item | Commit | What changed |
| --- | --- | --- |
| PL-042 | `1e42e0ef48` | The guard's `tee` appends. Every quarter second the guard reads the progress mark, then empties the trace once it is over `TRACE_KEEP` (64 KiB). Before, a library transfer kept rclone's whole stats stream on tmpfs. |
| PL-053 | `2bff4c70ce` | `wifictl connect` tries under a profile name of its own (`<SSID>.wifictl-<pid>`). A failed attempt deletes only that profile. A good one deletes the old profile and renames itself to the network's name. Before, the saved profile was deleted first, so a wrong key forgot the network. |
| PL-036 | `effa9c61f7` | Ten replaced-saves folders at rest, in the cloud and on the device: this run's folder and the nine newest others by name (D-CLOUD-200). Before, one was kept. |

**The runs** (batch 4, `TMPDIR` under `/workspace/tmp`). The commits carry these scripts and these cases byte for byte. The suite's PL-037 case was changed afterwards, in a hunk none of these commits carries.

| | The control (`BASE_REF=8c0d480e5d --old`) | The fix |
| --- | --- | --- |
| PL-042: a 1 MB stats stream | stdout whole; **the trace peaked at 1069188 bytes**, the whole stream | stdout whole (1069188 bytes); the trace peaked at 178003 bytes, under 256 KiB |
| PL-042: a transfer that goes silent | ended (124) | ended (124) |
| PL-053: a connect that fails | rc 1, **the saved network deleted** | rc 1, the saved profile kept |
| PL-053: a good connect, and a first connect | one profile under the network's name | the same, and no temporary profile left |
| #318 D-UI-118, the three connect checks in section y | pass | pass |
| PL-036: replaced-saves folders after a run, cloud and device | **1 and 1** | 10 and 10, the oldest by name pruned |
| The whole suite | 1320 PASS, 8 FAIL, rc 1 at 23:06:33 UTC | 1328 PASS, 0 FAIL, rc 0 at 22:57:03 UTC |

The control's other four failures belong to PL-037 (its own log). On the old code, the successful PL-053 cases and the silent-transfer PL-042 case pass. They guard behaviour the fix must keep, and only the failed-connect, trace-size and folder-count cases tell the fix from the old code. The case lines and each run's summary are in this folder.

**The killed attempt's profile, `97996b9d84`** (batch 6, `killed-attempt-batch6.txt`). A profile left by an attempt whose process is gone is deleted at the next connect, and one whose attempt is still running (a live process named wifictl stands in) is kept.

| | The control (`BASE_REF=62f4d5c5dd --old`, the merge before it) | The fix (`97996b9d84`) |
| --- | --- | --- |
| The killed-attempt case | **both temporary profiles kept** | the dead one deleted, the live one kept, one profile under the network's name |
| The whole suite | 1357 PASS, 2 FAIL, rc file 23:47:25 UTC | 1358 PASS, 1 FAIL, rc file 23:37:49 UTC |

The other failure in both runs is PL-037's floor case. Its save had the same size as the entry's, so it could be read as unchanged (`88572c9f51`, friction-log 23:37 UTC). Batch 7 runs the suite again with that case fixed.

**Behaviour to know.**
- **PL-053, a killed attempt:** if `wifictl` is killed during its 90-second attempt, the temporary profile `<SSID>.wifictl-<pid>` stays, holding the typed key. NetworkManager may autoconnect it, and `wifictl saved` lists it. Found while writing this log. `97996b9d84` removes such a profile at the next connect to that network, before it tries, when its pid has gone or now runs something that is not `wifictl`. The pid is read from `/proc/<pid>/cmdline` with the image's own grep (GNU grep 3.9, which matches across the file's NULs, rc 0 and rc 1 checked on the build root's binary). Its case is below.
- **PL-053:** the section y fake now honours `name` and the rename, and the #318 checks accept the `connection modify id` form. That is friction-log 22:47 UTC.
- **PL-036's cost** is the replaced files of ten runs, in the cloud and on the device. It is not measured on a device yet; D-CLOUD-200 weighs it under D-WORKFLOW-257 when it is.
- **PL-042:** the trace is emptied only after its mark is read, so the progress the guard counts is never lost to the emptying.

**Already written.**
- **PL-042:** nothing inherited. The trace lives in a per-run folder that the guard creates and removes.
- **PL-053:** read both. Profiles the old code saved are named after the network, and the new code brings them up, deletes them and renames over them by that name, as before.
- **PL-036:** nothing to migrate. A device or cloud holding the one folder the old code kept gains a folder per run until it holds ten.

**Owed on the rebuilt image.**
- PL-042: a long content transfer's `/tmp` use, read while it runs.
- PL-053: a wrong key on a real radio, once #796 gives the guest one.
- PL-036: ten real runs' folders at rest in the WebDAV cloud.
