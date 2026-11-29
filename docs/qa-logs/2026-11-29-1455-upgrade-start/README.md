# #1455 criterion 5: the rehearsal starts from each test device's own build

`tools/rc-preflight --only upgrade-start --build-set <target> ...` reads `docs/releases/test-device-builds.tsv` and the rehearsal records under `/workspace/artifacts/rocknix-images/qa-<set>-upgrade-from-*/`. A record counts when its own `rehearsal.log` names the device's build on the `old build id:` line and the set's build on the `PASS new build id is` line, ends `RESULT PASS`, and its `rc` is 0. The directory name is not read, because it says `previous` when the start image's folder does not end in a commit.

The three runs were made on 2026-11-29 against `constructed-6169621a4b.identity.json`, an identity file written for the proof. `6169621a4b`'s own PC images went with build 29's launch (#1519).

| Case | List | Result | rc |
| --- | --- | --- | --- |
| `a-real-list-6169621a4b.txt` | the real list | FAIL: no passing rehearsal to `6169621a4b` from the RG SP or the Nova (`672a7c995f`, by the action log); the RG35XX SP passed from `bcc866f1f3` | 1 |
| `b-rg35xxsp-only.txt` | `only-sp.tsv` | PASS: RG35XX SP from `bcc866f1f3`, `qa-6169621a4b-upgrade-from-bcc866f1f3-20261129-0124` | 0 |
| `c-short-build-id.txt` | `bad.tsv` | CANNOT: the line is not a 40-hex build | 2 |

The first version also ran the build-set check under `--only upgrade-start`. It was scoped to its own check before these runs.

Case a is a real finding, not only a proof. Steps 3 and 7 of `release-candidates.md` put the candidate on the RG SP and the Nova too, and no rehearsal from their November 6 build to the round's head has run yet.
