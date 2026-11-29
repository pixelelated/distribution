# #1526 PL-022: mangohud's three subprojects come from hashed sources, not curl at configure

**Can this be done on the VM?** It needs no guest. What changed is a recipe step, `pre_configure_target`, and the build host can run it with the network cut. The last proof is a package build in the next cold build, which this does not replace.

**Where it ran.** The build host, 2026-11-29 at about 21:27 UTC. `stage.sh` runs a recipe's `pre_configure_target` over the pinned mangohud source tarball from the shared source cache, in the way `scripts/build` reaches it. The network was cut with `bwrap --unshare-net`. The fix is `9a05aa9888` on `feature/m7-audit-fixes-20261129`.

| | Network cut | Network on |
| --- | --- | --- |
| The round's recipe | returns 0 with **no sources** for imgui, implot or spdlog. curl could not resolve github.com, and the folders held only the wrapdb patches' build files, 23 files in all (`old-offline-log-excerpt.txt`) | all three sources |
| The fix | all three sources, 432 files under `subprojects/` | (not needed) |

The fix's offline tree and the round's online tree are identical, file for file (`diff -r -q`). See `trees.txt` for the three runs.

**The archives.** The archives downloaded today match the `source_hash` that mangohud's own wraps name (`archives.sha256`), and the implot and spdlog patch zips in the repo match the wraps' `patch_hash`. The new packages' `PKG_SHA256` are those hashes. The recipe checks each archive against the wrap again at configure time, as it already did for `mangohud-vulkan-headers`.

**Freshness.** `FRESHNESS_HEAD=HEAD tools/fork-package-freshness` reports the three new packages as PINNED, with the reason they follow mangohud's wraps (`freshness.txt`). That run's one finding, `raofflineproxy` 10 commits behind, predates this change.

**Not shown.** A full mangohud package build on a device target. The next cold build of the set is that proof.
