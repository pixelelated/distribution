# #1521: fork-package-freshness lists the tree's own packages by default

Can this be done on the VM? Not needed: a host tool reading git refs. The round's worktree (`m7-rc-round-20261125`, head `ab3dc40407`) is the fixture.

| File | Run | Rows |
| --- | --- | --- |
| `01-control-round-copy.txt` | the round's own copy of the tool, from the round's tree, before | 54 (`next`'s list) |
| `02-control-next-copy-on-round.txt` | `next`'s copy with `FRESHNESS_ROOT=<round>`, before | 54 |
| `03-primary-before.txt` | `next`'s copy in the primary checkout, before | 54 |
| `04-round-as-rc-preflight-reads-it.txt` | the round with `FRESHNESS_HEAD=HEAD FRESHNESS_BASE=<merge base>`, what `rc-preflight` passes (#1460) | 29 |
| `05-after-next-copy-on-round.txt` | `next`'s copy with `FRESHNESS_ROOT=<round>`, after | **29, the same rows as 04** |
| `06-primary-after.txt` | the primary checkout, after | **54, the same rows as 03** |
| `07-no-head-refuses.txt` | `FRESHNESS_ROOT=<a repository with no commit>`, after | refused, exit 2 |

The change: `HEAD_REF` defaults to the tree's own `HEAD` (exit 2 when there is none) instead of `next`. `BASE_REF` still defaults to `upstream/next`.

**Considered and not taken: the merge base as the default base.** It is what `rc-preflight` passes, and it gives the round the same 29. But on `next`, whose merge base with `upstream/next` is 625 commits behind upstream's tip (`c445081a59`), it drops 28 rows from the primary's list: overrides such as `tools/qemu` and `audio/opus` that upstream deleted after that point (#3470). Those are not packages the fork introduced, so the shorter list is arguably right, but it changes the `pr/*` check D-WORKFLOW-024 governs, which this issue did not ask for. It is noted here for whoever next touches that check.
