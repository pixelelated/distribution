# Second opinion — M7 release candidate

## 1. New findings

No additional defect is established by the embedded evidence beyond the findings and leads already indexed or named in verification.

## 2. Refutation of our findings

References **02**, **03**, and **04** identify the embedded reports, with their full paths and Facilitator-verified hashes recorded in §3. Unless otherwise specified, an ID below cites its matching row in **02, § Verification**. I reviewed those reports, not the underlying source tree or earlier blind-call outputs.

Two distinctions drive the proposed changes:

- A recovery at the next boot does not make a present false-success result truthful. Under the supplied severity rubric, silent failure reported as success is High.
- A legitimate operator running a support command is not equivalent to an attacker crafting input as root. Likewise, a menu being opt-in does not remove its credential boundary.

Repeated IDs below describe the same underlying defect and should not be counted twice.

### Build, achievements and capture

- **F-D1-01 — re-grade High.** The checked operation fails, but release provenance certifies “clean.” That is a false-success guard, not merely an uncommon build error. A separate mandatory gate rejecting failed dirty-state queries would justify the lower grade; the row identifies none. A readable HEAD does not establish a readable index.

- **F-D1-02 — re-grade High.** “The VM would not boot” is a possible downstream detection mechanism, not evidence that the build fails closed. Build 29 having its payload proves only the successful branch. The downgrade needs a mandatory negative-tested release gate that prevents publication after this installer reports success without copying the selected bootloader.

- **F-D2b-01 — agree, High.** The quoted upstream launcher can leave real memory cards, and the new helper refuses them. A migration that adopts those cards before launch would refute the finding; none is identified.

- **F-D2b-02 — agree, High.** An alternative recipe supplying the RK3566 configuration would refute the build failure. The row instead identifies an unconditional copy from the missing configuration path.

- **F-D3-01 — agree, Critical.** The reported build-29 trace settles the recursion claim, and the DEL observation independently establishes the second keyboard failure.

- **F-D3-02 — widen, retain Medium.** This is not confined to the toggle if the same admission point serves sign-in. The start failure returns an error, so the false-success rule does not apply; its frequency remains unmeasured. However, the suggested cleanup needs an additional proof: a timed-out `systemctl start --no-block` request is not itself proof that the owner never starts. Before clearing admission, establish that the unit is stopped or that a late owner cannot act on the retired operation.

- **F-D3c-01 — re-grade High.** Changing HARDCORE MODE through the menus after a completed operation is an ordinary sequence, not an exceptional input. The same cause is graded High as N-1 when its victim is sign-in. A terminal record independent of later preference changes would refute both findings; the quoted comparison does the opposite.

- **F-D4-02 — re-grade High.** A normal failed attempt suppresses the retry promised for the next connection. Playing another game or rebooting is a workaround, not fulfillment of that promise. A failure marker overriding `last-topup-attempt` would refute this; the row identifies no such path.

- **F-D4d-01 — agree, Medium, with the stated narrowing.** The established reach is `ctl refresh`, not an ES flow. Ignoring `cache_unlocks` returning `None` establishes the false completion; the separate allegation about patch-refresh failure should remain withdrawn because that function raises.

- **F-D5-03 — re-grade Low on the demonstrated reach.** The demonstration requires a deliberately constructed root-edited configuration. The row expressly says the setup writer cannot produce that construction and the settings archive does not carry this file. A supported writer admitting equivalent values would overturn this downgrade. The validator still needs correction, but the host proof does not establish a player-reachable command-execution boundary—or target-awk acceptance.

- **F-D5-04 — agree, Medium.** A recovery-copy failure followed by sourcing the rejected file is an operational defect. A checked replacement that aborts before `source` would refute it; the quoted chain has no failure branch.

- **F-D5-07 — re-grade High.** Failed journal creation or appends become a successful capture. Full storage is not crafted input, particularly alongside F-D5b-01’s storage growth. To justify Medium, show that an append failure reaches `RC` or stops the operation; the row explicitly says those writes are unchecked.

