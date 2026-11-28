Guest a's side of the failed suite walks (#1506), taken 2026-11-28 18:09:57 UTC before any other suite ran.
Every text line passed through vm-qa's evidence_mask; binary and archive files are listed in files.txt, not copied.
The guest's disk: /tmp/rocknix-vm-pair/vm-a.qcow2 (2281963520 bytes, modified Nov 28 18:09), kept until the next tools/vm-pair up replaces it.
journal.txt: every boot since the guest's clock read 1795889394 at the suite's start (the last 20,000 lines at most).
files.txt: the files under /tmp, /run and /storage/.cache changed in the suite's last 2 minutes (bytes, path); the text ones up to 1 MiB are under files/.
