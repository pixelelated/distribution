# #1522 (the release audit's F-D3-01): the sign-in window's on-screen ENTER and DEL

Can this be done on the VM? Yes. Build 29 (`ab3dc40407`), guest a at 640x480. The window is opened over EmulationStation the way `cloud_oauth` opens it, on `http://127.0.0.1:8765/`, a test page (`index.html`) with one autofocused field and a key log; the window always permits localhost, so no provider is reached. Keys come from QEMU: F1 is the handheld's X, the arrows its d-pad, Return its A. `CLOUD_SIGNIN_DEBUG=1` makes `on_key()` log every key it is handed.

- **`run-1-wrong-start/`** (06:06 UTC): the keyboard rises by itself on a focused field (frame 01), and the run's first F1 closed it, so its steps pressed other keys. Kept as the record; it showed that a synthetic key reaches `on_key()` (its log has the synthetic `2`, keyval 50).
- **`run-2/`** (06:09-06:10 UTC), the proof:
  - frame 03: Return on `1` types `1`;
  - frames 04-05: DEL highlighted, Return: the keyboard closes and `1` stays;
  - frame 07: ENTER highlighted; Return: `key-lines.txt` counts 4,768 `key ? (65293)` lines, all at 01:09:59.517 guest time, and `proof.log` reads "window after enter: gone"; frame 08 is the game carousel.

Nothing ran on a handheld.