- **F-D5-09 — re-grade High.** The folder-emptiness test does not establish that any uploadable archive exists. Reporting the settings phase completed when its archive list is empty is the supplied rubric’s false-success case. A guard on that actual list would refute it; no such guard is identified.

- **F-D5-10 — re-grade High.** Relinking a connection under its existing name is a supported operation, and the stale marker silently suppresses the first settings backup to the new account. This is not merely a cache-efficiency issue. A stable account identity in the marker, or reliable invalidation on every relink, would refute it; the row finds neither.

- **F-D5b-01 — re-grade High.** “One copy per claimed path” limits versions, not storage consumption. The reported behavior affects ordinary game exits even with cloud sync disabled, and the cited replacement policy, D-CLOUD-110, is unimplemented. A warning at 256 MiB is not a bound. An implemented publication/eviction policy or cloud-off admission guard would defeat this conclusion; the row identifies neither.

### Content, phone and setup

- **F-D6-01 — widen the conclusion, retain High.** The finding supports rejection of reserved roots at every entry point. It does **not** support the executive summary’s broad assurance about saves merely because extension-matched files are excluded. To establish that assurance, identify the complete save/state naming contract and show that every affected path is protected. Conversely, the packet does not provide a concrete unprotected save filename sufficient for me to assert Critical save loss.

- **F-D6-02 — narrow, retain Medium provisionally.** The fail-open code shape is established; a real image/backend producing entries with these accepted failure codes is not. The row itself says normal rclone 3/4 results do not carry entries for this operation. Keep that reachability qualification. The player’s confirmation cannot establish that the underlying listing succeeded.

- **F-D6-03 — agree, High.** The ordinary ES invocation is ROM-only, and the reported protection list omits media directories named elsewhere in the same script. A common filter covering those names would refute the finding; the row expressly says it is not passed.

- **F-D6-05 — agree, Medium.** The single failed probe followed by `sent = ""` explains duplication without requiring a second browser field reset. A field-generation check preserving delivery history across mere transport failures would refute it; none is described.

- **F-D6-06 — re-grade High.** “Already matches” is false when an entire selected local system is absent. Keeping folders on one deletion route does not establish that all supported starting states contain them. The downgrade would require an explicit match contract excluding absent local systems; the row instead treats this as an erroneous successful outcome.

- **F-D6-08 — re-grade High.** Advancing delivery history before acknowledgment silently records failed input as delivered. This is the false-success condition, not just a recoverable typing inconvenience. An acknowledgment/replay protocol would refute it; `.catch(function () {})` and the immediate `sent = v` do not provide one.

- **F-D6-09 — re-grade High.** An unsuccessful BIOS discovery is converted into successful completion of a tier that includes BIOS. The discovery failure can be transient, but the resulting success is still false. A tri-state result distinguishing absent from unreadable would refute the finding; the row describes a Boolean that discards status.

- **F-D6a-01 — widen, retain High.** Same disposition and evidentiary limit as F-D6-01. This is a duplicate, not another independent loss mechanism.

- **F-D6a-02 — re-grade High.** CREATE FOLDERS itself manufactures the evidence that defeats the empty-cloud safeguard. That is a supported menu sequence, not an unusual foreign layout. The final deletion confirmation does not repair the invalid prerequisite, and F-D6a-03 separately undermines reliance on its count. A substantive-content test excluding setup artifacts and empty directories would refute this; the cited test accepts them.

- **F-D6a-03 — narrow, retain Medium pending target evidence.** The parser is suspect, but the exhibited output is from rclone 1.60.1, not the image’s 1.76.0. Preserve that distinction. The reported `--max-delete` value also means the packet does not establish deletion beyond the displayed count. Both target formatting and termination at the cap still need execution evidence.

- **F-D6c-01 — re-grade High.** This combines F-D6-05 and F-D6-08. The unacknowledged-delivery half warrants High; the probe-reset half remains Medium. Neither should be counted again separately in a defect total.

