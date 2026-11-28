# #1516: a started audit folder no longer counts as a done audit

Can this be done on the VM? Not a VM question. `tools/ceremony-check` runs against the tree on the build host. These runs were made in the primary checkout on 2026-11-28 from 18:02 to 18:04 UTC.

| Run | Tool | `docs/audits/2026-11-28-constructed/` | Audit item | Exit |
| --- | --- | --- | --- | --- |
| `A-baseline.out` | unchanged | absent | `DUE audit OVERDUE: 65 closed, 26 days since 2026-11-02` | 1 |
| `B-constructed-old.out` | unchanged (control) | present, empty | `ok audit last 2026-11-28T00:00:00+00:00; 9 of 12 closed issues, 0 of 14 days` | 0 |
| `C-constructed-fixed.out` | fixed | present, empty | `DUE audit OVERDUE: 65 closed, 26 days since 2026-11-02` | 1 |
| `D-fixed-no-folder.out` | fixed | absent | the same as A | 1 |

- **The control** shows the hole: one empty folder with a hyphen-dated name turned the overdue audit green, and the whole check's exit from 1 to 0.
- **The fix** removes the folder-name branch. A `docs/audits` folder is made when an audit begins, so only an `audit-completion.json` that passes `tools/lint-audit-artifacts --phase resolution` marks a done audit, or an `Audit:` issue. The function already read that file. `ceremonies.md`'s marker column and the tool's header now say the same.
- **No past verdict changes.** None of the 22 folders in `docs/audits/` has a hyphen-dated name (`ls -d docs/audits/*/`).
- **The constructed folder was removed** after run C, and `D` confirms the tree is back to `A`.
- **`tools/ceremony-check --gate` exits 0**, because the audit item is CI-tier and not part of the push gate.
