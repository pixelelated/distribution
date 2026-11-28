# #1506 criterion 1, the first rows: failure lines that say what was wanted and what was found

Can this be done on the VM? Yes. `fresh` and the exit test were run on `vm-pair`'s guests from build 26's PC image (`6169621a4b`) on 2026-11-28, 18:35 to 18:42 UTC (`times.txt`). The `round-trip` and `ra-offline` lines were run on made-up values, named below as synthetic. Nothing ran on a handheld or in a person's cloud.

## `fresh` (`tools/vm-qa`): constructed on the guest, fixed against unchanged

The construct (`run.sh`):
- `es_features.cfg` replaced by a copy;
- `es_systems.cfg` removed;
- the controller database linked to `/tmp/elsewhere`;
- `/storage/.configured` moved aside.

| Path | Unchanged (`K-fresh-old.log`) | Fixed (`J-fresh.log`) |
| --- | --- | --- |
| `es_features.cfg` | "(not a link)", blamed on userconfig-setup | "found a regular file -- userconfig-setup copied it" |
| `es_systems.cfg` | "(not a link)", blamed on userconfig-setup: **wrong**, it was absent | "found nothing there" |
| controller database | "is not a link": **wrong**, it was a link to the wrong place | "found a link to /tmp/elsewhere" |
| `/storage/.configured` | "absent … or the guest did not answer" | "want present, found absent" |

The fixed suite reads each path as a link and its target, a file, absent, or not read with ssh's exit code. It uses the guest's own port, not a hard-coded 10022.

## The exit test (`tools/emulator-exit-test`): a real launch failure

The fixed test prints the device's launch log when RetroArch does not start. The next launch replaces that log, so it is printed straight away. The fixed test also prints what the save held: absent, its first byte, or not read.

| Run | Output |
| --- | --- |
| Unchanged (`M`) | `FAIL  launch` |
| Fixed (`L`, `N`) | `FAIL  launch: want RetroArch running within 45 polls 2 s apart, found it not running; the launch log's last lines:` and then `runemu: verified managed launch ticket required` |

**The construct did not cause this failure.** RetroArch was blocked for L and M, and unblocked for N. All three failed at the same refusal. `next`'s exit test launches through `runemu.sh` directly, and the candidate's `runemu.sh` requires a managed launch ticket. The round's copy of the test launches through EmulationStation's API (`git diff next build/m7-rc-round-20261125 -- tools/emulator-exit-test`).

So `next`'s exit test cannot launch on the candidate. The unchanged line would have said only `FAIL  launch`, and the fixed line named the cause in its first run.

**Not shown here:** the save-byte line on a failure. On the candidate it needs a launch, which `next`'s test cannot make. It is shown when the round's test carries the change.

## `round-trip` and `ra-offline`: synthetic

These checks sit inside the full 27-step round trip, and inside an opt-in scenario that spends a QA achievement. Their edited lines were read out of each tool and run on made-up values:
- `O-roundtrip-synthetic.out`: the upload check names the archive it wanted and the cloud listing it found, whether empty, one entry, or the first eight of eleven.
- `P-raoffline-synthetic.out`: the reconnect check names the stamp time it wanted and the stamp it found, or that there was no stamp.

A real constructed failure of each comes with the rest of those suites' rows.

## Still open in criterion 1

- **`scripts`:** about 101 FAIL texts with no observed value, the computed-and-never-printed value, and the joined conditions.
- **`round-trip`:** about 90 FAIL texts, and the runner does not pass `--dump`.
- **`lifetime`:** `gpu-governor-save.py`'s shared message. It lives in the EmulationStation tree, so the fix moves the pin.
- **`ra-offline`:** its other checks.
- **The lifecycle test's `:455`:** waits for the round's next move.
- **The round's own guest tools.** They are newer than `next`'s (`vm-qa` differs by 367 lines), so each fix here reaches the candidate's runner at the round's next move.