- **F-D6c-02 — re-grade Critical under the supplied credential-disclosure criterion.** The normal phone-input flow puts a provider password on an unauthenticated, unencrypted LAN connection. An observer must actually be able to observe that traffic; mere Wi-Fi membership is not sufficient proof of interception. But requiring that attacker capability does not turn the caller into a root-crafted case. Encryption with authenticated server identity, or keeping provider secrets out of this route, would refute the exposure; the row describes neither. Disclosure and opt-in can support a risk-acceptance decision, not a lower technical severity.

- **F-D6d-01 — re-grade Critical.** Same defect, reasoning and falsifier as F-D6c-02. Moving the PIN into a header does not address it.

- **N-1 — agree, High, still runtime-unverified.** The recorded inclusion of hardcore preference in terminal-state comparison supports the ordinary menu sequence. A comparison excluding that preference, or reconciliation before browser admission, would refute it; the reported applied-tree reading rules out both. The VM result remains owed.

- **F-D7-02 — re-grade Low on the demonstrated reach.** Same reasoning and target-verification limit as F-D5-03. Do not count the three validator copies as three distinct security boundaries.

- **F-D7-03 — narrow, retain Medium.** The scratch example proves incomplete redaction of a valid value shape. It does not by itself demonstrate a complete credential reaching an exported bundle. The row asserts launch-log and bundle reach without exhibiting a producer-to-export trace. Correctly escaping every producer, or a downstream scrub before export, could narrow that reach; neither is established here.

- **F-D7-06 — agree, High, conditional on the reported backend behavior.** If the image’s missing-key `cat` returns a handled nonzero status, the default-path failure may not reproduce. The packet supplies a rule-file statement, not that target run. Keep the blocker and perform the run before declaring the behavior settled.

- **F-D7-07 — re-grade High.** The row identifies a legal, preserved path containing saves that startup restore reports as empty. That is silent false success. A migration or enforced precondition eliminating this path shape before restore would refute it; none is identified.

- **F-D7a-02 — agree, Medium.** The refusal is deliberately safe, but a shell-only recovery remains a real console-flow limitation. A reachable, confirmed on-device acceptance action would refute the usability finding; the row says none calls the acceptance verb.

- **F-D7c-01 — narrow, retain Medium.** Same disposition as F-D7-03. The additional rest-of-line credential names strengthen the parser concern, not proof of a particular exported secret.

### Settings, launch and installers

- **F-D8-02 — agree, Medium with all prerequisites retained.** This requires supported-but-manual configuration changes plus an old private snapshot under the newly covered tree. It is not a default-folder finding. Persistent exclusion of all historical private snapshot roots would refute it; exclusion of only the current backup root would not.

- **F-D8-03 — re-grade High.** Boot silently accepts a cut configuration and destroys a complete recovery candidate. “An old writer was interrupted” is an upgrade state the project explicitly supports, not a crafted archive. Critical would require establishing that the deleted temporary holds otherwise unrecoverable values; the packet does not settle the remaining copies. It does establish more than an uncommon, visibly reported failure.

- **F-D8-04 — re-grade Critical.** This is a crash-consistency defect involving the player’s pre-restore settings, not merely reconstructible installation files. A seconds-long window and a power-cut trigger do not establish recoverability. The lower grade needs a complete, independently durable pre-restore copy and recoverable marker before extraction begins. The row instead says neither has been flushed.

- **F-D8-06 — re-grade Critical.** An unsanitized archive retained from public ROCKNIX is a supported upgrade input, not a crafted one. Uploading it during ordinary backup crosses the very boundary the credential strip is intended to enforce. “The owner’s cloud” does not make omitted credentials acceptable there. Quarantine or sanitization of **every** upload candidate would refute this; quarantining one named archive does not.

- **F-D8-08 — re-grade High.** A game launch during a menu-driven toggle transition can leave all later launches refused until reboot. That is an ordinary concurrency boundary with a session-wide consequence. A terminal cancellation of the claimed-but-unlaunched ticket would refute it; the row identifies no such completion.

- **F-D8a-01 — re-grade Critical.** Same crash-consistency defect and falsifier as F-D8-04. The separate filesystems make durability ordering more important, not less.

