# #1526 PL-017: the Steam client extractor checks the archive's structure, not one exact member list

**Can this be done on the VM?** It needs no VM. The extractor is Python inside the installer, and `harness.py` drives that Python on the host, as the installer would: `Transaction.begin`, `add`, `extract` and the recovery journal's `journal_schema`. It runs on ZIP fixtures built with `zipfile` at run time. No archive was downloaded, and nothing ran on a handheld or in a person's cloud.

**The fix.** `ff34eb1e49`, merged into `feature/m7-audit-fixes-20261129` as `86ecf32061`. Every member must be a confined path under `steamrtarm64/`. Its type is read from the member itself: a folder, a stored Unix link, or a regular file, and any other mode is refused. Six core files must be present as regular files. A link still names a regular file in its own folder. The manifest's size and sha256 check and every size bound are unchanged. The number of members and the folders they imply is limited to 240 entries in all, which fits the recovery journal's existing bounds.

The validated inventory is written to the crash-recovery journal before the first staged file, and recovery accepts nothing it does not record. A journal left by the 55-member installer is still read against that installer's own list.

**Results.** The control is the installer at `6c7e8ebe51`; the fix is the committed file.
- `run3-committed.log`: 83 of 83 outcomes as expected. The extra member, the dropped member, the re-attributed file and the stored file are refused by the control and extracted by the fix. Every escaping path, a bad link target and a missing core file are refused by both. The recovery-journal cases are refused or accepted as named.
- `merged-86ecf32061.log`: the same harness on the merged file, again 83 of 83.

**Not proven here.** A real Valve archive; the image's own Python, since the host runs 3.14; the full install (fetch, transfer, publication); and three storage functions in the journal cases, which ran as stand-ins because the host has no `/storage`.
