# #1455: the build the RG35XX SP runs, read from the device

Can this be done on the VM? No. Which build a handheld runs is a fact only that handheld holds. Max switched it on for this one read (relayed by the one-on-one steward at 21:59 UTC on 2026-11-28: "I'm powering on the RG35XX SP right now."). The read changed nothing on the device.

Read at 21:59:41 UTC by OS coordination: one SSH command, `ssh -n -o BatchMode=yes -o ConnectTimeout=10 rg35xxsp`, which printed `/etc/os-release`, the uptime, the boot id and the device clock. The output was piped through `grep -v -i -E 'key|pass|token|user|psk'`. The output is `os-release-read.txt`, copied whole as it printed except for ssh's own known-hosts line.

**Result:**
- `BUILD_ID="bcc866f1f3143b3040947777f5e9098cecdaf8b4"`;
- `BUILD_DATE="2026-10-25T07:03:56Z"`;
- `BUILD_BRANCH="build/m7-signin-h700-20261025-01"`;
- `BUILD_DIRTY="no"`.

That is the October 25 build, not the October 7 one (`43d0bc3bf4`), and it matches the last update in the device action log. The device had been up 1,540 s (boot id `2a132cde-…`). Its clock agreed with the host's to the second.

## The PC build of `bcc866f1` it starts

The October 25 PC image of `bcc866f1` was retired on November 24. Only its sha256 is kept: `b2d4d6890ff5f35df6e639ba8b233a986142c1e9403da2b8ff7f6a6a4e04fb02` for the img.gz, under `/workspace/artifacts/pixelelated-release-sources/retired-october-roots-20261124/m7-signin-generic-build-20261025-01/target/`. So it is built again, cold.

- **The cache.** `tools/source-check --commit bcc866f1f3 --device GENERIC_X64` (22:01 UTC) found one source that cannot be fetched: x86_64 duckstation-sa (#1511). The shared cache held the arm64 copy under that name; its file, `.sha256` and `.url` were equal to the retained arm64 copy. At 22:05 UTC the retained x86_64 copy (`b204886b…`, the recipe's x64 pin) was put in its place. The arm64 copy stays in `/workspace/cache/rocknix-sources-retained/duckstation-sa/`.
- **EmulationStation.** `bcc866f1`'s recipe clones it from `https://github.com/pixelelated/emulationstation` at `16dbac5211ee`. GitHub's compare of that commit with `test/qa-integration`, the branch the recipe clones, reads `identical` (22:03 UTC). `tools/device-build` gained this git route, and the custody route is unchanged: the #1419 packet's run `l` against run `c`.
- **`bcc866f1-x64-dry-run.txt`.** `tools/device-build --device GENERIC_X64 --commit bcc866f1f3 --set rg35xxsp-start-bcc866f1 --dry-run` exits 0. Every source is cached or can be fetched. The one-build rule would remove the round's SM8550 build roots (160.2 GiB) and keep every `target/`.
