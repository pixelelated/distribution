# Forward Audit — the M7 release candidate `ab3dc40407`, everything of ours going upstream (D-QA-071)

**Auditor:** Code Auditor skill, milestone tier (orchestrator: Claude Opus 5.5, `claude-opus-5-5`, OS coordination; the seats: `openai/gpt-6-astra` at max and `anthropic/claude-fable-5.2` at xhigh, through the council Facilitator on OpenRouter)
**Date:** 2026-11-29 (blind calls dispatched 05:03 UTC; Fable's last call ended 08:49:57 UTC)
**Subject:** the distribution's upstream-bound diff (`0f4806b59b..ab3dc40407`, 375 files) and the EmulationStation fork's (`1e0e53678..3582ac97ce`, 254 files), read as 16 packets (`seats/manifest.json`)
**Spec:** the rule files embedded in each packet; M7's milestone body and the register rows its changes cite (`01-research-notes.md` § 1.1)

---

## How this phase was run

Each packet's diff went to both seats blind, neither seeing the other or any verdict of ours, with the rules it is judged by (`seats/<packet>.brief.md`). Each seat returned findings in the punch-list shape: severity, where, what, failure scenario, evidence, fix, confidence. It also returned an upstream-fit section and a coverage boundary.

- **GPT-6 Astra** read the 16 packets whole: 16 calls, each `outcome=success` with the served model from the provider response and effort verification PASS (`seats/<packet>-gpt.md` and their provenance).
- **Fable 5.2** read dist-01 whole. It could not finish the other packets whole: three of four full-size attempts spent its 128,000-token ceiling on reasoning. So it read them as 49 sub-packets of at most 130 KB of diff (`seats/claude/`; split by file, then by hunk, then by line, with a strict reassembly check). All 50 outputs name `anthropic/claude-fable-5.2`, served by Anthropic, finish `stop`, and each output hash matches its record.

The orchestrator's part is Phase 4.5. Every Critical and High item from either seat is read against the round's source at `ab3dc40407` (and ES `3582ac97ce`), its callers traced and its trigger weighed. Where reading cannot settle runtime behaviour, it is run on the VM. Some items were graded by read-only agents whose cited lines the orchestrator re-read: GPT's dist-07 to dist-09 and EmulationStation items, and 22 of Fable's. § Verification names the batch for each.

Medium and Low items are indexed below with the seats' own severities and are **not individually verified**. They are leads for the punch list and the fix round, and they sit on the coverage boundary (`04-analysis.md`).

## Findings index (the seats' own severities; unverified until § Verification)

Generated 2026-11-29 08:55 UTC from all 66 seat outputs (`/workspace/tmp/rocknix-session/audit-m7-collect.py --table`). GPT: 207 findings (15 Critical, 51 High, 130 Medium, 11 Low). Fable: 1,054 (1 Critical, 36 High, 444 Medium, 573 Low). 1,261 in all. Fable's ids carry the sub-packet letter (`F-D5a-01`); GPT's do not (`F-D5-01`). The exception is dist-01, which Fable read whole: its ids are `F-D1-NN`, the same shape as GPT's, and the seat column tells them apart (both seats have an `F-D1-10`, for example).

| packet | seat | id | sev | category | title |
|---|---|---|---|---|---|
| dist-01 | gpt | F-D1-01 | High | Build/packaging | A failed dirty-state query is represented as a clean build |
| dist-01 | gpt | F-D1-02 | High | Build/packaging | Missing selected bootloader files still report installation completed |
| dist-01 | gpt | F-D1-03 | Medium | Concurrency | Docker invocations overwrite and remove each other’s environment file |
| dist-01 | gpt | F-D1-04 | Medium | Build/packaging | Overriding the container image leaves its provenance pinned to another image |
| dist-01 | gpt | F-D1-05 | Medium | Concurrency | VM startup checks paths without retaining ownership of them |
| dist-01 | gpt | F-D1-06 | Medium | Correctness | UTM export can replace its own input disk |
| dist-01 | gpt | F-D1-07 | Medium | Concurrency | An atomic ZIP publication does not provide a consistent disk snapshot |
| dist-01 | gpt | F-D1-08 | Medium | Test gap | The offline changelog fixture inherits live credentials and Git repository selectors |
| dist-01 | gpt | F-D1-09 | Medium | Test gap | The canonical UTM configuration omits the Linux launcher’s watchdog |
| dist-01 | gpt | F-D1-10 | Medium | Security | Provider content is built to run without WebKit’s sandbox |
| dist-01 | gpt | F-D1-11 | Low | Player text | Newly generated UTM bundles ship the retired player-facing name |
| dist-01 | gpt | F-D1-12 | Low | Documentation | Headless documentation incorrectly implies software-only graphics |
| dist-02 | gpt | F-D2-01 | Critical | Data loss | First-run QEMU cleanup deletes modified retained configuration |
| dist-02 | gpt | F-D2-02 | High | Build/packaging | PPSSPP can package an HTTP error response as its cheat database |
| dist-02 | gpt | F-D2-03 | Medium | Build/packaging | MangoHud still fetches an undeclared dependency during configuration |
| dist-02 | gpt | F-D2-04 | Medium | Convention | The libatomic architecture decision violates the supplied late-binding rule |
| dist-02 | gpt | F-D2-05 | Medium | Correctness | Invalid firmware-config ports are converted into valid but unintended ports |
| dist-02 | gpt | F-D2-06 | Medium | Correctness | Rotation-table lexers treat continued C comments as live declarations |
| dist-02 | gpt | F-D2-07 | Medium | Correctness | Reapplying a saved RGB preset discards the newly selected LED brightness |
| dist-02 | gpt | F-D2-08 | Medium | Correctness | Any listener on port 8080 is accepted as a usable achievements proxy |
| dist-02 | gpt | F-D2-09 | Medium | Test gap | Xemu’s VM seed selects the backend that the packet says is unavailable |
| dist-03 | gpt | F-D3-01 | Critical | Correctness | On-screen Enter re-enters the keyboard command handler |
| dist-03 | gpt | F-D3-02 | High | Concurrency | A submission that never starts its owner blocks subsequent operations indefinitely |
| dist-03 | gpt | F-D3-03 | Medium | Security | Script-initiated navigation bypasses the authentication host boundary |
| dist-03 | gpt | F-D3-04 | Medium | Security | Debug instrumentation records password keystrokes |
| dist-03 | gpt | F-D3-05 | Medium | Correctness | PNG validation accepts files that are not PNG images |
| dist-03 | gpt | F-D3-06 | Medium | Resource | Image validation performs an unbounded decompression allocation |
| dist-03 | gpt | F-D3-07 | Medium | Correctness | Popup activation can suppress the automatic keyboard for a new field |
| dist-03 | gpt | F-D3-08 | Medium | Resource | ZIP staging returns ROM-sized storage consumption to RAM-backed temporary storage |
| dist-04 | gpt | F-D4-01 | High | Correctness | A partial after-index top-up loses its continuation |
| dist-04 | gpt | F-D4-02 | High | Correctness | A failed recent-games attempt suppresses its own retry |
| dist-04 | gpt | F-D4-03 | High | Correctness | Unreadable index files become an empty successful listing |
| dist-04 | gpt | F-D4-04 | High | Correctness | Image verification reports success after repair fails |
| dist-04 | gpt | F-D4-05 | Medium | Correctness | An exited helper bypasses the close-observation retry budget |
| dist-04 | gpt | F-D4-06 | Medium | Correctness | Image-only work has no automatic continuation |
| dist-04 | gpt | F-D4-07 | Medium | Correctness | Successful scan exits can omit required image work |
| dist-04 | gpt | F-D4-08 | Medium | Correctness | An unreadable ready count is reported as zero |
| dist-04 | gpt | F-D4-09 | Medium | Correctness | An uncommitted verification cursor counts as a successful slice |
| dist-04 | gpt | F-D4-10 | Medium | Resource | The top-up deadline can be extended by a clock correction |
| dist-04 | gpt | F-D4-11 | Medium | Concurrency | Summary rows are read from different SQLite snapshots |
| dist-04 | gpt | F-D4-12 | Medium | Correctness | A newline in a ROM filename is silently treated as a missing game |
| dist-05 | gpt | F-D5-01 | Critical | Security | Explicit content-backup arguments escape the content boundary |
| dist-05 | gpt | F-D5-02 | Critical | Data loss | Replacement-history pruning purges directories without establishing ownership |
| dist-05 | gpt | F-D5-03 | High | Security | Accepted configuration assignments can execute commands through ceiling arithmetic |
| dist-05 | gpt | F-D5-04 | High | Security | Failed configuration recovery falls through to sourcing the rejected file |
| dist-05 | gpt | F-D5-05 | High | Concurrency | Corrupt-manifest quarantine can remove another capture’s successful commit |
| dist-05 | gpt | F-D5-06 | High | Concurrency | Reusing an old seal races with stage garbage collection |
| dist-05 | gpt | F-D5-07 | High | Correctness | Failed operation-journal writes can be reported as a successful capture |
| dist-05 | gpt | F-D5-08 | High | Correctness | New helper lookups break the documented Tools symlink invocation |
| dist-05 | gpt | F-D5-09 | High | Correctness | A nonempty settings directory with no uploadable archives is stamped completed |
| dist-05 | gpt | F-D5-10 | High | Correctness | The settings upload cache is not bound to connection identity |
| dist-05 | gpt | F-D5-11 | Medium | Correctness | Capture cannot read supported quoting and comments in SAVESPATH |
| dist-05 | gpt | F-D5-12 | Medium | Correctness | Skipped or failed duplicate cleanup restores last-assignment behavior |
| dist-05 | gpt | F-D5-13 | Medium | Upgrade path | Legacy root-based saves configurations cannot be repaired through the folder API |
| dist-05 | gpt | F-D5-14 | Medium | Correctness | A usable LAN cloud is rejected when there is no default route |
| dist-05 | gpt | F-D5-15 | Medium | Resource | Progress tracing is unbounded and its setup failure disables the stall guard |
| dist-05 | gpt | F-D5-16 | Medium | Correctness | The separate game-list pass bypasses conflict exclusions |
| dist-05 | gpt | F-D5-17 | Medium | Resource | Credential reads bypass the bounded regular-file reader |
| dist-05 | gpt | F-D5-18 | Medium | Correctness | A connection named DEFAULT is interpreted as INI defaults |
| dist-05 | gpt | F-D5-19 | Medium | Correctness | --unlink errors do not affect the result or durable stamp |
| dist-05 | gpt | F-D5-20 | Medium | Correctness | Correcting the clock can immediately discard new retirement records |
| dist-05 | gpt | F-D5-21 | Medium | Concurrency | Signal cleanup releases the transfer lock without proving the child stopped |
| dist-05 | gpt | F-D5-22 | Low | Documentation | Help output runs through the remainder of the script |
| dist-06 | gpt | F-D6-01 | Critical | Data loss | Content operations accept directories owned by the saves and settings tiers |
| dist-06 | gpt | F-D6-02 | Critical | Data loss | A failed nonempty listing can authorize deletion of a whole system |
| dist-06 | gpt | F-D6-03 | Critical | Data loss | Match ignores media mode and can delete excluded artwork or ROMs |
| dist-06 | gpt | F-D6-04 | High | Upgrade path | Older scrub stamps prevent remediation of previously retained credential fragments |
| dist-06 | gpt | F-D6-05 | High | Correctness | A transient phone probe failure retypes already delivered credentials |
| dist-06 | gpt | F-D6-06 | High | Correctness | Match reports success without restoring systems missing locally |
| dist-06 | gpt | F-D6-07 | High | Correctness | Saving a system selection can publish a partial file and still print OK |
| dist-06 | gpt | F-D6-08 | High | Correctness | Failed phone input requests silently advance delivery history |
| dist-06 | gpt | F-D6-09 | High | Correctness | BIOS discovery errors are silently converted into omission |
| dist-06 | gpt | F-D6-10 | Medium | Resource | Failed or cancelled authorization startup can leave its child running |
| dist-06 | gpt | F-D6-11 | Medium | Resource | The inactivity guard retains an unlimited progress trace in tmpfs |
| dist-06 | gpt | F-D6-12 | Medium | Correctness | Missing Sway produces an uncaught cleanup exception |
| dist-06 | gpt | F-D6-13 | Medium | Correctness | Network readiness does not enforce its advertised wait bound |
| dist-06 | gpt | F-D6-14 | Medium | Correctness | Scan advertises artifacts that restore explicitly excludes |
| dist-06 | gpt | F-D6-15 | Medium | Correctness | The game-list pass bypasses conflict exclusions |
| dist-06 | gpt | F-D6-16 | Medium | Correctness | Pipe characters in filenames corrupt scan comparisons |
| dist-06 | gpt | F-D6-17 | Medium | Correctness | Phone Backspace ignores the caret and selected text |
| dist-06 | gpt | F-D6-18 | Medium | Concurrency | Wait reports completion even when the gamepad remains grabbed |
| dist-06 | gpt | F-D6-19 | Medium | Correctness | Readiness classification omits the stated N64 save-directory rule |
| dist-07 | gpt | F-D7-01 | Critical | Data loss | Partial-file cleanup deletes unowned files outside the transfer allowlist |
| dist-07 | gpt | F-D7-02 | High | Security | Accepted configuration can execute commands through arithmetic expansion |
| dist-07 | gpt | F-D7-03 | High | Security | Credential redaction leaves valid secret suffixes visible |
| dist-07 | gpt | F-D7-04 | High | Security | Failed configuration recovery falls through to sourcing the rejected file |
| dist-07 | gpt | F-D7-05 | High | Correctness | Card identity reads a different path from the restore |
| dist-07 | gpt | F-D7-06 | High | Correctness | An absent layout marker is rejected on the documented MinIO path |
| dist-07 | gpt | F-D7-07 | High | Correctness | Relative bucket-root saves are falsely reported as empty |
| dist-07 | gpt | F-D7-08 | High | Concurrency | The transfer lock can disappear while its writer is still running |
| dist-07 | gpt | F-D7-09 | High | Upgrade path | The rules migration activates previously shadowed rules |
| dist-07 | gpt | F-D7-10 | High | Upgrade path | Damaged rules are replaced with plausible defaults instead of recovered |
| dist-07 | gpt | F-D7-11 | High | Correctness | A failed custom-rule read is hidden by a later successful echo |
| dist-07 | gpt | F-D7-12 | High | Upgrade path | Upgrade appends convert torn settings into apparently whole settings |
| dist-07 | gpt | F-D7-13 | High | Upgrade path | The opening scan fails to nominate an undated legacy backup |
| dist-07 | gpt | F-D7-14 | Medium | Concurrency | PID locks identify the parent rather than a Bash subshell holder |
| dist-07 | gpt | F-D7-15 | Medium | Correctness | Acquiring a settings lock replaces the caller’s traps |
| dist-07 | gpt | F-D7-16 | Medium | Upgrade path | The one-time copy migration also overrides later fresh-install choices |
| dist-07 | gpt | F-D7-17 | Medium | Correctness | Cloud scanning rejects an IPv6-only network |
| dist-07 | gpt | F-D7-18 | Medium | Correctness | SQLite sidecars remain in the saves payload |
| dist-07 | gpt | F-D7-19 | Medium | Resource | A progressing deliberate transfer grows an unbounded tmpfs trace |
| dist-07 | gpt | F-D7-20 | Medium | Resource | Settings restore recursively reads other devices before selecting its archive |
| dist-07 | gpt | F-D7-21 | Medium | Correctness | Settings writers allow a value to create additional records |
| dist-08 | gpt | F-D8-01 | Critical | Security | Valid XML quoting bypasses settings credential stripping |
| dist-08 | gpt | F-D8-02 | Critical | Security | Changing the backup folder exposes old private snapshots to collection |
| dist-08 | gpt | F-D8-03 | Critical | Data loss | Boot verification accepts a cut configuration and deletes its complete temporary |
| dist-08 | gpt | F-D8-04 | Critical | Data loss | Restore overwrites live settings before its recovery state is durable |
| dist-08 | gpt | F-D8-05 | Critical | Data loss | Seed paths can bypass the pre-restore snapshot |
| dist-08 | gpt | F-D8-06 | Critical | Security | Only one old archive is removed from the upload root |
| dist-08 | gpt | F-D8-07 | High | Build/packaging | EmulationStation cannot build from an ordinary upstream checkout |
| dist-08 | gpt | F-D8-08 | High | Correctness | A temporary lifecycle refusal leaves a permanently unresolved game ticket |
| dist-08 | gpt | F-D8-09 | High | Correctness | The unmounted-ROMs recovery guard is bypassed for snapshot-only restores |
| dist-08 | gpt | F-D8-10 | High | Resource | Evidence collection recursively copies the cloud cache’s data directories |
| dist-08 | gpt | F-D8-11 | High | Correctness | Unavailable Wi-Fi reports success for several typed operations |
| dist-08 | gpt | F-D8-12 | High | Security | Core-dump controls announce success when the marker operation fails |
| dist-08 | gpt | F-D8-13 | High | Correctness | Reset verbs overwrite reboot failure with success |
| dist-08 | gpt | F-D8-14 | Medium | Upgrade path | Legacy directory members remain outside restore rollback coverage |
| dist-08 | gpt | F-D8-15 | Medium | Correctness | The exit hotkey no longer has a bounded escape from an unresponsive game |
| dist-08 | gpt | F-D8-16 | Medium | Correctness | A backward clock adjustment disables the exit hotkey |
| dist-08 | gpt | F-D8-17 | Medium | Correctness | Saved-network joining does not pin names containing escaped characters |
| dist-08 | gpt | F-D8-18 | Medium | Upgrade path | The mGBA migration changes the option before recording its once-only state |
| dist-08 | gpt | F-D8-19 | Medium | Upgrade path | Removed Wi-Fi verbs silently become successful no-ops |
| dist-08 | gpt | F-D8-20 | Low | Player text | Factory-reset console output still exposes raw tool errors and paths |
| dist-09 | gpt | F-D9-01 | Critical | Data loss | Rollback copies are deleted before replacement contents are durably committed |
| dist-09 | gpt | F-D9-02 | High | Correctness | FEX preparation can invalidate the installer’s own Steam-root plan |
| dist-09 | gpt | F-D9-03 | Medium | Upgrade path | Interrupted first journal publication permanently blocks runtime retries |
| dist-09 | gpt | F-D9-04 | Medium | Resource | Archive limits do not bound decoder and tar-metadata allocations |
| dist-09 | gpt | F-D9-05 | Medium | Correctness | Readiness checks do not pass their fallback environment to the Wayland client |
| dist-09 | gpt | F-D9-06 | Medium | Build/packaging | Target pruning removes the evidence used to reject reused build identities |
| es-01 | gpt | F-E1-01 | High | Concurrency | The send bypass also bypasses newly started save work |
| es-01 | gpt | F-E1-02 | Medium | Correctness | Capture identity receives shell syntax instead of argument values |
| es-01 | gpt | F-E1-03 | Medium | Correctness | A new tier’s early failure is attributed to the preceding tier’s unit |
| es-01 | gpt | F-E1-04 | Medium | Resource | TERM-only timeouts do not enforce the advertised upper bounds |
| es-01 | gpt | F-E1-05 | Medium | Concurrency | The achievement stop still signals an unpinned numeric PID |
| es-01 | gpt | F-E1-06 | Medium | Correctness | Rotation replacement can remain invisible to the cache |
| es-01 | gpt | F-E1-07 | Medium | Correctness | Finite byte inputs can still cause undefined floating-to-integer conversion |
| es-01 | gpt | F-E1-08 | Medium | Correctness | An oversized scan exit status can become success |
| es-01 | gpt | F-E1-09 | Medium | Correctness | A successful no-op backup does not settle an owed exit sync |
| es-01 | gpt | F-E1-10 | Medium | Resource | The launch-wait budget does not bound its pending-awards query |
| es-02 | gpt | F-E2-01 | High | Correctness | A successful final exit overrides failed transfer tiers |
| es-02 | gpt | F-E2-02 | High | Correctness | Owed cloud saves depend on offline-achievements availability |
| es-02 | gpt | F-E2-03 | Medium | Concurrency | The owed-save waiter mishandles an occupied transfer surface |
| es-02 | gpt | F-E2-04 | Medium | Concurrency | RunLock::holder() can identify a non-owner as the lock holder |
| es-02 | gpt | F-E2-05 | Medium | Concurrency | Offline scan cancellation still signals only a process group |
| es-02 | gpt | F-E2-06 | Medium | Correctness | Device fallback ignores the requested achievements account |
| es-02 | gpt | F-E2-07 | Medium | Player text | The sync card treats partial byte traffic as committed files |
| es-02 | gpt | F-E2-08 | Medium | Correctness | Folder rescanning misses changes inside existing subdirectories |
| es-02 | gpt | F-E2-09 | Medium | Resource | Reconnect indexing performs network fetches on the interface thread |
| es-02 | gpt | F-E2-10 | Medium | Resource | The shutdown grace period is renewed for every queued save-state job |
| es-02 | gpt | F-E2-11 | Medium | Concurrency | Card scheduling releases ownership before the outcome card closes |
| es-02 | gpt | F-E2-12 | Medium | Concurrency | Retry does not repeat the other-run identity guard |
| es-02 | gpt | F-E2-13 | Medium | Correctness | Manual Wi-Fi helpers lose a renamed saved profile’s identity |
| es-02 | gpt | F-E2-14 | Low | Player text | Transfer byte totals contain an untranslatable English “OF” |
| es-02 | gpt | F-E2-15 | Low | Player text | An online cache fallback is presented as proof that the player is offline |
| es-03 | gpt | F-E3-01 | Medium | Upgrade path | The legacy transfer fallback immediately rejects itself |
| es-03 | gpt | F-E3-02 | Medium | Resource | New cloud controls retain themselves and credential maps |
| es-03 | gpt | F-E3-03 | Medium | Correctness | Failed scan-file reads become successful empty results |
| es-03 | gpt | F-E3-04 | Medium | Concurrency | Folder checks are not bound throughout to the confirmed context |
| es-03 | gpt | F-E3-05 | Medium | Security | SSH setup exposes existing passwords in ordinary status rows |
| es-03 | gpt | F-E3-06 | Medium | Concurrency | Cloud page construction still performs blocking helper work |
| es-03 | gpt | F-E3-07 | Medium | Build/packaging | The patch introduces an unconditional POSIX-only include |
| es-03 | gpt | F-E3-08 | Medium | Correctness | QR availability is cached across sign-in attempts |
| es-03 | gpt | F-E3-09 | Medium | Player text | Cloud settings backup discards the script’s failure explanation |
| es-03 | gpt | F-E3-10 | Medium | Correctness | The content picker advances with no systems selected |
| es-03 | gpt | F-E3-11 | Medium | Resource | Reopening network settings can accumulate stuck detached workers |
| es-03 | gpt | F-E3-12 | Medium | Correctness | Offline-scan layout compresses text slots without compressing text |
| es-03 | gpt | F-E3-13 | Low | Player text | Maintenance failures bypass the localization path |
| es-03 | gpt | F-E3-14 | Low | Player text | Recovery messages name navigation routes that no longer exist |
| es-03 | gpt | F-E3-15 | Low | Player text | Saved-network help advertises FORGET while BACK is focused |
| es-03 | gpt | F-E3-16 | Low | Convention | Sign-in instructions hard-code a controller letter |
| es-04 | gpt | F-E4-01 | High | Concurrency | Scraper cancellation races worker destruction |
| es-04 | gpt | F-E4-02 | High | Correctness | Closing the offline page can skip enabling startup indexing |
| es-04 | gpt | F-E4-03 | Medium | Correctness | A scrape that finishes before the running check loses its outcome screen |
| es-04 | gpt | F-E4-04 | Medium | Correctness | Contextual scraper selections are still lost on tab changes |
| es-04 | gpt | F-E4-05 | Medium | Correctness | HTTP 200 is insufficient to diagnose rejected developer credentials |
| es-04 | gpt | F-E4-06 | Medium | Build/packaging | New signal handling breaks the retained native Windows build path |
| es-04 | gpt | F-E4-07 | Medium | Correctness | The fallback startup network wait is not bounded against clock correction |
| es-04 | gpt | F-E4-08 | Medium | Test gap | Failed child creation can make deadline tests pass without running |
| es-04 | gpt | F-E4-09 | Medium | Correctness | Scratch-directory cleanup mishandles valid TMPDIR paths |
| es-04 | gpt | F-E4-10 | Medium | Resource | Subprocess cleanup does not contain descendants that change process group |
| es-04 | gpt | F-E4-11 | Medium | Correctness | Scraper layout compression shrinks row allocation without shrinking content |
| es-04 | gpt | F-E4-12 | Low | Player text | Changed startup warning is not marked for localization |
| es-05 | gpt | F-E5-01 | High | Correctness | Reload retains settings that the new configuration removed |
| es-05 | gpt | F-E5-02 | Medium | Upstream fit | ROCKNIX builds unconditionally receive the fork’s splash |
| es-05 | gpt | F-E5-03 | Medium | Correctness | Help-prompt fitting still counts a spacer that is not drawn |
| es-05 | gpt | F-E5-04 | Medium | Correctness | Scratch-directory cleanup interprets TMPDIR as shell syntax |
| es-05 | gpt | F-E5-05 | Medium | Test gap | The emitter-completeness test cannot detect an unlisted emitter |
| es-05 | gpt | F-E5-06 | Medium | Concurrency | The settings backup is not bound to the XML snapshot that parsed |
| es-05 | gpt | F-E5-07 | Medium | Correctness | Settings reload uses session-cached existence checks |
| es-06 | gpt | F-E6-01 | High | Security | Quoting a complete credential argument exposes its password tail |
| es-06 | gpt | F-E6-02 | Medium | Security | Arbitrary angle-bracketed passwords bypass masking |
| es-06 | gpt | F-E6-03 | Medium | Concurrency | The no-hard-links fallback republishes the empty-lock race |
| es-06 | gpt | F-E6-04 | Medium | Concurrency | Session scanning can signal a recycled, unrelated PID |
| es-06 | gpt | F-E6-05 | Medium | Correctness | A zero PID leaves the settings lock permanently unreapable |
| es-06 | gpt | F-E6-06 | Medium | Upgrade path | An abandoned staging name prevents an otherwise free lock acquisition |
| es-06 | gpt | F-E6-07 | Medium | Correctness | Option replacement consumes shell command separators |
| es-06 | gpt | F-E6-08 | Medium | Test gap | The window-shutdown test does not prove that in-flight posts are drained |
| es-06 | gpt | F-E6-09 | Medium | Player text | The fuel-gauge reset safety warning has no French translation |
| es-06 | gpt | F-E6-10 | Medium | Build/packaging | The test project declares a CMake version that cannot configure it |
| es-06 | gpt | F-E6-11 | Medium | Resource | RVZ’s 128 MiB read counter does not constrain container I/O |
| es-06 | gpt | F-E6-12 | Medium | Correctness | Ethernet-style virtual interfaces still produce false connectivity |
| es-07 | gpt | F-E7-01 | High | Test gap | Credential operand scanning accepts an unquoted parenthesized password |
| es-07 | gpt | F-E7-02 | High | Test gap | Credential scanning reports success when it discovers no call sites |
| es-07 | gpt | F-E7-03 | Medium | Test gap | Selection test checks that the writer was called, not that its result gates continuation |
| es-07 | gpt | F-E7-04 | Medium | Test gap | Setup-row double hides stale filesystem-cache failures |
| es-07 | gpt | F-E7-05 | Medium | Test gap | Managed capture test never checks that the deferred game starts |
| es-07 | gpt | F-E7-06 | Medium | Test gap | OAuth lifetime test keeps the callback captures alive independently of the page |
| dist-01 | claude | F-D1-01 | Medium | Build/packaging | Seat-packet ignore rule misses seats/full/, so the audited tree reads dirty |
| dist-01 | claude | F-D1-02 | Medium | Build/packaging | Builder stamp and local container are not tied to the image that runs |
| dist-01 | claude | F-D1-03 | Medium | Correctness | Release identity is issued from a dirty tree, and a failed git status reads as clean |
| dist-01 | claude | F-D1-04 | Medium | Security | --pidfile is resolved through symlinks before QEMU writes it |
| dist-01 | claude | F-D1-05 | Medium | Correctness | qemu-args and run call qemu-img info without -U and hide its error |
| dist-01 | claude | F-D1-06 | Medium | Correctness | make docker-docs stops regenerating the tracked per-device documentation |
| dist-01 | claude | F-D1-07 | Medium | Concurrency | One fixed .env is shared by every concurrent docker-% run |
| dist-01 | claude | F-D1-08 | Medium | Build/packaging | glib-networking is a dependency of nothing in the packet |
| dist-01 | claude | F-D1-09 | Medium | Build/packaging | bootloader/install prints "completed" after copying nothing |
| dist-01 | claude | F-D1-10 | Medium | Security | WebKit renders remote sign-in pages with its sandbox compiled out |
| dist-01 | claude | F-D1-11 | Medium | Correctness | Pixman selector does nothing unless the service already exports WLR_DRM_DEVICES |
| dist-01 | claude | F-D1-12 | Medium | Build/packaging | dmidecode is built with a make variable the build system does not read and a PREFIX its Makefile may not use |
| dist-01 | claude | F-D1-13 | Low | Correctness | The watchdog is on the Linux guest only, and not in the profile |
| dist-01 | claude | F-D1-14 | Low | Correctness | Linux --net bridged puts the profile's fixed MAC on the LAN |
| dist-01 | claude | F-D1-15 | Low | Test gap | --gl auto silently changes the guest's GPU by host |
| dist-01 | claude | F-D1-16 | Low | Documentation | VM README and help text contradict the code in the same diff |
| dist-01 | claude | F-D1-17 | Low | Player text | Tester-facing VM text keeps the old name |
| dist-01 | claude | F-D1-18 | Low | Security | Passwordless root serial shell is gated on "any VM", not on a build flag |
| dist-01 | claude | F-D1-19 | Low | Build/packaging | LLVM_SUPPORT is no longer reset, and an unexplained LLVM switch is added to an Intel block |
| dist-01 | claude | F-D1-20 | Low | Convention | VAAPI_SUPPORT="yes" in the GENERIC_X64 options is discarded by the same reset |
| dist-01 | claude | F-D1-21 | Low | Resource | FreeType now loads HarfBuzz at run time on every device |
| dist-01 | claude | F-D1-22 | Low | Correctness | H700 hang detectors only log; the packet contains no reset for ramoops to survive |
| dist-01 | claude | F-D1-23 | Low | Test gap | The "offline" changelog test calls GitHub when a token is in the environment |
| dist-01 | claude | F-D1-24 | Low | Correctness | Generated GENERIC_X64 list has PlayStation with no default emulator |
| dist-01 | claude | F-D1-25 | Low | Correctness | m8c GENERIC_X64 config binds one scancode to two actions |
| dist-01 | claude | F-D1-26 | Low | Build/packaging | openjpeg declares dependencies its options make unused |
| dist-01 | claude | F-D1-27 | Low | Convention | Device-scoped atk override replaces a generic library package |
| dist-01 | claude | F-D1-28 | Low | Convention | GENERIC_X64 kernel config is another distribution's PC config, not regenerated here |
| dist-01 | claude | F-D1-29 | Low | Convention | webkitgtk recipe cites another version, a machine-specific job cap and a hard-coded GL provider |
| dist-01 | claude | F-D1-30 | Low | Build/packaging | Makefile: a dry run starts the watcher, and unset DEVICE_ROOT does nothing |
| dist-01 | claude | F-D1-31 | Low | Build/packaging | gamescope overlay assumes the wrap's directory equals its patch_directory |
| dist-01 | claude | F-D1-32 | Low | Security | Extra port forwards always bind all interfaces |
| dist-01 | claude | F-D1-33 | Low | Upstream fit | Authorship and copyright lines misattribute fork work |
| dist-02-a | claude | F-D2a-01 | Medium | Build/packaging | mangohud still downloads imgui with curl at configure time |
| dist-02-a | claude | F-D2a-02 | Medium | Test gap | Widget constants are shipped against a scale factor the new base removed |
| dist-02-a | claude | F-D2a-03 | Medium | Test gap | The auto-slot patch's shipped mechanism has no recorded run |
| dist-02-a | claude | F-D2a-04 | Medium | Concurrency | Layout mutates the on-screen message list without a lock on an unverified thread assumption |
| dist-02-a | claude | F-D2a-05 | Medium | Build/packaging | The DISTRO to DISTRONAME rename lands on lines that swallow a wrong path |
| dist-02-a | claude | F-D2a-06 | Low | Upgrade path | The achievements hook is now exec'd, which narrows what cheevos_cmd may hold, and failure is unlogged |
| dist-02-a | claude | F-D2a-07 | Low | Correctness | The sharp-size step is inert on shipped profiles and steps regular and bold independently where it does act |
| dist-02-a | claude | F-D2a-08 | Low | Build/packaging | Logging plumbing in the widget patches: include under the wrong guard, and one log on every layout pass |
| dist-02-a | claude | F-D2a-09 | Low | Correctness | A second measuring routine that does not match upstream's |
| dist-02-a | claude | F-D2a-10 | Low | Upgrade path | The mGBA default change reaches clean installs and not upgraded devices |
| dist-02-a | claude | F-D2a-11 | Low | Player text | The offline login toast is English for every language except French, and French is a literal in C |
| dist-02-a | claude | F-D2a-12 | Low | Test gap | The rotation-table floor is an eighth of the smallest expected table |
| dist-02-a | claude | F-D2a-13 | Low | Upgrade path | Generated, read-only tables are installed into the configuration seed tree |
| dist-02-a | claude | F-D2a-14 | Low | Convention | idtech-lr licence field narrowed to "-only" and silent on the Doom archive it ships |
| dist-02-a | claude | F-D2a-15 | Low | Convention | The melonDS patch has one line of context and no description |
| dist-02-a | claude | F-D2a-16 | Low | Build/packaging | ppsspp-lr strips the aarch64 flag only for x86_64, after the patch that adds it |
| dist-02-a | claude | F-D2a-17 | Low | Documentation | The PipeWire patch's file name describes a different change, and its premise cannot be checked here |
| dist-02-a | claude | F-D2a-18 | Low | Documentation | Patch descriptions contradict the code they carry |
| dist-02-b | claude | F-D2b-01 | High | Upgrade path | dolphin-save-paths refuses every GameCube/Wii launch on a state the previous launcher leaves behind |
| dist-02-b | claude | F-D2b-02 | High | Build/packaging | DuckStation's RK3566 config symlink is deleted and nothing replaces it |
| dist-02-b | claude | F-D2b-03 | Medium | Upgrade path | An interrupted first-run copy leaves a staging directory that blocks every later launch |
| dist-02-b | claude | F-D2b-04 | Medium | Upgrade path | Azahar "AUTO" now means "whatever the old launcher last wrote", and the fresh-install seed says the opposite |
| dist-02-b | claude | F-D2b-05 | Medium | Correctness | Offline-proxy routing is skipped without a log line when the hardcore key is empty |
| dist-02-b | claude | F-D2b-06 | Medium | Correctness | renameat2 flags have no fallback, so seeding cannot complete on a filesystem that rejects them |
| dist-02-b | claude | F-D2b-07 | Medium | Correctness | The FBA rotation table sees only the literal flag tokens inside the struct |
| dist-02-b | claude | F-D2b-08 | Low | Build/packaging | drastic-sa/config/GENERIC_X64/drastic.cfg can never be installed |
| dist-02-b | claude | F-D2b-09 | Low | Resource | DuckStation screenshot helper writes and fsyncs a probe on every launch |
| dist-02-b | claude | F-D2b-10 | Low | Build/packaging | amiberry is excluded from GENERIC_X64 by declaring a false architecture |
| dist-02-b | claude | F-D2b-11 | Low | Convention | Convention defects in new files |
| dist-02-b | claude | F-D2b-12 | Low | Correctness | Rotation generators exit 0 on a wrong path by default and break ties by directory order |
| dist-02-b | claude | F-D2b-13 | Low | Correctness | A failed achievements write refuses the launch even when achievements are off |
| dist-02-b | claude | F-D2b-14 | Low | Security | ARMSX2 token rewrite leaves a token-bearing temp file after a hard kill and replaces a symlinked secrets.ini |
| dist-02-b | claude | F-D2b-15 | Low | Correctness | GENERIC_X64 Dolphin.ini carries another machine's values |
| dist-02-b | claude | F-D2b-16 | Low | Correctness | GENERIC_X64 Cemu seed selects a graphics API the same diff says the VM lacks |
| dist-02-b | claude | F-D2b-17 | Low | Upgrade path | H700 dsperate seed remaps face buttons with no stated reason, on fresh installs only |
| dist-02-b | claude | F-D2b-18 | Low | Build/packaging | DuckStation gains an unexplained libcom-err dependency |
| dist-02-b | claude | F-D2b-19 | Low | Correctness | Proxy listener check ignores an IPv6 wildcard socket and ships a test override |
| dist-02-c | claude | F-D2c-01 | High | Correctness | SDL2 patch frees mode driver data in the generic display-removal function, tested only on the quit path |
| dist-02-c | claude | F-D2c-02 | Medium | Upstream fit | The packet ships repair code for states only fork-intermediate builds wrote |
| dist-02-c | claude | F-D2c-03 | Medium | Test gap | Project-wide packaging changes reach every device, justified by the VM or a fork feature |
| dist-02-c | claude | F-D2c-04 | Medium | Build/packaging | GStreamer option flips are unchecked, unlike the guarded ones in gst-plugins-bad |
| dist-02-c | claude | F-D2c-05 | Medium | Correctness | yabasanshiro: an explicit resolution choice sticks after the setting returns to default; value 3 and upstream' |
| dist-02-c | claude | F-D2c-06 | Medium | Correctness | GENERIC_X64 seeds select Vulkan-only paths that 092-retroarch-surface says the image cannot provide |
| dist-02-c | claude | F-D2c-07 | Medium | Build/packaging | harfbuzz-icu takes one packaging path on the QA VM and a different one on shipping devices |
| dist-02-c | claude | F-D2c-08 | Low | Correctness | PPSSPP achievements host is not cleared on the early exits |
| dist-02-c | claude | F-D2c-09 | Low | Build/packaging | ppsspp install guard turns a missing per-device directory into a silent omission for every device |
| dist-02-c | claude | F-D2c-10 | Low | Correctness | GENERIC_X64 seeds are copies of another device's files, with that device's values |
| dist-02-c | claude | F-D2c-11 | Low | Test gap | gliden64 keeps GLideNHQ off on the QA device for a reason its own comment says is gone |
| dist-02-c | claude | F-D2c-12 | Low | Correctness | 095-cloud-ssh builds a port by deleting non-digits, not by rejecting them |
| dist-02-c | claude | F-D2c-13 | Low | Correctness | PPSSPP offline gate skips the proxy without a log line when hardcore is on or unread |
| dist-02-c | claude | F-D2c-14 | Low | Correctness | Nova LED brightness has two sources of truth, and brightness writes regardless of LED state |
| dist-02-c | claude | F-D2c-15 | Low | Resource | mupen64plus repair rewrites the config on every launch when the header matches but the block does not |
| dist-02-c | claude | F-D2c-16 | Low | Upgrade path | The "somebody's file" rule in the retired-quirk scripts rests on stamps under /storage/.cache |
| dist-02-c | claude | F-D2c-17 | Low | Security | Port 8080 in LISTEN is taken as proof the proxy is there |
| dist-02-c | claude | F-D2c-18 | Low | Player text | Player text: "pixelelated" used as a device, and a menu path that cannot be checked here |
| dist-02-c | claude | F-D2c-19 | Low | Documentation | Comment and header defects |
| dist-02-c | claude | F-D2c-20 | Low | Build/packaging | spirv-tools override defines pre_configure_host without chaining to the generic recipe |
| dist-02-c | claude | F-D2c-21 | Low | Build/packaging | imagemagick uses patchelf with no dependency visible, and only at the top level of usr/lib |
| dist-02-d | claude | F-D2d-01 | Medium | Correctness | avahi.disabled alone does not turn the responder off |
| dist-02-d | claude | F-D2d-02 | Medium | Security | Enabling the daemon makes leftover static service files live; SSH/SFTP removal is conditional |
| dist-02-d | claude | F-D2d-03 | Low | Upstream fit | Comments cite fork-only trackers, decisions and a fork-only device |
| dist-02-d | claude | F-D2d-04 | Low | Convention | New recipe has an empty PKG_VERSION and no PKG_SHA256 |
| dist-02-d | claude | F-D2d-05 | Low | Build/packaging | The compile reads the package directory, so a patch can never change what is built |
| dist-02-d | claude | F-D2d-06 | Low | Build/packaging | -latomic works around an under-linked WebKit library in its consumer |
| dist-02-d | claude | F-D2d-07 | Low | Test gap | Nothing fails the build if the stock unit shadows the fork's again |
| dist-02-d | claude | F-D2d-08 | Low | Documentation | The unit comment states a systemd rule that is the opposite of the default |
| dist-03-a | claude | F-D3a-01 | Critical | Correctness | The on-screen keyboard's "enter" and "del" keys re-enter on_key; "enter" recurses without end, "del" hides the |
| dist-03-a | claude | F-D3a-02 | Medium | Security | The navigation allow-list fails open in three ways, and the header comment claims more than the code does |
| dist-03-a | claude | F-D3a-03 | Medium | Security | CLOUD_SIGNIN_DEBUG logs every key press, including each character of a password |
| dist-03-a | claude | F-D3a-04 | Medium | Correctness | A sign-in popup cannot be closed with B once it has navigated; closing it scrolls the parent to the top |
| dist-03-a | claude | F-D3a-05 | Medium | Correctness | Y never becomes "Next" while any visible control sits in a fixed or sticky box |
| dist-03-a | claude | F-D3a-06 | Medium | Correctness | A page reached by redirect on an unlisted host can be shown but not operated; the refusal is silent and only o |
| dist-03-a | claude | F-D3a-07 | Medium | Build/packaging | raofflineproxy builds from two other packages' sources without adding them to its stamp |
| dist-03-a | claude | F-D3a-08 | Medium | Player text | The loader gives way only at LOAD_FINISHED, and there is no handler for a failed load or a dead web process |
| dist-03-a | claude | F-D3a-09 | Medium | Upstream fit | The package description carries RetroAchievements' approval onto a client patched to lift the caching budget |
| dist-03-a | claude | F-D3a-10 | Medium | Security | Third-party web content is rendered with WebKit's process sandbox never enabled |
| dist-03-a | claude | F-D3a-11 | Low | Documentation | Patch 004's file name and message no longer describe it, and the message has lost its spaces |
| dist-03-a | claude | F-D3a-12 | Low | Player text | Player text is left in English in French mode, and the usage line omits two options |
| dist-03-a | claude | F-D3a-13 | Low | Resource | The clear-document record is rewritten twice a second whether or not it changed, and three timers never stop |
| dist-03-a | claude | F-D3a-14 | Low | Test gap | Eight of the nine patches and the whole C file come with no test |
| dist-03-a | claude | F-D3a-15 | Low | Documentation | Patch 005's description states a failure the patched code already caught |
| dist-03-a | claude | F-D3a-16 | Low | Resource | Unique temp names leave an orphan after every interrupted badge download; the flush stamp reuses the fixed nam |
| dist-03-a | claude | F-D3a-17 | Low | Correctness | The store-only header is matched in two spellings only |
| dist-03-a | claude | F-D3a-18 | Low | Security | The page record holds full provider URLs and is written with whatever mode the umask gives |
| dist-03-a | claude | F-D3a-19 | Low | Convention | New files disagree on SPDX form, and the daemon fragment has no header |
| dist-03-a | claude | F-D3a-20 | Low | Correctness | End-of-run cleanup is skipped on the documented way out, and nothing clears stale records at start |
| dist-03-a | claude | F-D3a-21 | Low | Correctness | The field record is written once per page load and goes stale across script-driven steps |
| dist-03-b | claude | F-D3b-01 | Medium | Correctness | Image downloads are not covered by the bounded name lookup |
| dist-03-b | claude | F-D3b-02 | Medium | Test gap | png_problem has no test, is stubbed where a test reaches it, and its caller hides any error in it |
| dist-03-b | claude | F-D3b-03 | Medium | Test gap | Five patches change behaviour and add no test |
| dist-03-b | claude | F-D3b-04 | Medium | Resource | 022 moves ZIP extraction back to RAM-backed temporary storage with no bound |
| dist-03-b | claude | F-D3b-05 | Medium | Upgrade path | Damaged images already in the cache stay "cached" and are served |
| dist-03-b | claude | F-D3b-06 | Medium | Concurrency | A failed lookup is never remembered, so each deciding request still waits the full bound |
| dist-03-b | claude | F-D3b-07 | Medium | Correctness | The startup catch-up flushes awards but skips the corruption-report retry, and runs unguarded |
| dist-03-b | claude | F-D3b-08 | Medium | Test gap | The socket.getaddrinfo replacement has no test, and upstream-path tests now need live DNS |
| dist-03-b | claude | F-D3b-09 | Low | Upstream fit | network.py replaces socket.getaddrinfo for the whole process at import |
| dist-03-b | claude | F-D3b-10 | Low | Upstream fit | Fork brand added to platform detection in a patch meant for two upstreams |
| dist-03-b | claude | F-D3b-11 | Low | Documentation | Two patches have no description, one file name no longer matches its content, and several stated claims are un |
| dist-03-b | claude | F-D3b-12 | Low | Correctness | The empty 204 answer survives on two image paths |
| dist-03-b | claude | F-D3b-13 | Low | Correctness | A PNG the server holds in damaged form is "transient" forever, and the test is stricter than decoders |
| dist-03-b | claude | F-D3b-14 | Low | Correctness | The publish path is not durable, and the per-game icon copy bypasses the temp-and-rename |
| dist-03-b | claude | F-D3b-15 | Low | Correctness | "Whole and is an image" holds only for .png, and the length check cannot fire on the urllib path |
| dist-03-b | claude | F-D3b-16 | Low | Convention | Each uncached image is now logged at info with its unredacted URL |
| dist-03-b | claude | F-D3b-17 | Low | Correctness | The three-second bound may be shorter than one resolver retransmit |
| dist-03-c | claude | F-D3c-01 | High | Correctness | A completed toggle blocks every later toggle once live state drifts from what it recorded |
| dist-03-c | claude | F-D3c-02 | High | Upgrade path | Only two exact states are accepted; every other flag/marker/service combination is refused in both directions |
| dist-03-c | claude | F-D3c-03 | Medium | Correctness | Enable publishes the marker on /storage before the service has started and cannot roll back a service that die |
| dist-03-c | claude | F-D3c-04 | Medium | Correctness | A FAILED, never-launched or timed-out operation has no exit; barrier, drop-in and pointer persist until reboot |
| dist-03-c | claude | F-D3c-05 | Medium | Correctness | The recovery run can overwrite a successful terminal phase with FAILED |
| dist-03-c | claude | F-D3c-06 | Medium | Correctness | stop_workers now raises inside the shutdown finally, skipping the rest of cleanup on an ordinary stop |
| dist-03-c | claude | F-D3c-07 | Medium | Concurrency | Disable and enable make one non-blocking attempt, while several leases are long-lived by construction |
| dist-03-c | claude | F-D3c-08 | Medium | Test gap | No test in the patch exercises the new modules; the one adjusted test now reaches the real gate |
| dist-03-c | claude | F-D3c-09 | Medium | Build/packaging | The toggle depends on a hard-coded unit-file hash and exact systemctl show text |
| dist-03-c | claude | F-D3c-10 | Low | Resource | queue_status runs PRAGMA quick_check inside a 0.4 s budget |
| dist-03-c | claude | F-D3c-11 | Low | Correctness | The legacy CLI gives up after 17.5 s while the owner may legitimately take longer |
| dist-03-c | claude | F-D3c-12 | Low | Correctness | The "service predates owned start" check compares two different clocks |
| dist-03-c | claude | F-D3c-13 | Low | Correctness | Readiness is tied to a literal 127.0.0.1:8080 IPv4 listener |
| dist-03-c | claude | F-D3c-14 | Low | Upgrade path | flags() rejects a system.cfg without a final newline or with a non-0/1 value, turning every observation unknow |
| dist-03-c | claude | F-D3c-15 | Low | Resource | Runtime records are never pruned, and in-flight observations mostly read unknown |
| dist-03-c | claude | F-D3c-16 | Low | Convention | Four of six new modules carry no licence header; one docstring is stale |
| dist-03-d | claude | F-D3d-01 | High | Concurrency | Owner-side users of browser.lock do not retry; a concurrent broker close ends the owner in FAILED |
| dist-03-d | claude | F-D3d-02 | Medium | Correctness | Patch 025 makes deadline expiry raise through BrowserLease.start() and close_target() |
| dist-03-d | claude | F-D3d-03 | Medium | Correctness | The owner unit's RuntimeMax outlives the recovery budget, so the systemd fallback recovers nothing |
| dist-03-d | claude | F-D3d-06 | Medium | Correctness | A reservation cancelled or expired before the grant still pauses the proxy, then fails as adapter-error |
| dist-03-d | claude | F-D3d-07 | Medium | Build/packaging | Two unit-file hashes are hard-coded with no build-time link to the files they pin |
| dist-03-d | claude | F-D3d-04 | Medium | Concurrency | The recovering branch of run_browser has no terminal-phase guard |
| dist-03-d | claude | F-D3d-05 | Medium | Concurrency | The "previous owner still active" check is vacuous for browser submissions, and an argument-less recover is no |
| dist-03-d | claude | F-D3d-08 | Low | Correctness | After 027, recovery of an operation that never recorded an original requires the proxy to be absent |
| dist-03-d | claude | F-D3d-09 | Low | Security | reserve() writes the private descriptor before validating the request, and a refusal orphans it |
| dist-03-d | claude | F-D3d-10 | Low | Correctness | launch_status reports failed for a browser that launched and then closed normally |
| dist-03-d | claude | F-D3d-11 | Low | Correctness | A late close of an already-closed browser returns False |
| dist-03-d | claude | F-D3d-12 | Low | Convention | The patch stack is not reviewable as submitted |
| dist-03-d | claude | F-D3d-13 | Low | Convention | Missing licence headers, unused names and comment defects |
| dist-04-a | claude | F-D4a-01 | Medium | Test gap | Patch 034 rewrites read_record and declares itself unintegrated and unrun |
| dist-04-a | claude | F-D4a-02 | Medium | Correctness | recovery-status answers unknown while the owner is working |
| dist-04-a | claude | F-D4a-03 | Medium | Build/packaging | Image facts are hard-coded with nothing in the packet that fails a build when they drift |
| dist-04-a | claude | F-D4a-04 | Medium | Correctness | pending is the catch-all for every unresolved non-FAILED state and never ends |
| dist-04-a | claude | F-D4a-05 | Medium | Data loss | --verify deletes a cached image before a replacement exists |
| dist-04-a | claude | F-D4a-06 | Medium | Correctness | A stop request that timed out is never re-issued |
| dist-04-a | claude | F-D4a-07 | Medium | Correctness | The first read in revoke_close gets no retry, and its fallback refuses a helper that has already exited |
| dist-04-a | claude | F-D4a-08 | Medium | Security | Any credential-resolution failure is reported as NO_ACCOUNT, and its exception text goes to the log |
| dist-04-a | claude | F-D4a-09 | Medium | Correctness | Patch 034's reopen is disabled for any path with a symlinked component |
| dist-04-a | claude | F-D4a-10 | Medium | Correctness | An image that fails the download test is retried and fails every pass |
| dist-04-a | claude | F-D4a-11 | Low | Concurrency | Multi-second manager calls run while holding the browser gate |
| dist-04-a | claude | F-D4a-12 | Low | Correctness | recovery_status() can exit with a traceback instead of unknown |
| dist-04-a | claude | F-D4a-13 | Low | Correctness | The image script's exit codes collide and one is undocumented |
| dist-04-a | claude | F-D4a-14 | Low | Documentation | The progress protocol disagrees with itself and with its header |
| dist-04-a | claude | F-D4a-15 | Low | Convention | Five patches have no description, one carries an unrelated change, and comments are garbled |
| dist-04-a | claude | F-D4a-16 | Low | Correctness | classify() has no mapping for 039's refused-at-admission end state |
| dist-04-a | claude | F-D4a-17 | Low | Correctness | A timed-out read on an attached, unpaused browser fails with the text "unattached" |
| dist-04-a | claude | F-D4a-18 | Low | Resource | Steady-state polling spends the bounded journal that the close and recovery need |
| dist-04-b | claude | F-D4b-01 | Medium | Correctness | The 30-second batch cooldown is charged per job line, not per request |
| dist-04-b | claude | F-D4b-02 | Medium | Correctness | A rejected job line disappears from stdout, from the totals and from the numbering |
| dist-04-b | claude | F-D4b-03 | Medium | Correctness | One byte that is not UTF-8 in the job file ends the run before the first game |
| dist-04-b | claude | F-D4b-04 | Medium | Correctness | An exception outside the two per-job try blocks ends the run with no DONE and skips the bounded badge wait |
| dist-04-b | claude | F-D4b-05 | Medium | Correctness | An I line is cached, aliased and stamped with no check that id, hash and file still belong together |
| dist-04-b | claude | F-D4b-06 | Medium | Convention | The script depends on the client's internals with no build-time check, and the HTTP wrapper pins a two-argumen |
| dist-04-b | claude | F-D4b-07 | Medium | Correctness | The "already cached" stamp holds one path per game, so two files of one game take turns |
| dist-04-b | claude | F-D4b-08 | Medium | Security | FAIL lines carry raw exception text, so the header's promise about credentials is not enforced by this file |
| dist-04-b | claude | F-D4b-09 | Medium | Correctness | The default badge grace (120 s) is longer than the tail the docstring says got the process killed (83 s) |
| dist-04-b | claude | F-D4b-10 | Low | Correctness | The hash alias is written before the patch row is confirmed |
| dist-04-b | claude | F-D4b-11 | Low | Documentation | The trace and comments say things the code does not do |
| dist-04-b | claude | F-D4b-12 | Low | Upstream fit | Comments cite the fork's tracker and decision ids |
| dist-04-c | claude | F-D4c-01 | Medium | Correctness | An online after-index top-up that does not finish leaves nothing to resume from |
| dist-04-c | claude | F-D4c-02 | Medium | Correctness | The scan commits its walk cursor only after the image pass |
| dist-04-c | claude | F-D4c-03 | Medium | Correctness | A top-up that cached games but has any WHY never runs the image pass |
| dist-04-c | claude | F-D4c-04 | Medium | Correctness | A top-up that could not finish is not retried until another game is launched |
| dist-04-c | claude | F-D4c-05 | Medium | Convention | Lifecycle admission refuses with a bare exit 75 and no log |
| dist-04-c | claude | F-D4c-06 | Medium | Convention | The image pass passes when its helper is missing or not executable |
| dist-04-c | claude | F-D4c-07 | Medium | Player text | A library whose index holds hashes but no ids scans as NO_GAMES, rc 0 |
| dist-04-c | claude | F-D4c-08 | Medium | Concurrency | The settings adapter depends on profile internals to release a lock it takes itself |
| dist-04-c | claude | F-D4c-09 | Medium | Build/packaging | Two files run by path are added without the exec bit |
| dist-04-c | claude | F-D4c-10 | Low | Correctness | A cut walk moves the cursor past games whose fetch failed |
| dist-04-c | claude | F-D4c-11 | Low | Correctness | pending_lock silences the script's stderr for the rest of the run |
| dist-04-c | claude | F-D4c-12 | Low | Player text | No running marker and no page line during the image pass |
| dist-04-c | claude | F-D4c-13 | Low | Player text | A helper crash in a top-up is reported as RetroAchievements not answering |
| dist-04-c | claude | F-D4c-14 | Low | Concurrency | Orphaned sleep children keep both locks after a stopped run exits |
| dist-04-c | claude | F-D4c-15 | Low | Correctness | A run can end rc 0 without the helper's DONE |
| dist-04-c | claude | F-D4c-16 | Low | Resource | The online probe is outside the deadline and blocks signals |
| dist-04-c | claude | F-D4c-17 | Low | Correctness | The top-up's deadline is wall-clock time |
| dist-04-c | claude | F-D4c-18 | Low | Correctness | count_ready reports 0 for a count it could not read |
| dist-04-c | claude | F-D4c-19 | Low | Security | The entrypoint's "no raw output" guarantee covers only a list of exception types |
| dist-04-c | claude | F-D4c-20 | Low | Documentation | The file contradicts itself on stopping runs and carries dead configuration |
| dist-04-c | claude | F-D4c-21 | Low | Convention | Two new files have no SPDX or copyright header |
| dist-04-c | claude | F-D4c-22 | Low | Test gap | The lifecycle entrypoint is hard-coded to /usr/bin, unlike the helpers |
| dist-04-d | claude | F-D4d-01 | High | Correctness | A refresh is counted done when nothing raised, and the session row is deleted on that basis |
| dist-04-d | claude | F-D4d-02 | Medium | Correctness | The second field of >>> done A\|B has three meanings, and the deadline exit drops failures from it |
| dist-04-d | claude | F-D4d-03 | Medium | Correctness | --seconds does not bound a game, and has no effect with --game |
| dist-04-d | claude | F-D4d-04 | Medium | Correctness | The header says "Refuses while offline"; the file contains no such refusal |
| dist-04-d | claude | F-D4d-05 | Medium | Build/packaging | timeout (coreutils) is a runtime tool of the shipped scripts and is not declared |
| dist-04-d | claude | F-D4d-06 | Medium | Correctness | drop_startsession counts delete calls, not removed rows, and does not read back |
| dist-04-d | claude | F-D4d-07 | Medium | Resource | The owner units allow shutdown to wait minutes |
| dist-04-d | claude | F-D4d-08 | Medium | Upgrade path | Tools symlinks are removed from the image; nothing in the packet removes them from upgraded devices |
| dist-04-d | claude | F-D4d-09 | Medium | Correctness | A proxy that exhausts its start limit at boot leaves the device routed to a dead port |
| dist-04-d | claude | F-D4d-10 | Medium | Security | Raw exception text is printed to the stream the interface reads |
| dist-04-d | claude | F-D4d-11 | Medium | Build/packaging | No visible line installs autostart/102-cloud-saves |
| dist-04-d | claude | F-D4d-12 | Low | Resource | The interface's start waits on the proxy's readiness check at every boot |
| dist-04-d | claude | F-D4d-13 | Low | Correctness | row_ages reports a read error as "none", the newest sibling as the age, and rescans every row per game |
| dist-04-d | claude | F-D4d-14 | Low | Correctness | Command-line edges: admission before parsing, --game 0, wrong empty-cache text, bare tracebacks |
| dist-04-d | claude | F-D4d-15 | Low | Security | The sign-in window unit has no limits, no tie to its owner, no output, and failed instances are never collecte |
| dist-04-d | claude | F-D4d-16 | Low | Convention | Importable Python modules are installed into /usr/bin and made executable |
| dist-04-d | claude | F-D4d-17 | Low | Correctness | The start-limit arithmetic omits the stop phase |
| dist-04-d | claude | F-D4d-18 | Low | Documentation | The rule file and three comments no longer describe the code |
| dist-04-d | claude | F-D4d-19 | Low | Convention | The refresh tool binds to private interfaces by position and by ambient environment |
| dist-04-d | claude | F-D4d-20 | Low | Test gap | The fourth cached row is neither refreshed, dropped nor checked |
| dist-05-a | claude | F-D5a-01 | High | Correctness | cloud_remote is looked up beside BASH_SOURCE[0], with no symlink resolution and no /usr/bin fallback |
| dist-05-a | claude | F-D5a-02 | Medium | Security | A config that failed validation is sourced anyway when the put-back copy fails |
| dist-05-a | claude | F-D5a-03 | Medium | Correctness | The settings phase reports completion when the backups folder holds no archive at its root |
| dist-05-a | claude | F-D5a-04 | Medium | Correctness | The automatic wrapper's appended flags override every probe's and listing's retry count |
| dist-05-a | claude | F-D5a-05 | Medium | Security | The config grammar denies shell-owned names but not the script's own control variables; RCLONE_OUTER is execut |
| dist-05-a | claude | F-D5a-06 | Medium | Data loss | The replaced-saves record is purged after one cycle, and ordinary play completes the cycle |
| dist-05-a | claude | F-D5a-07 | Medium | Upgrade path | A leftover RESTOREPATH blocks every backup, and the remedy is to hand-edit a file |
| dist-05-a | claude | F-D5a-08 | Medium | Resource | The superseded-folder check lists the remote on every --recent run |
| dist-05-a | claude | F-D5a-09 | Medium | Correctness | Saves paths that back nothing up return 0, so the stamp says success and the --recent window closes |
| dist-05-a | claude | F-D5a-10 | Medium | Upgrade path | The superseded-folder presence test is case-exact on case-insensitive clouds |
| dist-05-a | claude | F-D5a-11 | Medium | Correctness | The -replaced sibling of a one-level saves folder is a different bucket or share |
| dist-05-a | claude | F-D5a-12 | Medium | Correctness | "No network" is decided by a default route, a root listing and ICMP to two public addresses |
| dist-05-a | claude | F-D5a-13 | Medium | Correctness | The stall ceiling reads only the multi-line stats block; a display flag in RCLONEOPTS blinds it |
| dist-05-a | claude | F-D5a-14 | Medium | Correctness | Deadlines are computed from the wall clock, which steps at boot on a device with no RTC |
| dist-05-a | claude | F-D5a-15 | Medium | Upgrade path | Headless duplicate cleanup silently flips which value is in force |
| dist-05-a | claude | F-D5a-16 | Medium | Correctness | The "gaps" stamp breaks the one-field contract stated above it |
| dist-05-a | claude | F-D5a-17 | Medium | Correctness | A provider-directed wait longer than the ceiling is ended as a stall |
| dist-05-a | claude | F-D5a-18 | Low | Correctness | Calls without a stats block are killed at the ceiling from their start, however much work they have |
| dist-05-a | claude | F-D5a-19 | Low | Data loss | The prune purges any directory under <saves>-replaced, whatever its name |
| dist-05-a | claude | F-D5a-20 | Low | Data loss | At the cloud's root, a sync-mode backup now runs with no kept copy |
| dist-05-a | claude | F-D5a-21 | Low | Concurrency | A transfer that finishes as the ceiling fires is reported as 124 |
| dist-05-a | claude | F-D5a-22 | Low | Correctness | idle_timeout_seconds cannot read compound or sub-second durations |
| dist-05-a | claude | F-D5a-23 | Low | Concurrency | Two fixes exist only on the deliberate branch |
| dist-05-a | claude | F-D5a-24 | Low | Correctness | An automatic run's "did anything move" depends on rclone logging at INFO |
| dist-05-a | claude | F-D5a-25 | Low | Correctness | device_folder invents a shared name, and device.json is built without escaping |
| dist-05-a | claude | F-D5a-26 | Low | Resource | The settings phase touches the remote and starts rclone before its local "unchanged" test |
| dist-05-a | claude | F-D5a-27 | Low | Player text | Player text: "Try again." after whys that retrying cannot fix, and a warning that repeats for the stock layout |
| dist-05-a | claude | F-D5a-28 | Low | Documentation | Comments contradict the code and the rule file |
| dist-05-a | claude | F-D5a-29 | Low | Convention | Test hooks and copied validators live in the shipped script |
| dist-05-b | claude | F-D5b-01 | High | Resource | The seal stage keeps a full copy of every unpublished save, with no bound, even when cloud sync is off |
| dist-05-b | claude | F-D5b-02 | Medium | Correctness | Exit mode attributes any out-of-session change at a claimed path to the exiting session |
| dist-05-b | claude | F-D5b-03 | Medium | Data loss | A seal is trusted by name forever, and nothing is ever synced |
| dist-05-b | claude | F-D5b-04 | Medium | Correctness | The boot --full pass keeps recording after the card check fails |
| dist-05-b | claude | F-D5b-05 | Medium | Correctness | When --retire --unlink refuses a path, the player's delete silently does nothing |
| dist-05-b | claude | F-D5b-06 | Medium | Data loss | The stage GC deletes against a reference set it never verified |
| dist-05-b | claude | F-D5b-07 | Medium | Convention | cloud_backup resolves cloud_remote beside BASH_SOURCE, against the sibling-helper rule |
| dist-05-b | claude | F-D5b-08 | Medium | Upgrade path | project() validates the old pointers with the new folder policy, so a refused pointer cannot be rewritten |
| dist-05-b | claude | F-D5b-09 | Medium | Correctness | providers_valid refuses rclone backend types that contain a space |
| dist-05-b | claude | F-D5b-10 | Low | Correctness | cloud_capture --help prints the whole script |
| dist-05-b | claude | F-D5b-11 | Low | Resource | SIGTERM is ignored in every mode, including the detached --full |
| dist-05-b | claude | F-D5b-12 | Low | Correctness | retire_rel and rel_of do not refuse an interior // |
| dist-05-b | claude | F-D5b-13 | Low | Upgrade path | read() raises a bare OSError for a symlinked settings file |
| dist-05-b | claude | F-D5b-14 | Low | Correctness | The exit stamp can be malformed, overwritten by a non-game, or raced |
| dist-05-b | claude | F-D5b-15 | Low | Upgrade path | An unchanged exit writes an INFO line for ever on upgraded devices |
| dist-05-b | claude | F-D5b-16 | Low | Resource | A no-op exit pays for the whole manifest and for work it may not need |
| dist-05-b | claude | F-D5b-17 | Low | Data loss | RETIRED_MAX=200 drops the oldest deletions whether or not they were reconciled |
| dist-05-b | claude | F-D5b-18 | Low | Correctness | --adopt onto an occupied path overwrites its entry with no replaces, no warning, and possibly no seal |
| dist-05-b | claude | F-D5b-19 | Low | Correctness | The folder policy accepts the provider root for settings while its refusal text says a separate folder is requ |
| dist-05-b | claude | F-D5b-20 | Low | Correctness | --full refuses an empty saves root before asking whether anything is claimed |
| dist-05-b | claude | F-D5b-21 | Low | Documentation | Comments and rule file contradict the code |
| dist-05-b | claude | F-D5b-22 | Low | Convention | The Python file carries no ROCKNIX copyright line |
| dist-05-c | claude | F-D5c-01 | Medium | Correctness | Unrelated connection operations overwrite a pending folder review |
| dist-05-c | claude | F-D5c-02 | Medium | Security | Positional directory arguments bypass every scope check |
| dist-05-c | claude | F-D5c-03 | Medium | Player text | The readable refusal reasons are pre-empted or mapped to the wrong sentence |
| dist-05-c | claude | F-D5c-04 | Medium | Correctness | Verification lists the remote root, which bucket-scoped credentials cannot do |
| dist-05-c | claude | F-D5c-05 | Medium | Correctness | Media-only mode mixes --include with --exclude, so the excludes do not hold inside media folders |
| dist-05-c | claude | F-D5c-06 | Medium | Correctness | config_id hashes raw rclone.conf bytes, so a routine token refresh reads as changed settings |
| dist-05-c | claude | F-D5c-07 | Medium | Resource | A remote that hangs while the internet is up stalls once per unit, and a stopped unit does not stop the run |
| dist-05-c | claude | F-D5c-08 | Medium | Security | Staged copies of the credentials are never swept |
| dist-05-c | claude | F-D5c-09 | Low | Correctness | cloud_remote active's exit status is ignored and an empty context compares equal |
| dist-05-c | claude | F-D5c-10 | Low | Convention | Sibling helpers are resolved without readlink -f or the /usr/bin fallback |
| dist-05-c | claude | F-D5c-11 | Low | Concurrency | save() never checks the finalization itself before publishing |
| dist-05-c | claude | F-D5c-12 | Low | Player text | The sign-in path's verification can wait the whole 300 s budget on a dead endpoint |
| dist-05-c | claude | F-D5c-13 | Low | Player text | Player text names one menu two ways and uses wrong sentences for some failures |
| dist-05-c | claude | F-D5c-14 | Low | Correctness | Early refusals and killed runs leave the previous stamp, and one success stamp is written outside the lock |
| dist-05-c | claude | F-D5c-15 | Low | Correctness | remove()'s wrapper check refuses on host:port and timestamp text |
| dist-05-c | claude | F-D5c-16 | Low | Resource | Non-sign-in rclone calls inherit stdin |
| dist-05-c | claude | F-D5c-17 | Low | Correctness | The content folder is used as a raw string in bash and cleaned in Python |
| dist-05-c | claude | F-D5c-18 | Low | Correctness | has_content and content_bytes disagree on a symlinked system folder |
| dist-05-c | claude | F-D5c-19 | Low | Convention | Header, usage text and dead code |
| dist-05-c | claude | F-D5c-20 | Low | Documentation | The governing rule file still says ROMs and BIOS are never uploaded |
| dist-06-a | claude | F-D6a-01 | High | Data loss | Other tiers' folders pass as "systems" on restore, --all and match |
| dist-06-a | claude | F-D6a-02 | High | Data loss | The setup's own BIOS/README.txt satisfies "the cloud holds something" |
| dist-06-a | claude | F-D6a-03 | High | Correctness | rclone size object count is misread for 1,000 files or more |
| dist-06-a | claude | F-D6a-04 | Medium | Data loss | Match protects fewer scraper folders than the script itself declares |
| dist-06-a | claude | F-D6a-05 | Medium | Correctness | One oddly named folder in the cloud's ROMs/ aborts --all entirely |
| dist-06-a | claude | F-D6a-06 | Medium | Correctness | --selected reads BIOS presence fail-open |
| dist-06-a | claude | F-D6a-07 | Medium | Player text | Match tells the player a system "already matches the cloud" when it has no local folder |
| dist-06-a | claude | F-D6a-08 | Medium | Correctness | The scan counts the cloud's BIOS without the rule it applies to the device's |
| dist-06-a | claude | F-D6a-09 | Medium | Correctness | A selected system the cloud does not have fails the whole restore |
| dist-06-a | claude | F-D6a-10 | Medium | Upgrade path | An identity seeded from machine-id is kept for ever |
| dist-06-a | claude | F-D6a-11 | Medium | Correctness | A stopped unit does not stop the run |
| dist-06-a | claude | F-D6a-12 | Medium | Correctness | The stall guard has no counter for a destination hash |
| dist-06-a | claude | F-D6a-13 | Low | Data loss | absent_not_broken compares folder names case-sensitively |
| dist-06-a | claude | F-D6a-14 | Low | Correctness | --set-systems is not "whole or not at all" when the write fails |
| dist-06-a | claude | F-D6a-15 | Low | Player text | Failure sentences describe an upload or a cloud fault in a script that only downloads and deletes locally |
| dist-06-a | claude | F-D6a-16 | Low | Data loss | RCLONE_NET_OPTS reaches the deleting sync unfiltered |
| dist-06-a | claude | F-D6a-17 | Low | Correctness | --media-only mixes --include with --exclude |
| dist-06-a | claude | F-D6a-18 | Low | Correctness | Progress detection misses multi-thread copies |
| dist-06-a | claude | F-D6a-19 | Low | Resource | The guard's trace grows without bound in tmpfs, and its byte counter is coarse |
| dist-06-a | claude | F-D6a-20 | Low | Player text | The guard forces --progress onto calls that asked for --stats 0 |
| dist-06-a | claude | F-D6a-21 | Low | Correctness | "Network gone" is decided by pinging two public addresses |
| dist-06-a | claude | F-D6a-22 | Low | Upgrade path | An absent CONTENT_REMOTE key, or an absent conf file, is read as the cloud's root |
| dist-06-a | claude | F-D6a-23 | Low | Build/packaging | A missing ethtool is indistinguishable from "no adapter" |
| dist-06-a | claude | F-D6a-24 | Low | Correctness | The identity depends on inputs that vary by caller or build |
| dist-06-a | claude | F-D6a-25 | Low | Security | The comment's privacy claim for the hashed address is stronger than the hash |
| dist-06-a | claude | F-D6a-26 | Low | Upstream fit | Healing and legacy branches serve only ids that unpublished fork builds wrote |
| dist-06-a | claude | F-D6a-27 | Low | Convention | Sibling helpers are resolved without readlink -f or a /usr/bin fallback |
| dist-06-a | claude | F-D6a-28 | Low | Documentation | Comments, usage text and the rule file disagree with the code |
| dist-06-b | claude | F-D6b-01 | Medium | Concurrency | A connected answer in the no-route branch ends the wait as "no network" |
| dist-06-b | claude | F-D6b-02 | Medium | Correctness | A complete listing over 4,096 entries is thrown away, so sizeable libraries are unreadable |
| dist-06-b | claude | F-D6b-03 | Medium | Correctness | Saves the classifier recognises below depth three can never be listed |
| dist-06-b | claude | F-D6b-04 | Medium | Upgrade path | The scrub's "done" stamp has no rule-set version |
| dist-06-b | claude | F-D6b-05 | Medium | Correctness | misplaced at the content root is decided from names alone, and case-sensitively |
| dist-06-b | claude | F-D6b-06 | Medium | Correctness | One unrecognised file in the ROMs root turns a valid library into misplaced |
| dist-06-b | claude | F-D6b-07 | Medium | Correctness | A duplicate name makes the whole category invalid-listing |
| dist-06-b | claude | F-D6b-08 | Medium | Correctness | On FTP a folder that does not exist yet reads as unreadable, not missing |
| dist-06-b | claude | F-D6b-09 | Medium | Correctness | At boot, "not started yet" is indistinguishable from "radio off" and exits at once |
| dist-06-b | claude | F-D6b-10 | Medium | Security | The cloud-log rules are per line and keyed on a prefix; the family is then recorded clean |
| dist-06-b | claude | F-D6b-11 | Medium | Correctness | The validator's own rclone runs may be what "changes" the configuration |
| dist-06-b | claude | F-D6b-12 | Low | Correctness | A malformed helper answer crashes the validator instead of producing its JSON |
| dist-06-b | claude | F-D6b-13 | Low | Resource | An interrupted scrub leaves cloud_sync.log.scrub.<pid> behind for good |
| dist-06-b | claude | F-D6b-14 | Low | Build/packaging | The header calls timeout busybox-provided; the rule file says it is coreutils' |
| dist-06-b | claude | F-D6b-15 | Low | Resource | rclone backend features runs without the bounds its neighbours carry |
| dist-06-b | claude | F-D6b-16 | Low | Correctness | deeper-folders-not-checked is raised for folders that could not hold recognised content |
| dist-06-b | claude | F-D6b-17 | Low | Convention | The classifier is a second copy of the allowlist and the content excludes |
| dist-06-b | claude | F-D6b-18 | Low | Concurrency | The scrub renames a new file over logs other processes may be writing |
| dist-06-b | claude | F-D6b-19 | Low | Correctness | A selected root that is a file reads as an empty, accessible folder |
| dist-06-b | claude | F-D6b-20 | Low | Resource | A SIGKILL of the validator orphans its rclone in a session of its own |
| dist-06-b | claude | F-D6b-21 | Low | Correctness | --wait accepts values the arithmetic rejects |
| dist-06-b | claude | F-D6b-22 | Low | Security | The scrub's regexes run in whatever locale the boot environment gives |
| dist-06-b | claude | F-D6b-23 | Low | Convention | cloud_net_ready writes the log with its own function, not the package's helpers |
| dist-06-b | claude | F-D6b-24 | Low | Upstream fit | Shipped comments cite fork-internal commits, decision IDs, issue numbers and audit seats |
| dist-06-b | claude | F-D6b-25 | Low | Upstream fit | cloud_log_scrub repairs a leak its header dates to fork builds |
| dist-06-c | claude | F-D6c-01 | High | Correctness | Phone keyboard re-sends the whole box after one failed probe, and counts unsent text as sent |
| dist-06-c | claude | F-D6c-02 | High | Security | Provider passwords and the PIN cross the LAN in cleartext |
| dist-06-c | claude | F-D6c-03 | Medium | Correctness | sway_env() never detects "no session"; BrowserSession.stop() then raises before closing the lease |
| dist-06-c | claude | F-D6c-04 | Medium | Resource | rclone authorize is left running when the provider address cannot be read |
| dist-06-c | claude | F-D6c-05 | Medium | Correctness | submit() replays whatever was pasted |
| dist-06-c | claude | F-D6c-06 | Medium | Correctness | The gamepad bridge ends silently on any OSError |
| dist-06-c | claude | F-D6c-07 | Medium | Correctness | The collector thread has no catch-all, so an unexpected exception leaves the state at waiting |
| dist-06-c | claude | F-D6c-08 | Medium | Player text | The PIN page tells the player to type the last four digits of the address, which is the port |
| dist-06-c | claude | F-D6c-09 | Medium | Build/packaging | Cloud sign-in hard-depends on the RetroAchievements proxy package and on tools with no visible declaration |
| dist-06-c | claude | F-D6c-10 | Medium | Correctness | The two-label navigation domain is wrong for at least Microsoft personal accounts |
| dist-06-c | claude | F-D6c-11 | Medium | Correctness | The virtual keyboard is only correct under a US layout, and nothing pins one |
| dist-06-c | claude | F-D6c-12 | Low | Convention | pkill -f "rclone authorize" contradicts the file's own rule; the serve cleanup can kill a wrapper and waits a  |
| dist-06-c | claude | F-D6c-13 | Low | Upstream fit | Fork branding and internal audit identifiers ship in served pages and device names |
| dist-06-c | claude | F-D6c-14 | Low | Convention | Every log line is written as [INFO] |
| dist-06-c | claude | F-D6c-15 | Low | Correctness | The cursor-hide timeout is restored to a hard-coded 1000 and not restored on abnormal exit |
| dist-06-c | claude | F-D6c-16 | Low | Concurrency | reset_state removes the markers before it takes the lock |
| dist-06-c | claude | F-D6c-17 | Low | Correctness | The wait for rclone's link is measured on the wall clock |
| dist-06-c | claude | F-D6c-18 | Low | Player text | Failure wording does not fit the on-device path, and three of four pages are English-only |
| dist-06-c | claude | F-D6c-19 | Low | Concurrency | submit() can report failure in the instant between rclone exiting and the collector recording the token |
| dist-06-d | claude | F-D6d-01 | High | Security | The phone keyboard carries the PIN and the provider password over plain HTTP |
| dist-06-d | claude | F-D6d-02 | Medium | Concurrency | A SIGTERM during a teardown that did not start from a signal aborts holder.end() midway |
| dist-06-d | claude | F-D6d-03 | Medium | Security | cloud_remote create and update take credentials only as command-line arguments |
| dist-06-d | claude | F-D6d-04 | Medium | Correctness | choices and the fields count ignore each example's own Provider constraint |
| dist-06-d | claude | F-D6d-05 | Medium | Correctness | Any request whose first path segment is not the PIN counts as a wrong PIN, and ten end the phone session |
| dist-06-d | claude | F-D6d-06 | Medium | Build/packaging | The rclone package's script hard-imports raofflineproxy with no guard |
| dist-06-d | claude | F-D6d-07 | Medium | Concurrency | One unguarded daemon thread owns window open, close, reap and the budget check |
| dist-06-d | claude | F-D6d-08 | Low | Concurrency | cancel kills every rclone authorize on the device and resets state unconditionally |
| dist-06-d | claude | F-D6d-09 | Low | Player text | With no route, the serve blames another program or offers a loopback address |
| dist-06-d | claude | F-D6d-10 | Low | Security | REQUEST_TIMEOUT bounds each socket read, not the request |
| dist-06-d | claude | F-D6d-11 | Low | Security | The key field is logged verbatim despite "counts only" |
| dist-06-d | claude | F-D6d-12 | Low | Correctness | A non-ASCII PIN raises TypeError instead of being refused |
| dist-06-d | claude | F-D6d-13 | Low | Security | Page templates interpolate values without HTML escaping |
| dist-06-d | claude | F-D6d-14 | Low | Correctness | wait and close time out on the wall clock, and wait returns 0 with the pad still held |
| dist-06-d | claude | F-D6d-15 | Low | Correctness | open leaves its ticket and launch window live on its failure paths |
| dist-06-d | claude | F-D6d-16 | Low | Correctness | serve argument parsing misreads values and crashes on a non-numeric port or timeout |
| dist-06-d | claude | F-D6d-17 | Low | Documentation | cloud_remote's header contract does not match its code |
| dist-06-d | claude | F-D6d-18 | Low | Convention | cloud_remote turns any unexpected error into a traceback with exit 1, and logs failures at INFO |
| dist-06-d | claude | F-D6d-19 | Low | Player text | The fallback phone page mixes one French string with English and serves the stock 403 page |
| dist-06-d | claude | F-D6d-20 | Low | Correctness | create accepts the backends the file calls harmful, and update does not carry directory_markers |
| dist-07-a | claude | F-D7a-01 | High | Correctness | The active connection is looked up beside BASH_SOURCE, so a run through the Tools symlink refuses |
| dist-07-a | claude | F-D7a-02 | High | Correctness | A saves-root refusal has no on-device way out, and "try again" never works |
| dist-07-a | claude | F-D7a-03 | Medium | Security | A config that failed validation is sourced when the put-back of the good copy fails |
| dist-07-a | claude | F-D7a-04 | Medium | Correctness | Every deadline is wall-clock time on devices whose clock steps |
| dist-07-a | claude | F-D7a-05 | Medium | Correctness | On a size-only remote the manual restore cannot bring a cloud copy down over a newer local file, and says COMP |
| dist-07-a | claude | F-D7a-06 | Medium | Correctness | The settings phase judges its folder by listing the folder itself |
| dist-07-a | claude | F-D7a-07 | Medium | Upgrade path | A customised RESTOREPATH from upstream blocks every run and tells the player to edit a file |
| dist-07-a | claude | F-D7a-08 | Medium | Security | conf_valid lets the config set $0 and a variable the script executes |
| dist-07-a | claude | F-D7a-09 | Medium | Data loss | The candidate ships a known window in which a newer local save is replaced and kept for one cycle only |
| dist-07-a | claude | F-D7a-10 | Medium | Correctness | On FTP an absent saves folder is still a failure |
| dist-07-a | claude | F-D7a-11 | Medium | Concurrency | The first record can be made on the wrong card, and nothing in the product undoes it |
| dist-07-a | claude | F-D7a-12 | Medium | Player text | Runs that restored nothing say COMPLETED, exit 0 and stamp 0 |
| dist-07-a | claude | F-D7a-13 | Medium | Resource | Replaced saves are copied to the internal card and pruned only by a completed run |
| dist-07-a | claude | F-D7a-14 | Medium | Correctness | Reachability and blame are decided at the remote's root, not at the configured folder |
| dist-07-a | claude | F-D7a-15 | Medium | Correctness | The dev: identity is valid for one boot but the record outlives it |
| dist-07-a | claude | F-D7a-16 | Low | Documentation | Automatic runs override the listing and probe retry counts; the header comment says the opposite |
| dist-07-a | claude | F-D7a-17 | Low | Convention | The terminal-width guard is called unreliable in one phase and trusted in the other |
| dist-07-a | claude | F-D7a-18 | Low | Data loss | The partial-file sweep deletes any matching file in the whole ROM library |
| dist-07-a | claude | F-D7a-19 | Low | Correctness | bucket_dir_listed lists a slashless one-part folder inside itself |
| dist-07-a | claude | F-D7a-20 | Low | Correctness | cloud_saves_root reads SAVESPATH differently from the scripts it guards, and hangs on a bare --wait |
| dist-07-a | claude | F-D7a-21 | Low | Player text | Player-text defects |
| dist-07-a | claude | F-D7a-22 | Low | Correctness | The stamp can carry one phase's code with the other's reason, and one token breaks its own format |
| dist-07-a | claude | F-D7a-23 | Low | Convention | Unquoted expansions on folder values that may contain spaces |
| dist-07-a | claude | F-D7a-24 | Low | Correctness | The newest settings archive is chosen by a name stamp the packet elsewhere says cannot be trusted |
| dist-07-b | claude | F-D7b-01 | High | Data loss | The last-good config copy predates the one-time safety migrations, and their markers stop them from running ag |
| dist-07-b | claude | F-D7b-02 | Medium | Upgrade path | The first rules merge wakes rules that never took effect when they sit above the catch-all |
| dist-07-b | claude | F-D7b-03 | Medium | Upgrade path | A config whose last line has no trailing newline is never migrated |
| dist-07-b | claude | F-D7b-04 | Medium | Correctness | The "once only" mirror migration overrules the first deliberate sync on any device that never had it |
| dist-07-b | claude | F-D7b-05 | Medium | Correctness | cloud_scan lists settings archives at a folder cloud_setup does not use |
| dist-07-b | claude | F-D7b-06 | Medium | Correctness | --seed-folders validates the confirmed context, then creates folders from a different reader with defaults |
| dist-07-b | claude | F-D7b-07 | Medium | Correctness | An empty .layout read is treated as an unknown layout, which blocks the default folder on bucket remotes |
| dist-07-b | claude | F-D7b-08 | Medium | Upgrade path | cloud_setup and cloud_scan read only the new keys, and the update-time helper call is deleted |
| dist-07-b | claude | F-D7b-09 | Medium | Player text | A cloud that cannot be reached is reported as the provider rejecting the folder name |
| dist-07-b | claude | F-D7b-10 | Medium | Upgrade path | A customised RESTOREPATH is left to make every saves transfer refuse |
| dist-07-b | claude | F-D7b-11 | Medium | Correctness | The settings and content setters skip the checks the saves setter makes, and the "sibling check" does not exis |
| dist-07-b | claude | F-D7b-12 | Medium | Upgrade path | The key carry-over reproduces the nested layout the shipped conf forbids, and the saves allowlist now admits t |
| dist-07-b | claude | F-D7b-13 | Medium | Convention | cloud_remote is resolved through BASH_SOURCE with no readlink and no /usr/bin fallback |
| dist-07-b | claude | F-D7b-14 | Low | Correctness | cloud_scan exits without a reason on several paths and loses the codes it is written to handle |
| dist-07-b | claude | F-D7b-15 | Low | Correctness | --free-auth-port reports OK without checking the port, and kills any rclone config |
| dist-07-b | claude | F-D7b-16 | Low | Upgrade path | The rules merge drops a last line that has no newline |
| dist-07-b | claude | F-D7b-17 | Low | Correctness | main edits the live config in place, outside the validate-and-rename the helper describes |
| dist-07-b | claude | F-D7b-18 | Low | Resource | Worst-case time for --folder-state is several bounded calls in sequence, and one backend features call has no  |
| dist-07-b | claude | F-D7b-19 | Low | Correctness | trim_cloud_log can lose lines and can replace the log with an empty file |
| dist-07-b | claude | F-D7b-20 | Low | Resource | The duplicate cleanup rewrites the config on every run |
| dist-07-b | claude | F-D7b-21 | Low | Player text | Seed and setter reporting: duplicate rows, a note failure reported as "couldn't be created", silent exits, mac |
| dist-07-b | claude | F-D7b-22 | Low | Documentation | Shipped comments and headers describe behaviour the code in this packet does not have |
| dist-07-b | claude | F-D7b-23 | Low | Convention | Convention departures in the new scripts |
| dist-07-c | claude | F-D7c-01 | High | Security | redact_credentials leaves the tail of an unquoted credential that contains a space, quote, & or ; |
| dist-07-c | claude | F-D7c-02 | Medium | Concurrency | wait_lock replaces the caller's INT/TERM/EXIT traps and never restores them |
| dist-07-c | claude | F-D7c-03 | Medium | Data loss | settings_base treats a missing final newline as a torn write and drops the last line |
| dist-07-c | claude | F-D7c-04 | Medium | Upgrade path | Three new exit 1 points let one minor migration stop every later one |
| dist-07-c | claude | F-D7c-05 | Medium | Upgrade path | RetroAchievements default keys are renamed with no migration or dual read in the packet |
| dist-07-c | claude | F-D7c-06 | Medium | Correctness | Settings-archive discovery fails on FTP when the first candidate folder does not exist |
| dist-07-c | claude | F-D7c-07 | Medium | Concurrency | The lock names $$, so a holder killed inside a subshell leaves a lock nobody can reap |
| dist-07-c | claude | F-D7c-08 | Medium | Correctness | A failed or missing device-ID helper silently turns archive discovery into "flat legacy only" |
| dist-07-c | claude | F-D7c-09 | Medium | Correctness | The card-wait condition reads GAMES_DEVICE, but the hunk adds no assignment before the loop |
| dist-07-c | claude | F-D7c-10 | Low | Correctness | external_node_present counts a built-in eMMC as a card "in, not probed yet" |
| dist-07-c | claude | F-D7c-11 | Low | Concurrency | post-update's new system.cfg writers bypass the settings lock and leave full copies behind when interrupted |
| dist-07-c | claude | F-D7c-12 | Low | Upgrade path | es_savestates.cfg joins a move-and-link loop that discards the owner's copy on the second update |
| dist-07-c | claude | F-D7c-13 | Low | Security | Secondary gaps in redact_credentials |
| dist-07-c | claude | F-D7c-14 | Low | Convention | The new rclone script carries a personal handle as its name and only copyright |
| dist-07-c | claude | F-D7c-15 | Low | Documentation | The cloud rule file no longer matches the diff |
| dist-07-c | claude | F-D7c-16 | Low | Build/packaging | zerotier unpack() does not carry tar's status, and overrides a core function |
| dist-07-c | claude | F-D7c-17 | Low | Player text | 007-rootpw console line misstates the device's state |
| dist-07-c | claude | F-D7c-18 | Low | Correctness | sort_settings logs one cause for four different failures |
| dist-08-a | claude | F-D8a-01 | High | Data loss | The pre-restore copy and the restore mark are not flushed before extraction starts |
| dist-08-a | claude | F-D8a-02 | High | Upgrade path | valid() rejects a system.cfg with a comment or indented line, and recovery then overwrites it |
| dist-08-a | claude | F-D8a-03 | Medium | Player text | take_lock reports "already running" when the backups folder cannot be opened |
| dist-08-a | claude | F-D8a-04 | Medium | Data loss | After a failed revert the player is told to retry, and the retry re-bases on the half-restored tree |
| dist-08-a | claude | F-D8a-05 | Medium | Correctness | A config key ending in _pass refuses the whole backup, and the refusal says nothing to do |
| dist-08-a | claude | F-D8a-06 | Medium | Security | ./-prefixed member names are accepted, but the restore's exclusion patterns are not written for them |
| dist-08-a | claude | F-D8a-07 | Medium | Security | The credential scan cannot read XML, JSON or CamelCase keys, so es_settings.cfg is guarded by three hard-coded |
| dist-08-a | claude | F-D8a-08 | Medium | Data loss | verify boots on a system.cfg that backup classifies as cut |
| dist-08-a | claude | F-D8a-09 | Medium | Security | Pre-restore copies holding every password stay on the games card after a successful restore |
| dist-08-a | claude | F-D8a-10 | Low | Correctness | SETTINGS_BACKUPS accepts any /storage/*, including ancestors of what is backed up |
| dist-08-a | claude | F-D8a-11 | Low | Correctness | Rotation moves one archive with an unchecked, overwriting mv; other root archives stay and keep being uploaded |
| dist-08-a | claude | F-D8a-12 | Low | Correctness | A failed mark read-back leaves the mark in place; several temp files leak |
| dist-08-a | claude | F-D8a-13 | Low | Upgrade path | A seed left by an older image is archived as the player's edit and restored over a newer image's file |
| dist-08-a | claude | F-D8a-14 | Low | Upgrade path | The live-symlink test looks at the last path component only |
| dist-08-a | claude | F-D8a-15 | Low | Player text | Screen text breaks the script's own rule in three places |
| dist-08-a | claude | F-D8a-16 | Low | Convention | The archive now carries artwork the cloud rule says is never uploaded, and the rule still describes a .zip |
| dist-08-a | claude | F-D8a-17 | Low | Documentation | Dead branches and comments that describe code that is not there |
| dist-08-a | claude | F-D8a-18 | Low | Upgrade path | Nothing in the packet answers "does old code read new data?" |
| dist-08-b | claude | F-D8b-01 | High | Correctness | A launch refused after its ticket is claimed can never be cleared; every later launch is refused until reboot |
| dist-08-b | claude | F-D8b-02 | Medium | Correctness | retire records UNKNOWN when the scope is demonstrably empty; a finished session is reported as a failed launch |
| dist-08-b | claude | F-D8b-03 | Medium | Correctness | A non-ASCII byte in /proc/1/mountinfo refuses every managed launch |
| dist-08-b | claude | F-D8b-04 | Medium | Resource | rocknix-evidence collect copies the sealed save store into the archive and runs the text filter over it |
| dist-08-b | claude | F-D8b-05 | Medium | Correctness | factoryreset failure paths leave the device half-reset and running, with no restart and no instruction |
| dist-08-b | claude | F-D8b-06 | Medium | Correctness | run executes a failing single-path command twice |
| dist-08-b | claude | F-D8b-07 | Medium | Correctness | Shell-script ROMs without a #! line no longer start |
| dist-08-b | claude | F-D8b-08 | Medium | Upgrade path | The empty-password fix does not answer what was already written |
| dist-08-b | claude | F-D8b-09 | Medium | Security | When the credential filter cannot finish, collect leaves unfiltered pieces and tells the player where they are |
| dist-08-b | claude | F-D8b-10 | Medium | Test gap | The whole-or-cut verdict in rocknix-corekeep depends on gzip -l |
| dist-08-b | claude | F-D8b-11 | Low | Correctness | The none fallbacks in rocknix-evidence show can never print |
| dist-08-b | claude | F-D8b-12 | Low | Security | The management flags of rocknix-corekeep are reachable from the kernel's %e |
| dist-08-b | claude | F-D8b-13 | Low | Resource | A failed gzip leaves the partial dump on the card under a note that says NOT KEPT |
| dist-08-b | claude | F-D8b-14 | Low | Correctness | rocknix-info guards on BUILD_TIMESTAMP and prints BUILD_DATE |
| dist-08-b | claude | F-D8b-15 | Low | Correctness | --thp never leaves shared-memory huge pages on advise; the mode is never validated at set time |
| dist-08-b | claude | F-D8b-16 | Low | Resource | collect has no free-space floor and archives are never pruned |
| dist-08-b | claude | F-D8b-17 | Low | Player text | A failed default copy says nothing about the configuration it has just removed |
| dist-08-b | claude | F-D8b-18 | Low | Player text | rocknix-update prints a URL as its instruction and carries a typo |
| dist-08-b | claude | F-D8b-19 | Low | Concurrency | Every snapshot takes the cloud transfer lock in order to report on it |
| dist-08-b | claude | F-D8b-20 | Low | Correctness | A failing filter rotates an empty page into the snapshot ring |
| dist-08-b | claude | F-D8b-21 | Low | Player text | The two refusal sentences in runemu.sh are hard-coded in English and French |
| dist-08-b | claude | F-D8b-22 | Low | Security | The helper proves descent and repetition, not identity or execution |
| dist-08-b | claude | F-D8b-23 | Low | Correctness | Games now inherit Python's ignored SIGPIPE and SIGXFSZ |
| dist-08-b | claude | F-D8b-24 | Low | Upgrade path | mgba-interframe-once can overwrite a chosen OFF |
| dist-08-b | claude | F-D8b-25 | Low | Correctness | The free-space read in rocknix-corekeep can fail closed on a long device name |
| dist-08-c | claude | F-D8c-01 | High | Build/packaging | EmulationStation builds only from one host path, one /tmp tar and five device/arch tuples |
| dist-08-c | claude | F-D8c-02 | High | Data loss | wifictl connect deletes the saved profile before the attempt, so a failed attempt forgets the network |
| dist-08-c | claude | F-D8c-03 | High | Data loss | Hang policy reboots every device on any 120 s uninterruptible stall |
| dist-08-c | claude | F-D8c-04 | Medium | Correctness | input_sense drops upstream's fallback and SIGKILL escalation; a hung emulator cannot be exited |
| dist-08-c | claude | F-D8c-05 | Medium | Correctness | current, saved, forget and join exit 0 with nothing when the adapter or nmcli is missing |
| dist-08-c | claude | F-D8c-06 | Medium | Security | A ScreenScraper developer login is hard-coded in the recipe |
| dist-08-c | claude | F-D8c-07 | Medium | Security | join copies the Wi-Fi key from NetworkManager into system.cfg |
| dist-08-c | claude | F-D8c-08 | Medium | Correctness | pin_wifi still splits terse nmcli output on every colon |
| dist-08-c | claude | F-D8c-09 | Medium | Correctness | list and scanlist fail outright when a rescan is refused, and scanlist rescans twice |
| dist-08-c | claude | F-D8c-10 | Medium | Correctness | The per-unit hostname never arrives if the adapter is absent at ~2 s and no id is stored |
| dist-08-c | claude | F-D8c-11 | Medium | Build/packaging | The ntfs-3g override defines post_makeinstall_target for every device and calls an undeclared patchelf |
| dist-08-c | claude | F-D8c-12 | Medium | Upgrade path | Every launch with RetroAchievements enabled and the offline toggle off blanks cheevos_custom_host; the proxy p |
| dist-08-c | claude | F-D8c-13 | Medium | Upgrade path | Log redaction is fixed forward only; the packet shows no answer for passwords already in exec.log |
| dist-08-c | claude | F-D8c-14 | Low | Correctness | The kill debounce uses wall-clock seconds |
| dist-08-c | claude | F-D8c-15 | Low | Correctness | A failed iw reg set makes the scan list fail |
| dist-08-c | claude | F-D8c-16 | Low | Upstream fit | Unknown commands exit 0, three upstream commands are gone, and two new ones are undocumented |
| dist-08-c | claude | F-D8c-17 | Low | Upgrade path | Upgraded devices on the default name are renamed with no player notice |
| dist-08-c | claude | F-D8c-18 | Low | Resource | The pstore archive loses its age-out, and the opt-out marker does not cover it |
| dist-08-c | claude | F-D8c-19 | Low | Correctness | saved lists the netplay profile, and forget says "disconnected" for a profile active on another adapter |
| dist-08-c | claude | F-D8c-20 | Low | Correctness | connect-open leaves the settings and the pin on the previous network |
| dist-08-c | claude | F-D8c-21 | Low | Upgrade path | The "auto" screen-gap choice is removed with no handling of a stored value |
| dist-08-c | claude | F-D8c-22 | Low | Correctness | add_setting_either falls back only on a fully empty lookup |
| dist-08-c | claude | F-D8c-23 | Low | Documentation | Rule file and recipe disagree on the build directory, and the recipe's comments are not readable |
| dist-08-c | claude | F-D8c-24 | Low | Convention | rocknix-report-stats.timer is masked by committing a symlink to /dev/null |
| dist-08-c | claude | F-D8c-25 | Low | Build/packaging | Device-gated packaging for things that are not device-specific |
| dist-09-a | claude | F-D9a-01 | High | Resource | FEX download and extraction share a hard 900-second limit, with no resume |
| dist-09-a | claude | F-D9a-02 | Medium | Upgrade path | A dangling Steam link from the old installer blocks reinstall with a raw errno message |
| dist-09-a | claude | F-D9a-03 | Medium | Correctness | A "committed" journal that fails re-validation refuses every later install and strands the previous RootFS |
| dist-09-a | claude | F-D9a-04 | Medium | Player text | The fetcher's output is hidden from the player and deleted on failure |
| dist-09-a | claude | F-D9a-05 | Medium | Build/packaging | Install Steam.sh now requires python3; the diff declares no dependency |
| dist-09-a | claude | F-D9a-06 | Medium | Build/packaging | GENERIC_X64 drops four cores from the build with no matching change to the launcher entries |
| dist-09-a | claude | F-D9a-07 | Medium | Correctness | The saved layout plan is invalidated when the installer itself creates a missing parent directory |
| dist-09-a | claude | F-D9a-08 | Medium | Test gap | The updater hard-codes facts about a rolling third-party image, with no test in the packet |
| dist-09-a | claude | F-D9a-09 | Low | Correctness | IDTECH_CORES pins are written on GENERIC_X64 although idtech-lr is dropped there |
| dist-09-a | claude | F-D9a-10 | Low | Correctness | The pin filter drops mednafen, an emulator named in the same file |
| dist-09-a | claude | F-D9a-11 | Low | Player text | Raw exception text and internal terms reach the player; the retry advice cannot work for fixed failures |
| dist-09-a | claude | F-D9a-12 | Low | Convention | Two patches share the 001- prefix, and comments cite fork-only trackers |
| dist-09-a | claude | F-D9a-13 | Low | Upgrade path | The old installer's leftover ArchLinux.sqsh is no longer cleaned, and a refresh now needs more free space |
| dist-09-a | claude | F-D9a-14 | Low | Concurrency | The signal handler raises an OSError subclass, which os.walk swallows |
| dist-09-a | claude | F-D9a-15 | Low | Resource | The guardian walks the whole staging tree every second |
| dist-09-a | claude | F-D9a-16 | Low | Correctness | An existing Steam folder that is not a link to the library is accepted without a word |
| dist-09-a | claude | F-D9a-17 | Low | Upgrade path | FEX directories reached through a symlink or on another filesystem are refused |
| dist-09-a | claude | F-D9a-18 | Low | Correctness | The FEX updater does not validate its data-path argument, and the FEX_DATA default was removed here |
| dist-09-a | claude | F-D9a-19 | Low | Build/packaging | core-pins can disagree with the cores in the image |
| dist-09-a | claude | F-D9a-20 | Low | Convention | Tiny5-OFL.txt ships with no font visible in the packet, and its copyright line needs checking |
| dist-09-b | claude | F-D9b-01 | High | Correctness | A hard interruption during the client download bricks the installer permanently |
| dist-09-b | claude | F-D9b-02 | High | Correctness | Client extraction is pinned to one archive build while the download follows a moving beta channel |
| dist-09-b | claude | F-D9b-03 | Medium | Upgrade path | Artifacts written by the previous installer are refused forever or orphaned |
| dist-09-b | claude | F-D9b-04 | Medium | Correctness | Runtime journal has stuck states recovery cannot leave |
| dist-09-b | claude | F-D9b-05 | Medium | Correctness | The "durable v2" checkpoint adds states that can only refuse |
| dist-09-b | claude | F-D9b-06 | Medium | Correctness | Fixed wall-clock caps and no resume replace wget -c |
| dist-09-b | claude | F-D9b-07 | Medium | Resource | Proton versions are never pruned |
| dist-09-b | claude | F-D9b-08 | Medium | Upgrade path | An existing client with a missing or re-pointed support folder stops the whole installer |
| dist-09-b | claude | F-D9b-09 | Medium | Correctness | Runtime pre-validation and extraction disagree on link targets |
| dist-09-b | claude | F-D9b-10 | Medium | Security | Runtime and Proton archives are executed without digest verification, over wget |
| dist-09-b | claude | F-D9b-11 | Medium | Build/packaging | New runtime dependencies have no declaration in the packet |
| dist-09-b | claude | F-D9b-12 | Low | Player text | Refusal messages give the player nothing to act on |
| dist-09-b | claude | F-D9b-13 | Low | Upgrade path | registry.vdf is no longer refreshed on upgraded devices |
| dist-09-b | claude | F-D9b-14 | Low | Convention | Dead constants, dead code and a misleading comment |
| dist-09-b | claude | F-D9b-15 | Low | Correctness | Deflate loop never drains pending output |
| dist-09-b | claude | F-D9b-16 | Low | Correctness | sway-init appends to the env file and widens card detection on every device |
| dist-09-c | claude | F-D9c-01 | High | Correctness | OS_BUILD assignment removed, key still written to /etc/os-release |
| dist-09-c | claude | F-D9c-02 | Medium | Correctness | build_distro prune defeats the "identity never reused" guard and deletes prior candidates |
| dist-09-c | claude | F-D9c-03 | Medium | Correctness | Identity record is written before any image exists |
| dist-09-c | claude | F-D9c-04 | Medium | Security | Secret filter in get_env misses common secret names |
| dist-09-c | claude | F-D9c-05 | Medium | Build/packaging | get_env silently drops non-secret variables |
| dist-09-c | claude | F-D9c-06 | Medium | Build/packaging | Five build entry points hard-depend on ./tools/watch-build |
| dist-09-c | claude | F-D9c-07 | Medium | Build/packaging | --wrap-mode=nodownload fixes forward only and can silently disable optional features |
| dist-09-c | claude | F-D9c-08 | Medium | Build/packaging | build_distro now uses DISTRONAME for build roots; the rule file says build.ROCKNIX-… |
| dist-09-c | claude | F-D9c-09 | Medium | Build/packaging | New bootloader/install hook sourced during release assembly, undocumented |
| dist-09-c | claude | F-D9c-10 | Medium | Upgrade path | /etc/os-release and /etc/release change meaning; upstream version knobs removed |
| dist-09-c | claude | F-D9c-11 | Medium | Test gap | "Credential bytes remain device-only" is asserted by a source grep |
| dist-09-c | claude | F-D9c-12 | Medium | Test gap | validate_history passes with no frames and trusts frame_slots_expected as a policy switch |
| dist-09-c | claude | F-D9c-13 | Low | Test gap | Negative controls that accept any error, and fixtures that encode the unchecked case |
| dist-09-c | claude | F-D9c-14 | Low | Documentation | README says the adapter controls passed; the test file calls itself UNRUN |
| dist-09-c | claude | F-D9c-15 | Low | Correctness | sway-ready defaults are not passed to the tools it runs, and it reports no cause |
| dist-09-c | claude | F-D9c-16 | Low | Convention | mkdir → mkdir -p in scripts/extract with no stated reason |
| dist-09-c | claude | F-D9c-17 | Low | Correctness | Identity JSON built by unescaped heredoc; git remote get-url origin errors without an origin |
| dist-09-c | claude | F-D9c-18 | Low | Test gap | pkgcheck exit status has no control |
| dist-09-c | claude | F-D9c-19 | Low | Convention | New files without SPDX or copyright lines; test placed in scripts/ |
| es-01-a | claude | F-E1a-01 | Medium | Correctness | A launch that logs a banner and no rotation line overwrites a good record with a trusted zero |
| es-01-a | claude | F-E1a-02 | Medium | Correctness | Three protocol lines still read numbers with atoi/atol, so garbage reads as zero |
| es-01-a | claude | F-E1a-03 | Medium | Player text | The create-folder offer discards the script's why and exit code |
| es-01-a | claude | F-E1a-04 | Medium | Resource | waitCloudSignIn blocks the interface thread with the renderer down and no bound, and its two comments disagree |
| es-01-a | claude | F-E1a-05 | Medium | Correctness | A time-box that closes is indistinguishable from an empty answer |
| es-01-a | claude | F-E1a-06 | Medium | Upgrade path | The update guard depends on an environment variable and fails open |
| es-01-a | claude | F-E1a-07 | Medium | Resource | The boxes bound the command, not the read; a descendant that survives SIGTERM holds the pipe |
| es-01-a | claude | F-E1a-08 | Medium | Upgrade path | Distrusting every existing rotation record loses correct ones where the table cannot stand in |
| es-01-a | claude | F-E1a-09 | Medium | Player text | Two whys the rule file lists as printed by backuptool are not keys of whySentences |
| es-01-a | claude | F-E1a-10 | Low | Correctness | The launch-log age test does not prove the last banner belongs to this session |
| es-01-a | claude | F-E1a-11 | Low | Correctness | The ping box sits inside the healthy worst case it replaces |
| es-01-a | claude | F-E1a-12 | Low | Correctness | getCurrentWifiSsid reads a bare exit 1 as the answer "joined to none" |
| es-01-a | claude | F-E1a-13 | Low | Resource | lookupDue is true on every boot where the clock starts behind the last stamp |
| es-01-a | claude | F-E1a-14 | Low | Upgrade path | exitSyncOwed tests the token where parseLastRun reads the code |
| es-01-a | claude | F-E1a-15 | Low | Correctness | Offer arguments are split on \| with no escape, and \| is a legal folder character |
| es-01-a | claude | F-E1a-16 | Low | Correctness | Runs are classified by substring over the whole command line |
| es-01-a | claude | F-E1a-17 | Low | Correctness | A blank output line reaches the callbacks as "\n", so the empty-line guard does not fire |
| es-01-a | claude | F-E1a-18 | Low | Correctness | The record's two readers disagree, and a table prefix collision ends the search |
| es-01-a | claude | F-E1a-19 | Low | Player text | actionCandidates returns nothing when there is an in-place clause and no recovery |
| es-01-a | claude | F-E1a-20 | Low | Correctness | parseLastRun does not normalise the why after one of its own tokens |
| es-01-a | claude | F-E1a-21 | Low | Correctness | recordAfterSession logs and caches a write it never checked |
| es-01-a | claude | F-E1a-22 | Low | Player text | Player text that names different places and words for the same thing |
| es-01-a | claude | F-E1a-23 | Low | Documentation | The rule files and the code disagree in four places, and three comments are stale |
| es-01-a | claude | F-E1a-24 | Low | Correctness | getBiosInformations silently drops the system filter when all is set |
| es-01-a | claude | F-E1a-25 | Low | Test gap | CloudFolderValidation accepts a self-contradictory row |
| es-01-a | claude | F-E1a-26 | Low | Build/packaging | Build list and option nits |
| es-01-b | claude | F-E1b-01 | Medium | Correctness | A why printed before a later part's first unit is blamed on the previous part's last unit |
| es-01-b | claude | F-E1b-02 | Medium | Correctness | A screenshot is matched to a game by bare stem, first system wins |
| es-01-b | claude | F-E1b-03 | Medium | Correctness | Lines over 1024 bytes are cut and then parsed as if whole |
| es-01-b | claude | F-E1b-04 | Medium | Test gap | The page's rclone parsing lives in the job, private, beside a second parser in CloudText |
| es-01-b | claude | F-E1b-05 | Medium | Correctness | Run totals under-count when a second rclone in a unit starts above the first one's last value |
| es-01-b | claude | F-E1b-06 | Medium | Player text | A part that ends on a sentinel code (69, 75) is recorded as a failed item in the tier path only |
| es-01-b | claude | F-E1b-07 | Medium | Security | The stop target is taken from any >>> pid line in a stream that also carries file names |
| es-01-b | claude | F-E1b-08 | Medium | Correctness | A marker glued to an unterminated rclone line is consumed as that line |
| es-01-b | claude | F-E1b-09 | Low | Convention | The outcome set and its comment disagree with es-player-text.md |
| es-01-b | claude | F-E1b-10 | Low | Documentation | Comments that contradict the code beside them |
| es-01-b | claude | F-E1b-11 | Low | Convention | Non-ASCII byte in a comment |
| es-01-b | claude | F-E1b-12 | Low | Correctness | The no-tier fallback lists one unit once per why |
| es-01-b | claude | F-E1b-13 | Low | Correctness | The stem index is dropped after a game session but not after a rescan |
| es-01-b | claude | F-E1b-14 | Low | Documentation | CloudText.h says translation stays outside, then declares functions that return translated text |
| es-01-b | claude | F-E1b-15 | Low | Concurrency | A stop that lands as the command fails on its own is reported as a stop |
| es-01-b | claude | F-E1b-16 | Low | Concurrency | File I/O and the session signal run under the lock the page reads each frame |
| es-01-b | claude | F-E1b-17 | Low | Player text | FILE or FILES is chosen by comparing the script's text with "1" |
| es-01-b | claude | F-E1b-18 | Low | Correctness | The 4:3 table is keyed on the theme folder alone |
| es-01-c | claude | F-E1c-01 | High | Data loss | sPlayThroughSend leaks across launches and suppresses the saves-sync gate |
| es-01-c | claude | F-E1c-02 | High | Data loss | An UNKNOWN retirement is decided by one helper call and drops the session's exit work for good |
| es-01-c | claude | F-E1c-03 | Medium | Correctness | "Helper did not answer" is treated as "ticket held", with side effects that are never undone |
| es-01-c | claude | F-E1c-04 | Medium | Resource | About ten helper processes per game cycle, nine on the interface thread |
| es-01-c | claude | F-E1c-05 | Medium | Correctness | LaunchTemplate.h describes fixes FileData.cpp does not apply |
| es-01-c | claude | F-E1c-06 | Medium | Correctness | A capture that never returns blocks every managed launch with "TRY AGAIN IN A MOMENT" |
| es-01-c | claude | F-E1c-07 | Medium | Correctness | The RVZ attempt identity is not stable on FAT/exFAT or FUSE storage, so the retry bound never holds |
| es-01-c | claude | F-E1c-08 | Medium | Correctness | With SAVE METADATA ON EXIT off, automatic RVZ hashing never runs and still spends attempts |
| es-01-c | claude | F-E1c-09 | Medium | Correctness | The pre-launch recheck fails silently |
| es-01-c | claude | F-E1c-10 | Medium | Upgrade path | Launches the policy does not declare are refused, with no read-both path visible |
| es-01-c | claude | F-E1c-11 | Medium | Concurrency | Stopping the offline top-up signals one pid, and the wait has no hard stop |
| es-01-c | claude | F-E1c-12 | Medium | Concurrency | Deferred launches hold a raw FileData* across waits of up to 45 s |
| es-01-c | claude | F-E1c-13 | Low | Resource | call() treats EINTR as failure and can leave the helper unkilled and unreaped |
| es-01-c | claude | F-E1c-14 | Low | Player text | New player strings break the text rules |
| es-01-c | claude | F-E1c-15 | Low | Documentation | es-player-text.md still specifies the questions this diff removes |
| es-01-c | claude | F-E1c-16 | Low | Documentation | Stale comments, a misleading log line and dead branches |
| es-01-c | claude | F-E1c-17 | Low | Security | The retirement receipt is logged whole and unmasked |
| es-01-c | claude | F-E1c-18 | Low | Test gap | The launch gate state machine has no test seam |
| es-01-d | claude | F-E1d-01 | Medium | Correctness | A restart-required answer under a new id or generation ends observation with no notice |
| es-01-d | claude | F-E1d-02 | Medium | Correctness | Pending awards, ready ids and the ready count return "none" for "could not be told" |
| es-01-d | claude | F-E1d-03 | Medium | Correctness | A patch or set whose every entry is junk parses as a valid game with no achievements |
| es-01-d | claude | F-E1d-04 | Medium | Correctness | cached_game_ids.txt is a bare-digit record that the three-byte trap reads as empty |
| es-01-d | claude | F-E1d-05 | Medium | Correctness | A stale online_state.json is taken at its word |
| es-01-d | claude | F-E1d-06 | Medium | Correctness | stopRun() signals whatever pid the lock file names |
| es-01-d | claude | F-E1d-07 | Low | Correctness | Success is read three different ways, and a miss is recognised by one English sentence |
| es-01-d | claude | F-E1d-08 | Low | Correctness | An unreadable or rejected recovery status is never logged |
| es-01-d | claude | F-E1d-09 | Low | Convention | The recovery files compile only through another header's includes |
| es-01-d | claude | F-E1d-10 | Low | Documentation | Comments that disagree with the code or are malformed |
| es-01-d | claude | F-E1d-11 | Low | Correctness | parseStoreGame marks unlock counts unknown only when unlocked itself is null |
| es-01-d | claude | F-E1d-12 | Low | Correctness | Integer conversions truncate or defer to an unbounded helper |
| es-01-d | claude | F-E1d-13 | Low | Resource | A pending recovery spawns the lifecycle process every two seconds for up to 21 minutes |
| es-01-d | claude | F-E1d-14 | Low | Test gap | The observer's decision order sits where no unit test can reach it |
| es-01-d | claude | F-E1d-15 | Low | Player text | The notice uses RESTART for two different things and offers no fix |
| es-01-d | claude | F-E1d-16 | Low | Convention | observe() starts a process without reading the toggle |
| es-01-d | claude | F-E1d-17 | Low | Security | badgeUrl puts an unvalidated JSON string into a URL path |
| es-01-d | claude | F-E1d-18 | Low | Documentation | toggleDeclined's comment and code name different tokens |
| es-01-d | claude | F-E1d-19 | Low | Correctness | parse() calls MemberCount() with no object check of its own |
| es-02-a | claude | F-E2a-01 | Medium | Correctness | With no web API key, the achievements pages refuse online what they show offline |
| es-02-a | claude | F-E2a-02 | Medium | Convention | OfflineScanJob stops its command by process group, which the repository's own rule says is not the whole comma |
| es-02-a | claude | F-E2a-03 | Medium | Concurrency | The owed-saves decision is made before a wait of up to 120 seconds and not re-asked |
| es-02-a | claude | F-E2a-04 | Medium | Correctness | A top-up refused because a scan holds the run raises a COULDN'T FINISH card over the scan |
| es-02-a | claude | F-E2a-05 | Medium | Correctness | A wrong password answered with HTTP 401 is not reported as refused |
| es-02-a | claude | F-E2a-06 | Medium | Concurrency | The save-state worker holds the scripts' transfer lock for a whole copy, past the one-second wait the design r |
| es-02-a | claude | F-E2a-07 | Medium | Correctness | The owed saves sync at a link's return is gated on offline achievements being available |
| es-02-a | claude | F-E2a-08 | Medium | Correctness | The send card's 45-second bound is on the whole send, not on a send that has stopped moving |
| es-02-a | claude | F-E2a-09 | Medium | Data loss | The new-slot copy still removes a file whenever two spellings of a path differ |
| es-02-a | claude | F-E2a-10 | Medium | Data loss | An invalid slot now takes the numbered-slot path at launch and at game end |
| es-02-a | claude | F-E2a-11 | Medium | Correctness | The top-up decides whether a stamp is its own by wall clock |
| es-02-a | claude | F-E2a-12 | Low | Correctness | A stray thumbnail at the free slot refuses every copy, and the slot is not reserved between press and copy |
| es-02-a | claude | F-E2a-13 | Low | Security | >>> pid is accepted from any line, with any value |
| es-02-a | claude | F-E2a-14 | Low | Concurrency | A queued refresh calls the callback captured when it was posted, not the one set last |
| es-02-a | claude | F-E2a-15 | Low | Concurrency | Detached card threads use the card after the window may be gone |
| es-02-a | claude | F-E2a-16 | Low | Correctness | Three ways two cards can be up at once |
| es-02-a | claude | F-E2a-17 | Low | Player text | Every non-401/403 failure counts as the network, and raw libcurl text still reaches the page |
| es-02-a | claude | F-E2a-18 | Low | Player text | EVERYTHING'S UP TO DATE. is reachable only when nothing is ready |
| es-02-a | claude | F-E2a-19 | Low | Resource | Exit waits five seconds per queued job, not five in all |
| es-02-a | claude | F-E2a-20 | Low | Documentation | Comments that contradict the code beside them |
| es-02-a | claude | F-E2a-21 | Low | Convention | The trophy macro is a bare space as embedded |
| es-02-a | claude | F-E2a-22 | Low | Test gap | The card and queue decisions have no pure seam to test |
| es-02-b | claude | F-E2b-01 | High | Concurrency | ThreadedHasher::start() uses and installs the hasher after its threads may have deleted it |
| es-02-b | claude | F-E2b-02 | High | Correctness | A failed part cannot make a zero exit code a failure |
| es-02-b | claude | F-E2b-03 | Medium | Correctness | A manual sync against a cloud with no saves folder is reported and stamped COMPLETED |
| es-02-b | claude | F-E2b-04 | Medium | Correctness | The mtime gate misses subfolder changes and same-second changes |
| es-02-b | claude | F-E2b-05 | Medium | Upgrade path | A system that was empty at startup is never rescanned |
| es-02-b | claude | F-E2b-06 | Medium | Resource | The lookup pass and the link-up retry add new UI-thread fetches of the hash library |
| es-02-b | claude | F-E2b-07 | Medium | Correctness | A typed SSID that is saved under a differently named profile is joined by the wrong name |
| es-02-b | claude | F-E2b-08 | Medium | Correctness | The rescan replays populateFolder and nothing the constructor does after it |
| es-02-b | claude | F-E2b-09 | Medium | Correctness | The ten-minute throttle discards the link-up retry instead of deferring it |
| es-02-b | claude | F-E2b-10 | Medium | Concurrency | The detached worker keeps using the window after the instance is cleared, with no shutdown path |
| es-02-b | claude | F-E2b-11 | Medium | Test gap | The outcome decision, token table and stamp shape sit in the thread class where no unit test reaches them |
| es-02-b | claude | F-E2b-12 | Low | Player text | An offline manual index answers "NO GAMES FIT THAT CRITERIA" |
| es-02-b | claude | F-E2b-13 | Low | Resource | cheevosLibraryCameThisSession() stays false when there was nothing to fetch |
| es-02-b | claude | F-E2b-14 | Low | Concurrency | The instance stays installed while non-sync work runs |
| es-02-b | claude | F-E2b-15 | Low | Correctness | preferredProfile returns no profile for two unnamed inactive profiles |
| es-02-b | claude | F-E2b-16 | Low | Convention | The gamelist gate uses the session-cached exists() |
| es-02-b | claude | F-E2b-17 | Low | Resource | dropCollectionEntries is quadratic work on the interface thread |
| es-02-b | claude | F-E2b-18 | Low | Correctness | ThreadedCloudSync::start() raises a dialog for automatic syncs and leaves no stamp |
| es-02-b | claude | F-E2b-19 | Low | Security | Pipe-handling hardening in run() |
| es-02-b | claude | F-E2b-20 | Low | Correctness | writeStamp fails silently and one restamp overload trusts the wall clock |
| es-02-b | claude | F-E2b-21 | Low | Player text | Two cancel-path outcomes say something that did not happen |
| es-02-b | claude | F-E2b-22 | Low | Documentation | The rule file and the code disagree on outcome wording and stamp format |
| es-02-b | claude | F-E2b-23 | Low | Player text | Recovery lines name rows inconsistently and are built from fragments |
| es-02-b | claude | F-E2b-24 | Low | Correctness | The BIOS page lists every system with no sign of which ones the device has games for |
| es-02-b | claude | F-E2b-25 | Low | Player text | BIOS page strings: fragments, register, prompt and row height |
| es-02-b | claude | F-E2b-26 | Low | Convention | Raw private-use glyphs replace \uXXXX escapes |
| es-02-b | claude | F-E2b-27 | Low | Correctness | fitOneLine can return text wider than the width and longer than its input |
| es-02-b | claude | F-E2b-28 | Low | Convention | Dead code, unused includes and a device-local stamp in the settings file |
| es-02-c | claude | F-E2c-01 | Medium | Player text | The CANCEL confirmation calls a match a "backup or restore" that the next run will finish |
| es-02-c | claude | F-E2c-02 | Medium | Correctness | A stopped match that removed files leaves the last running progress on line 4 of the outcome page |
| es-02-c | claude | F-E2c-03 | Medium | Correctness | A stop flag outranks a clean exit code, and the cancel confirmation is not tied to the run it asked about |
| es-02-c | claude | F-E2c-04 | Medium | Correctness | "Not cancellable, and restart on completion" is page state, so a second page on the same run loses both |
| es-02-c | claude | F-E2c-05 | Medium | Correctness | A page with a non-cancellable action refuses every button for the whole run, not only the unsafe phase |
| es-02-c | claude | F-E2c-06 | Medium | Correctness | COMPLETED is decided by the exit code alone; a failed tier or failed item cannot downgrade it |
| es-02-c | claude | F-E2c-07 | Low | Correctness | A finished page is dismissed by any input event, judged against state the player may not have been shown |
| es-02-c | claude | F-E2c-08 | Low | Correctness | A restore cut mid-tier gets no rescan, although the page says files landed |
| es-02-c | claude | F-E2c-09 | Low | Player text | A cancelled run that moved files reads SKIPPED, against the function's own definition and the rule's list |
| es-02-c | claude | F-E2c-10 | Low | Correctness | The other-run guard is incomplete: setFailedNote ignores it and TRY AGAIN never recomputes it |
| es-02-c | claude | F-E2c-11 | Low | Test gap | The outcome classifier and the rclone formatter are private statics of a GUI class, out of reach of the unit t |
| es-02-c | claude | F-E2c-12 | Low | Player text | The offline header says "YOU'RE OFFLINE" where the same file and the rule say "YOU'RE NOT ONLINE", and infers  |
| es-02-c | claude | F-E2c-13 | Low | Documentation | Comments and retired-flow surface that no longer match the code or the rules |
| es-02-c | claude | F-E2c-14 | Low | Correctness | prettyRclone appends LEFT to a speed that has no unit letter, and other fragment edges |
| es-02-c | claude | F-E2c-15 | Low | Convention | The run's kind is decided two ways, and the done summary knows only two verbs |
| es-02-c | claude | F-E2c-16 | Low | Player text | Sentences assembled from fragments cannot be translated correctly, and several msgids are bare homonyms |
| es-02-c | claude | F-E2c-17 | Low | Convention | The layout is computed from Font::getHeight() in the constructor, and several rows are not fitted despite the  |
| es-02-c | claude | F-E2c-18 | Low | Resource | The done page is rebuilt every frame under the job's mutex |
| es-02-c | claude | F-E2c-19 | Low | Correctness | A seed review that fails to bind does so silently, and the page then treats a typed refusal as a generic failu |
| es-02-c | claude | F-E2c-20 | Low | Correctness | Line 4 reads only mFailed, while playerFixLine also falls back to the run-level why |
| es-02-c | claude | F-E2c-21 | Low | Correctness | The bar-below layout is placed from an unwrapped measure and never clamped, and the reflow assumes a non-empty |
| es-02-c | claude | F-E2c-22 | Low | Correctness | The job constructor dereferences its argument unchecked |
| es-03-a | claude | F-E3a-01 | Medium | Data loss | A failed restore or reset leaves ES running on changed storage with no reload, guard, restart or recovery |
| es-03-a | claude | F-E3a-02 | Medium | Upstream fit | Fork brand and release URL hard-coded into shared code |
| es-03-a | claude | F-E3a-03 | Medium | Player text | The command's last output line becomes player text, upper-cased and untranslated |
| es-03-a | claude | F-E3a-04 | Medium | Correctness | After a successful reset the only reboot sits behind an OK press in the process that was just reset |
| es-03-a | claude | F-E3a-05 | Medium | Upgrade path | Update controls vanish on the fork; an inherited updates.enabled has no switch |
| es-03-a | claude | F-E3a-06 | Medium | Data loss | The "deleted on next reboot" warning is removed and nothing in the packet shows the deletion is gone |
| es-03-a | claude | F-E3a-07 | Low | Player text | The fallback failure dialog repeats its headline, and the in-place clause disappears when the script speaks |
| es-03-a | claude | F-E3a-08 | Low | Test gap | Protocol parsing and why-selection are file-static in GuiMenu.cpp with no test |
| es-03-a | claude | F-E3a-09 | Low | Correctness | The escape stripper swallows text after any sequence that does not end in m |
| es-03-a | claude | F-E3a-10 | Low | Player text | Rewritten confirmations break the tier word, the closing-question shape and same-words |
| es-03-a | claude | F-E3a-11 | Low | Player text | Two fork strings are sentence case, and one assumes a computer |
| es-03-a | claude | F-E3a-12 | Low | Build/packaging | Unguarded POSIX include, duplicate includes, inconsistent feature guard |
| es-03-a | claude | F-E3a-13 | Low | Player text | Edited msgids orphan existing translations, including the factory-reset warning |
| es-03-a | claude | F-E3a-14 | Low | Convention | The GPU governor row is still built when there is nothing to choose |
| es-03-a | claude | F-E3a-15 | Low | Security | The root password is applied on every close with no non-empty or changed guard |
| es-03-a | claude | F-E3a-16 | Low | Correctness | The settings backup snapshots disk while ES holds unsaved state |
| es-03-a | claude | F-E3a-17 | Low | Resource | The zram page is still deleted from inside its own switch callback |
| es-03-b | claude | F-E3b-01 | Medium | Correctness | The picker rewrites the device's whole system selection with only the rows it listed |
| es-03-b | claude | F-E3b-02 | Medium | Upgrade path | The "older scripts" fallback is dead; without cloud_scan the options page can never open |
| es-03-b | claude | F-E3b-03 | Medium | Player text | The automatic-sync rows never show a date, and say AFTER YOUR LAST GAME from a stamp of any age |
| es-03-b | claude | F-E3b-04 | Medium | Correctness | Scan-file read failures are discarded, so an unreadable listing reads as an empty cloud |
| es-03-b | claude | F-E3b-05 | Medium | Resource | Unbounded synchronous script calls on the interface thread |
| es-03-b | claude | F-E3b-06 | Medium | Correctness | The match preview reports ALREADY MATCHES whenever it parses no removals |
| es-03-b | claude | F-E3b-07 | Medium | Player text | A refused match shows the script's raw output, upper-cased |
| es-03-b | claude | F-E3b-08 | Medium | Correctness | Last-run lines are computed once at page build and go stale after the run the row starts |
| es-03-b | claude | F-E3b-09 | Medium | Correctness | The picker starts a run with nothing ticked |
| es-03-b | claude | F-E3b-10 | Medium | Correctness | One name the script will not store blocks the whole selection with a generic message |
| es-03-b | claude | F-E3b-11 | Medium | Correctness | The first scan's stamp is checked once, though a folder change is offered before the run |
| es-03-b | claude | F-E3b-12 | Medium | Test gap | Protocol parsing and the command builder sit in GuiMenu.cpp lambdas, out of reach of the unit tests |
| es-03-b | claude | F-E3b-13 | Low | Player text | A backup's settings tier throws away backuptool's output |
| es-03-b | claude | F-E3b-14 | Low | Convention | The one deleting confirmation ends on a statement and grows without bound |
| es-03-b | claude | F-E3b-15 | Low | Player text | The same things are named with different words |
| es-03-b | claude | F-E3b-16 | Low | Documentation | Two SKIPPED outcomes are not in the rule's vocabulary |
| es-03-b | claude | F-E3b-17 | Low | Player text | Sentences are built by concatenation with two-form plurals |
| es-03-b | claude | F-E3b-18 | Low | Upstream fit | Upstream strings and an upstream option are changed outside the cloud work |
| es-03-b | claude | F-E3b-19 | Low | Player text | Two row descriptions exceed the length the diff itself calls its one-line budget |
| es-03-b | claude | F-E3b-20 | Low | Correctness | SELECT ALL ticks systems the scan marked as ones this device cannot run |
| es-03-b | claude | F-E3b-21 | Low | Convention | Two sources for one inset, and two classes with one body |
| es-03-b | claude | F-E3b-22 | Low | Documentation | Comments that describe code that is no longer there |
| es-03-b | claude | F-E3b-23 | Low | Upstream fit | Sizes are parsed with atol into long |
| es-03-c | claude | F-E3c-01 | Medium | Correctness | Repair picker frees the chooser page, then keeps a pointer to it when the next step refuses |
| es-03-c | claude | F-E3c-02 | Medium | Correctness | Wi-Fi row on the restore checklist reconnects on every close and is silent when it does nothing |
| es-03-c | claude | F-E3c-03 | Medium | Correctness | Step 3 gate reports every status other than 0 and 2 as "no cloud storage is set up" |
| es-03-c | claude | F-E3c-04 | Medium | Correctness | Password editor's guard skips setrootpass but leaves root.password blank in the settings store |
| es-03-c | claude | F-E3c-05 | Medium | Correctness | Remote names are split on spaces, and two default names contain spaces |
| es-03-c | claude | F-E3c-06 | Medium | Resource | Scripts that run rclone are called on the interface thread with no timeout |
| es-03-c | claude | F-E3c-07 | Medium | Upgrade path | Automatic-sync gate refuses the remedy the pages prescribe and nothing turns sync back on |
| es-03-c | claude | F-E3c-08 | Medium | Convention | Back on every sign-in dialog cancels the sign-in |
| es-03-c | claude | F-E3c-09 | Medium | Correctness | Success of create, update, select and remove is read from merged free text, by two different rules |
| es-03-c | claude | F-E3c-10 | Medium | Correctness | Folder result page uses map::at for a path the selection page treats as optional |
| es-03-c | claude | F-E3c-11 | Medium | Correctness | Fallback-tier providers are routed to the on-device form |
| es-03-c | claude | F-E3c-12 | Low | Player text | With no connections saved, two folder pages still say "CHOOSE A CONNECTION" |
| es-03-c | claude | F-E3c-13 | Low | Security | Device password shown in clear against the style guide; secrets passed as command arguments; sshd left on |
| es-03-c | claude | F-E3c-14 | Low | Convention | The sign-in flow and connection changes log nothing |
| es-03-c | claude | F-E3c-15 | Low | Player text | Player-text rule breaks |
| es-03-c | claude | F-E3c-16 | Low | Documentation | Comments that no longer describe the code, and unused code |
| es-03-c | claude | F-E3c-17 | Low | Convention | QR file existence is read through the cached exists |
| es-03-c | claude | F-E3c-18 | Low | Test gap | Protocol parsing lives untested in GuiMenu.cpp, with a second parser for cloud_oauth info |
| es-03-c | claude | F-E3c-19 | Low | Correctness | Done step never says the connection works; one dialog stacks a duplicate page |
| es-03-c | claude | F-E3c-20 | Low | Player text | Default-folder preview is hard-coded in the interface |
| es-03-c | claude | F-E3c-21 | Low | Correctness | Ignored results, and one check that fails open |
| es-03-c | claude | F-E3c-22 | Low | Correctness | One empty info reply drops the session wait to the unverified url path |
| es-03-d | claude | F-E3d-01 | Medium | Correctness | NETWORK SETTINGS is not rebuilt after MANAGE SAVED NETWORKS forgets the connected network |
| es-03-d | claude | F-E3d-02 | Medium | Convention | Wi-Fi apply uses a modal spinner with no cancel for an operation the code says takes about two minutes |
| es-03-d | claude | F-E3d-03 | Medium | Correctness | The row shows the live connection, but every apply path connects to the saved wifi.ssid/wifi.key |
| es-03-d | claude | F-E3d-04 | Medium | Upgrade path | A startup game set before the upgrade has no global.bootgame.retirement, and nothing here writes one |
| es-03-d | claude | F-E3d-05 | Medium | Correctness | Turning LAUNCH THIS GAME AT STARTUP on can save nothing and say nothing, and the refusal sentence describes a  |
| es-03-d | claude | F-E3d-06 | Medium | Resource | The RetroAchievements page now looks up a game file for every row on the interface thread |
| es-03-d | claude | F-E3d-07 | Medium | Upgrade path | MOUNT CLOUD DRIVE is removed with no answer for devices holding clouddrive.mounted=1 |
| es-03-d | claude | F-E3d-08 | Medium | Concurrency | The picker callback deletes a captured page pointer and is safe only if GuiWifi calls it exactly once |
| es-03-d | claude | F-E3d-09 | Low | Player text | SKIPPED - A SCAN IS ALREADY RUNNING has no recovery line and offers TRY AGAIN at once |
| es-03-d | claude | F-E3d-10 | Low | Test gap | Pure string rules live in GUI classes, out of reach of the unit tests |
| es-03-d | claude | F-E3d-11 | Low | Player text | Three adjacent rows treat "no answer" three different ways, and the IP row contradicts its own comment |
| es-03-d | claude | F-E3d-12 | Low | Player text | Translatable sentences are assembled from fragments |
| es-03-d | claude | F-E3d-13 | Low | Player text | MANAGE SAVED NETWORKS shows FORGET on the confirm button whatever has focus |
| es-03-d | claude | F-E3d-14 | Low | Resource | The finished scan page recomputes everything every frame, including OfflineAchievements::readyCount() |
| es-03-d | claude | F-E3d-15 | Low | Convention | The scan page lays out from Font::getHeight() in its constructor and never fits its title |
| es-03-d | claude | F-E3d-16 | Low | Player text | The scan page title repeats line 1 and still says SCANNING after the run has ended |
| es-03-d | claude | F-E3d-17 | Low | Documentation | SKIPPED - YOU CANCELLED IT adds a SKIPPED reason the rule says does not exist |
| es-03-d | claude | F-E3d-18 | Low | Correctness | Any input closes a finished scan page, including a direction press while TRY AGAIN is offered |
| es-03-d | claude | F-E3d-19 | Low | Documentation | FINISH RESTORE PROCESS: the header's contract contradicts the call, and the row outlives the marker |
| es-03-d | claude | F-E3d-20 | Low | Correctness | A game whose progress could not be read is still dimmed like one with nothing earned |
| es-03-d | claude | F-E3d-21 | Low | Player text | Player-text deviations in new strings |
| es-03-d | claude | F-E3d-22 | Low | Resource | Each page build starts detached workers, and the address worker has no bound |
| es-03-d | claude | F-E3d-23 | Low | Upgrade path | The Tailscale fix writes forward only, and the callback still blocks the interface for seven seconds |
| es-03-d | claude | F-E3d-24 | Low | Convention | The save-state notice is keyed to two hard-coded emulator names |
| es-03-d | claude | F-E3d-25 | Low | Data loss | The Moonlight refresh still deletes the library before the replacement is written |
| es-03-d | claude | F-E3d-26 | Low | Correctness | COMPLETED is decided from the exit code alone while the page holds an error count |
| es-04-a | claude | F-E4a-01 | Medium | Player text | The off-state paragraph is false on a device that never turned the feature on |
| es-04-a | claude | F-E4a-02 | Medium | Correctness | Follow-through after TURN ON is lost if the page closes before the backend answers |
| es-04-a | claude | F-E4a-03 | Medium | Correctness | The remembered SYSTEMS INCLUDED set shrinks whenever a remembered system is not listed |
| es-04-a | claude | F-E4a-04 | Medium | Correctness | Pressing the dimmed switch with no request in memory shows it as off |
| es-04-a | claude | F-E4a-05 | Medium | Player text | The parent page's two index rows go stale after the child page changes the switch |
| es-04-a | claude | F-E4a-06 | Medium | Convention | The scrape now takes the whole screen; the embedded Waiting rule says a minutes-long job leaves the UI usable |
| es-04-a | claude | F-E4a-07 | Medium | Correctness | HARDCORE MODE can be switched on while OFFLINE ACHIEVEMENTS is on |
| es-04-a | claude | F-E4a-08 | Medium | Correctness | A delete shows success before it is attempted, and the outcome is lost if the page is closed |
| es-04-a | claude | F-E4a-09 | Medium | Test gap | The toggle state machine and several text rules sit in GUI files with no test seam |
| es-04-a | claude | F-E4a-10 | Medium | Player text | On full-screen-menu panels nothing keeps the two closing paragraphs on screen |
| es-04-a | claude | F-E4a-11 | Medium | Security | Three new stored credentials, and the packet does not show that backups leave them out |
| es-04-a | claude | F-E4a-12 | Medium | Upgrade path | The default scraper is refused until the player supplies a ScreenScraper developer pair |
| es-04-a | claude | F-E4a-13 | Medium | Correctness | flags.at() on the UI thread throws if a terminal result lacks the hardcore key |
| es-04-a | claude | F-E4a-14 | Low | Correctness | A press on the scan row while a background run is in flight starts a second scan |
| es-04-a | claude | F-E4a-15 | Low | Player text | One page speaks in two dialects, and "console" and "device" name the same thing |
| es-04-a | claude | F-E4a-16 | Low | Player text | A permanent CHECK SETTING STATUS row and status line expose internal state |
| es-04-a | claude | F-E4a-17 | Low | Player text | The scrape's outcome has no reason for per-game errors and clips the scraper's own reason |
| es-04-a | claude | F-E4a-18 | Low | Correctness | Any input, including a stick or hat movement, dismisses the finished scrape page |
| es-04-a | claude | F-E4a-19 | Low | Correctness | DELETE on a placeholder tile asks for confirmation and then does nothing |
| es-04-a | claude | F-E4a-20 | Low | Player text | COPY gives no sign it started, and repeat presses are swallowed |
| es-04-a | claude | F-E4a-21 | Low | Upgrade path | Renaming the title msgid drops its translation in every language without a new entry |
| es-04-a | claude | F-E4a-22 | Low | Convention | Leftover churn in GuiSettings |
| es-04-a | claude | F-E4a-23 | Low | Convention | lifeToken() hands out the owning pointer |
| es-04-a | claude | F-E4a-24 | Low | Concurrency | A static std::async future can hold up process exit |
| es-04-a | claude | F-E4a-25 | Low | Resource | The toggle refresher does its work on every frame |
| es-04-a | claude | F-E4a-26 | Low | Documentation | Comments that disagree with the code beside them |
| es-04-b | claude | F-E4b-01 | High | Upstream fit | The paid-for notice names the fork instead of ROCKNIX |
| es-04-b | claude | F-E4b-02 | High | Security | Media downloads waive peer verification on URLs the diff itself treats as secret-bearing |
| es-04-b | claude | F-E4b-03 | Medium | Correctness | LATER, and the Back button, permanently discard the restore continuation |
| es-04-b | claude | F-E4b-04 | Medium | Upgrade path | A refused startup game shows the same dead-end dialog at every start |
| es-04-b | claude | F-E4b-05 | Medium | Correctness | A certificate failure does not end a scrape run; every game repeats the doomed request |
| es-04-b | claude | F-E4b-06 | Medium | Upgrade path | The legacy startup-game reseal erases the setting on any lookup miss and announces success without checking th |
| es-04-b | claude | F-E4b-07 | Medium | Upgrade path | The RetroAchievements password prompt fires at every start, whether or not achievements are on, in any UI mode |
| es-04-b | claude | F-E4b-08 | Medium | Correctness | The state-changing offline toggle runs through the "read-only" Wi-Fi runner, and a command that never started  |
| es-04-b | claude | F-E4b-09 | Medium | Resource | Startup indexing is switched on for --no-splash boots while the hash-library fetch still runs on the interface |
| es-04-b | claude | F-E4b-10 | Low | Correctness | A certificate failure on a media file is recorded as done |
| es-04-b | claude | F-E4b-11 | Low | Build/packaging | The diff breaks non-glibc and Windows builds the tree still guards for |
| es-04-b | claude | F-E4b-12 | Low | Correctness | SIGINT is ignored until the main loop, and startup carries on behind it |
| es-04-b | claude | F-E4b-13 | Low | Player text | Player-text rules broken in new strings |
| es-04-b | claude | F-E4b-14 | Low | Documentation | Comments that contradict the code, sit on the wrong function, or skip a documented trap |
| es-04-b | claude | F-E4b-15 | Low | Correctness | The picker accepts nothing but Back for the scan's whole bound, and the three reads time out in sequence |
| es-04-b | claude | F-E4b-16 | Low | Player text | First-request ScreenScraper failures blame the player's connection; the new probe has no stall bound and no em |
| es-04-b | claude | F-E4b-17 | Low | Correctness | The startup saves sync and the boot prompts run per process start, not per boot |
| es-04-b | claude | F-E4b-18 | Low | Correctness | The scan-time touch filter finds BACK by comparing translated label text |
| es-04-b | claude | F-E4b-19 | Low | Resource | The runner signals a process group it has already reaped, and gives up on a child it could not reap |
| es-04-c | claude | F-E4c-01 | Medium | Security | The recovery-mode cases pass for an implementation that takes only the chosen source's mode |
| es-04-c | claude | F-E4c-02 | Medium | Build/packaging | The three new file-touching binaries are registered with nothing and are outside both documented recipes |
| es-04-c | claude | F-E4c-03 | Medium | Data loss | chooseConfig's precedence is pinned only where the copies agree |
| es-04-c | claude | F-E4c-04 | Medium | Concurrency | The lock suite never shows PidLock an empty lock or a live pid that is not the holder |
| es-04-c | claude | F-E4c-05 | Medium | Data loss | A save onto a cut file leaves a file the suite's own rule records at the next load |
| es-04-c | claude | F-E4c-06 | Medium | Correctness | shouldRecord is pinned to treat a banner alone as a finished launch |
| es-04-c | claude | F-E4c-07 | Medium | Upgrade path | A cut record's intact lines are discarded for defaults, while a cut live file is read |
| es-04-c | claude | F-E4c-08 | Low | Test gap | The _WIN32 test proves the Windows source under POSIX semantics |
| es-04-c | claude | F-E4c-09 | Low | Test gap | Several failure paths abort or hang the runner instead of reporting |
| es-04-c | claude | F-E4c-10 | Low | Test gap | The ThreadedCloudSync guard is a string search and checks less than its comment says |
| es-04-c | claude | F-E4c-11 | Low | Build/packaging | es-file-tests is Linux- and libc-specific but described as POSIX and built without a guard |
| es-04-c | claude | F-E4c-12 | Low | Documentation | Comments and one rule file no longer match the code beside them |
| es-04-c | claude | F-E4c-13 | Low | Convention | CloudFolderValidationTests.cpp does not follow the form of its neighbours |
| es-04-c | claude | F-E4c-14 | Low | Test gap | The first PL-069 case tests the C library, leaks on purpose and depends on timing |
| es-04-c | claude | F-E4c-15 | Low | Test gap | Race and timing cases can pass on the broken shape or fail on a slow host |
| es-04-c | claude | F-E4c-16 | Low | Security | The mode test asserts the end state only |
| es-04-c | claude | F-E4c-17 | Low | Test gap | Boundary cases the suite leaves open |
| es-04-c | claude | F-E4c-18 | Low | Resource | Two pinned schedules keep work the comments say was removed |
| es-05-a | claude | F-E5a-01 | Medium | Security | The mask leaves any value in angle brackets unmasked |
| es-05-a | claude | F-E5a-02 | Medium | Player text | Tests pin TRY AGAIN for failures a retry cannot get past |
| es-05-a | claude | F-E5a-03 | Medium | Test gap | The emitter table is a hand copy, and its comment claims enforcement it does not have |
| es-05-a | claude | F-E5a-04 | Medium | Test gap | No case for a backslash-escaped quote in a ROM path |
| es-05-a | claude | F-E5a-05 | Medium | Security | No case for a Wi-Fi name with an apostrophe before the passphrase |
| es-05-a | claude | F-E5a-06 | Medium | Correctness | The launcher's misread of a netplay nick is asserted, not fixed |
| es-05-a | claude | F-E5a-07 | Medium | Player text | One failure names two different menus |
| es-05-a | claude | F-E5a-08 | Medium | Security | The root password is passed to the shell unquoted, and the test records it as a fact |
| es-05-a | claude | F-E5a-09 | Medium | Correctness | The settings back up fixture discards backuptool's output, so its sentences cannot reach the page |
| es-05-a | claude | F-E5a-10 | Medium | Security | The mask's name rule does not cover every credential the forms carry |
| es-05-a | claude | F-E5a-11 | Medium | Correctness | An unreadable >>> removed count reads as zero files removed |
| es-05-a | claude | F-E5a-12 | Medium | Correctness | A \| in a folder name splits an offer's arguments |
| es-05-a | claude | F-E5a-13 | Medium | Correctness | A dead run's progress file reads as running for up to a day when the clock is behind |
| es-05-a | claude | F-E5a-14 | Low | Test gap | "every token the ctl stamps has words" covers half the tokens |
| es-05-a | claude | F-E5a-15 | Low | Test gap | The --wait 60abc case cannot fail |
| es-05-a | claude | F-E5a-16 | Low | Documentation | Stale and misplaced comments in CloudTextTests.cpp |
| es-05-a | claude | F-E5a-17 | Low | Documentation | es-player-text.md no longer describes what these tests pin |
| es-05-a | claude | F-E5a-18 | Low | Test gap | exitSyncOwed is not pinned for a later run that failed |
| es-05-a | claude | F-E5a-19 | Low | Correctness | A completed token outranks a failure code, and an unknown token becomes a sentence |
| es-05-a | claude | F-E5a-20 | Low | Test gap | OAuth STATUS gets none of the strictness BROWSER gets |
| es-05-a | claude | F-E5a-21 | Low | Test gap | verbOf is tested with a backuptool shape nothing else uses |
| es-05-a | claude | F-E5a-22 | Low | Test gap | Three junk boundaries are left open in a file that says "a parser is judged on its junk" |
| es-05-a | claude | F-E5a-23 | Low | Player text | New strings depart from the vocabulary in es-player-text.md |
| es-05-a | claude | F-E5a-24 | Low | Test gap | The two files disagree on what a netplay launch command looks like |
| es-05-a | claude | F-E5a-25 | Low | Player text | The shortest candidate under keepInPlace is 63 characters and is never measured |
| es-05-a | claude | F-E5a-26 | Low | Upgrade path | The legacy settings archive name is refused, with no case showing it is still read elsewhere |
| es-05-a | claude | F-E5a-27 | Low | Convention | A test literal is split to get past the repository's secret scan |
| es-05-a | claude | F-E5a-28 | Low | Build/packaging | near as a variable name, and raw non-ASCII in one literal |
| es-05-b | claude | F-E5b-01 | High | Upstream fit | The fork's wordmark replaces the splash in every ROCKNIX build |
| es-05-b | claude | F-E5b-02 | Medium | Build/packaging | One literal CA bundle path decides whether any HTTPS request works |
| es-05-b | claude | F-E5b-03 | Medium | Upgrade path | Deleting es_settings.cfg no longer resets the interface |
| es-05-b | claude | F-E5b-04 | Medium | Test gap | The first offline-toggle case does not exercise what its title claims |
| es-05-b | claude | F-E5b-05 | Medium | Test gap | The patch fixture lacks the warning row its comment says was added |
| es-05-b | claude | F-E5b-06 | Medium | Security | "Hostnames are always checked" gives no protection once the peer is unverified |
| es-05-b | claude | F-E5b-07 | Medium | Upgrade path | Verification turns on for every caller at once, with nothing for an unset clock |
| es-05-b | claude | F-E5b-08 | Medium | Correctness | A connected row with no claimed profile still joins by a name that is wrong |
| es-05-b | claude | F-E5b-09 | Medium | Test gap | #535 leaves the typed path and the two-profile SSID without a pinned join name |
| es-05-b | claude | F-E5b-10 | Medium | Concurrency | The lock-busy recovery case ends before the holder releases |
| es-05-b | claude | F-E5b-11 | Medium | Test gap | Nothing shows how the offline-toggle guard ends without a valid adoption |
| es-05-b | claude | F-E5b-12 | Low | Convention | New default-cached exists() calls on files this code creates during the session |
| es-05-b | claude | F-E5b-13 | Low | Correctness | Recovery is reported when the write-back failed, and its log lines probably go nowhere |
| es-05-b | claude | F-E5b-14 | Low | Data loss | Files beside es_settings.cfg are overwritten without knowing they are ours |
| es-05-b | claude | F-E5b-15 | Low | Upgrade path | The CollectionSystemsAuto default changes with no reason given |
| es-05-b | claude | F-E5b-16 | Low | Convention | !ROCKNIX in one file, defined(ROCKNIX) in another |
| es-05-b | claude | F-E5b-17 | Low | Convention | Adjacent timeout fields use different units |
| es-05-b | claude | F-E5b-18 | Low | Correctness | An all-unofficial set reads as a cached game with nothing in it |
| es-05-b | claude | F-E5b-19 | Low | Test gap | A save onto an unusable live file never asserts what the live file becomes |
| es-05-b | claude | F-E5b-20 | Low | Convention | Harness hygiene in SystemConfTests |
| es-05-b | claude | F-E5b-21 | Low | Documentation | The flush comment and the rule file disagree about where the log lives |
| es-05-b | claude | F-E5b-22 | Low | Documentation | The README's prose list is stale again |
| es-05-b | claude | F-E5b-23 | Low | Test gap | "Same number of characters" stands in for drawn width |
| es-05-b | claude | F-E5b-24 | Low | Test gap | Delete-then-copy onto the same path is not pinned |
| es-05-b | claude | F-E5b-25 | Low | Test gap | The proxy-URL near-misses omit a user-info form |
| es-05-c | claude | F-E5c-01 | Medium | Correctness | A toast waits behind any progress card with no bound, then every held toast opens at once |
| es-05-c | claude | F-E5c-02 | Medium | Correctness | A reload keeps in memory every key the file no longer has |
| es-05-c | claude | F-E5c-03 | Medium | Correctness | On a tabbed menu, wrapping down past the buttons leads to the last row, never the first |
| es-05-c | claude | F-E5c-04 | Medium | Resource | The empty-download branch returns out of update() before the request is released |
| es-05-c | claude | F-E5c-05 | Medium | Correctness | The offline-toggle guard has one exit, and until it is taken set() silently refuses three keys |
| es-05-c | claude | F-E5c-06 | Medium | Correctness | A quarter-turned picture in crop-to-fill mode cannot be cropped correctly with one crop() call |
| es-05-c | claude | F-E5c-07 | Medium | Correctness | canMoveCursor is a second, separate search that the comment says equals moveCursor's |
| es-05-c | claude | F-E5c-08 | Medium | Data loss | A save onto a cut-short file makes it look whole, so the record's protection lasts one save |
| es-05-c | claude | F-E5c-09 | Medium | Upgrade path | Empty badge files already in the cache are not answered |
| es-05-c | claude | F-E5c-10 | Medium | Concurrency | createAsyncNotificationComponent now destroys toasts on whichever thread calls it |
| es-05-c | claude | F-E5c-11 | Medium | Resource | An SVG's recorded size is now its raster, which may never equal a stretched request |
| es-05-c | claude | F-E5c-12 | Low | Concurrency | The settings lock is waited for twice per save and per load, and the second wait fails silently |
| es-05-c | claude | F-E5c-13 | Low | Correctness | Two failed-reload paths leave memory inconsistent |
| es-05-c | claude | F-E5c-14 | Low | Convention | es-core now includes and links against an es-app source file |
| es-05-c | claude | F-E5c-15 | Low | Correctness | A re-queued toast loses its duration and its place |
| es-05-c | claude | F-E5c-16 | Low | Correctness | The card's 0.9 is a floor, while the comment calls it a cap |
| es-05-c | claude | F-E5c-17 | Low | Correctness | The help bar's fit test still charges the trailing spacer it no longer draws |
| es-05-c | claude | F-E5c-18 | Low | Correctness | fitWidthToButtons has no screen clamp, and setBackButton ignores a bad index silently |
| es-05-c | claude | F-E5c-19 | Low | Player text | CLEAR commits an empty value and closes, and the rename drops existing translations |
| es-05-c | claude | F-E5c-20 | Low | Correctness | setCursorToButton downcasts the button grid without checking its type |
| es-05-c | claude | F-E5c-21 | Low | Convention | The button gap is quadrupled on every screen with no bound on the bar's width |
| es-05-c | claude | F-E5c-22 | Low | Documentation | Comments and layout that misstate the code |
| es-06-a | claude | F-E6a-01 | Medium | Security | maskSecrets logs a quoted secret when an unmatched quote precedes it |
| es-06-a | claude | F-E6a-02 | Medium | Data loss | saveUnderLock refuses a missing live file although the header says the next save merges onto the recovery |
| es-06-a | claude | F-E6a-03 | Medium | Player text | New player strings have no French in this packet (D-UI-051) |
| es-06-a | claude | F-E6a-04 | Medium | Test gap | RVZ reader defaults on for ROCKNIX while its notice says qualification is unrun |
| es-06-a | claude | F-E6a-05 | Medium | Correctness | Every acquire failure is reported as LockBusy, and the save paths never proceed |
| es-06-a | claude | F-E6a-06 | Medium | Concurrency | An empty lock is reaped after 20 ms, which can remove a lock its creator is still writing |
| es-06-a | claude | F-E6a-07 | Medium | Upgrade path | writeText replaces a symlink with a regular file |
| es-06-a | claude | F-E6a-08 | Medium | Correctness | RVZ failure classification marks a file still being copied as permanent, and deterministic failures as transie |
| es-06-a | claude | F-E6a-09 | Medium | Data loss | A stale path.tmp outranks a newer whole record when the live file is empty, with no age test |
| es-06-a | claude | F-E6a-10 | Medium | Security | maskSecrets leaves several credential shapes unmasked |
| es-06-a | claude | F-E6a-11 | Low | Convention | The .pot carries process notes that declare required evidence unrun |
| es-06-a | claude | F-E6a-12 | Low | Player text | New strings break the register, outcome and dialect rules |
| es-06-a | claude | F-E6a-13 | Low | Convention | A msgid typo fix lands in fr.po only, and en_GB gains entries the template lacks |
| es-06-a | claude | F-E6a-14 | Low | Security | Any value shaped <...> is exempt from masking |
| es-06-a | claude | F-E6a-15 | Low | Resource | Orphaned temporaries and lock staging files are never swept |
| es-06-a | claude | F-E6a-16 | Low | Concurrency | Pid reuse makes a dead holder look alive |
| es-06-a | claude | F-E6a-17 | Low | Correctness | gameCubeRvzFailurePermanent() returns a stale answer after a non-RVZ hash |
| es-06-a | claude | F-E6a-18 | Low | Build/packaging | The RVZ reader identity depends on build paths and recompiles the whole library on any change |
| es-06-a | claude | F-E6a-19 | Low | Build/packaging | RVZ support needs a private Boost header and fails configuration without it |
| es-06-a | claude | F-E6a-20 | Low | Correctness | Link-only address test reads point-to-point uplinks as offline |
| es-06-a | claude | F-E6a-21 | Low | Correctness | GetShOutputLines cannot tell a failed command from an empty one |
| es-06-a | claude | F-E6a-22 | Low | Upstream fit | New headers break the Windows build the packet says it keeps compiling |
| es-06-a | claude | F-E6a-23 | Low | Convention | TimeText has a missing include, a self-contradicting comment, and a sentence built by concatenation |
| es-06-a | claude | F-E6a-24 | Low | Convention | maskSecrets has an unused helper, over-masks -P, and masks '' against its own comment |
| es-06-a | claude | F-E6a-25 | Low | Resource | readText has no size bound and blocks on a FIFO |
| es-06-a | claude | F-E6a-26 | Low | Upstream fit | Vendored rcheevos and libretro-common are patched in place |
| es-06-b | claude | F-E6b-01 | Medium | Player text | "Sign-in", cloud "connection" and network "connection" are all CONNEXION, so sign-in advice reads as network a |
| es-06-b | claude | F-E6b-02 | Medium | Test gap | The catalog's own comments say the visual proof for about sixty strings has not been run |
| es-06-b | claude | F-E6b-03 | Medium | Player text | Two entries ship with an empty msgstr under a comment that calls them retained translations |
| es-06-b | claude | F-E6b-04 | Medium | Correctness | Retracted and mutually contradictory sentences are live entries, including one the rules call false |
| es-06-b | claude | F-E6b-05 | Medium | Upgrade path | The same recovery sentence exists three times, each naming a different menu row |
| es-06-b | claude | F-E6b-06 | Medium | Player text | Strings hard-code console button letters |
| es-06-b | claude | F-E6b-07 | Low | Player text | A message names "GÉRER LES CONNEXIONS CLOUD"; the row is "GÉRER LES CONNEXIONS AU CLOUD" |
| es-06-b | claude | F-E6b-08 | Low | Player text | "Casual" and "hardcore" each have two French renderings |
| es-06-b | claude | F-E6b-09 | Low | Player text | The tier words are not held constant in French, and "save" and "backup" are the same word |
| es-06-b | claude | F-E6b-10 | Low | Player text | English msgids in this candidate break the player-text rules |
| es-06-b | claude | F-E6b-11 | Low | Player text | Individual mistranslations |
| es-06-b | claude | F-E6b-12 | Low | Convention | Typography departs from the file's stated style |
| es-06-b | claude | F-E6b-13 | Low | Documentation | The rule file's why-sentences and the catalog disagree |
| es-06-b | claude | F-E6b-14 | Low | Test gap | French lines run 45 to 65 percent longer than the English, and nothing shows they were measured |
| es-06-b | claude | F-E6b-15 | Low | Convention | Count strings bypass plural forms, and single-word fragments have no context |
| es-06-b | claude | F-E6b-16 | Low | Documentation | Catalog hygiene |
| es-06-c | claude | F-E6c-01 | Medium | Test gap | AppWindow test cannot see a post that is still in flight when closing() returns |
| es-06-c | claude | F-E6c-02 | Medium | Test gap | The FileSystem double discards useCache, so the documented session-cache trap is invisible |
| es-06-c | claude | F-E6c-03 | Medium | Test gap | Bookkeeper suite never runs with the transfer lock file absent |
| es-06-c | claude | F-E6c-04 | Medium | Test gap | Negative assertions are fixed sleeps tied to durations inside the code under test |
| es-06-c | claude | F-E6c-05 | Medium | Test gap | RunLock cases race the decoy's exec |
| es-06-c | claude | F-E6c-06 | Medium | Test gap | jobs-tests has no command that leaves the shell's process group |
| es-06-c | claude | F-E6c-07 | Medium | Test gap | The top-up "old stamp" cases differ from a fresh stamp in kind as well as age |
| es-06-c | claude | F-E6c-08 | Medium | Test gap | "SKIPPED - YOU STARTED A GAME" is asserted only in an order the launch does not produce |
| es-06-c | claude | F-E6c-09 | Medium | Test gap | The "completed run is not called stopped" cases never check the stamps |
| es-06-c | claude | F-E6c-10 | Low | Build/packaging | tests/app-unit/CMakeLists.txt — minimum version, non-fatal UBSan, no CTest registration |
| es-06-c | claude | F-E6c-11 | Low | Test gap | A failed REQUIRE in ProxyCardsTests aborts the binary or leaves dangling captures |
| es-06-c | claude | F-E6c-12 | Low | Player text | Eight French entries use the straight apostrophe the catalogue rule forbids |
| es-06-c | claude | F-E6c-13 | Low | Test gap | Bookkeeper cases depend on leftovers and on run order |
| es-06-c | claude | F-E6c-14 | Low | Test gap | JourneyTiers — a damaged record's outcome is not pinned |
| es-06-c | claude | F-E6c-15 | Low | Test gap | TextFit is never given invalid UTF-8 or a width narrower than the ellipsis |
| es-06-c | claude | F-E6c-16 | Low | Test gap | FolderMerge has no case for a vanished folder that still has children |
| es-06-c | claude | F-E6c-17 | Low | Test gap | The Window double runs every post synchronously on the posting thread |
| es-06-c | claude | F-E6c-18 | Low | Player text | Two generations of the setting-status strings, in two dialects |
| es-06-c | claude | F-E6c-19 | Low | Player text | "ENDPOINT ADDRESS" is translated as an access point |
| es-06-c | claude | F-E6c-20 | Low | Upstream fit | The Tiny5 copyright line may not be the upstream notice |
| es-06-c | claude | F-E6c-21 | Low | Documentation | A test comment quotes an outcome the vocabulary rule does not allow |
| es-07-a | claude | F-E7a-01 | Medium | Security | The credential-quoting scan passes four unquoted shapes and never reconciles what it found |
| es-07-a | claude | F-E7a-02 | Medium | Test gap | The managed-retirement capture gate is never shown to start the game, and has no bound case |
| es-07-a | claude | F-E7a-03 | Medium | Test gap | The gated-row double for exists() ignores the cache flag |
| es-07-a | claude | F-E7a-04 | Medium | Test gap | The lifetime test copies the row's handler out of its page before invoking it |
| es-07-a | claude | F-E7a-05 | Medium | Test gap | The session-cancel assertions test a call made by the stand-in sign-in page |
| es-07-a | claude | F-E7a-06 | Medium | Concurrency | run-lock-signal counts one dead pid as a stopped run while its own holder leaves a child holding the lock |
| es-07-a | claude | F-E7a-07 | Medium | Test gap | The picker's three "shape" checks are keyed to names and line positions |
| es-07-a | claude | F-E7a-08 | Medium | Test gap | md5-alignment.c prints digests and cannot fail |
| es-07-a | claude | F-E7a-09 | Medium | Player text | A maintenance script that prints no why puts its raw last line on screen, and the test requires it |
| es-07-a | claude | F-E7a-10 | Medium | Test gap | The offline index test deletes the hasher itself, so nothing shows who does on the device |
| es-07-a | claude | F-E7a-11 | Medium | Concurrency | A capture past the "hung" age lets the launch through with nothing asserted about the capture or the exit sync |
| es-07-a | claude | F-E7a-12 | Low | Test gap | launch-deferred-state decides by comparing a freed address, and omits ASan for a reason that does not hold |
| es-07-a | claude | F-E7a-13 | Low | Test gap | cloud-oauth-await has no case for the other answers info can give, and pins "empty info means old script" |
| es-07-a | claude | F-E7a-14 | Low | Test gap | Several cases depend on wall-clock margins, and one named scenario has no case |
| es-07-a | claude | F-E7a-15 | Low | Test gap | "The row no longer draws dimmed" is checked only after the press and never before setup |
| es-07-a | claude | F-E7a-16 | Low | Convention | Pure string functions stay in GuiMenu.cpp and are tested by text extraction, not in CloudText with doctest |
| es-07-a | claude | F-E7a-17 | Low | Convention | Two shell quoters exist, and the one guarding credentials is trusted by name |
| es-07-a | claude | F-E7a-18 | Low | Test gap | cloud-folder-reopen infers "cursor here" from the position of a bool inside a 200-character window |
| es-07-a | claude | F-E7a-19 | Low | Correctness | A cloud folder with a space in its name can never be selected, and the test fixes that as correct |
| es-07-a | claude | F-E7a-20 | Low | Correctness | A save state deleted between the choice and the deferred launch starts the game with no state |
| es-07-a | claude | F-E7a-21 | Low | Test gap | cloud-sync-last-run names three routes and tests two |
| es-07-a | claude | F-E7a-22 | Low | Convention | The extractor is copied ten times, counts braces inside strings and comments, and two copies do not skip decla |
| es-07-a | claude | F-E7a-23 | Low | Documentation | Stale and inert text in the tests |

## Verification (Phase 4.5: every Critical and High item, read against the round)

Every Critical and High item from either seat, 103 in all, read against `ab3dc40407` (ES `3582ac97ce`). Grades: confirmed / agree, re-graded / agree, narrowed / disagree, with the artifact / could not verify. The final severities are set in `04-analysis.md`. A row graded by a read-only agent says so in its section heading, with the lines the orchestrator re-read.

### dist-01-gpt, dist-02-gpt

| Seat item | Seat severity | Grade | Proposed | Evidence (round ab3dc40407) |
| --- | --- | --- | --- | --- |
| F-D1-01 (gpt) build identity treats a failed `git status` as clean | High | confirmed, re-graded | Medium | `config/build-identity:37`: `if [[ -n "$(git status --porcelain=v1 ...)" ]]` has no exit check, while `:16` checks `git rev-parse HEAD`. Trigger needs HEAD readable and the index not (a corrupt index); a guard that fails open. Fix: capture status with a checked assignment, return 1 on failure. Fork-added (`scripts/image:60-61` calls it). |
| F-D1-02 (gpt) bootloader install reports success with missing payload | High | confirmed, re-graded | Medium | `projects/ROCKNIX/bootloader/install:16-22,27-32,37-42,71-76` warn and fall through to `:80` "completed". Only `syslinux` users reach it (GENERIC_X64, AMD64 options). Build 29's log: "installation completed for syslinux", no warning (payload present). A missing payload would surface as an unbootable VM in vm-qa, not silently. Fork-added (`73b20caf86`). Fix: exit 1 when a copy branch finds no payload. |
| F-D2-01 (gpt) first-run QEMU cleanup deletes modified config | Critical | agree, narrowed | Low | `.../QEMU Standard PC (Q35 + ICH9, 2009)/091-retired-vm-fixes:61-71`: the first run removes the named files without a hash check. Design note `:25-28` (and `16ae2219ca`): the old quirks rewrote each of these exact files at every boot, so only an edit made after the last old boot and before the update boot is at risk, on a QEMU guest, to a file the old build overwrote each boot. Optional fix: hash-check on the first run too and leave unmatched files. |
| F-D2-02 (gpt) PPSSPP cheat.db fetched without `--fail` | High | confirmed, pre-existing upstream | Low (out of the fork's diff) | `projects/ROCKNIX/packages/emulators/standalone/ppsspp-sa/package.mk:93`, identical on `upstream/next` (`9f1fab30f6`, upstream's). Context in the hunk, not our change. Candidate for an upstream note, not a fork fix in this round. |

### Primary findings from traces (not seat items)

- **P-03 (from #1518's trace):** `es-app/src/guis/GuiMenu.cpp:1156-1157` (STOP LAUNCHING THIS GAME AT STARTUP) clears `global.bootgame.path` and `.cmd` and leaves `global.bootgame.retirement`. After a downgrade (or a settings restore) whose old menu sets a new startup game, the stale proof meets the new command and the re-upgraded build refuses it with the technical message instead of sealing it again. Low. Fix: clear the third key in that row (one line, ES). Fold into the round if the audit moves the head.

### Seat outputs read for Critical/High

- dist-01-gpt: 2 High (above). dist-02-gpt: 1 Critical, 1 High (above).
- dist-01-claude (attempt 2, 33 findings): no Critical or High. Cross-seat agreement: claude F-D1-03 = gpt F-D1-01 (build identity; claude grades Medium), claude F-D1-09 = gpt F-D1-02 (bootloader; claude grades Medium). Both match the Phase 4.5 re-grades above.

### dist-06-gpt (cloud content), Criticals

| Seat item | Seat severity | Grade | Proposed | Evidence (round ab3dc40407) |
| --- | --- | --- | --- | --- |
| F-D6-02 match plans `remove` from a failed listing that returned entries | Critical | confirmed, re-graded | Medium | `cloud_content_restore:734-736,747-781`: `0\|3\|4` accepted, and every non-0 or empty result goes to the `remove` branch; the stricter `list_content_dirs` (`:484-490`, refuses a failed listing with output, returns 5) is not used here, and `cloud_root_populated` (`:698-704`) discards exit status. rclone's 3/4 (not found) do not come with entries for one directory, and the preview's count is confirmed by the player before apply, so the trigger is unlikely; but it is the fail-open shape the file's own rule 3 and #307 PL-001 forbid, and the fix is one condition. |
| F-D6-03 match ignores media mode; scraped folders not protected | Critical | confirmed (default path), re-graded | High | ES calls only `--match` / `--match --apply` (`GuiMenu.cpp:5478,5569`), so ROM-only. `METADATA_EXCLUDES` (`:675-683`) protects images, videos, manuals, magazines, media and gamelist.xml; `MEDIA_DIRS` (`:1240`) also names screenshots, fanart, boxart, wheel, mix, maps, and match never passes `MEDIA_EXCLUDES` (built at `:1244-1247`). A match removes those scraped folders when the cloud lacks them, which `:660-667`'s comment says it must not. The `--media-only --match` half is command-line only. |
| F-D6-01 reserved roots selectable as systems | Critical | confirmed, re-graded | High | Rule 2 (`:531-533`): /storage/roms also holds savefiles, savestates, screenshots, backup, bezels, themes, music -- other tiers'. `--set-systems` (`:1378-1395`) checks name shape only; `--scan`'s cloud side (`:1270-1276`, `cloud_content_filter` `:1206-1224`) lists every top-level folder under the cloud's ROMs/; only the local side skips four names (`:1165`, `legacy_dirs` `:39`). A cloud whose ROMs/ holds such a folder (a whole roms folder copied up, which D-CLOUD-175's manual population invites) is offered as a system to restore or match; only extension-matched saves are protected. Needs that layout and the player choosing it. Fix: one reserved list, refused at --set-systems, the scan's cloud side, explicit arguments and --all. |

### dist-05-gpt (cloud backup), Criticals

| Seat item | Seat severity | Grade | Proposed | Evidence (round ab3dc40407) |
| --- | --- | --- | --- | --- |
| F-D5-01 positional arguments to cloud_content_backup escape the content folder | Critical | confirmed shape, re-graded | Low | `DIRS=("$@")` reaches `SRC="${DEST}/${DIR}"` unvalidated. ES calls only `cloud_content_backup --selected` (`GuiMenu.cpp:5287`); no other caller in the image. So only root at a shell reaches it, and the destination is the owner's own cloud. Not a security boundary; a robustness gap. Fix: the same name check `--set-systems` uses, plus the reserved list (F-D6-01). |
| F-D5-02 replaced-saves pruning purges any folder under `<saves>-replaced` | Critical | agree, narrowed | Low | `cloud_backup:1564-1578`: every folder but the pinned stamp is purged. The root is the sibling this code names (`:1872`) and creates with `--backup-dir`; a user folder would have to sit inside it. "Never move what you did not put there" (`upgrade-and-install.md`) still argues for the cheap fix: purge only names shaped like this code's stamps (`%Y_%m_%d-%H%M%S`, `:1890`). |
| F-D5-03 config validator accepts values that run through bash arithmetic | High | confirmed (proved on the host), re-graded | Medium | Proof (host bash, the validator extracted from `cloud_backup:1107-…`): a config of `PIECE_D='$'`, `PIECE_O='('`, `DELIBERATE_CEILING_GRACE="x[${PIECE_D}${PIECE_O}touch F)]"` is ACCEPTED by `conf_valid`; sourced, the variable holds `x[$(touch F)]`; `$(( idle + DELIBERATE_CEILING_GRACE ))` (`:1386`) ran `touch F`. The direct forms are refused. Threat model (`:1089-1100`): folder values the setup page writes from player input, which `whole()` already confines to plain text; settings backups do not carry cloud_sync.conf (`backuptool:270-330`). So only a hand edit as root reaches it, but the validator's guarantee "nothing in it runs when it is sourced" is broken, in all three copies (`cloud_backup`, `cloud_restore`, `cloud_sync_helper`). Fix: refuse keys outside the documented set, or refuse `$` references in any value. Not yet run on the image's busybox awk. |
| F-D5-04 a failed restore of the good copy falls through to sourcing the refused file | High | confirmed, re-graded | Medium | `cloud_backup:1210-1222`: `cp -f "${conf}.bak" … && mv -f …` has no failure branch, and `source "${conf}"` follows. A torn file mostly ends in `source` failing and the run refusing; the refused content does execute up to that point. Fix: refuse when the restore fails. Same shape to check in the other two copies. |
| F-D5-05 corrupt-manifest quarantine outside the capture lock | High | agree, narrowed | Low | `cloud_capture:826-833`: the `mv` aside runs before the lock, right after the parse. To move another run's valid replacement, this run must be paused for the whole of another capture between its `jq` and its next command, on a manifest already corrupt. Fix: move aside under `capture_lock`. |
| F-D5-06 a reused old seal can race stage GC | High | agree, narrowed | Low | Needs an orphaned seal older than 600 s with exactly the new bytes, and another capture's GC at that moment. Consequence: an entry whose seal is gone. Fix: renew the reused seal's mtime, or GC under the lock with a re-check. |
| F-D5-07 failed journal writes read as "nothing changed" | High | confirmed, re-graded | Medium | `cloud_capture:762` (`: > "${OPS}"`) and `emit_op` (`:959-961`) are unchecked; STEP 9 (`:1511`) finishes with `RC` (0) when the journal is empty. On a full card a capture that recorded nothing reports success: P-04's shape (`engineering-practices.md`). Fix: check the journal's creation and each append, and fail the run. |
| F-D5-08 helper lookups do not resolve the Tools symlink | High | agree, narrowed | Low | `cloud_backup:475,957,2423` use `dirname "${BASH_SOURCE[0]}"` while `:1446,1599` use `readlink -f`. The Tools symlinks this relies on are retired: `post-update:68-87` removes ours; only an owner's own symlink would hit it. Fix for consistency: `readlink -f` at the three sites. Any doc still naming the Tools entries is drift. |
| F-D5-09 settings folder with only rotated archives reads Completed | High | confirmed, re-graded | Medium | `cloud_backup:1991` tests emptiness with `ls -A`; `:2106-2115` collects only root-level `*.zip`/`*.tar.gz`; with none, no copy runs and the status stays 0. Success over a run that sent nothing (P-04). Fix: test the archive list, not the folder. |
| F-D5-10 settings upload marker not bound to the account | High | confirmed, re-graded | Medium | `cloud_backup:2087-2124` compares `"${local_sum} ${device_dest}"` only; no other script clears `settings-backup.uploaded` on a relink (`cloud_sync_helper:421` only renames it). A connection relinked to another account under the same name is told "nothing to send" and gets no settings backup. Fix: put the connection's identity in the marker. |

### dist-06-gpt, Highs

| Seat item | Seat severity | Grade | Proposed | Evidence (round ab3dc40407) |
| --- | --- | --- | --- | --- |
| F-D6-04 an older scrub stamp skips the fixed log scrub | High | agree, narrowed | Low | `cloud_log_scrub:61-62,190`: an unversioned `scrubbed=` stamp ends the cloud family. Only builds between `790011706a` (2026-09-28 16:50, the first rule) and `eb4fbe9b2c` (01:25 the next morning, the quoted-tail fix) wrote it with the weaker rule; both test builds of record (`bcc866f1f3`, `672a7c995f`) are later. And the leak needs a log line cut inside a quoted value. Fix: version the stamp so the fixed rule runs once more. |
| F-D6-05 one failed probe makes the phone retype everything | High | confirmed, re-graded | Medium | `cloud_oauth:1850-1857`: the catch sets `ready = false`; the next good probe computes `opened`, sets `sent = ""` and delivers the whole box again into a field that already holds it. Flaky phone Wi-Fi gives the provider doubled text; the sign-in fails with no reason given. Recoverable by clearing the field. |
| F-D6-08 failed keystroke posts still advance `sent` | High | confirmed, re-graded | Medium | `cloud_oauth:1470` (`.catch(function () {})`, no status check) and `:1492` (`sent = v` when queued). A dropped POST loses characters silently; the next delivery sends only the suffix. Fix: advance `sent` on an acknowledged response, and say on the phone when delivery failed. |
| F-D6-06 match skips a selected system with no local folder | High | confirmed, re-graded | Medium | `cloud_content_restore:732`: `[ -d "${local_dir}" ] || … none` before any listing, and apply says it already matches. Rule 5 keeps the folder when a system is removed, so this needs the folder gone by other means; the deliberate restore path still brings it back. A wrong outcome, not a loss. |
| F-D6-07 `--set-systems` can publish a partial file and print OK | High | agree, narrowed | Low | `:1395-1405`: the write is unchecked and `OK` is unconditional. The interface reads the file back and refuses on a mismatch (`GuiMenu.cpp:4367-4390`, PL-019), so the player is told; the script's own `OK` is still untruthful, and a partial file stays for the next run. |
| F-D6-09 BIOS listing failure reads as no BIOS | High | confirmed, re-graded | Medium | `exists_remote` discards both listings' status; `--selected` adds BIOS only on its true (`:1418`). A transient failure leaves BIOS out of a ROMS AND BIOS restore that reports success. Fix: a listing that failed is a failure, as `--all` already treats it. |

### dist-03-gpt and dist-04-gpt

| Seat item | Seat severity | Grade | Proposed | Evidence (round ab3dc40407) |
| --- | --- | --- | --- | --- |
| F-D3-01 the sign-in window's on-screen "enter" re-enters `on_key`; "del" closes the keyboard | Critical | **VM proof running** | -- | Read: `cloud-signin-window.c:146-166` (`osk_type` feeds a synthetic key through `gtk_main_do_event`), `:1531` (`on_key` on the toplevel's `key-press-event`), `:1164-1173` (with the keyboard showing, Return presses the selected key and BackSpace hides the keyboard). GTK 3 sends a key event to the toplevel's handler before the focus widget, so the synthetic Return reaches `on_key` and presses "enter" again. In the image since 2026-08-31 (`96ac1fb07f`, `9457360f0a`); no walk covers the keyboard. Proof: `/workspace/tmp/rocknix-session/f-d3-01-proof/` on build 29. |
| F-D3-02 a submission whose owner never starts blocks the offline toggle until reboot | High | confirmed, re-graded | Medium | `023-explicit-toggle-backend.patch:1329-1345`: state and `active-owner.json` are written before `systemctl start --no-block` (3 s timeout); a failure or timeout returns 2 and undoes neither. `observe()` (`:960-1000`) reaches a clean end only with `owner_invocation`, so the next submission is refused (75) until `/run` is cleared by a reboot. Trigger: a start request that fails or takes over 3 s. Fix: on a failed start, mark the operation terminal and clear the pointer under the lock. |
| F-D4-01 a partial after-index top-up leaves no marker | High | agree, narrowed | Low | `raofflineproxy-ctl:2147-2148` writes `index-pending` only when offline. The games left over are picked up by the next startup's index, which ends in `--after-index` (D-RA-035), so they wait for the next boot or UPDATE GAMELISTS, not forever. |
| F-D4-02 a failed top-up is not retried at the next connection | High | confirmed, re-graded | Medium | `:2153` touches `last-topup-attempt` before either pass; `:2124` then exits at the next link return unless a game was played since. The failed card says IT'LL TRY AGAIN NEXT TIME YOU'RE CONNECTED. (`es-player-text.md`), which this makes untrue until the player plays something. Fix: touch the mark on success, or leave a failure marker the gate reads as due. |
| F-D4-03 an unparseable gamelist reads as no games and can clear `index-pending` | High | confirmed shape, re-graded | Low | `read_index().take()` (`:1260-1264`) returns on any parse error, as the interface's own reader does; the listing then succeeds empty and `:2234-2236` acknowledges the marker. Those games wait for the next startup's index. |
| F-D4-04 image verification counts an unrepaired damaged image | High | confirmed shape, re-graded | Low | `raofflineproxy-cache-images`: an `unlink` failure is only noted; completion counts presence. Needs a failed unlink on a writable cache; the effect is a damaged badge image. |

### F-D3-01 settled on the VM

| F-D3-01 (gpt) on-screen ENTER re-enters `on_key`; DEL closes the keyboard | Critical | **confirmed (VM)** | Critical | Build 29, `docs/qa-logs/2026-11-29-signin-osk-enter/run-2/`: ENTER highlighted, A pressed -> 4,768 Return events in one millisecond, the window process gone, the carousel back; DEL closes the keyboard and the character stays. A crash on the common path for typing a sign-in on the handheld. Filed as #1522 (bug, M7). |
| F-D2b-01 (claude) dolphin-save-paths refuses launches on a real memory card the old launcher left | High | confirmed | High (upstream fit) | `dolphin-save-paths:240-286` refuses any managed path that is a real file or directory (design: "without converting retained real data", `:4`). Upstream's launcher (`upstream/next` `start_dolphin_gc.sh:93-109`) links a card only if one exists under roms/bios, so a card created in a session stays a real file under the config folder. Every GameCube and Wii launch is then refused after the update until the player moves files by hand. Not H700 (no Dolphin); the Nova already runs this script from `672a7c995f`. Upstream's Dolphin devices are the exposure. No register row decided refuse over adopt. |

### dist-07, dist-08, dist-09 (gpt) -- graded by two read-only agents, cited lines re-read by the orchestrator

Spot-checks re-read at the round (06:27-06:33 UTC): `cloud_setup:363-399` (F-D7-06), `runemu.sh:56-74` (F-D8-08), `cloud_backup:2181-2185` and `backuptool:1812-1816,1847-1850` (F-D8-06), `chksysconfig:57-63,270-276` (F-D8-03). Each says what the agent quoted. The rest rest on the agents' citations until synthesis re-reads them.

| Seat item | Seat | Grade | Proposed | One line |
| --- | --- | --- | --- | --- |
| F-D7-01 partial-file sweep over all of SAVESPATH | Critical | agree, narrowed | Low | Matches only rclone's exact `*.XXXXXXXX.partial` shape under the cloud lock. |
| F-D7-02 validator bypass, cloud_restore's copy | High | confirmed, re-graded | Medium | Same as F-D5-03 (byte-identical `conf_valid`, `:1425` arithmetic). One fix for three copies. |
| F-D7-03 redaction leaves secret tails (`&`, `;`, `"`, and spaces) | High | confirmed, re-graded | Medium | `001-functions:111-113`; agent's scratch run: `wifi.key=correct horse battery` -> `wifi.key=<redacted> horse battery`. Reaches the support bundle and launch logs. |
| F-D7-04 restore of the good copy unchecked, cloud_restore's copy | High | confirmed, re-graded | Low | Same as F-D5-04; needs a refused config and a failed cp/mv. |
| F-D7-05 cloud_saves_root misreads a single-quoted SAVESPATH | High | agree, narrowed | Low | Nothing writes SAVESPATH but a root hand edit. |
| **F-D7-06 the layout marker check refuses a fresh S3/MinIO folder** | High | **confirmed by reading; VM run owed** | **High** | `cloud_setup:363-389`: `rclone cat` exit 0 with no output fails both `cmp` tests and returns 4 ("a layout this version can't read"). MinIO's `cat` of a missing key exits 0 empty (`rclone-cloud-sync.md:770-772`). On the default `pixelelated/Saves` path, CREATE FOLDERS with saves and the opening scan would refuse on MinIO-like backends. One MinIO VM run settles it; queued after the build. |
| F-D7-07 slashless one-component saves folder on a bucket reads as empty | High | confirmed, re-graded | Medium | `cloud_restore:821-831,1716-1748`: "Nothing to restore yet" over existing saves, at startup sync. A legal, preserved input. |
| F-D7-08 lock can drop while rclone runs | High | agree, narrowed | Low | Deliberate (`cloud_restore:424-434`); ES signals the whole session. |
| F-D7-09 rules migration activates shadowed rules | High | agree, narrowed | Low | Needs a root hand edit in one exact spot. |
| F-D7-10 damaged rules replaced with defaults | High | confirmed, re-graded | Low | Needs upstream's old helper cut mid-write and hand-written rules. |
| F-D7-11 failed custom-rule read masked | High | confirmed, re-graded | Low | Under the lock; a tmpfs read failure. |
| F-D7-12 upgrade appends end the torn-file signal | High | agree, narrowed | Low | `001-setup` consumes the signal before post-update on a normal boot. |
| F-D7-13 scan ignores an undated legacy backup | High | agree, narrowed | Low | No consumer reads NEWEST. Related design question (agent's new item): a public-ROCKNIX adopter's `ROCKNIX_BACKUP.zip` dims SETTINGS (D-CLOUD-162). |
| F-D9-01 Steam installer commits without fsync | Critical | confirmed, re-graded | Low | Power loss in the writeback window; re-running the installer recovers. |
| F-D9-02 FEX preparation creates ancestors and then refuses the link | High | confirmed, re-graded | Medium | First install without `/storage/.local/share`; loud failure after the long download; a re-run passes. |
| F-D8-01 XML quoting bypasses the settings credential strip | Critical | agree, narrowed | Low | ES's pugixml writer never emits the bypass shape (`Settings.cpp:504-522`, pugixml 1.16 `:4180,4196`); only a hand edit. |
| F-D8-02 a changed backup folder exposes old snapshots | Critical | agree, narrowed | Medium | Needs SETTINGS_BACKUPS changed by hand, a custom LOCATIONS covering the old folder, and a snapshot there. |
| F-D8-03 boot check deletes a whole `.tmp` beside a cut live file | Critical | confirmed, re-graded | Medium | `chksysconfig:57-63,265-275` defeats ES's own recovery (`AtomicFileUtil.cpp:335-336`); needs an old-writer cut. |
| F-D8-04 restore overwrites live settings before its recovery state is durable | Critical | confirmed, re-graded | Medium | No `sync` between the snapshot/marker and extraction (`backuptool:655-656,1614-1618,1679-1680,1759`); power loss in a seconds-long window. |
| F-D8-05 a `/./` seed path skips the snapshot | Critical | agree, narrowed | Low | Only a crafted archive. |
| F-D8-06 only `ARCHIVED_*` is quarantined; other root archives upload | Critical | agree, narrowed | Medium | An upstream `ROCKNIX_BACKUP.zip` (unsanitized) beside a dated archive uploads to the owner's cloud. Agent's broader lead (any unmatched root archive uploads every time) to confirm at synthesis. |
| F-D8-07 the ES recipe builds only from this machine's custody route | High | agree, narrowed | Low (image); blocks a PR | The deliberate local-tar route until Max answers on publication; must become a GitHub pin before any `pr/*`. |
| F-D8-08 a refused launch leaves a ticket that blocks games until reboot | High | confirmed, re-graded | Medium | `runemu.sh:60` authorizes before the lifecycle lock (`:71`); a launch during an offline-toggle transition then shows THE GAME MAY STILL BE RUNNING. RESTART THE DEVICE... until a reboot. |
| F-D8-09 unmounted-roms guard bypass | High | confirmed, re-graded | Low | Contrived mount flip across a power cut. |
| F-D8-10 evidence bundle copies cloud cache data | High | confirmed, re-graded | Low | Root at a shell only; but it would put saves into a bundle "a player sends to a stranger". |
| F-D8-11 wifictl exits 0 with no adapter | High | agree, narrowed | Low | ES guards three of four verbs. |
| F-D8-12 corekeep reports success on a failed marker op | High | agree, narrowed | Low | Root at a shell only. |
| F-D8-13 reset verbs report success over a failed reboot | High | agree, narrowed | Low | ES always passes `--no-restart`. |

### es-06-gpt, es-07-gpt (and the GPT seat complete: 16/16 success, effort PASS, $55.21 upstream)

| Seat item | Seat | Grade | Proposed | Evidence (ES pin 3582ac97ce) |
| --- | --- | --- | --- | --- |
| F-E6-01 the masker reads a whole-quoted `key=value` as an inner command and stops at a space | High | confirmed (logic), narrowed | Medium | `es-core/src/utils/StringUtil.cpp:602-640`: an enclosing quote is read as an `sh -c` body and a top-level space ends the value. `cloudShellQuote(kv.first + "=" + kv.second)` (`GuiMenu.cpp:~7922`) produces `'pass=front back'`, but that command goes through `GetShOutput`, which logs nothing (`Platform.cpp:891`); only `runSystemCommand` logs (`:855`), and `Scripting.cpp:49,122,129` at Debug. A gap in the guard for passphrases with spaces; no logged producer found. |
| F-E7-01 the quoting check misses `+ (pass)` | High | agree, narrowed | Low | `tests/credential-quoting.py:57-69`; no such call site in the pin (build 29's quoting suite: 11 sites, 11 quoted). A blind spot for a future rewrite. |
| F-E7-02 the quoting check can pass with no inspected site | High | agree, narrowed | Low | `:185-196` refuses a tree with no `setrootpass` literal, but not one where SITE matched none of them (a `std::string("setrootpass ")` form). Today SITE finds 11. Fix: require SITE to match every literal it counts. |

### Batch C (es-01, es-02, es-04, es-05 gpt; dist-03-c claude) -- graded by a read-only agent; the toggle gate re-read by the orchestrator

Re-read (06:47-06:50 UTC, the proxy as built: the cached tarball at 40201a2a with all 37 patches applied, in the agent's scratch copy): `lifecycle_owner.py:336-340` (a non-terminal previous operation refuses with 75), `lifecycle_observe.py:26-28` (the observed values include `global.retroachievements.hardcore`) and `:242-258` (ENABLED, RESTORED and BROWSER_DONE are terminal only while the live values equal the recorded ones), `browser_client.py:149-158` and `cloud_oauth:1064-1081` (a refused `browser-pause` stops the sign-in before the window opens).

| Seat item | Seat | Grade | Proposed | One line |
| --- | --- | --- | --- | --- |
| F-E1-01 send bypass also bypasses newly started save work | High | agree, narrowed | Low | A sync starting inside the launch animation's window; copy-only, re-sent at the next exit. |
| F-E2-01 a final 0 overrides failed tiers | High | agree, narrowed | Low | Every composer propagates a non-zero tier; only a tier exiting 9 masks, and nothing passes `--error-on-no-transfer`. |
| F-E2-02 owed saves depend on offline-achievements availability | High | disagree | Low (residual) | `available()` tests the ctl binary, which ships wherever cloud_backup does; residual only during a send card. |
| F-E4-01 scraper cancellation races worker destruction | High | agree, narrowed | Low | A YES landing within milliseconds of the run's own end; inherited from upstream, the fork's mutex widened it; a completed run can read SKIPPED. |
| F-E4-02 closing the offline page skips enabling startup indexing | High | confirmed, re-graded | Medium | BACK while "Checking..." loses INDEX NEW GAMES AT STARTUP that the confirmation promised; the row stays visible to turn on by hand. |
| F-E5-01 reload keeps settings the file dropped | High | agree, narrowed | Low (Medium if the VM shows the deletion) | The cited callers reboot; the agent found a reachable path (N-2). |
| **F-D3c-01 a drifted toggle blocks every later toggle until reboot** | High | **confirmed (re-read)** | **Medium** | A hardcore change (a player action) or a proxy restart after a toggle makes it non-terminal; the switch then reads "isn't confirmed yet" and refuses until a reboot clears /run. |
| F-D3c-02 only two exact states accepted | High | agree, narrowed | Low | Boot reconciles flag and marker (`099-networkservices:22-43`); a refused change is terminal and does not block. |
| **N-1 (new): the same gate refuses the cloud sign-in window** | -- | **confirmed by reading; VM run owed** | **High** | `browser-pause` goes through the same `submit()`; BROWSER_DONE compares `values == preference`. So: sign in (or toggle offline achievements), change HARDCORE MODE, and the next provider sign-in in that boot cannot open until reboot. The player-facing words are not traced yet. A VM run after the build: toggle, change hardcore, open a sign-in. |
| N-2 (new): an open-network join keeps the previous network's key in memory | -- | lead | Low, or Medium if the VM shows the saved profile deleted | `GuiWifi.cpp:335` reload; `AtomicFileUtil.cpp:470` drops empty values; ENABLE WI-FI off/on then calls `wifictl connect` with the stale key, which deletes the saved open profile (`wifictl:172-177`). One VM run settles it. |

### Fable dist-02-b, dist-02-c Highs

| Seat item | Seat | Grade | Proposed | Evidence (round ab3dc40407) |
| --- | --- | --- | --- | --- |
| F-D2b-02 DuckStation's RK3566 config link deleted | High | confirmed | High (upstream fit; one-line fix) | `duckstation-sa` is in every device's base list (`virtual/emulators/package.mk:12`); upstream has `config/RK3566 -> InputPlumber` (`git ls-tree upstream/next`), the round has no `config/RK3566`. `c2a5f85c93` (#1462, "take back upstream changes the fork had undone") deleted the fork's old RK3566 directory without restoring upstream's link, so an RK3566 build's `cp -a ${PKG_DIR}/config/RK3566/*` (`package.mk:32`) has nothing to copy. Fix: restore the link. A sibling check for #1462's other take-backs belongs in the fix. |
| F-D2c-01 SDL2 patch frees mode data on runtime display removal | High | disagree (crash), test gap only | Low | `0010-release-display-modes-on-display-removal.patch` adds `SDL_ResetDisplayModes(index)` and frees `desktop_mode.driverdata` in `SDL_DelVideoDisplay`. SDL 2.32.10 (the cached tarball): Wayland zeroes both modes before adding them (`SDL_waylandvideo.c:582,595`), so their driverdata is NULL and the frees are no-ops, while the display's own data was already freed there; X11's removal (`SDL_x11modes.c:417`) frees per-mode data SDL allocated and owns (it leaked before); KMSDRM never removes a display at runtime. No backend shares a mode's pointer. Only the quit path was exercised, which is the remaining gap. |

### Fable seat complete (49 sub-packets + dist-01 full read), and its Highs that repeat graded GPT items (orchestrator, 08:52 UTC)

Seat: 50 outputs, every provenance `anthropic/claude-fable-5.2`, served by Anthropic, finish `stop`, output hash matching (fable-all-ended 08:49:57Z). 1 Critical + 36 High. Six graded above (F-D2b-01, F-D2b-02, F-D2c-01, F-D3a-01 = F-D3-01, F-D3c-01, F-D3c-02); 22 to three read-only agents (batches D, E, F); these nine repeat GPT items:

| ID | Seat sev | Verdict | Our sev | Evidence |
|---|---|---|---|---|
| F-D5a-01, F-D7a-01 (claude) cloud_remote looked up beside BASH_SOURCE | High | agree, narrowed (= F-D5-08) | Low | The Tools route is retired in the round: rclone's `package.mk` no longer installs `/usr/config/modules/cloud_*.sh` (upstream's `:50-52` did), and `post-update:69-86` removes our symlinks from upgraded devices. Two side items: `misc/modules/sources/gamelist.xml:63-85` still lists both entries (the fork even rewrote their descriptions), dead weight in an upstream-bound file; and `rclone-cloud-sync.md:130-131` still says the Tools entries are those symlinks (rule drift). Fix: `readlink -f` at the sites for consistency; drop the two gamelist entries; correct the rule. |
| F-D6a-01 (claude) other tiers' folders pass as systems | High | confirmed (= F-D6-01) | High | Same defect; Fable adds `bios` to the names a copied-up roms folder brings. One reserved list for both. |
| F-D6c-01 (claude) phone keyboard resends after a failed probe; counts unsent as sent | High | confirmed (= F-D6-05 + F-D6-08) | Medium | Same two lines in `cloud_oauth`'s page script. |
| F-D7c-01 (claude) redaction leaves credential tails | High | confirmed (= F-D7-03) | Medium | Same `001-functions` expressions; Fable names iwd's `Passphrase=` and `root.password=` as further rest-of-line shapes. |
| F-D8a-01 (claude) pre-restore copy and mark not flushed | High | confirmed (= F-D8-04) | Medium | Same window; Fable adds that the copy sits on the games card, a different filesystem, so one `sync` covers both. |
| F-D8b-01 (claude) a launch refused after its ticket is claimed blocks every later launch | High | confirmed (= F-D8-08) | Medium | Same order (`authorize` before the lifecycle lock); Fable adds that `begin` creates `active` before calls that can fail and never rolls it back. The fix covers both. |
| F-D8c-01 (claude) ES builds only from one host path and one /tmp tar | High | agree, narrowed (= F-D8-07) | Low (image); blocks a PR | The deliberate local custody route until Max decides on publication. |
| F-E2b-02 (claude) a failed part cannot make a zero exit a failure | High | agree, narrowed (= F-E2-01) | Low | Every composer propagates a non-zero tier. |

### Batch E (Fable dist-06-c/d, dist-07-a/b, dist-08-a/c) -- graded by a read-only agent; the decisive lines re-read by the orchestrator (09:03 UTC)

Spot-checked: `wifictl:173-180` (the keyed path deletes first; upstream's `connect_wifi` 96-99 does the same), the kernel configs (SM8550 `# CONFIG_DETECT_HUNG_TASK is not set`; RK3566 `DETECT_HUNG_TASK=y` with `# CONFIG_PSTORE_RAM is not set`; H700 both on), `chksysconfig valid()` (`grep -qvE '^[[:space:]]*$|^[^=[:space:]][^=]*='` refuses comments and indented lines), and the register: D-NET-012 sits under Open decisions (line 851), D-CLOUD-054 (115) and D-SYS-003 (163) are decided.

| ID | Seat sev | Verdict | Our sev | Evidence |
|---|---|---|---|---|
| F-D6c-02, F-D6d-01 (claude) provider password and PIN cross the LAN in cleartext | High | confirmed, re-graded | Medium | `cloud_oauth` serves the phone page over plain HTTP on the Wi-Fi address (`make_server:3033`, `serve_with:3393`); keystrokes post to `/<pin>` (`send():1459-1469`), the PIN is in the page (`:1413`) and the query. Disclosed under the pad (`:1312-1315`), box masked, phone route opt-in, needs an observer on the same network. **The trade-off is undecided: D-NET-012 is still an open question**, though the September audit's F-RS-01 asked for the row. A release decision for Max, not a code fix: TLS with a self-signed certificate, keep plain HTTP as a recorded trade, or no phone page. Moving the PIN into a header protects nothing. |
| F-D7a-02 (claude) a saves-root refusal has no on-device way out | High | confirmed, re-graded | Medium | `cloud_saves_root check:132-165` refuses on a changed card; only `accept:194-201` clears it, and no interface row calls it (no `accept-saves-root` in es-app). D-CLOUD-054 decided the refusal and names `cloud_setup --accept-saves-root` as the way out, a shell command. Trigger: a two-card device whose second card is replaced. Nothing is lost locally (D-CLOUD-063); sync stops until a shell command. Fix: offer accept from the refusal, with words for a changed card. |
| F-D7b-01 (claude) the last-good config predates the one-time migrations | High | agree, narrowed | Low | `.bak` is taken before the merge (`cloud_sync_helper:484`), the `BACKUPMETHOD` migration runs after it with a marker (`:570-577`). But a completed run deletes `.bak` (`cloud_backup:927`, `cloud_restore:920`); automatic syncs force copy (`--recent`, `:1818-1820`); the settings archive carries neither the conf nor the rules (backuptool `DEFAULT`, `:284-318`). Needs an upgrade then an invalid live conf before the first completed run. Fix: migrate inside the work copy. |
| F-D8a-02 (claude) `valid()` refuses a `system.cfg` with a comment or indented line | High | agree, narrowed | Medium | `chksysconfig:62` as above. No writer emits such a line, and `sort_settings` strips them at every boot. But a hand edit mid-session makes shutdown's backup refuse, and the next boot restores the boot-time record, losing that session's settings silently. Fix: accept comments and indented lines, or judge after the same strip. |
| F-D8c-02 (claude) `wifictl connect` deletes the saved profile before the attempt | High | agree, narrowed | Medium | Inherited from upstream for the keyed path; the fork extended the unkeyed path. Callers: ES `enableWifi` only (the ENABLE WI-FI switch, the page's save, the restore relink); the picker's saved-network press uses `join`, which deletes nothing. Out of range: the profile (and iwd's stored network, through NM) is gone, but `wifi.ssid`/`wifi.key` rebuild it at the next toggle in range. Fix: modify in place and `up`; delete only a profile this run created. Upstream fit. |
| F-D8c-03 (claude) the hang policy reboots every device on a 120 s stall | High | agree, narrowed | Medium | The fork's `hang-policy.conf` (D-SYS-003) ships everywhere, but the hung-task detector is built only on H700, RK3399, RK3566, RK3576 and the PCs; not on SM8550 or RK3326. Trigger: one uninterruptible wait of 120 s, such as a large journal flush to a worn card; plausible, uncommon. D-SYS-003 never weighed slow cards, while D-SYS-002 disabled `RebootWatchdogSec` for that risk. **New, from the agent:** `CONFIG_PSTORE_RAM` is unset on RK3399, RK3566 and RK3576, so a hung-task panic there leaves no trace, defeating the file's stated purpose; and `handheld-evidence.md:63-67` promises a reboot SM8550 and RK3326 never perform. Fix: raise `hung_task_timeout_secs` or drop `hung_task_panic`; correct the rule. |

Agent's further leads, kept at Low: the four `sed -i` migrations in `cloud_sync_helper main` (548-616) skip the copy/validate/rename contract, and the `--verbose` cleanup collapses double spaces inside quoted paths; a keyed `connect` resets a working profile's per-profile settings (static IP, priority).

### Batch D (Fable dist-03-d, dist-04-d, dist-05-b, dist-06-a) -- graded by a read-only agent against the proxy as built (patches 023-039 applied to the cached 40201a2a tarball); decisive lines re-read by the orchestrator (09:04 UTC)

Spot-checked: patch `029-retry-owned-browser-descriptor-cleanup.patch` exists and carries the retry; `cloud_content_restore:698-704` (`cloud_root_populated` passes on any file under `BIOS/`) and `:772` (`sed -n 's/^Total objects: *\([0-9]*\).*/\1/p'`); D-CLOUD-058 (120) and D-CLOUD-110 (201) in the register. The agent also ran the host's rclone 1.60.1 on scratch files only (not the image's 1.76.0); that run is a lead, not image evidence.

| ID | Seat sev | Verdict | Our sev | Evidence |
|---|---|---|---|---|
| F-D3d-01 (claude) owner-side `browser.lock` users do not retry | High | disagree (the cited path is fixed by patch 029); narrow remainder | Low | Read against patch 024 alone. Patch 029 wraps the owner's `erase_private_descriptor` in a retry until `recovery_until` (`lifecycle_browser.py:326-341`, applied tree). Remaining try-locks (`grant:187`, `execute:401`, `reserve:116`) lose only to a concurrent close, and both outcomes end as a cancel (`ExecStopPost recover`, `launch-failed`). |
| F-D4d-01 (claude) a refresh counted done when nothing raised; the session row deleted | High | confirmed, re-graded (the `answer` half is wrong) | Medium | `raofflineproxy-refresh:190-192` ignores `cache_unlocks`'s return; upstream's `cache_unlocks` returns None on a network error, 429 exhaustion or an API refusal (`rom_cache.py:213-217`, applied tree). The tool then drops the start session (`:207`), counts the game done (`:208`) and exits 0. `refresh_game_patch` raises on failure, so that half cannot happen. Reach: `ctl refresh` only, no ES caller; the service rebuilds the session from the same row, so the harm is a false "done". Fix: raise when `cache_unlocks` returns None. |
| F-D5b-01 (claude) the seal stage keeps a copy of every unpublished save, unbounded, even with cloud sync off | High | agree, narrowed | Medium | One copy per currently claimed path (entries keyed by path; a superseded seal is collected after 600 s, `cloud_capture:1648-1686`), not every version. Nothing reads `stage/` or writes `pub`. The exit capture runs regardless of the cloud toggles (`FileData.cpp:1321`). D-CLOUD-058 accepted the cost "until #22 sets pub" with a 256 MiB warning; **D-CLOUD-110 decided the stage shrinks to one cache, and nothing implements it** (decision drift). Net: a duplicate of every tracked save on /storage, also on devices with cloud off. Fix: seal only when a cloud toggle is on, or implement D-CLOUD-110. |
| F-D6a-02 (claude) the setup's own `BIOS/README.txt` satisfies "the cloud holds something" | High | confirmed, re-graded | Medium | `cloud_content_restore:702` passes on any file under `BIOS/`, and `cloud_setup --seed-folders` writes `BIOS/README.txt` when BIOS is chosen. A freshly created folder then passes rule 3, and match plans `remove` for every selected system whose `ROMs/<sys>` is missing. The REMOVE N FILES dialog, which lists each system and size, is the last safeguard. Likely trigger: D-CLOUD-175's fresh `/pixelelated` folder while the library sits elsewhere. Fix: ignore `README.txt` in the test and require a real content file; an empty `ROMs/<sys>` folder should not count either (`:700-701`). |
| F-D6a-03 (claude) `rclone size`'s object count misread at 1,000 files or more | High | confirmed, re-graded | Medium | `:772` reads the digits before the first non-digit. rclone prints `Total objects: 1.234k (1234)` (format `%s (%d)`; seen on host rclone 1.60.1, image's 1.76.0 not run), giving `1`. The plan and dialog say REMOVE 1 FILE with the true byte size; apply runs `rclone delete --max-delete 1` (`:1015-1018`) and reports YOUR CLOUD WOULDN'T TAKE THE FILES. Nothing beyond the agreed count is deleted; the count and the error are wrong. Fix: `rclone size --json` and `jq .count`. |

Agent's further leads: (1) the remove branch's plain `rclone delete --max-delete` may not exit once the cap is hit (host 1.60.1 did not, within two minutes); it is not under `bounded_content_rclone` like the sync branch (`:1046`). **VM run owed on the image's rclone.** (2) The match's sync path does not exclude the setup's `/README.txt` (`:750-753`, `:1046-1049`) although the restore copy does (`:1538-1540`, #308 F-CS-30's drift again): Low.

