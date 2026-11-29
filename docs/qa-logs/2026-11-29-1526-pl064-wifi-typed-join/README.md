# #1526 PL-064: a typed SSID saved under another profile name joins by that profile

**Can this be done on the VM?** Yes, and it needs no guest. The helpers are pure functions in `WifiText`, built into `es-unit-tests` with the host compiler. The page itself is `GuiWifi`, and its call was read from the round's source. Nothing ran on a handheld or in a person's cloud.

**What the round did.** `manualAction` answered Join for a typed SSID saved under another profile name: "Home", saved as "Home 1", with another network in use. `manualJoinName` answered "Home", which is no profile. The Wi-Fi page did not rely on that answer. Since `c8dc72cf9e`, which is in the round's EmulationStation commit `3582ac97ce`, the page calls `preferredProfile` first and hands `wifictl join` "Home 1". So no player met the failure; the helper pair on its own was wrong. Both seats rated the finding medium confidence because the page was outside their packets.

**The change.** `3f8310c83` on `m7/audit-fixes-es-20261129`. `manualJoinName` takes the saved list and answers `preferredProfile`'s choice first, and the page calls it alone. Two profiles for one SSID, with neither in use, still answer the name, and the page asks which one.

| | The round's helper (`bb07a6409`) | The fix |
| --- | --- | --- |
| `manualJoinName` for "Home" saved as "Home 1", "Office" in use | "Home" (`control-round.txt`) | "Home 1" (`WifiTextTests`) |
| Unit tests | 5114 assertions | 5117 assertions, all pass (`unit-tests.txt`) |

`control.cpp` builds the round's `WifiText.cpp` with a `main` that asks the question, and exits 1 when the answer is not "Home 1". `es-syntax-check` passed on `WifiText.cpp` and `GuiWifi.cpp` with the image build's own commands.

**Not shown.** There is no walk of the typed join on the VM: the guest has no Wi-Fi radio, and the page's behaviour did not change.
