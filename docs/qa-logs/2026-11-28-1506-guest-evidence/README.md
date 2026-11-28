# #1506 criterion 2: a failed suite keeps the guest's side

Can this be done on the VM? Yes. This is the host runner, run on `vm-pair`'s guests from build 26's PC image (`6169621a4b`) on 2026-11-28 between 18:09 and 18:14 UTC (`times.txt`). Nothing ran on a handheld or in a person's cloud. The friction stub went to a scratch log.

## The construct

`VM_QA_WALK_SUITE` names `constructed-suite.txt`. Its one walk, `manager-hookdir`, puts a file where the walk's hook folder goes. The `walks` suite therefore fails on guest a before its reboot (`G-walks.log`: `walk manager-hookdir: could not make the system-selected hook folder …`, exit 1). The walk's pre-hook also writes probes on the guest, assembled at run time:
- a credential-shaped value and a `Passphrase=` line, beside a PASS line;
- a file named like a key (`/tmp/qa-probe_key`);
- an innocently named file that holds a private-key block (`/tmp/qa-pem-probe.txt`);
- a path with spaces.

## What each runner kept

| Run | Runner | Report row | Guest evidence |
| --- | --- | --- | --- |
| E, 18:09 | fixed, first cut | `` walks.log`, `walks-guest/ `` | journal, units, changed files (`E-walks-guest-run1-*`) |
| F, 18:11 | unchanged (`HEAD:tools/vm-qa`, the control) | `walks.log` only | none: the guest's side was not kept |
| G, 18:13 | fixed, as committed | `` walks.log`, `walks-guest/ `` | `G-walks-guest/` |

`G-walks-guest/` holds:
- **`README.txt`:** what was taken and when. It names the guest's disk (`/tmp/rocknix-vm-pair/vm-a.qcow2`, kept until the next `vm-pair up`), and it says when a cap was hit.
- **`journal.txt`:** every boot since the guest's clock at the suite's start.
- **`units.txt`:** the failed units, then every unit.
- **`files.txt`:** the files under `/tmp`, `/run` and `/storage/.cache` changed in the suite's window, with their sizes.
- **`files/`:** the text copies. The packet keeps the `/tmp` ones. Run G copied 197 files in all, mostly boot files under `/run`, because the guest had booted a minute earlier. The run's artifact folder keeps the full set.

## The probes in G

- **The credential-shaped values are masked.** `files/tmp/qa-mask-probe.txt` reads `key=***` and `Passphrase=***`, and its PASS line is whole.
- **The raw value is gone.** It appears in no file of the evidence: `grep -r -l` counts 0.
- **The key-named file and the private-key file are listed but not copied.** Both are in `files.txt` and absent from `files/`. No evidence file contains a private-key block.
- **The path with spaces is copied whole.**

## What the first cut got wrong, and the fix

Run E copied 197 of the files that changed, and the guest's `ssh_host_ecdsa_key` (a private key, created at first boot) was in its window. It was not copied only because it fell after the 200-file copy cap. The mask reads lines and does not cover a PEM block. It also missed `Passphrase=` (iwd's key file) and split a path that held spaces. The committed runner:
- never copies archives, images, or `.pem`, `.psk`, `.key` and `.tdb` files;
- never copies a name ending `_key`, `secret`, `token` or `rclone.conf`, or anything under an `iwd`, `connman` or `ssh` folder;
- drops any file holding a private key;
- adds `passphrase` to the mask;
- parses whole paths;
- says in the README when either cap was hit.

Run G is that runner.

## The mask

`mask-test.sh` reads `evidence_mask` out of `tools/vm-qa` and feeds it fake values built at run time. `mask-test.out` shows them all masked (0 survivors), with the three verdict lines unchanged.

## Not in this criterion

- **Each suite's own failure lines** are criterion 1.
- **The re-run and its classification** are criterion 3. A re-run on a fresh guest would replace the kept disk, so criterion 3 must move it aside first.
- **A suite that cleans up its own work folder on failure** leaves nothing in `/tmp` to copy. Its journal and units are still kept.
