# #1524: the rehearsal tool's two copies merged, and C05 compares three columns

- Base: `a11b0cacfca47db1ab8d8f8b27582b8cab651fdb` (the merge base of next and the round `ab3dc40407`). `git merge-file` of next's copy and the round's copy over it gave two conflicts, each two independent additions at one spot; both sides kept. Next's older-state seeds (#1455) and boot-game seed (#1518) come first. The round's selection baseline (#1465) stays the last read before the update. The round's mGBA seed and check (#1423) and second-connection check (#1111) follow, the last one last because it selects the second connection and puts the selection back.
- `merged-vs-next.diff` and `merged-vs-round-ab3dc40407.diff` are the merged tool against each parent: what each copy gains, and nothing dropped.
- The C05 list check compares `cut -f1-3` (name, provider, state). Host proof on the lists the 672a7c995f rehearsal printed (before: four tab fields; after: five, #1489):
  - the unchanged pair compares EQUAL under `cut -f1-3`, and DIFFERS whole-line (the defect);
  - a constructed change, the selection moved from qa-cloud to REHEARSAL_TWO, DIFFERS under `cut -f1-3`.
- `bash -n` passes. The guest run follows; its log goes beside this file.