- **F-D8a-02 — agree, Medium.** The supported configuration grammar and the boot/shutdown validator disagree. The manual-edit prerequisite limits reach, but comments are not a malicious payload. Normalizing with the same grammar before validation would refute the loss scenario; the row describes validation before that protection can help.

- **F-D8b-01 — re-grade High.** Same launch-admission defect as F-D8-08, with the additional reported `begin` failure paths. Fix all paths that establish ownership before a fallible operation, not just the toggle race. Cleanup must distinguish a proven unlaunched operation from an ambiguously started one.

- **F-D8c-02 — re-grade High for the fork-added unkeyed path.** ENABLE WI-FI and restore relinking are normal menu routes; a currently unreachable saved network is ordinary input. Recreating a profile on a later successful toggle is recovery, not rollback of this failed attempt. Preserving the previous profile until the new attempt succeeds would refute the defect. The inherited keyed path should remain separately identified as upstream behavior.

- **F-D8c-03 — widen, retain Medium.** There are two distinct concerns: a forced reboot after a long storage stall, and a platform policy whose promised evidence is unavailable on several kernels. D-SYS-003 accepting panic does not settle either risk. A demonstrated safe timeout for supported storage and a working persistence path on every enabled target would narrow them; the packet supplies neither. It also does not establish how often normal I/O reaches 120 seconds.

- **F-D9-02 — re-grade High.** The identified missing ancestor is a valid first-install state, and the installer invalidates its own plan while preparing that state. “Run it again after the long download” does not make a first-install failure uncommon. A guaranteed image invariant that the ancestor already exists would justify narrowing; the row does not provide one.

- **F-D9a-01 — agree, Medium.** The old environment is retained and failure is reported. The packet lacks a supported-link/extraction budget showing that this defeats ordinary installations, so High is not established. A progress-based download limit and separate extraction bound address the identified mechanism.

- **F-D9b-01 — agree, Medium, but do not describe the hold as recovery.** A hard interruption is the necessary trigger, and the old installation is not shown lost. Nevertheless, a durable state with no retirement path is a permanent retry refusal. A later-run reconciliation of the interrupted transfer would refute it; `starts == stops` alone cannot provide that.

- **F-D9b-02 — agree, High.** A fixed member set and a moving source are incompatible contracts. The certainty is conditional: installs fail **when the relevant archive attributes change**, not at a date demonstrated here. A permanently pinned manifest/archive pair would refute this mismatch; the reported fetch does not pin one.

### EmulationStation

- **F-E1c-01 — re-grade High.** The second leak path does not require a process surviving SIGKILL: declining an ordinary BIOS or format warning leaves permission for a later launch. That invalidates the rarity argument based on the first path. A reset on every abandoned launch, or permission bound to that launch’s options and transfer, would refute it; the static is not so bound.

- **F-E1c-02 — agree, Medium pending latency evidence.** The three-second overrun rate is unknown, so common-path frequency is not established. The next startup sync recovers saves, not the discarded session bookkeeping or the current boot’s launch availability. A later reconciliation path would refute those persistent consequences; the cited no-retry contract supplies none.

- **F-E2b-01 — re-grade High.** A normal lookup-only pass starts self-deleting workers before their instance is safely installed. The scheduling window is part of ordinary execution, not an unusual external input. A start barrier or lifetime lock spanning construction, `saveFile()` and installation would refute the race; the cited ordering provides no such protection. Critical crash frequency is not established by this packet, but Medium understates the reported use-after-free and dangling-instance outcomes.

- **F-E4-02 — re-grade High.** BACK during an asynchronous menu operation is normal use. It silently loses a consequence the accepted confirmation promised. The continued presence of a manual setting is a workaround. A page-independent completion handler performing the promised change would refute this; the row says closing the page loses it.

- **F-E4b-02 — re-grade Critical on the row’s stated credential flow.** If the media URLs carry the reported developer and user credentials, disabling peer verification allows an active intermediary to receive them during a normal scrape. “Narrower than upstream” and “D-NET-017 decided it” do not refute that exposure. Credential-free media requests or authenticated TLS would. The packet asserts the secret-bearing URL behavior rather than exhibiting a concrete URL/call trace; that premise still needs source evidence.

