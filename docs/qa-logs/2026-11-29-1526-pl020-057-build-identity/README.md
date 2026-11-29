# #1526 PL-020 and PL-057: the build identity refuses an unknown tree and a reused name

**Can this be done on the VM?** Yes, and it needs no guest. `tools/build-identity-test` runs the real `config/build-identity` and the real `build_distro` block in a synthetic git repository, on the build host. No image is built, nothing is published, and nothing runs on a handheld or in a person's cloud.

**PL-020** (`dfb55d9c5e`). The dirty check read `git status`'s output and nothing else. A status that failed printed nothing, and nothing read as a clean tree. The status is now read first, and a failure refuses the identity. The test corrupts the fixture's index: `git status` fails while `rev-parse` still reads HEAD.

**PL-057** (`05b5d82851`). `scripts/image` refuses an image name already in `target/` (#532). `build_distro` pruned `target/` before that check ran, so the refusal never fired, and a frozen `BUILD_TIMESTAMP` replaced the earlier image of the same commit. With a frozen timestamp, `build_distro` now asks the same question before it removes anything. The test runs `build_distro`'s block, from the check to the image root's removal, against an image of this commit and timestamp.

| Check | The round (control) | The fix |
| --- | --- | --- |
| a failed `git status` refuses the identity | fails: the identity was made, BUILD_DIRTY=no (`pl020-control.json`) | passes (`pl020-after.json`) |
| the tree reads clean again once status reads | not reached | passes |
| a reused identity is refused before the prune, and the image kept | fails: the image was deleted (`pl057-control.json`) | passes (`pl057-after.json`) |
| a new timestamp prunes as before | not reached | passes |

Each control run swapped the round's file into the fix worktree for that run only, and put the fix back afterwards; `git diff --stat` was read after each.

**Both runs also fail two checks that are not these fixes.** They are the release-plan checks, where `fork-publish-release`'s selected-state gate refuses the test's synthetic firmware. Those are #801 and #989, open since October, and `next` fails them the same way (21 passed, 2 failed, at 15:13 UTC). The harness stops at its first failed check, so the new checks were placed before the release-plan half, where they run.
