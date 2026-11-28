Guest a's side of the failed suite walks (#1506), taken 2026-11-28 18:13:41 UTC before any other suite ran.
Every text line passed through vm-qa's evidence_mask; binary and archive files are listed in files.txt, not copied.
The guest's disk: /tmp/rocknix-vm-pair/vm-a.qcow2 (2281635840 bytes, modified 2026-11-28 18:13:40.726572130 +0000), kept until the next tools/vm-pair up replaces it.
journal.txt: every boot since the guest's clock read 1795889619 at the suite's start (the last 20,000 lines at most).
files.txt: the files under /tmp, /run and /storage/.cache changed in the suite's last 2 minutes (bytes, path); the text ones up to 1 MiB are under files/, except archives, images, key, secret and token files and any file holding a private key, which are listed only.
files.txt stopped at its 400-line cap: more files changed than it lists.
Copying stopped at 200 files: files.txt lists ones not copied.