- **F-E6-01 — re-grade Low on the demonstrated reach.** The parser counterexample is real, but the concrete whole-quoted emitter traced in the row uses non-logging `GetShOutput`. Naming other logging sinks is not a producer-to-sink trace. Show this argument shape reaching `runSystemCommand` or the relevant Debug logging before counting an exposed credential. Without that, the established result is a latent masking/test defect.

### Low or disagreed dispositions that need reopening

- **F-D7-04 — re-grade Medium.** It is explicitly the same rejected-file recovery defect as F-D5-04. Both need a refused configuration plus failed replacement. The packet identifies no reach or consequence difference supporting Low for this copy.

- **F-D6-07 — re-grade Medium.** Interface read-back prevents the immediate continuation, but it does not restore the previously committed selection. The partial file remains for later readers. A rollback or checked atomic publication would refute that residual defect; an accurate refusal dialog alone does not.

- **F-D4-03 — re-grade High.** An unreadable index is acknowledged as a successful empty result and can clear pending work. A future startup index is not evidence that this acknowledgment was correct—or that it repairs the unreadable source. Error propagation without acknowledgment would refute the finding.

- **F-D8-10 — re-grade Medium.** The legitimate support collection route includes sealed save data in a bundle intended for another person. Running that tool as root does not make its recipient trusted or its contents expected. Excluding the data subtree before collection would refute this; the row says it is recursively copied. The packet does not establish that those saves contain credentials, so Critical is not justified.

- **F-E4-01 — disagree with closure at Low; reopen the lifetime question.** Millisecond timing and upstream origin do not prove that `stop()` cannot touch a destroyed worker. **03 §3.1** describes a self-deleting worker reached through a raw instance pointer, while the verification row reduces the consequence to SKIPPED without presenting a lifetime-exclusion argument. Serialization of pointer lookup, call and destruction could refute the memory-safety allegation. That proof is missing; I cannot assign its final runtime severity from this packet.

- **F-E5-01 — re-grade Medium.** N-2 supplies a reported in-session reload path, so “the cited callers reboot” no longer disposes of retained deleted keys. The eventual saved-profile deletion remains unproved, but reload retaining absent values is already a runtime correctness issue. Clearing the old store or explicitly adopting removed values would refute it.

- **F-D9-01 — re-grade Medium, not Critical on this evidence.** Even accepting “rerunning recovers,” an interrupted installation requiring repair is not a style or documentation defect. The packet does not establish loss of unique player data, so reconstructible runtime damage should not inherit the settings-restore Critical grade. The asserted rerun recovery still needs its actual journal/replacement trace.

- **P-03 — re-grade Medium.** A retained proof poisoning a later startup-game choice after downgrade or restore is an uncommon supported-state failure, not just wording. A reseal or removal of the stale proof before comparing the new command would refute it; the row says the old proof instead causes refusal.

### Conclusions that should change

**04’s executive claim that nothing verified sends a credential off the device by default is too broad for an in-place-update audit.** F-D8-06 describes ordinary upload of an unsanitized retained archive. The default scraper verification exception is also not the phone page’s separate opt-in trade-off. Any “default” assurance must distinguish a pristine installation from supported retained state and identify the exact credential flow being excluded.

Likewise, **“aligned with a decision” and “safe enough to release” are separate conclusions**. D-NET-017 and D-WORKFLOW-243 can explain intentional behavior without refuting its security or availability consequence.

For D-NET-012, “use a self-signed certificate” is incomplete remediation unless the phone authenticates that certificate or key. Merely teaching the player to bypass certificate warnings does not establish protection against an active intermediary.

## 3. What I could not judge from the packet

- **The underlying source and caller coverage.** I could compare the reports’ arguments, but could not independently verify assertions such as “no other caller,” “no writer emits this,” or “all composers propagate failure.” The distribution and ES trees, applied proxy sources, and full blind finding bodies were not embedded.

