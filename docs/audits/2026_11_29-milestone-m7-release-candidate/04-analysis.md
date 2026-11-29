# Analysis — the M7 release candidate, everything of ours going upstream

**Auditor:** Code Auditor skill, milestone tier (orchestrator: Claude Opus 5.5, `claude-opus-5-5`; the seats: `openai/gpt-6-astra` at max and `anthropic/claude-fable-5.2` at xhigh, through the Facilitator on OpenRouter)
**Date:** 2026-11-29
**Subject:** the distribution's upstream-bound diff (`0f4806b59b..ab3dc40407`, 375 files) and the EmulationStation fork's (`1e0e53678..3582ac97ce`, 254 files)
**Spec:** the rule files and `docs/decision-register.md`; scope D-QA-071 (`01-research-notes.md` § 1.1)

---

## Executive summary

Both seats read everything of ours going upstream, blind to each other and to us. GPT-6 Astra made 16 calls; Fable 5.2 made 50 (dist-01 whole, then 49 sub-packets, because three of its four full-size attempts spent the reasoning ceiling). Together they returned **1,261 findings**: GPT 207, Fable 1,054. The seats filed **16 Critical and 87 High**. Every one of those 103 was read against the round's source (`02-forward-audit.md` § Verification). The orchestrator graded 45 directly, one of them on the VM. Read-only agents graded 58, and the orchestrator re-read each batch's decisive lines.

After that pass:

- **1 Critical stands.** The cloud sign-in window's on-screen keyboard kills the window when ENTER is pressed, and DEL closes the keyboard instead of deleting. Both seats found it independently. It was proved on build 29 (4,768 Return events in one millisecond, the process gone) and is filed as #1522, with a fix prepared on `feature/m7-audit-fixes-20261129`.
- **7 Highs stand,** six from the seats and one found while verifying:
  - match removes scraped folders (F-D6-03);
  - folders of other tiers are offered as systems (F-D6-01, both seats);
  - Dolphin refuses a memory card upstream's launcher left (F-D2b-01, upstream fit);
  - DuckStation's RK3566 config link is gone (F-D2b-02, upstream fit);
  - CREATE FOLDERS refuses a fresh S3/MinIO folder at the default path (F-D7-06, VM run owed);
  - the Steam client extractor is pinned to one archive while the download follows a moving channel (F-D9b-02);
  - N-1: after a HARDCORE MODE change, the offline-achievements gate refuses the cloud sign-in window until reboot (VM run owed).
