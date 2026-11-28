# #1515: inbox notes carry their class, and the steward's watcher wakes only for the other two

Can this be done on the VM? Not a VM question. Each check reads the steward's inbox, a script and a process on the host.

Copied by OS coordination at 21:33 UTC on 2026-11-28 from the one-on-one steward's folder `/workspace/tmp/rocknix-session/steward-notes/`, at the steward's request (relay of 21:26 UTC).

## The files

- `inbox-watch.sh`: the steward's watcher, sha256 `80bfe96b680827720840c9798542e9f59ad28ef5795596bb5a3ad7f642d4e8d3`. It ends, and so wakes the steward, only for a note whose first line is not exactly `INFORMATION`. A missing, misspelt or unknown first line wakes too, so the filter fails closed.
- `inbox-watch-proof-20261128.txt`: the steward's constructed run at 17:59:56 UTC, one note per case. `INFORMATION` gives NO WAKE. `NEEDS MAX`, `STOPPED WORK`, a note with no class line and an empty first line each give WAKE. Its hash prefix, `80bfe96b68082772`, is the copied script's.
- `notes-and-watcher.txt`: OS's notes in the inbox written since #1515 was filed at 17:54 UTC, each with its mode and first line, read at 21:33:23 UTC. All four open with `INFORMATION` and are mode 600. It also has the watcher's process line and start time.

## What it shows

- **Criterion 1.** All four OS notes written after the issue open with a class line. The note OS writes next is listed on the issue when it is sent.
- **Criterion 3, on a real run as well as the constructed one.** The steward's live watcher (pid 1445596) armed at 18:00:30 UTC. It was still running at 21:33 UTC, after OS's two `INFORMATION` notes of 18:16 and 18:47 UTC. Neither note ended the watch, so neither put anything in front of Max.

## Not shown here

- A real `NEEDS MAX` or `STOPPED WORK` note waking the live watcher. Only the constructed run shows a wake.
- Any other watcher the steward runs. This packet covers the inbox watcher only.
