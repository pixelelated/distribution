# #1526 PL-054: a hung task is logged, not panicked on (D-SYS-014)

**Can this be done on the VM?** Yes. The GENERIC_X64 kernel builds the hung-task detector, and EFI pstore keeps a panic's dmesg across the reboot. A filesystem frozen under a writer makes a real hung task: an ext4 file on a loop device in the guest's `/tmp`, frozen with the kernel's FIFREEZE ioctl. Nothing ran on a handheld or in a person's cloud.

**Where it ran.** Guest a, from build 29 (`BUILD_ID` ab3dc40407), 2026-11-29 from 17:32 to 17:35 UTC. `kernel.hung_task_timeout_secs` was lowered to 10 s for both runs; the policy line is what was tested, not the 120 s figure. The fix is `515fd4d0f0` on `feature/m7-audit-fixes-20261129`.

| | The round's `hang-policy.conf` | The fix, applied by the guest's own `systemd-sysctl` |
| --- | --- | --- |
| `kernel.hung_task_panic` | 1 (`a-before.txt`) | 0, with `softlockup_panic` 1 and `panic` 10 unchanged, and no error from the service (`b-apply.txt`) |
| A writer blocked on the frozen filesystem | "INFO: task sh blocked for more than 10 seconds", then "Kernel panic - not syncing: hung_task: blocked tasks" (EFI pstore, `a-pstore.txt`) | "blocked for more than 10 ... 50 seconds" in dmesg, no panic (`b-after.txt`) |
| The boot | rebooted: a new boot id 39 s after the freeze (`a-after.txt`); the journal stops at the loop mount (`a-previous-boot.txt`) | kept: the same boot id 66 s after the freeze |
| The write | lost with the boot | completed on thaw (`x` in the file) |

The new file was bind-mounted over `/usr/lib/sysctl.d/hang-policy.conf`, and `systemctl restart systemd-sysctl` applied it. That is a synthetic input; the checkbox on #1526 stays open until a rebuilt image boots with the file in place. The leading `-` is systemd-sysctl's own "ignore a failure" mark. The guest's systemd 255.8 took it without a word. On SM8550 and RK3326, kernels built without the detector, it lets the line be skipped.

**Seen before.** The September audit (`docs/audits/2026_09_12-milestone-cloud-saves-since-60/05-punch-list.md:296`) named this exact risk. It recorded it under "Observations recorded, no punch item", so nothing tracked it until the release audit raised it again.

**Also changed.** `.claude/rules/handheld-evidence.md`, which said a task stuck for 120 s reboots the device and that every device leaves a trace. It now says the hung task is written to the journal, and that ramoops is on every H700 board, not on RK3399, RK3566 or RK3576.