- **46 come down to Medium:** real, and bounded by a confirmation, a root-only caller, a rare trigger or a recovery. **47 to Low.** **6 are disagreed** with the artifact that settles them, among them F-D9c-01 (`OS_BUILD` is exported by `config/build-identity`) and F-D3d-01 (fixed by the proxy's patch 029, which the seat did not have in its sub-packet).
- **One release decision is open:** D-NET-012. The phone keyboard page carries the PIN and the provider's password over plain HTTP on the LAN. September's audit asked for a register row and none was written.

Nothing verified deletes a player's game saves or save states on a default path, and nothing verified sends a credential off the device by default. The deletions that stand are content behind the match's confirmation (scraped artwork; folders of other tiers). Three Medium paths expose a credential to someone on the same network or in a support bundle: the phone page (F-D6c-02), media downloads without peer verification (F-E4b-02), and the redaction's tails (F-D7-03).

The shape of what stands is the retrospective's (`03-retrospective.md` § 3.1). One safety idea has several copies that drift; success is reported over a no-op; and one admission gate has four clients and no way back short of a reboot.

**The recommendation:**

- Fix the Critical and the seven Highs on `feature/m7-audit-fixes-20261129` before the set is built (release step 4, then back to step 2). Each fix gets its VM proof, and the three owed VM runs come first.
- Fix the Mediums in the fork's own lanes in the same round where the fix is contained. Put the rest on the punch list with owners.
- Put D-NET-012 to Max with the punch list: TLS with a self-signed certificate, plain HTTP as a recorded trade, or no phone page.

## Acceptance-criteria scorecard

The spec for this scope is the rules and the register, so the scorecard is per packet: what each seat filed (Fable's sub-packets are summed into their packet), and what the reading left standing.

| Packet | GPT (C/H/M/L) | Fable (C/H/M/L) | Filed C+H | Stand at High or above | To Medium | To Low | Disagreed |
| --- | --- | --- | ---: | --- | ---: | ---: | ---: |
| dist-01 | 0/2/8/2 | 0/0/12/21 | 2 | -- | 2 | 0 | 0 |
| dist-02 | 1/1/7/0 | 0/3/18/45 | 5 | F-D2b-01 (H), F-D2b-02 (H) | 0 | 3 | 1 |
| dist-03 | 1/1/6/0 | 1/3/30/33 | 6 | F-D3-01 = F-D3a-01 (C, both seats) | 2 | 2 | 1 |
| dist-04 | 0/4/8/0 | 0/1/38/33 | 5 | -- | 2 | 3 | 0 |
| dist-05 | 2/8/11/1 | 0/2/32/37 | 12 | -- | 6 | 6 | 0 |
| dist-06 | 3/6/10/0 | 0/6/35/51 | 15 | F-D6-01 = F-D6a-01 (H, both seats), F-D6-03 (H) | 10 | 2 | 0 |
| dist-07 | 1/12/8/0 | 0/4/33/28 | 17 | F-D7-06 (H) | 5 | 11 | 0 |
| dist-08 | 6/7/6/1 | 0/6/26/36 | 19 | -- | 10 | 9 | 0 |
| dist-09 | 1/1/4/0 | 0/4/27/24 | 6 | F-D9b-02 (H) | 3 | 1 | 1 |
| es-01 | 0/1/9/0 | 0/2/33/46 | 3 | -- | 2 | 1 | 0 |
| es-02 | 0/2/11/2 | 0/2/26/44 | 4 | -- | 1 | 3 | 1 |
| es-03 | 0/0/12/4 | 0/0/37/51 | 0 | -- | 0 | 0 | 0 |
| es-04 | 0/2/9/1 | 0/2/27/34 | 4 | -- | 2 | 2 | 1 |
| es-05 | 0/1/6/0 | 0/1/34/40 | 2 | -- | 0 | 2 | 1 |
| es-06 | 0/1/11/0 | 0/0/25/38 | 1 | -- | 1 | 0 | 0 |
| es-07 | 0/2/4/0 | 0/0/11/12 | 2 | -- | 0 | 2 | 0 |
| **Total** | 15/51/130/11 | 1/36/444/573 | 103 | **C 1, H 6** (+ N-1 from verification) | 46 | 47 | 6 |

The "Disagreed" column overlaps "To Low": a disagreed item keeps a Low when a residue remains (F-D2c-01's test gap, F-E4b-01 and F-E5b-01 as upstream fit). F-D9c-01 has no residue. "Stand" counts defects, so the two items found by both seats are one row each.

## Code Quality Assessment

### Strengths

- **The prior audits' fixes hold.** All six of #596's are in the round by content, and #307's are in place except PL-001's rule in two listings (§ 3.6.5).
- **The fork's identity and wordlist are clean in the packets:** 0 wordlist hits, 0 credential-shaped lines, `pkgcheck` 0 failures over 97 recipes (each guard proven to fire first).
- **Hardening that held under a hostile reading:**
  - the Steam installer's transactional staging (F-D9-01 needs power loss in the writeback window);
  - `cloud_capture`'s retire path;
  - the proxy's lifecycle once patch 029 is in (F-D3d-01);
  - the settings archive's credential strip (F-D8-01 needs a hand edit pugixml never writes).
- **Many Criticals fell on reading,** because the fork's guards sit one call away from the line the seat read: the interface's read-back after `--set-systems` (F-D6-07), ES calling only `--selected` (F-D5-01), `--no-restart` on every reset (F-D8-13).

### Concerns

- **Copies that drift** (§ 3.1): `conf_valid` three times, listing tests twice, the reserved names only on the local side, the README exclusion only on the restore side.
- **Success over a no-op,** six instances in new code after September's rule.
- **The offline-achievements gate:** one terminal test, four clients, no recovery verb.
- **Statics and self-deleting workers in ES** (`sPlayThroughSend`, `ThreadedHasher`, `ThreadedScraper`).

### Complexity hotspots

- `projects/ROCKNIX/packages/network/rclone/sources/cloud_content_restore` (dist-06: 15 Critical/High filed, 2 stand).
- `cloud_backup`, `cloud_restore` and `cloud_capture` (dist-05 and dist-07: 29 filed, 1 stands, 11 Medium).
- `backuptool` and `chksysconfig` (dist-08: 19 filed, the most of any packet; none stands High, 10 Medium).
- The proxy's patch stack (023-039), read here only as applied; a sub-packet that holds one patch misreads it.
- `es-app/src/FileData.cpp`'s launch gate (F-E1c-01, F-E1c-02, F-E1-01).

## Cornerstone Conformance

### Findings (the rows of `03-retrospective.md` § 3.2)

| Rule | Verified breaks | Stand at High or above |
| --- | --- | --- |
| Guards must fail closed | F-D1-01, F-D6-02, F-D6a-02, F-D6-09 | -- |
| Success reported over a no-op | F-D5-07, F-D5-09, F-D6-07, F-D4d-01, F-D1-02 | -- |
| Outcome vocabulary | F-D6a-03, F-D4-02 | -- |
| Every change lands on devices with state | F-D2b-01 | F-D2b-01 |
| Least surprise | F-E4-02, F-D6-03, F-D7a-02 | F-D6-03 |
| Upstream fit | F-D2b-02, F-E4b-01, F-E5b-01, F-D8-07, P-01 | F-D2b-02 |
| Flow and visual evidence | F-D3-01 (no keyboard walk) | F-D3-01 |
| The rules' own accuracy | `handheld-evidence.md:63-67`, `rclone-cloud-sync.md:130-131` | -- |

## Spec Fidelity

### Aligned

- D-CLOUD-054 (a changed saves card refuses), D-SYS-003 (the hang policy), D-NET-017 (verification waived for media only), D-WORKFLOW-243 (no retirement retry), D-WORKFLOW-144/145 (the name and the wordmark), D-CLOUD-063 (capture never refuses): the code does what each row says. Where that hurts, it is § Diverged's question for the row, not a code defect (F-D7a-02, F-D8c-03, F-E4b-02, F-E1c-02).

### Diverged

- **D-CLOUD-110:** decided, not implemented (F-D5b-01).
- **D-NET-012:** open; the release would ship an undecided trade-off (F-D6c-02, F-D6d-01).
- **D-CLOUD-175:** the content scripts still assume the retired migration's layout (F-D6-01, F-D6a-02).

## Missing Artifacts

- A walk over the sign-in window's on-screen keyboard (#1522 owes it with the fix).
- VM runs: CREATE FOLDERS on MinIO at the default path (F-D7-06); N-1; N-2; a match over 1,000 files, and `rclone delete --max-delete` at the cap on the image's rclone (F-D6a-03).
- An upgrade-rehearsal seed carrying a raw Dolphin memory card (F-D2b-01).
- An RK3566 build, or a check of upstream's devices beyond our three (F-D2b-02).
- D-NET-012's row; doctest's `LICENSE.txt` (P-01).

## Risk assessment

| Risk | Where | Likelihood | Impact | Standing |
| --- | --- | --- | --- | --- |
| Signing in on the handheld kills the sign-in window | `cloud-signin-window.c` `on_key`/`osk_type` (F-D3-01) | high (ENTER on the on-screen keyboard, the handheld's way to type) | medium (the sign-in cannot finish on the device; the phone route works) | Critical, VM-proved, #1522 |
| Scraped artwork removed from the device by a match | `cloud_content_restore --match` (F-D6-03) | medium (any match where the cloud lacks screenshots, fanart, boxart, wheel, mix or maps) | medium (re-scrape; time and API quota) | High |
| Saves, screenshots or backups treated as a system and restored or matched | `cloud_content_restore` (F-D6-01) | low (needs a copied-up `roms` folder and the player choosing it) | high (match removes local folders of another tier) | High |
| Every GameCube and Wii launch refused after the update | `dolphin-save-paths` (F-D2b-01) | medium on upstream's Dolphin devices; the Nova already runs it | high (no game until files are moved by hand) | High, upstream fit |
| RK3566 builds of DuckStation break | `duckstation-sa` (F-D2b-02) | certain on RK3566 | medium (a build failure, caught by the first RK3566 build) | High, upstream fit |
| A fresh S3/MinIO cloud cannot be set up at the default path | `cloud_setup` (F-D7-06) | high for S3/MinIO users | medium (a different path works) | High, VM run owed |
| Fresh Steam installs fail once Valve changes its client list | `Install Steam.sh` (F-D9b-02) | certain, at an unknown date | medium (fails safe; needs an OS update) | High |
| A sign-in refused until reboot after a hardcore change | the proxy's toggle gate (N-1) | medium (an ordinary sequence) | medium (restart the device) | High, VM run owed |
| A credential seen on the LAN | the phone keyboard page (F-D6c-02) | low (an observer on the same Wi-Fi during an opt-in sign-in) | high (a provider password) | Medium; D-NET-012 open |

## Coverage boundary

- **Agent-graded rows rest partly on the agents' citations.** The orchestrator re-read each batch's decisive lines (02 names them), not every line an agent cited. Each Medium or High fix re-reads its own lines before the code changes.
- **The seats read diffs and rule files, not the tree.** Fable read sub-packets of at most 130 KB, so a fix in another sub-packet was outside its view. F-D3d-01 read patch 024 without patch 029. The orchestrator's reading closes such gaps only for Critical and High.
- **The 1,158 Medium and Low items are the seats' own severities, not verified individually.** The protocol's kill pass is for Critical and High. They are leads for the fix round, and the punch list carries only those a verified item points at.
- **Runtime evidence:** F-D3-01 on build 29. Four runs are owed once the `672a7c995f` build is off the machine: F-D7-06, N-1, N-2, and F-D6a-03 with the `--max-delete` behaviour. Until they run, those grades are "confirmed by reading". No device was touched (D-QA-015).
- **The proxy** was read as built: patches 023-039 applied to the cached `40201a2a` tarball (batches C and D).
- **The image's rclone (1.76.0) was not run** for F-D6a-03's count format; the host's 1.60.1 was, on scratch files.
- **Upstream's other devices are read, not built** (F-D2b-02 was found by reading).
- **Commit hygiene and the PR series are outside this audit:** the packets are range diffs, and the series is cut by content.
- **The vendored `doctest.h`** was read for its licence and version only.

## Finding Verification (Phase 4.5)

All 103 Critical and High seat items are in `02-forward-audit.md` § Verification, plus two the orchestrator found while verifying (N-1, N-2) and two primary findings from traces (P-01, P-03).

- **Verdicts,** over 104 graded rows (the 103 seat items, less F-D3a-01, which shares F-D3-01's row, plus N-1 and N-2):
  - 13 confirmed as described; a repeat of a re-graded GPT item keeps that item's lower severity;
  - 43 confirmed and re-graded;
  - 41 agreed and narrowed;
  - 6 disagreed with the artifact;
  - 1 lead (N-2, one VM run from settled).
- **Final severities:** 1 Critical (one defect, found by both seats), 7 High (six from the seats, one of them found by both, plus N-1), 46 Medium, 47 Low, 1 with no residue.
- **Method:**
  - The orchestrator graded 45 directly: GPT's dist-01 to dist-06, es-06 and es-07, and Fable's dist-02 and its repeats.
  - Read-only agents graded 58: GPT's dist-07 to dist-09 (28); GPT's es-01, es-02, es-04 and es-05 Highs with Fable's dist-03-c (8); and 22 of Fable's. Each section of 02 names the lines the orchestrator re-read. The rest of an agent's rows rest on its citations (§ Coverage boundary).
  - One item was proved on the VM (F-D3-01).
  - Ten of Fable's items repeat a GPT item (F-D3a-01 and nine more) and carry its grade.