### Batch F (Fable dist-09-a/b/c, es-01-c, es-02-b, es-04-b, es-05-b) -- graded by a read-only agent; decisive lines re-read by the orchestrator (09:04 UTC)

Spot-checked: `ThreadedHasher.cpp` (threads started in the constructor `:125`; `run` deletes the hasher and nulls `mInstance` when the last thread ends `:246-252`; `start()` calls `saveFile()` and reads `hasher->mTotal` before `mInstance = hasher` `:365-382`); `config/build-identity:42-43` exports `OS_BUILD`; `Install Steam.sh:2478,2503,2520` require the exact 55-member set; `FileData.cpp:990` sets `sPlayThroughSend`; `Scraper.cpp:550` sets `allowUnverifiedPeer` for every media download.

| ID | Seat sev | Verdict | Our sev | Evidence |
|---|---|---|---|---|
| F-D9a-01 (claude) FEX download and extraction share a 900 s limit, no resume | High | confirmed, re-graded | Medium | `Install Steam.sh:291` one clock from the fetcher's start (`:496`) to `:508-509`; failure recovers to the old environment and deletes `data/` (`:660`). "No resume" is inherited (upstream deleted partial images every run); the wall clock is new. Fails safe, before the client step. Slow-link adequacy was already open from the October audit (G-23/24, #563). Fix: a stall timeout on growth, a separate bound for extraction. |
| F-D9b-01 (claude) a hard interruption during the client download blocks the installer permanently | High | confirmed, re-graded | Medium | `transfer-start` is fsynced before the download (`:2442-2446`); the stop record only in `finally` (`:2369`); `check_owned_state` requires starts == stops (`:2681-2684`) on every later run, and nothing retires it. Holding the stage is deliberate (`docs/qa-logs/2026-10-14-steam-client-source-review/followup-03e130.md`), but the player has no way out without SSH. Trigger: power loss or SIGKILL inside a download window of at most 210 s, in a one-time install. Fix: record the child's pid and start time, and retire the record once that process is gone. |
| F-D9b-02 (claude) client extraction pinned to one archive while the download follows the moving beta channel | High | confirmed | High | `EXPECTED` (`:1212-1268`) hard-codes 55 members; the extractor demands the exact count and set (`:2478,2520`) and fixed attributes (`:2503`); `manifest` (`:2216-2253`) takes whatever archive the live publicbeta manifest names. Once Valve changes the file list, every fresh Steam install fails until an OS update. Fails safe, existing clients kept (`:2789`). October's audit recorded it as G-03 (Medium, deferred to #563). Fix: validate structure (confined paths, entry types, bounds, the core ELFs) rather than set equality. |
| F-D9c-01 (claude) `OS_BUILD` assignment removed, key still written | High | disagree | -- | `config/build-identity:42-43` sets and exports `OS_BUILD` (`dev`, `rc.N` or `stable`) before `scripts/image` writes `/etc/os-release`; the removed block's categories are retired by NAMING.md (D-WORKFLOW-157). The file was outside the packet. |
| F-E1c-01 (claude) `sPlayThroughSend` leaks across launches and suppresses the saves-sync gate | High | agree, narrowed | Medium | `FileData.cpp:990` sets it before any branch; the `!gone` refusal (`:904-908`) returns without clearing it, so a retry skips the gate (`:1190`). `cancelForLaunch` now kills the whole session (SIGTERM then SIGKILL at 1.5 s, `ThreadedCloudSync.cpp:790-870`), so the refusal needs a writer surviving SIGKILL. **Second leak path (new, the agent's):** the relaunch (`:854`) re-runs `checkLaunchOptions`; answering NO to a BIOS or format warning returns before `launchGame` with the flag still set, so the next launch skips the gate. Fork code. Fix: carry the answer in `LaunchGameOptions`, cleared on every branch that does not launch. |
| F-E1c-02 (claude) an UNKNOWN retirement is decided by one helper call and drops the session's exit work | High | agree, narrowed | Medium | `FileData.cpp:1278`, one `consume` under `timeout 3s` (`LaunchRetirement.cpp:198,357-360`); no retry is the decided contract (D-WORKFLOW-243). Saves stay on the device and the next startup sync pushes them; lost are that session's capture record, play stats and game-end event, and every later launch is refused until reboot. How often the helper exceeds 3 s on a normal exit is unmeasured; a retry needs a register decision. |
| F-E2b-01 (claude) `ThreadedHasher::start()` uses and installs the hasher after its threads may delete it | High | confirmed, re-graded | Medium | As spot-checked: a lookup-only pass of one or two games can finish during `saveFile()`'s two atomic writes, leaving a use-after-free read, a possible double delete, or a dangling `mInstance` that keeps `isRunning()` true for the session (rescans, startup indexing and menus refuse). The shape is upstream's; the fork's `saveFile()` before installation made it reachable. Trigger: the once-a-day lookup-only pass. Fix: install `mInstance` before the threads start, atomically. |
| F-E4b-01 (claude) the paid-for notice names the fork | High | disagree as a product defect | Low (upstream fit) | Intended in the fork's image (NAMING.md, D-WORKFLOW-144); wrong only if carried into a ROCKNIX PR; submission is parked (D-WORKFLOW-087/084). Neutral form: `ApiSystem::getApplicationName()`. |
| F-E4b-02 (claude) media downloads waive peer verification on URLs carrying secrets | High | confirmed, re-graded | Medium | `Scraper.cpp:550`, every media download; ScreenScraper media URLs come from its XML (`ScreenScraper.cpp:900`) and, per its public API, repeat the developer and user credentials (the fork's own `maskSecrets` assumes so). Narrower than the base, which disabled verification everywhere; D-NET-017 narrowed it. Needs an active man-in-the-middle during a scrape. Fix: keep verification when the URL carries credentials, or strip them. |
| F-E5b-01 (claude) the fork's wordmark replaces the splash in every ROCKNIX build | High | disagree as a product defect | Low (upstream fit) | `Splash.h:10-12` under `#if defined(ROCKNIX)`, set by the distribution's recipe; the decided identity in the fork's image (D-WORKFLOW-145). A fork-only define if ever submitted. |

Agent's further lead: a failed `stopTopUp()` (`FileData.cpp:1009`, result ignored) still costs the full 20 s wait before refusal: Low.

## Phase 4.6 follow-through: the refutations' source questions, the Medium extension and the VM runs

The refutation calls (`04-analysis.md` § Second opinion) raised questions the packet could not settle. Each was answered from the source or on the VM, below. The method finding G-14 extended the read to every Medium row in Data loss and Security (batches K and L) and to the pairs both seats filed (batch M). The VM runs used build 29, one guest at a time, with each proof's script, log and frames under `/workspace/tmp/rocknix-session/vm-owed/` (session scratch, not committed; the verdicts are quoted here).

### New from the VM-script agent's reading, confirmed by the orchestrator (09:49 UTC)

| ID | Seat sev | Verdict | Our sev | Evidence |
|---|---|---|---|---|
| **N-3 (new): the CREATE IT offer always fails** | -- | **confirmed by reading; VM run queued** | **High** | ES `CloudOffer.cpp:37` runs `timeout 90 /usr/bin/cloud_setup --seed-folders saves`, one argument; `cloud_setup:779` requires three (`[ "$#" -eq 3 ] && seed_categories "$2"`) and otherwise prints the argument refusal and exits 2, and then needs a 64-hex config id (`:786-790`). So the offer shown after a restore that finds no saves folder always ends COULDN'T CREATE IT. CHECK YOUR CONNECTION..., a wrong reason, every time. The other two callers (`GuiMenu.cpp:7420`, `GuiCloudTransfer.cpp:222`) pass the csv and the id. The three-argument contract came in with `0282367b4a`; the ES caller was not updated (memory: grep callers by the name you changed). Fix: pass the selection and the validation context's config id, as GuiMenu does; a test that runs every ES call of cloud_setup against its argument check. |

### Batch K (extension after the refutation's G-14): Fable's 18 Medium Data-loss rows and GPT's 5 Medium Security rows -- graded by a read-only agent; decisive lines re-read by the orchestrator (09:52 UTC)

Spot-checked: `cloud_backup:1866-1872` (one replaced folder per run, every folder but the newest removed after a completed full run, D-CLOUD-078 (3)); `cloud_restore:1872-1882` (the code's own note: a save written under a wrong clock and never uploaded can be replaced, the copy kept one cycle, #317); `packages/web/webkitgtk/package.mk:94` (`-DENABLE_BUBBLEWRAP_SANDBOX=OFF`); `autostart/001-setup:26-34` (`chksysconfig verify`, then `sort_settings`, then `backup`, at every boot).

| ID | Seat sev | Verdict | Our sev | Evidence |
|---|---|---|---|---|
| F-D5a-06 (claude) a replaced cloud save is kept for one cycle only | Medium | confirmed | Medium | `--backup-dir=<saves>-replaced/<stamp>` on every run, `--recent` included; `prune_replaced_remote` (`cloud_backup:1564-1577`) keeps only the newest after each completed full run (`:1944`). Deliberate (D-CLOUD-078 (3)), and it conflicts with `rclone-cloud-sync.md`'s "never auto-delete the conflict loser": nothing checks for a conflict, and D-CLOUD-103's wizard is not in this candidate. A missed hand-off between two devices keeps the other device's save about one cycle. **Saves at risk on a default path.** Fix: keep replaced folders by age or count until #22/#317. |
| F-D7a-09 (claude) a local save replaced at startup is kept one cycle | Medium | confirmed | Medium | The code states the gap (`cloud_restore:1872-1882`); `prune_replaced_local` (`:1607-1621`) removes every other folder after a completed restore that replaced something (`:1914-1915`); nothing shows `/storage/.cache/cloud_sync/replaced` to the player. Trigger: no RTC, played offline, a size-only remote. **Saves at risk.** No register row accepts the loss (D-CLOUD-153/154 name #317). Fix: keep N folders, or by age. |
| F-D6a-04 (claude) match deletes the six media folders ROM transfers never upload | Medium | confirmed (= F-D6-03) | as F-D6-03 (batch H decides) | Same defect as F-D6-03. Its narrowing applies to both: the default ES scraper writes only images/videos/manuals, so the six folders come from an external scraper layout. See batch H for F-D6-03's grade. |
| F-D1-10 (gpt), with claude F-D1-10 and F-D3a-10: WebKit's sandbox compiled out; the renderer runs as root | Medium | confirmed | Medium | `webkitgtk/package.mk:94`; the package is fork-introduced; `cloud_oauth:1066-1072` starts the window with no uid drop, namespace or seccomp. Exposure is limited to an open sign-in: provider pages over TLS and the subresources they load. No register row accepts it. Fix: ship bubblewrap with its D-Bus proxy, or run the window as an unprivileged user; or record the trade-off. |
| F-D4a-05, F-D5b-03, F-D5b-06, F-D7c-03, F-D8a-04, F-E2a-09, F-E3a-01, F-E4c-03, F-E4c-05, F-E5c-08, F-E6a-02, F-E6a-09 (claude); F-D3-03, F-D3-04, F-E3-05, F-E6-02 (gpt) | Medium | agree, narrowed / confirmed, re-graded | Low | Real mechanisms with contrived or unreachable triggers. **The boot repairs a cut `system.cfg` before ES reads it** (`sort_settings` through `settings_base`, which refills from the whole `.backup`), which removes most cut-file scenarios. The seal stage has no reader, so seal loss costs provenance only. The sign-in window's non-gesture navigations skip the host check by design. Debug key logging needs a variable nothing sets. The unmasked root password on SECURITY is upstream's and deliberate (#116), with no recorded style exception. The angle-bracket placeholder only exempts values no logged builder produces. Each carries its one-line fix in the agent's row, kept in the session notes. |
| F-D8a-08, F-E2a-10, F-E3a-06 (claude) | Medium | disagree | -- | F-D8a-08: `sort_settings` merges before `backup` records, so the truncated file is never recorded. F-E2a-10: the only invalid-slot state is `_empty` (slot -99), and its constructor makes it inert. F-E3a-06: nothing clears `/storage/roms/backup` at boot, in the candidate or upstream. |

Agent's further leads, Low: the shell's `settings_base` drops an unterminated last line at every boot before ES's mtime rule (G-E1-04) can keep it, so pick one rule; the netplay client password is appended unquoted (`FileData.cpp:727`, upstream's, outside the lanes, D-UI-079); `cloud-signin-window` allows every host when run with no allowed-host argument (the product always passes one); the image verifier's `PNG_FLOOR` is stricter than the download check.

**F-D8a-02, answered from the boot order:** `chksysconfig verify` runs before `sort_settings` (`001-setup:26-29`), so a comment or indented line added mid-session makes shutdown's backup refuse, and the next boot's verify restores the earlier record before anything strips the line. The session's settings are lost. Medium holds (Fable B asked).

### Batches G, I, J (the refutations' source questions) -- graded by read-only agents; decisive lines re-read by the orchestrator (12:34 UTC)

Spot-checked: `input_sense` (upstream/next :219-227 escalates with `kill -9` after 5 s; the round's :216-225 ends at `killall`); `ThreadedScraper.cpp:242-251` (`delete this` after the mutex is released) against `:325-338` (`stop()` copies `mInstance`, then writes `thread->mExitCode`); `duckstation-sa/config/` (no RK3566) with `package.mk:32` and `config/path:4` (`set -e`); `dolphin-save-paths:159-177` (every GC region's card checked whatever the system); `Install Steam.sh:633-639`; `runemu.sh:58-76` (authorize, then the lock and `transition.json`; no `observe()`); the applied proxy's `lifecycle_systemd.py:510-512`.

| ID | Seat sev / refutation | Verdict | Our sev | Evidence |
|---|---|---|---|---|
| G-01 (Fable A) a drifted gate refuses launches too | High if so | disagree, with the artifact | -- | Launch admission checks `authorize`, a shared flock on `admission.lock` and an absent `transition.json` (`runemu.sh:60-75`); it never calls `observe()`, and a HARDCORE change creates neither the lock nor the file. The drift refuses the toggle and every sign-in, not launches. **Widened instead:** a sign-in alone (offline achievements never enabled) records `preference`, so sign in, change HARDCORE, and both the next sign-in and the toggle are refused until reboot (batch G, `lifecycle_observe.py:247-258`). N-1's VM run tests it. |
| F-D8-08, F-D8b-01 a launch refused after its ticket is claimed | Medium; GPT High; Fable B High if launches refuse on drift | confirmed | Medium | Holds for a refusal during a live transition: the enable's starting barrier, the disable's stopping, **a browser-pause with the proxy on for the whole sign-in window**, or a `transition.json` left by a failure. Not on drift (G-01). The last window is wider than "a launch during a toggle": a launch while a sign-in window is open with offline achievements on. Fix: authorize after the lifecycle checks, and a terminal cancel for a claimed, unlaunched ticket. |
| F-D3-02 a failed owner start blocks until reboot | Medium; Fable A: re-read on the applied tree | confirmed on the final tree | Medium | `lifecycle_owner.py:362-377` publishes then starts; a failed start returns 2 and leaves SUBMITTED, which `observe()` never makes terminal (`lifecycle_observe.py:234`); patches 027 and 039 act only inside a started owner. A second route: ES kills `ctl toggle` at 8 s, and the steps before the start can approach that. GPT's caution stands: a timed-out start is not proof the owner never runs. |
| F-D3c-02 offline on with hardcore on | Low; Fable A conditional | agree, narrowed | Low | Reachable, the launcher goes direct (hardcore wins); the refusal lives in `/run` and does not survive reboot. |
| **N-4 (new, from batch G): turning offline achievements off undoes a later HARDCORE MODE ON** | -- | confirmed by reading | Medium | `commit_disabled` (`lifecycle_systemd.py:510-512`) sets hardcore to `was` (the value before offline went on). ES lets the player turn HARDCORE on while offline is on (the row is gated only while unresolved, F-E4a-07) and the launcher honours it, so the later disable silently turns it off again. D-RA-002 covers only offline ON forcing hardcore off. Fix: on disable, keep a hardcore value the player changed since the enable. |
| F-E1c-01 the play-through flag leaks | Medium; both seats High | confirmed, re-graded | High | Never cleared on `:904-908`, `:1105`, `:1113` or a declined `checkLaunchOptions` warning (a menu path). With it leaked, the gate at `:1190` is skipped while any card sync runs, including the startup sync's receiving `cloud_restore`, and nothing after it checks `ThreadedCloudSync`. So a game can start while a restore replaces its save (the code's own comment `:1131-1135` names the hazard). Trigger: a BIOS or format warning answered NO once, then a launch during the startup sync. |
| F-E1c-02 one helper call decides an UNKNOWN retirement | Medium; Fable B High | agree, narrowed | Medium | Unmeasured rate. A read-only re-observation exists (`group_observation`, `game_retirement:360-388`) but no exposed verb returns it. Whether a read counts as D-WORKFLOW-243's excluded retry is a register decision. Measure the helper at exit on the VM before choosing. |
| F-E4-02 the offline page's promise is lost on BACK | Medium; both seats High | confirmed, re-graded | High | "Checking..." lasts up to about 20 s after the toggle (`OfflineToggleObservation.h:266-272`), long enough to back out of; the promised INDEX NEW GAMES AT STARTUP is then never set, silently. |
| F-E4-01 the scraper's cancel can write freed memory | Low; GPT: reopen | confirmed, re-graded | Medium | `stop()` copies `mInstance` and later writes `thread->mExitCode`; `run()` deletes itself after releasing the mutex `stop()` waits on, so a YES landing in that window writes freed memory. Upstream's shape, widened by the fork's mutex. Same fix as F-E2b-01: own the worker's lifetime. |
| G-12, F-D8-15 (gpt), F-D8c-04 (claude) the exit hotkey lost its SIGKILL | Medium (both seats) | confirmed, re-graded | **High** | Upstream added `( sleep 5; kill -9 ${NAMED} ${GAME} ) &` and a fallback for unnamed games (`0bf9356953`, 2026-10-05); the fork's `execute_kill` ends at `killall` (`input_sense:224`), and merge `f207c4ccd3` kept the fork's side. A hung emulator can no longer be left with the hotkey; the player holds power (G-12's trigger for every "needs power loss" row). D-LAUNCH-003 accepts only the 3 s repeat drop. A merge regression; fix: take upstream's escalation back. |
| F-D8-06 an upstream ROCKNIX_BACKUP.zip uploads | Medium; GPT Critical; Fable B High | confirmed, re-graded | High | Upstream's own `cloud_backup` already uploads every `*.zip` in `/storage/roms/backup` unsanitized on every game exit (`--include=*.zip`, upstream `:485`; the default is on). The fork narrows that, but uploads the legacy zip at every settings backup whenever a dated archive also sits at the root (after a cloud restore, or a killed run). The legacy zip holds `system.cfg`, `es_*.cfg`, RetroArch and Bluetooth keys, unstripped. **04's "nothing sends a credential off the device by default" is withdrawn for adopters.** Fix: quarantine or sanitize every upload candidate the fork did not write. |
| F-D7-03, F-D7c-01 redaction tails | Medium; Fable B: High if the bundle takes system.cfg | confirmed, narrowed | Medium | The bundle (`rocknix-evidence`) takes no `system.cfg` and no Wi-Fi profile (sizes only, `:28,200-201`). The real exposures: `exec.log`'s `cheevos_password = "..."` when the password holds a `"`, and `gopher64`'s `--ra-password` with a space (upstream's script). nmcli's `password X` shape has no rule at all, but no producer logs it. |
| F-D8a-07 the es_settings strip is three fixed names; F-E4a-11 new stored credentials | High (claude) | agree, narrowed / disagree | Low / -- | The strip covers every secret-named key the fork has today (ScreenScraperPass, ScreenScraperDevPass, IGDBSecret; `backuptool:1219`), and `global.retroachievements.key` is stripped by `:1202`. A fourth key would leak, which is fragility, not a leak. |
| G-10, F-D1-10 (both), F-D3-03, F-D3a-02, F-D3a-06 the sign-in window: no sandbox, runs as root, gesture-only host check | Medium (both seats) | confirmed | Medium | `-DENABLE_BUBBLEWRAP_SANDBOX=OFF`; the unit has no `User=` and the launcher execs as root; non-gesture navigation skips `host_permitted` (`cloud-signin-window.c:1393`). No register row accepts any of it. Fix: run the window unprivileged and filter non-gesture main-frame navigation, or record the trade-off. |
| F-E4b-02 media downloads without peer verification | Medium; GPT Critical | agree, narrowed | Medium | ES appends no credentials to media URLs; it takes them from the API's XML (`ScreenScraper.cpp:722-928`). Whether ScreenScraper echoes credentials there is not decidable from the source; the fork masks the download URL before logging it, which suggests it may. Needs an active man-in-the-middle. |
| F-E6-01, F-E6a-01, F-E5a-05 the masker | Medium (gpt); Fable B | agree, re-graded | Low | The unmatched-quote copy is real (`StringUtil.cpp:575-580,631,701`), but no logged producer was found, and a Wi-Fi name with an apostrophe is masked correctly (`shellQuote` balances it). Test gap: add the apostrophe case. |
| F-D6d-05 ten wrong PIN requests lock the phone page | Medium (claude) | confirmed | Medium | Any LAN host's ten bad paths give 403 for the rest of the serve (`cloud_oauth:3111-3146,2974-2981`), and the pages carry no icon link, so a browser's `/favicon.ico` may count as a strike against the player's own phone. Whether phones send it is one VM read. |
| F-D6c-18 the PIN and done pages are English only | Medium (claude) | confirmed | Medium | Only `REMOTE_PAGE` is translated (`cloud_oauth:111-155`); D-UI-051 asks for French with every fork string. |
| F-D4d-01 refresh counted done | Medium; Fable A Low | confirmed, re-graded | Low | No caller in the image: no unit, timer, script or ES call reaches `ctl refresh` (batch J; build 29's SYSTEM read). |
| F-D2b-02 DuckStation's RK3566 link | High | confirmed | High (upstream fit) | No `config/RK3566`; `cp -a ${PKG_DIR}/config/${DEVICE}/*` under `set -e` stops every RK3566 build (loud, not silent). The other three deletions against the merge base are deliberate. |
| F-D2b-01 the Dolphin refusal | High | confirmed, narrowed in reach | High (upstream fit) | Upstream's launcher links StateSaves, the regions and the shared dir before every launch, so the exposure is a raw card that is still a real file in the config folder; the refusal covers Wii launches too (`plan()` checks every GC card whatever the system). F-D2b-03 (a leftover stage after SIGKILL during the short copy) holds, Medium; F-D2b-06 does not reach a shipped mount, Low. |
| F-D9-01, F-D9a-03 a committed FEX journal that fails re-validation refuses for good | Critical narrowed to Low; GPT and Fable B: Medium | confirmed, re-graded | Medium | `recover()` re-validates a committed journal and raises (`Install Steam.sh:635-638`), on every run (`:737,746-748`); an interrupted `clean()` then a packaged FEX config change (an OS update) reaches it, as does power loss before the unsynced files land. No in-product reset. |
| F-D9-02 FEX preparation invalidates the Steam-root plan | Medium; GPT High; Fable B: depends on a fresh image | confirmed by reading; one VM read owed | Medium, **High if a fresh device lacks `/storage/.local/share`** | Batch J found no tmpfiles rule or first-boot script that creates `/storage/.local/share`. If a fresh device lacks it, every first Steam install fails once, after the FEX download. |
| F-D9a-01, F-D9a-04 FEX's 900 s clock, no progress | Medium | confirmed | Medium | No RootFS size or digest recorded; the fetcher's output is piped, capped at 64 KiB and deleted; the player sees one static line. The clock is new against upstream. |
| G-13 relaxing the Steam client pin | Medium (Fable A) | disagree, with the artifact | -- | The client archive is checked against the manifest's sha256 (`:2246-2250,2464-2465`) over https-only curl; relaxing the member-set check keeps that digest. The runtime and Proton downloads have no digest (F-D9b-10, Medium); busybox wget verifies certificates with `openssl` present. |
| F-D1-02 the bootloader install reports success | Medium; Fable A Low | agree, re-graded | Low | No automated path publishes a GENERIC_X64 image; `fork-publish-release` requires a recorded qualification. |
| F-D1-01 (gpt), F-D1-03 and F-D1-01 (claude) build identity | Medium | confirmed (gpt), narrowed (claude) | Medium / Low | Builds 29 and 672 were clean (`BUILD_DIRTY="no"`, `identity.json`). The publisher refuses `dirty != "no"`, but a failed `git status` reads clean, so the gpt row stands. The `.gitignore` pattern `seats/*.diff` misses `seats/full/*.diff`; only the local exclude covers it (Low; fix the pattern). |

### Batches H and L -- graded by read-only agents; decisive lines re-read by the orchestrator (12:35 UTC)

Spot-checked for L: `distributions/ROCKNIX/options:87` (`SFTP_SERVER="yes"`), `packages/network/avahi/package.mk:74-84` (the ssh and sftp-ssh service files are removed only when `SFTP_SERVER` is not yes; `u=root`, `path=/storage` added), and both trees' avahi unit (`ConditionPathExists=/storage/.cache/services/avahi.conf`, the same upstream and here). H's code lines are those batch D, the extension and the first pass already re-read in `cloud_content_restore` and `cloud_backup`.

| ID | Seat sev / refutation | Verdict | Our sev | Evidence |
|---|---|---|---|---|
| G-03 (Fable A), with F-D6-01 / F-D6a-01: reserved and non-system folders in MATCH | High (all) | confirmed, widened | High | The local enumerators skip only `savefiles|savestates|screenshots|backup` (`cloud_content_restore:39,1165`). The image creates `themes`, `bezels`, `music` and `bios`, and ES installs themes and bezels there. SELECT ALL ticks every row the scan lists, unsupported ones included, and `--set-systems` stores them. The backup's `--selected` drops them (`list_local_dirs`), so the cloud never gets `ROMs/themes`. MATCH reads the stored selection unfiltered and plans `themes|remove`; on YES it runs `rclone delete /storage/roms/themes` with only the save and metadata excludes. **No unusual cloud layout is needed:** SELECT ALL, then MATCH, removes the player's installed themes and bezels, outside `images/**`. A `bios` selection made on the BIOS-only page meets the same rule 3 gap (F-D6a-02) and can remove `/storage/roms/bios`. Fix: MATCH accepts only names the device's system list knows, and handles `bios` as its own tier. |
| F-D6-01 backup direction (Fable A) | -- | disagree, with the artifact | -- | `cloud_content_backup --selected` intersects with `list_local_dirs` (ES-declared systems plus `bios`), so `backup`, `savefiles` and themes never upload; the pre-restore copies cannot reach the cloud by any route. |
| F-D6-03 / F-D6a-04 match removes the six media folders | High | agree, narrowed | Medium | Nothing in the image writes `screenshots`, `fanart`, `boxart`, `wheel`, `mix` or `maps` (ES's scraper writes `images/`, `videos/`, `manuals/`, `magazines/`), and the remove branch applies `METADATA_EXCLUDES`, so images, videos and gamelist.xml are kept. Only an external scraper's layout is exposed. Low aside: `MEDIA_DIRS` lacks `magazines`. |
| G-04, F-D5-04, F-D7-04 the good copy's put-back | Medium / Low; Fable A: advisory when `.bak` is gone? | disagree on G-04 point 1; one grade for both copies | Low | With `.bak` absent or invalid the else branch exits (`clean_exit 1`) before `source`, in both scripts. The fail-open needs a valid `.bak` and a failing `cp`/`mv` (a full or read-only card). |
| F-D5-03, F-D7-02 the validator's arithmetic bypass | Medium; GPT Low; Fable B: Medium only if a restore can land the file | agree, re-graded | Low | A restore lands `cloud_sync.conf` only from an archive made under a custom `LOCATIONS` covering `/storage/.config`, or a hand-made one; neither default list carries it. Fix still: an allowlist of the documented keys plus integer checks where values reach arithmetic (G-04 point 3). |
| F-D7-07 a slashless one-component saves folder on a bucket remote | Medium; GPT and Fable B: High | confirmed, re-graded | **High** | The interface accepts it: `syncpath_problem` (`cloud_setup:403-520`) has no one-level refusal, though `rclone-cloud-sync.md:256` says it does (spec drift). The startup restore reports "Nothing to restore yet." and returns 0. The startup send runs anyway (`main.cpp:752-772`), and every exit backup forces copy with no `--update` on S3 and no conflict check. So a save made from stale local state replaces the cloud's differing copy, and `--backup-dir` goes to `<bucket>-replaced`, a separate bucket whose creation is unverified. **Saves at risk.** An upgraded upstream device (`/GAMES`) is not on this path. |
| F-D5-09 / F-E3-09 / F-E3b-13 the settings phase | Medium | confirmed | Medium | A refused `backuptool` stops the upload through `&&` (`GuiMenu.cpp:5298`) and the page reads COULDN'T FINISH - SOMETHING WENT WRONG: backuptool's reason is lost (F-E3-09, Medium, player text), not COMPLETED. F-D5-09's COMPLETED case (only rotated archives) stands as graded. |
| F-D7b-11 setters allow a nested saves and settings folder | Medium (claude) | confirmed (code) | Medium | `cloud_setup:654-678` checks strings only; no nesting comparison anywhere, though a comment cites one. |
| F-D2d-02 avahi publishes root SSH and SFTP | Medium (claude) | confirmed in the files; one VM read owed | Medium | `SFTP_SERVER="yes"` keeps `ssh.service` and `sftp-ssh.service` with `u=root`, `path=/storage`, even with `ssh.enabled=0`. The daemon runs only when `/storage/.cache/services/avahi.conf` exists, as upstream; whether a fresh fork device has it (D-NET-003, D-NET-006) is one read on a fresh guest. |
| F-E4b-02 / F-E5b-06 media downloads without peer verification | Medium; batch L: High if the URLs carry credentials | agree, conditional | Medium (High if confirmed) | D-NET-017 decided the waiver. The media URLs come verbatim from ScreenScraper's XML, and its documented API echoes the developer pair and the user's `ssid`/`sspassword` in them (the orchestrator's knowledge of the API, not verified offline; the fork masks this URL in its own log, `Scraper.cpp:532`). If so, an attacker on hostile Wi-Fi reads the player's ScreenScraper password during a scrape. A question for D-NET-017's owner: verify ScreenScraper's media hosts, or strip the credentials. |
| Batch L's other 32 rows | Medium | narrowed or disagreed | Low or -- | Root-only, host-only or unreachable from the shipped callers: F-D1-04, F-D3a-02, F-D3a-03, F-D4a-08, F-D4b-08, F-D4d-10, F-D5a-02, F-D5a-05, F-D5c-02, F-D5c-08, F-D6b-10, F-D6d-03, F-D7a-03, F-D7a-08, F-D8a-06, F-D8a-09, F-D8b-09, F-D9b-10, F-D9c-04, F-E1b-07, F-E4c-01, F-E5a-01, F-E5a-05, F-E5a-10, F-E6a-01, F-E6a-10, F-E7a-01 (Low). F-D8c-06 (decided, D-WORKFLOW-166), F-D8c-07 (`wifi.key` stripped from backups, upstream's model), F-E4a-11, F-E5a-08 (every `setrootpass` call quotes; the test comment is stale) do not hold. F-D1-10 and F-D3a-10 are one item (G-10, above). |

### The owed VM runs on build 29 (12:37 UTC; logs under /workspace/tmp/rocknix-session/vm-owed/)

| ID | Before | VM result | Our sev | Evidence |
|---|---|---|---|---|
| N-3 the CREATE IT offer | High by reading | **holds** | High | `timeout 90 /usr/bin/cloud_setup --seed-folders saves` exits 2 with "Choose which cloud folders to create." (the argument-count refusal); the control with three arguments and a malformed id refuses on the id instead. |
| F-D6a-03 the match count, and `--max-delete` | Medium by reading | **(a) holds; (b) does not** | Medium | The image's rclone 1.76.0 prints `Total objects: 1.234k (1234)`; the preview plans 999 for 999 files, **1 for 1,000 and 1 for 1,234**, so the dialog reads REMOVE 1 FILE(S). The 1,234 apply ended by itself (rc 7, 0 s, 1,233 files left): no hang at the cap. The player then reads YOUR CLOUD WOULDN'T TAKE THE FILES for a cap the script set. G-02's fix order stands: the rule-3 and selection fixes land with or before the count fix. |
| G-05 what the keyboard crash leaves | lead | **the lifecycle copes** | -- | Started through `cloud_oauth` with offline achievements on: ENTER killed the window (4,758 Return events, as F-D3-01). The operation reached RESTORED, terminal; the proxy was active and listening again; a second sign-in was admitted and its window opened. Leftover `rclone authorize` and `serve` processes until ES's close and cancel, then gone. |
| F-D7-06 S3/MinIO CREATE FOLDERS at the default path | High by reading | **does not hold (cases A and B); case C running** | -- (pending C) | With no `pixelelated` bucket, CREATE CLOUD FOLDERS ended rc 0 and wrote `.layout`; again with the bucket present, rc 0; WebDAV the same. `rclone cat` of the missing marker before CREATE returned **exit 3**, not exit 0 with nothing, so the premise taken from `rclone-cloud-sync.md:770-772` does not hold for the image's rclone against this MinIO (rule drift). Case C (a bucket present with no marker) runs next. |
| N-1 sign-in after a HARDCORE change | High by reading | attempt 1 a harness failure; attempt 2 running | -- | Attempt 1: the two control sign-ins were admitted; the guest helper ran under `set -u`, and the image's `get_setting` reads `${3}` unguarded (`001-functions:131`), so every read and write of the setting died and read empty. No shipped script combines `set -u` with `get_setting`. |

### The owed VM runs, continued (12:44 UTC)

| ID | Before | VM result | Our sev | Evidence |
|---|---|---|---|---|
| **N-1** sign-in after a HARDCORE change (and F-D3c-01, the toggle, by the same test) | High by reading | **holds** | High | Attempt 2, helper fixed: S1 and S2 admitted; after HARDCORE 0 -> 1 (ES's own row) S3 **refused**; set back to 0, S4 admitted; 0 -> 1 again, S5 refused. Launches L1-L4 all admitted in both orders, so launches are not wedged (G-01 disagreed, now on the VM too). |
| **N-5 (new, VM-observed): after a reboot, with HARDCORE on, a sign-in is refused** | -- | **observed; cause under diagnosis** | High (provisional) | N-1's S6: after the reboot `/run` was clean (no owner, no operation, no transition, recovery none), and the sign-in was still refused in 0.5 s with HARDCORE=1 and offline achievements never on. S7, admitted with HARDCORE=1, came after the toggle had run on and off. The code read so far (`submit()`, `coherent_skip`) does not explain it. A diagnosis run varying one thing at a time across reboots, with the lifecycle's records and the journal kept, is running. If it holds, a player with HARDCORE MODE on who has never used offline achievements cannot sign in to a cloud provider on the device. |
| F-D7-06 S3/MinIO CREATE FOLDERS at the default path | High by reading | **does not hold (all three cases)** | -- | Case C, a bucket present with no marker: `rclone cat` exit 3 with nothing; CREATE FOLDERS rc 0, the marker written. With cases A and B, every S3 shape succeeds. Disagree with the artifact; `rclone-cloud-sync.md:770-772` (MinIO's cat of a missing key exits 0 empty) is stale for the image's rclone 1.76.0 and goes on the rule-drift list. |
| F-D9-02 FEX preparation invalidates the Steam-root plan | Medium; High if a fresh device lacks the folder | **fresh-guest read: the folder is absent** | **High** | A fresh build-29 guest has `/storage/.local` and no `/storage/.local/share`, so the first Steam install's FEX preparation creates it and the link step refuses the changed plan, after the download. A re-run passes. The read is on GENERIC_X64; the storage setup is shared, and the FEX path runs on the ARM devices. |
| F-D2d-02 avahi publishes root SSH and SFTP | Medium | **holds** | Medium | A fresh guest has `/storage/.cache/services/avahi.conf` (made at first boot), avahi active, and `/etc/avahi/services/{ssh,sftp-ssh}.service` installed. The QA guest's SSH was on for the harness, so the SSH-off advertisement is read from the files, not watched on the wire. |

### Batch M (extension after G-14): pairs both seats filed at Medium or below -- graded by a read-only agent; decisive lines re-read by the orchestrator (12:46 UTC)

Matched by file and function in each finding's Where field, ranked by shared rare identifiers within a packet family, plus a cross-packet keyword pass, every candidate read in full on both sides. **66 pairs**, plus the wall-clock group (2 pairs, 6 single-seat rows). Excluded: pairs where one seat filed High or Critical (already graded), pairs both seats filed Low, and same-place-different-defect pairs (listed in the agent's report). Spot-checked: `cloud_sync_helper:567-578` (the copy-default marker is touched only when the helper rewrites `sync`), `cloud_sync_cleanup_duplicates.sh:3` (keeps the first occurrence, where `source` uses the last), `GuiMenu.cpp:4733-4746` (CONTINUE exists whatever is ticked).

**Kept at Medium (26 pairs + 3 wall-clock rows); none rises above Medium:**

| Pair | Finding | Fix |
|---|---|---|
| gpt F-D1-04 + claude F-D1-02 | `BUILDER_VERSION` records the mirror digest even when `DOCKER_IMAGE` is overridden: wrong provenance | derive it from the image that runs |
| gpt F-D1-10 + claude F-D1-10 | (G-10, above) | |
| gpt F-D2-03 + claude F-D2a-01 | mangohud fetches imgui with `curl` at configure time, no hash, past the no-download guard | a cached imgui source with `PKG_SHA256` |
| gpt F-D3-08 + claude F-D3b-04 | proxy patch 022 extracts a ZIP entry to RAM-backed `/tmp` with no size bound (a recorded trade, #629) | a size cap or a `/storage` scratch dir |
| gpt F-D4-05 + claude F-D4a-07 | patch 033's `revoke_close` does not retry a `show()` timeout and raises when the helper already exited | retry; treat an exited helper as stopped |
| gpt F-D5-12 + claude F-D5a-15 | the duplicate cleanup keeps the first assignment, `source` used the last; an appended override is silently lost on an automatic run | keep the last occurrence |
| gpt F-D5-13 + claude F-D5b-08 | a conf with `SAVES_REMOTE="/"` can neither load nor be rewritten by the profile store; the folder page is stuck | validate only new paths |
| gpt F-D5-14 + claude F-D5a-12 | no default route means "no network", so a LAN-only NAS remote is never tried | probe the remote's own route |
| gpt F-D6-11 + claude F-D6a-19 | the content transfer tees the whole `--progress` stream to tmpfs: tens of MB over a long transfer | a rolling trace |
| gpt F-D6-14 + claude F-D6a-08 | the scan reports cloud BIOS files the restore never brings (save and conflict excludes) | filter the BIOS lines alike |
| gpt F-D7-16 + claude F-D7b-04 | a fresh install has no copy-default marker, so the owner's first deliberate `sync` is reverted once (the log line promises the opposite) | set the marker when the conf already says copy |
| gpt F-D8-15 + claude F-D8c-04 | (G-12, re-graded High above) | |
| gpt F-D9-03 + claude F-D9b-04 | a lone `state.tmp` makes the runtime recovery's `rmdir` fail on every later run | mirror the FEX branch |
| gpt F-D9-06 + claude F-D9c-02 | `build_distro` prunes `target/` before `scripts/image` checks identity reuse: the guard cannot fire | check before pruning |
| gpt F-E1-03 + claude F-E1b-01 | a tier change keeps the last system's label, so a settings failure is blamed on a system | clear `mUnitLabel` on Tier |
| gpt F-E2-08 + claude F-E2b-04 | the folder rescan compares only the start folder's mtime; a ROM added in a subfolder is missed | a recursive fingerprint |
| gpt F-E2-09 + claude F-E2b-06 | the hash library fetch freezes the interface for up to about 40 s at the link's return (#300) | fetch on a worker |
| gpt F-E2-13 + claude F-E2b-07 | a network saved under another profile name ("Home 1") fails to join by SSID | return the profile's name |
| gpt F-E3-06 + claude F-E3b-05 / F-E3c-06 | two unbounded Python reads on every return to the cloud page (1-2 s on an A53) | a worker and a cache |
| gpt F-E3-09 + claude F-E3b-13 | (backuptool's reason lost, above) | |
| gpt F-E3-10 + claude F-E3b-09 | CONTINUE with nothing ticked stores an empty selection and the backup reads COMPLETED; the remembered selection is wiped | build CONTINUE only when something is ticked |
| gpt F-E3-13 + claude F-E3a-03 | maintenance failures show the raw `>>> why` or a tool's last line, unlocalized | localize, fall back to the fail text |
| gpt F-E5-05 + claude F-E5a-03 | the "every protocol shape" test table is a hand copy and cannot fail on a new emitter | generate it from the scripts |
| gpt F-E7-04 + claude F-E7a-03 | the gated-row test's `exists` double ignores the cache flag, so the documented trap cannot fail it | model the cache |
| gpt F-E7-05 + claude F-E7a-02 | the capture-gate test never asserts the deferred launch happens | assert it |
| gpt F-E7-06 + claude F-E7a-04 | the lifetime test copies the `std::function` before calling it, hiding the "captures die with the page" crash | call in place under ASan |
| gpt F-D4-10 + claude F-D4c-17 (wall clock) | the top-up's 900 s budget runs on `date +%s`; a forward step at the link's return zeroes it | `/proc/uptime` |
| claude F-D5a-14 (wall clock) | `cloud_backup`'s deadline and stall guard on `date +%s`: a forward step kills a healthy transfer, a backward step lets an exit sync overrun | `/proc/uptime` |
| claude F-D7a-04 (wall clock) | the same in `cloud_restore`, at the startup sync, right as NTP comes up | `/proc/uptime` |

**Re-graded to Low (40 pairs, 5 wall-clock rows):** build-host, test-harness, VM-only, broken-image or hostile-input triggers. The agent's table, kept in the session notes, gives each one's line and fix. Notable: `wait_lock` writes the parent's pid from a subshell (no caller takes it so); the writers' traps replace the caller's (fancontrol only); the French for RESET BATTERY FUEL GAUGE is missing (RK817 devices, D-UI-051); the root password shown in clear on two pages (upstream's own page does the same).

### Seat-and-number index of every Critical and High item (Phase 4.5 and 4.6)

One line per item a seat filed at Critical or High, with its final grade; the evidence is in the tables above. A Phase 4.6 grade overrides the Phase 4.5 one where both exist.

- **F-D1-01** (gpt, dist-01): filed High; confirmed, re-graded; final Medium
- **F-D1-02** (gpt, dist-01): filed High; agree, re-graded; final Low
- **F-D2-01** (gpt, dist-02): filed Critical; agree, narrowed; final Low
- **F-D2-02** (gpt, dist-02): filed High; confirmed, pre-existing upstream; final Low
- **F-D3-01** (gpt, dist-03): filed Critical; confirmed (VM); final Critical
- **F-D3-02** (gpt, dist-03): filed High; confirmed on the final tree; final Medium
- **F-D4-01** (gpt, dist-04): filed High; agree, narrowed; final Low
- **F-D4-02** (gpt, dist-04): filed High; confirmed, re-graded; final Medium
- **F-D4-03** (gpt, dist-04): filed High; confirmed shape, re-graded; final Low
- **F-D4-04** (gpt, dist-04): filed High; confirmed shape, re-graded; final Low
- **F-D5-01** (gpt, dist-05): filed Critical; confirmed shape, re-graded; final Low
- **F-D5-02** (gpt, dist-05): filed Critical; agree, narrowed; final Low
- **F-D5-03** (gpt, dist-05): filed High; agree, re-graded; final Low
- **F-D5-04** (gpt, dist-05): filed High; disagree on G-04 point 1; one grade for both copies; final Low
- **F-D5-05** (gpt, dist-05): filed High; agree, narrowed; final Low
- **F-D5-06** (gpt, dist-05): filed High; agree, narrowed; final Low
- **F-D5-07** (gpt, dist-05): filed High; confirmed, re-graded; final Medium
- **F-D5-08** (gpt, dist-05): filed High; agree, narrowed; final Low
- **F-D5-09** (gpt, dist-05): filed High; confirmed; final Medium
- **F-D5-10** (gpt, dist-05): filed High; confirmed, re-graded; final Medium
- **F-D6-01** (gpt, dist-06): filed Critical; disagree, with the artifact; final --
- **F-D6-02** (gpt, dist-06): filed Critical; confirmed, re-graded; final Medium
- **F-D6-03** (gpt, dist-06): filed Critical; agree, narrowed; final Medium
- **F-D6-04** (gpt, dist-06): filed High; agree, narrowed; final Low
- **F-D6-05** (gpt, dist-06): filed High; confirmed, re-graded; final High
- **F-D6-06** (gpt, dist-06): filed High; confirmed, re-graded; final Medium
- **F-D6-07** (gpt, dist-06): filed High; agree, narrowed; final Low
- **F-D6-08** (gpt, dist-06): filed High; confirmed, re-graded; final High
- **F-D6-09** (gpt, dist-06): filed High; confirmed, re-graded; final Medium
- **F-D7-01** (gpt, dist-07): filed Critical; agree, narrowed; final Low
- **F-D7-02** (gpt, dist-07): filed High; agree, re-graded; final Low
- **F-D7-03** (gpt, dist-07): filed High; confirmed, narrowed; final Medium
- **F-D7-04** (gpt, dist-07): filed High; disagree on G-04 point 1; one grade for both copies; final Low
- **F-D7-05** (gpt, dist-07): filed High; agree, narrowed; final Low
- **F-D7-06** (gpt, dist-07): filed High; does not hold (all three cases); final refuted (VM)
- **F-D7-07** (gpt, dist-07): filed High; confirmed, re-graded; final High
- **F-D7-08** (gpt, dist-07): filed High; agree, narrowed; final Low
- **F-D7-09** (gpt, dist-07): filed High; agree, narrowed; final Low
- **F-D7-10** (gpt, dist-07): filed High; confirmed, re-graded; final Low
- **F-D7-11** (gpt, dist-07): filed High; confirmed, re-graded; final Low
- **F-D7-12** (gpt, dist-07): filed High; agree, narrowed; final Low
- **F-D7-13** (gpt, dist-07): filed High; agree, narrowed; final Low
- **F-D8-01** (gpt, dist-08): filed Critical; agree, narrowed; final Low
- **F-D8-02** (gpt, dist-08): filed Critical; agree, narrowed; final Low
- **F-D8-03** (gpt, dist-08): filed Critical; confirmed, re-graded; final Medium
- **F-D8-04** (gpt, dist-08): filed Critical; confirmed, re-graded; final Medium
- **F-D8-05** (gpt, dist-08): filed Critical; agree, narrowed; final Low
- **F-D8-06** (gpt, dist-08): filed Critical; confirmed, re-graded; final High
- **F-D8-07** (gpt, dist-08): filed High; agree, narrowed; final Low
- **F-D8-08** (gpt, dist-08): filed High; confirmed; final Medium
- **F-D8-09** (gpt, dist-08): filed High; confirmed, re-graded; final Low
- **F-D8-10** (gpt, dist-08): filed High; confirmed, re-graded; final Medium
- **F-D8-11** (gpt, dist-08): filed High; agree, narrowed; final Low
- **F-D8-12** (gpt, dist-08): filed High; agree, narrowed; final Low
- **F-D8-13** (gpt, dist-08): filed High; agree, narrowed; final Low
- **F-D9-01** (gpt, dist-09): filed Critical; confirmed, re-graded; final Medium
- **F-D9-02** (gpt, dist-09): filed High; fresh-guest read: the folder is absent; final High
- **F-E1-01** (gpt, es-01): filed High; agree, narrowed; final Low
- **F-E2-01** (gpt, es-02): filed High; agree, narrowed; final Low
- **F-E2-02** (gpt, es-02): filed High; disagree; final Low
- **F-E4-01** (gpt, es-04): filed High; confirmed, re-graded; final Medium
- **F-E4-02** (gpt, es-04): filed High; confirmed, re-graded; final High
- **F-E5-01** (gpt, es-05): filed High; agree, narrowed; final Low
- **F-E6-01** (gpt, es-06): filed High; agree, re-graded; final Low
- **F-E7-01** (gpt, es-07): filed High; agree, narrowed; final Low
- **F-E7-02** (gpt, es-07): filed High; agree, narrowed; final Low
- **F-D2b-01** (claude, dist-02-b): filed High; confirmed, narrowed in reach; final High
- **F-D2b-02** (claude, dist-02-b): filed High; confirmed; final High
- **F-D2c-01** (claude, dist-02-c): filed High; disagree (crash), test gap only; final Low
- **F-D3a-01** (claude, dist-03-a): filed Critical; confirmed (VM; = F-D3-01); final Critical
- **F-D3c-01** (claude, dist-03-c): filed High; holds; final High
- **F-D3c-02** (claude, dist-03-c): filed High; agree, narrowed; final Low
- **F-D3d-01** (claude, dist-03-d): filed High; disagree (the cited path is fixed by patch 029); narrow remainder; final Low
- **F-D4d-01** (claude, dist-04-d): filed High; confirmed, re-graded; final Low
- **F-D5a-01** (claude, dist-05-a): filed High; agree, narrowed (= F-D5-08); final Low
- **F-D5b-01** (claude, dist-05-b): filed High; agree, narrowed; final Medium
- **F-D6a-01** (claude, dist-06-a): filed High; confirmed, widened; final High
- **F-D6a-02** (claude, dist-06-a): filed High; confirmed, re-graded; final High
- **F-D6a-03** (claude, dist-06-a): filed High; (a) holds; (b) does not; final Medium
- **F-D6c-01** (claude, dist-06-c): filed High; confirmed (= F-D6-05 + F-D6-08); final High
- **F-D6c-02** (claude, dist-06-c): filed High; confirmed, re-graded; final High
- **F-D6d-01** (claude, dist-06-d): filed High; confirmed, re-graded; final High
- **F-D7a-01** (claude, dist-07-a): filed High; agree, narrowed (= F-D5-08); final Low
- **F-D7a-02** (claude, dist-07-a): filed High; confirmed, re-graded; final High
- **F-D7b-01** (claude, dist-07-b): filed High; agree, narrowed; final Low
- **F-D7c-01** (claude, dist-07-c): filed High; confirmed, narrowed; final Medium
- **F-D8a-01** (claude, dist-08-a): filed High; confirmed (= F-D8-04); final Medium
- **F-D8a-02** (claude, dist-08-a): filed High; agree, narrowed; final Medium
- **F-D8b-01** (claude, dist-08-b): filed High; confirmed; final Medium
- **F-D8c-01** (claude, dist-08-c): filed High; agree, narrowed (= F-D8-07); final Low
- **F-D8c-02** (claude, dist-08-c): filed High; agree, narrowed; final Medium
- **F-D8c-03** (claude, dist-08-c): filed High; agree, narrowed; final Medium
- **F-D9a-01** (claude, dist-09-a): filed High; confirmed; final Medium
- **F-D9b-01** (claude, dist-09-b): filed High; confirmed, re-graded; final Medium
- **F-D9b-02** (claude, dist-09-b): filed High; confirmed; final High
- **F-D9c-01** (claude, dist-09-c): filed High; disagree; final --
- **F-E1c-01** (claude, es-01-c): filed High; confirmed, re-graded; final High
- **F-E1c-02** (claude, es-01-c): filed High; agree, narrowed; final Medium
- **F-E2b-01** (claude, es-02-b): filed High; confirmed, re-graded; final High
- **F-E2b-02** (claude, es-02-b): filed High; agree, narrowed (= F-E2-01); final Low
- **F-E4b-01** (claude, es-04-b): filed High; disagree as a product defect; final Low
- **F-E4b-02** (claude, es-04-b): filed High; agree, conditional; final Medium
- **F-E5b-01** (claude, es-05-b): filed High; disagree as a product defect; final Low

### N-5 settled as a watch item (12:58 UTC)

| ID | Before | VM result | Class | Evidence |
|---|---|---|---|---|
| N-5 a sign-in refused after a reboot with HARDCORE on | High (provisional) | **not reproduced** | keep an eye on (bugs-are-agent-first.md) | The diagnosis run (`vm-owed/n-5-signin-hardcore-at-boot/`) admitted all six sign-ins: HARDCORE on at boot as the boot's first operation (D2, D4, D6), off (D3), and after a toggle (D5; its disable ended busy, so offline stayed on). The exact replay of the N-1 run with the lifecycle's records around each refusal (`vm-owed/n-1b-replay-with-records/`) reproduced S3 and S5 refused, S4 admitted, launches admitted, and **S6 admitted**, at the same time after boot (about 20 s). One refusal in eight post-reboot sign-ins, nothing on record to explain it. What would make it a bug: the lifecycle's records and journal at a refusal, which the harness now captures (`flags()` in both scripts). |

