# #1463 criterion 3: the guard

Can this be done on the VM? Not a VM question. `tools/register-check` reads registers on the host. These runs were made on 2026-11-28 from 18:45:43 to 18:45:59 UTC (the output files' modification times).

## Slash shorthands (`A`, `B`)

A temporary file in `tools/` cited a real ID and a nonexistent one in one shorthand: `D-WORKFLOW-200/` plus `99999`, written at run time.
- **The unchanged tool** (`HEAD:tools/register-check`, `A-slash-old.out`): passed, because it reads only the first ID.
- **The new tool** (`B-slash-new.out`): `MISSING D-WORKFLOW-99999 … (in D-WORKFLOW-200/99999)`, exit 1.

Both files were removed after the runs. The live tree's 124 shorthands all resolve, and the default run still passes: 760 IDs.

## Comparing another register (`C` to `H`)

`--against <ref>:<path> | <file>` looks up each decided row of the other register here by content: the text after the ID, with decision numbers made placeholders, as `docs/qa-logs/2026-11-27-1463-offnext-rows/offnext-check.py` did. `--register` sets the base.

| Run | Base | Other | Result |
| --- | --- | --- | --- |
| C | `next` before the integration (`38cbebf9a5^`) | the candidate line (`build/m7-h700-0a3e979e-20261125`) | **21 ABSENT**, exit 1 |
| D | `next` now | the candidate line | every row is here, **7 MOVED** (the clerical rekeys found under their new numbers), exit 0 |
| E | `next` now | the round (`build/m7-rc-round-20261125`) | 755 against 755, every row here, exit 0 |
| F | `next` now | a copy with one row's text changed | `DIFFERS D-QA-001`, exit 1 |
| G | `next` now | a ref that does not exist | `cannot read`, exit 2 |
| H | `next` now | an empty file | `has no decided rows -- nothing was compared`, exit 2 |

C and D are the criterion's evidence: the guard fails on the state before the integration, and passes after it. A rekeyed row is reported as moved, not missing. A register that cannot be read, or holds no rows, refuses rather than passing.
