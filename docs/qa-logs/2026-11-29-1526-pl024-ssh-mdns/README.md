# #1526 PL-024: the SSH and SFTP mDNS records are published only while SSH is on

**Can this be done on the VM?** Yes. The GENERIC_X64 guest runs the fork's mDNS responder and has `avahi-browse`. Nothing ran on a handheld or in a person's cloud.

**Where it ran.** Guest a, from build 29 (`ab3dc40407`), between 22:15 and 22:15 UTC on 2026-11-29 (the output files' times), its disk on `/workspace/tmp`. The fix is `fff98aafd8` on `feature/m7-audit-fixes-20261129`.

**The round.** With `sshd.service` and `sshd.socket` both inactive, `avahi-browse -a -t -r -p` listed `_ssh._tcp` and `_sftp-ssh._tcp` on port 22, on eth0 (IPv4 and IPv6) and lo (`round-ssh-off.txt`). The fork turned the responder on in D-NET-003, so every device told its LAN there was root SSH and SFTP whether SSH was on or not.

**The fix.**
- The avahi recipe moves the two service files to `/usr/share/avahi-ssh` and leaves links in `/etc/avahi/services` pointing into `/run/avahi-ssh`.
- `sshd.service` copies the files into `/run/avahi-ssh` when SSH starts, removes them when it stops, and reloads the daemon each time.

On the same guest, the fix's links were bind-mounted over `/etc/avahi/services`, and the unit's two lines went in as a runtime drop-in. The source in `/tmp/pl024/src` stood in for the read-only `/usr/share/avahi-ssh`: a synthetic input. The checkbox is ticked from the rebuilt image. Steps (`guest.sh`, `guest2.sh`; output in `fix-steps.txt`):

| Step | SSH | Advertised SSH records |
| --- | --- | --- |
| 1 | off | none. avahi's journal: "Failed to load service group file .../ssh.service, ignoring." |
| 2 | started | `_ssh._tcp` and `_sftp-ssh._tcp` on eth0 and lo |
| 3 | stopped | none |
| 4 | on, avahi restarted after it (the boot order) | both |
