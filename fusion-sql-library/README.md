# Fusion SQL Library

> Client confidential. Keep this repository private.

3,189 Oracle Fusion SQL queries collected from 2024–2026 project work, re-organised from a flat
folder of `new 101.sql` files into a **process map** you can browse, search and reuse.

## The idea: shelve SQL the way finance works, not the way it was saved

```
library/
├── 01_record-to-report/      general-ledger · subledger-accounting · cash-management · fixed-assets · tax      (282)
├── 02_order-to-cash/         receivables · order-management · customers                                        (1,180)
├── 03_procure-to-pay/        purchasing · payables · suppliers                                                 (538)
├── 04_plan-make-move/        inventory-costing · items · planning                                              (553)
├── 05_projects/              projects                                                                           (134)
├── 06_people/                hcm                                                                                (57)
└── 07_custom-and-unclassified/  fragments-and-notes · bursting-and-delivery · otbi-logical-sql                 (445)
```

Inside every area:

| What you see | Meaning |
|---|---|
| `F151_payments-aging/` | A **family**: 2+ queries that use exactly the same set of 3+ tables, so they're variants of one report |
| `F151_…/00_master__2026-new-702.sql` | **The one to reuse**: newest, most complete member |
| `F151_…/v01__…sql`, `v02__…` | Older or alternative variants, kept for reference |
| `receipts-unapplied__new-544.sql` | A single query, named by what it does + where it came from |

Every file starts with a header: title, area, tables, bind parameters, original file name and date,
family and tags. The SQL below the header is the original, except for redactions (see below).

## Numbers
| | |
|---|---|
| Source files read | 3,524 |
| Copied into the library | **3,189** |
| Families | **445** (1,603 queries) |
| Left out: exact duplicates | 297 |
| Left out: older editor saves of a file that also exists | 2 |
| Skipped: not SQL | 36 |
| Biggest families | `F151` AR payments/aging (23) · `F059` sales orders (19) · `F265` requisitions (15) · `F001` bank statements (14) |

Every source file, and where it went (or why it was left out), is in [`manifest/SOURCE_MAP.csv`](manifest/SOURCE_MAP.csv).
Families with their master are in [`manifest/FAMILIES.csv`](manifest/FAMILIES.csv).

## Find something
| Need | Where |
|---|---|
| Browse by process | [`library/README.md`](library/README.md), then each process README |
| "Which queries use `AR_RECEIVABLE_APPLICATIONS_ALL`?" | [`catalog/TABLE_INDEX.md`](catalog/TABLE_INDEX.md) |
| Everything with tables, binds and issues | [`catalog/CATALOG.md`](catalog/CATALOG.md), [`catalog/catalog.json`](catalog/catalog.json) |
| "Where did my old `new 431.sql` go?" | search `manifest/SOURCE_MAP.csv` |
| With Claude Code (open this folder) | `/find-sql unapplied receipts by customer`, `/review-fusion-sql library/01_record-to-report`, `/new-bip-report …` |

## Redactions applied to the copies
The original files were not changed. In the copies:
- e-mail addresses → `user@example.com`; e-mail domains → `@example.com`; `@First.Last` mentions → `@person`
- Fusion pod host names → `your-pod.fa.your-dc.oraclecloud.com`
- passwords and passcodes → `<REDACTED>`
- literal customer or bank account numbers in filters → `<ACCOUNT_NUMBER>`

Client names in comments, business-unit names and custom lookup codes are **not** redacted.
That's another reason the repository must stay private.

## Rebuild or add more SQL
```powershell
# Re-organise from the source folder (wipes and rebuilds library/ and manifest/)
.\tools\Organize-SqlLibrary.ps1 -SourceDir "C:\path\to\All SQL queries" -Clean

# Rebuild the catalog after any change
.\tools\Build-SqlCatalog.ps1 -Root . -SqlDir .\library -OutDir .\catalog
```
On Windows, clone to a short path (for example `C:\src\ubr-otbi`). The deepest file is about 150 characters inside the repo.

## Known limits
- Areas and names are worked out from table names and keywords. A few queries will be on the wrong shelf; move them freely.
- Families group queries by the same set of tables, not identical logic. Check `00_master` before assuming the variants are redundant.
- 99 queries use ANSI `LEFT JOIN`. They work, but they break the house `(+)` standard in [CLAUDE.md](CLAUDE.md); fix them when you touch them.
- Status of every query is `LEGACY` until someone validates it in a pod and changes it to `PROD`.