- **The outstanding target behavior.** F-D7-06, N-1, N-2, and F-D6a-03—including `--max-delete` termination—remain without the reported target runs. The host rclone result is not image evidence. F-D3-01 is the only reported VM proof, and its original logs were not embedded.

- **Crash-consistency recovery coverage.** The packet identifies absent durability barriers, but does not expose every retained copy, journal transition and reboot recovery path. That particularly limits the sole-copy conclusion for F-D8-03 and the “rerunning recovers” conclusion for F-D9-01. A process kill alone would not establish power-loss durability.

- **Worker lifetime synchronization and ambiguous service starts.** The full `ThreadedScraper` destruction/`stop()` protocol is missing. So is the proof that a late lifecycle owner cannot act after a timed-out start request is retired. These are necessary to close the allegation or approve the proposed cleanup, respectively.

- **Concrete credential flows.** I need a secret-free reproducer using sentinel values for the ScreenScraper media URL flow, a production-emitter trace for shell redaction, and the upload-selection trace for retained unsanitized archives. The reports state relevant behavior; they do not embed these artifacts. F-E6-01 expressly lacks a logging producer.

- **The unverified Medium/Low bodies.** Their titles cannot support a new verified severity. Source review is especially warranted for the indexed delete-then-copy alias case **F-E2a-09**, freed chooser **F-E3c-01**, restore-exclusion spelling case **F-D8a-06**, and unbounded image decompression **F-D3-06**. These are existing leads, not new findings or independently confirmed defects.

- **P-01 and the governing documents.** The embedded **02** contains P-03 but no P-01 verification entry. **03/04** assert a missing doctest licence file, but the vendored header, accompanying files and licence obligation are not available here. The decision register and rule files are also available only through the reports’ quotations, not as embedded sources.

**Orchestrator action:** supply those missing sources or attach the corresponding targeted evidence before treating these boundaries as closed. Nothing in this response represents a filesystem reread, a recomputed hash, or an independently executed test.

### `corpus.provenance.json` — supplied content, not written to disk

The labels used above correspond to the arrays below in the same order.

```json
{
  "source_labels": [
    "02",
    "03",
    "04"
  ],
  "source_file_paths": [
    "/workspace/repos/rocknix/docs/audits/2026_11_29-milestone-m7-release-candidate/02-forward-audit.md",
    "/workspace/repos/rocknix/docs/audits/2026_11_29-milestone-m7-release-candidate/03-retrospective.md",
    "/workspace/repos/rocknix/docs/audits/2026_11_29-milestone-m7-release-candidate/04-analysis.md"
  ],
  "source_file_hashes": [
    "438aa5dd2d1483fd305b6cf791ae1548714e086c191f217a5904c6938ffb9809",
    "6528df18573fdbe68fe951e6a57077dfaf5cbf6cf45eca4b6bc5b596d39764f0",
    "483a241b327aaad99e883f47e05ba86e0009f884107daeb493d82637e7f2f1c1"
  ],
  "hash_algorithm": "sha256",
  "hash_verification": "Verified by the Council Facilitator at embed time; not independently recomputed by this reviewer.",
  "manifest_read_timestamp_utc": "2026-11-29T09:10:57Z",
  "access_method": "Embedded source contents supplied in the prompt.",
  "filesystem_access": false,
  "independent_file_reread": false,
  "independent_hash_computation": false,
  "independent_test_execution": false,
  "missing_sources": [
    "Underlying distribution source tree at ab3dc40407 and EmulationStation source tree at 3582ac97ce, including complete callers and applied proxy sources.",
    "Full original blind-review finding bodies and packet diffs.",
    "Original VM proof logs and outstanding image-level runtime evidence.",
    "Complete crash-recovery, worker-lifetime and lifecycle-owner implementation traces.",
    "Concrete credential producer-to-sink and retained-archive upload traces.",
    "Decision register and governing rule files beyond the quotations in the embedded reports.",
    "P-01 verification entry and vendored doctest licensing artifacts."
  ]
}
```