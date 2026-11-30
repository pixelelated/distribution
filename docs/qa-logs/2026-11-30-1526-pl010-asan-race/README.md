# #1526 PL-010: the hasher's and the scraper's instance lifetimes, raced under AddressSanitizer and ThreadSanitizer

**Can this be done on the VM?** It needs no guest. The race is in EmulationStation's own threads, and a host test compiles the shipped files with stand-ins and runs them under the sanitizers. Nothing ran on a handheld or in a person's cloud.

**The fix** was already on the ES fix branch:
- `4f37b275e`: one owner for the running instance, installed before the threads start and cleared after them.
- `48cbcab42`: nothing writes to the object after the thread that may delete it has started.

**The test.** An agent wrote it on ES `m7/pl010-asan-race`, cut from `681ee2ad4`; its commit is `5a3c434a5`, `tests/hasher-scraper-lifetime.py`.
- It compiles the shipped `ThreadedHasher.cpp`, `scrapers/ThreadedScraper.cpp` and `CheevosIndex.cpp` whole, with their real headers, and with stand-ins for the window, settings, the game and system data, and the fetches. It uses host g++ and no build root, and takes about 40 s.
- Each race runs in its own process under ASan, then TSan:
  - **(a)** a one-game lookup pass that ends at once, racing `ThreadedHasher::start()`;
  - **(b)** a CANCEL (`ThreadedScraper::stop()`) against a scrape that is finishing;
  - **(c)** the instance contract: every worker sees its own run, the destructor sees the instance already cleared, and the instance never names freed memory.
- Each race runs at three timings:
  - **plain;**
  - **jitter:** seeded sleeps and yields at every stand-in;
  - **forced:** (a) if the run's threads already exist when `start()` stamps the settings, holds `start()` until that run has ended and its threads have exited; (b) pins the canceller so `stop()` blocks on the progress lock as the run ends. The lock is read from `/proc/self/task/<tid>/syscall`.
- A case also fails when its race did not run as designed.

**The second defect the test found.** On the fixed code, ThreadSanitizer found two data races on a live run, a stop flag each:
- `ThreadedHasher::mExit`, written under the instance lock and read under `mLoaderLock`;
- `ThreadedScraper::mExitCode`, read by `run()` under no lock.

`d708f2097` makes both atomic (two headers, `std::atomic<bool>` and `std::atomic<int>`). `mPaused` has the same shape, but nothing writes it.

| Code | ASan | TSan | Log |
| --- | --- | --- | --- |
| The round, `3582ac97ce` | heap-use-after-free at `ThreadedHasher.cpp:373` (`mTotal` read after `run()`'s `delete this`) and `ThreadedScraper.cpp:337` (`mExitCode` written after it) | data races, and the constructor's use-after-free | `final-3582ac97ce.log`: FAIL, 11 cases. OS coordination's rerun, `coord-rerun-3582ac97ce.log`: FAIL, 12 cases. |
| The fix branch, `681ee2ad4` | PASS, all 6 | FAIL, 3: the stop-flag races | `final-681ee2ad4.log` |
| With `d708f2097` | PASS | PASS | `final-d708f2097.log`: 12 of 12. Five more runs: `stability-runs.txt`. `stress-x3.log`: three times the iterations. OS coordination's rerun at 02:15 UTC: PASS. |

The round's count differs between the two runs (11 and 12 cases). The plain scraper case hits naturally in some runs and not others, and the forced schedule is the one that always reproduces (b).

**Owed:**
- `tools/es-syntax-check` on the real toolchain once build 30 has compiled EmulationStation. Before that, it exits 2 (no ES build directory), which is not a pass.
- `d708f2097` adds no `#include <atomic>`. Host g++ compiled it, presumably through another header; the real check settles it.
- Then the merge into `m7/audit-fixes-es-20261129`, and the route after it.

**What the test does not prove.** The shipped workers are never joined: their `std::thread`s are leaked, as upstream does. So "cleared only after every thread has joined" is checked by the thread count in `/proc/self/status`, not by a join. Leak checking is off.

**Harness defects the agent fixed in its own test before the final runs**, each of which made a case flake once:
- "every thread has exited" was counted from a `/proc/self/task` listing, which the kernel cuts short when a thread exits mid-read;
- a posted task could run while its poster was still exiting.

Both now fail closed.
