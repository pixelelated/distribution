# #1419: `tools/device-build --host` and `--fetch`, proven with serval standing in for Catamount

Can this be done on the VM? Partly, and no guest is needed. The tool runs on the host. Catamount is not reachable yet, so each run below has serval stand in for it through a transport shim (`DEVICE_BUILD_SSH`). That is a synthetic input (`vm-first.md`), and the #1419 checkbox stays open until the first real use on Catamount.

Runs of 2026-11-28, 21:40 to 21:54 UTC, by OS coordination. Each file starts with the command and ends with its exit status.

## The shims

- `standin-ssh` drops ssh's options and the host name and runs the command on serval. ssh, git and rsync all go through it.
- `far-ssh` does the same, but maps `/workspace/repos/rocknix` and `/workspace/tmp/device-build-bundles` onto a single-branch clone of `next` that is two commits behind and lacks the round head. That makes the "build machine" lag this one, as a fresh Catamount would.

## The runs

| File | What it shows | Exit |
| --- | --- | --- |
| `a-control-default-route-before.txt` | **Control, before the change:** the dry run of a PC build of `6169621a4b` refuses at step 3. The shared cache holds the arm64 DuckStation file under the name x64 wants, and both upstream URLs return 404. This is #1511, and the tool fails closed on it. | 2 |
| `b-control-default-route-before.txt` | **Control, before the change:** the same dry run with `--sources` pointing at a linked scratch cache that holds the x64 copy from the retained folder. It runs to the end, and nothing is created. | 0 |
| `c-default-route-after.txt` | **The same dry run after the change.** Apart from times it is identical to b, so the route without `--host` is unchanged. | 0 |
| `d0-standin-checkout-dirty.txt` | **A refusal:** the stand-in checkout carried the uncommitted edit, so `--host` refused before sending anything ("must be on next with no tracked change"). | 2 |
| `d-standin-dry-run.txt` | **`--host standin --dry-run`** checks reach, branch and ancestry, reports what it would send, then runs the far side's own dry run to its end. | 0 |
| `e-unreachable-host.txt` | **`--host nosuchhost.invalid`**, through real ssh, is refused with ssh's message, and nothing is sent. | 2 |
| `i-host-not-on-next.txt` | **A build machine's checkout on another branch** with tracked changes is refused, and nothing is sent. | 2 |
| `j-relative-path.txt` | **A relative `--es-supplier`** is refused, because the build machine reads every path at the same place. | 2 |
| `f0-next-has-no-custody-recipe.txt` | **`--commit next`** is refused locally. `next`'s EmulationStation recipe is upstream's, not the custody route the tool encodes, which was already true before this change. | 2 |
| `f1-push-hook-tmp-quota.txt`, `f2-push-hook-whole-history.txt` | **The first cut sent objects with `git push`.** `.githooks/pre-push` scans the whole history for a URL with no configured remote, by design. Its temporary files hit the user's /tmp quota (f1, at 20.6 GB used), and then, with 4.56 GB freed, ran past line 21 million and hit it again (f2). The hook failed closed both times. The tool now sends a bundle instead (`c87ffe919a`). | 1 |
| `f-far-real-run-stops-at-far-step-1.txt`, `f-after.txt`, `f-scratch-set-file.json` | **A real `--host far` run:** the bundle path end to end. See the list below this table. | 2 |
| `g-fetch-pass.txt`, `g-FETCH.json` | **`--fetch m7-round-x64-20261125`** copies build 26's `target/` (5 files), and each matches the build machine's sha256. | 0 |
| `h-fetch-dropped-files-fail.txt`, `h-FETCH.json` | **A constructed failure:** `DEVICE_BUILD_RSYNC_EXTRA='--exclude=*.sha256'` drops two files from the copy. Both are named, each with the hash it should have had. | 1 |
| `k-fetch-unreachable.txt` | **`--fetch` from an unreachable host** is refused before anything is copied. | 2 |

The real `--host far` run did the following, in order:

1. The far clone was at `16b05719e0` and lacked `6169621a4b`.
2. A bundle of `next` and the round head, minus what the far clone had, was sent and fetched.
3. The far checkout fast-forwarded to `c87ffe919a`, and the round head was present.
4. The EmulationStation tar arrived. Its sha256 begins `ebca37904e73`, the recipe's.
5. The plan log was copied.
6. The far side ran the tool and refused at its own step 1, because the scratch set file is at `6169621a4b^`. No build was started.
7. The bundle files were gone from both sides afterwards.

## Not shown here

- **A real second machine.** Catamount's own SSH, its link and a build there are the first real use, and #1419's checkbox waits for them.
- **A non-dry run that goes past step 1.** No build was launched for this proof.
- **The bundle's next part on a clone that truly lacks next's newest commits.** The far clone already held them as its `origin/next` from the clone. The round head reached it only through the bundle.

## Cleaned up

These were removed after the runs:

- the stand-in ref `refs/device-build/host-proof-20261128` in serval's primary checkout;
- the two fetched copies, 4.1 GB each;
- the far clone, 3.9 GB;
- the scratch owner folder and the linked cache.

`tools/device-build`'s sha256 before the change (`229dfefd9583606c…`) is in `device-build-before.sha256`.
