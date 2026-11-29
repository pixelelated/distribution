# #1526 PL-019: ScreenScraper's media URLs carry sign-in values, so their downloads stay verified

**Can this be done on the VM?** The question was what ScreenScraper's API puts in its media URLs. That is the service's answer, not the OS's, so one host request with the QA account settles it, the same request a guest would make. The interface's handling was read from its source and held by a unit test. Running a rebuilt image's scrape on the VM with the QA account is the remaining check, and the checkbox on #1526 stays open until then. Nothing ran on a handheld or in a person's cloud.

## What ScreenScraper returns (`probe.py`, `probe.out`)

One `jeuInfos` request for the QA account, made 2026-11-29 shortly before 13:53 UTC. The script read its values from the environment (`~/.ROCKNIX/qa-accounts`), never from argv, and printed only counts, hosts and parameter names. The response held 102 media URLs, all on `https://neoclone.screenscraper.fr`, and every one carried `devid`, `devpassword`, `ssid` and `sspassword`. Every one of the four QA values appeared in all 102.

Every media download in the interface set `allowUnverifiedPeer` (D-NET-017's exception). So anyone on the same network as a scrape could read the developer pair and the player's ScreenScraper password.

## The fix

ES branch `m7/audit-fixes-es-20261129`, commit `126f9bcb7` (`Scraper.cpp`). A media download keeps peer verification whenever `Utils::String::maskSecrets` would change its URL, which means the log's own list of secret names decides it. The exception stays only for a URL that carries no credential. D-NET-019 records the decision.

- `ca-check.txt`: both ScreenScraper hosts verify against the image's CA bundle (`verify=0`). Media downloads from them keep working with verification on.
- `es-unit-tests.txt`: a new `MaskSecretsTests` case holds the two shapes, built at run time. The media URL changes under the mask; a CDN image URL does not. The whole suite passed, 198 cases.
- `es-syntax-check.txt`: `tools/es-syntax-check` on `Scraper.cpp` passed.

**Not done.** The other way, removing the values from the URLs, was not tried. Whether ScreenScraper's media endpoint needs them was not tested.
