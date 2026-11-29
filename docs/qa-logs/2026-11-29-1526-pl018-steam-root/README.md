# #1526 PL-018: the Steam installer links its folder before FEX is prepared

**Can this be done on the VM?** Yes, for the steps that refused. The installer's `steam_root_layout`, its plan, verify and link, is Python over the guest's mounts and `/storage`, the same on the PC image as on a handheld. No download ran, and neither FEX nor Steam ran. The runner extracted the function from the edited installer; the function is the same in the image's installer, and only the order of the calls changed. Nothing ran on a handheld or in a person's cloud.

**Where it ran.** A fresh guest from build 29's PC image (`BUILD_ID ab3dc4040700d779ac3e99fd2265ee86b34ba983`), 2026-11-29 from 13:51 to 13:52 UTC, where `/storage/.local/share` is absent. The fix is `a49d9212a9` on `feature/m7-audit-fixes-20261129`.

| Order | Result |
| --- | --- |
| inspect, verify, `mkdir /storage/.local/share/fex-emu` (what FEX's preparation does), link: the shipped order | link refused: `The Steam folder or storage changed. Try again when it is available.` |
| inspect, verify, link, then FEX's folder: the fixed order | linked `/storage/.local/share/Steam` to `/storage/games-internal/roms/steam`; FEX's folder made beside it |

Between and after the two cases, only what the runner had made was removed (`STATE_end`: all absent).

**Not proven.** The steps after the link (runtime, client, Proton) have never run on a fresh device, because this refusal always stopped the install first. Their downloads cannot run on the VM without a stub.
