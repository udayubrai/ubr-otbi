---
name: review-fusion-sql
description: Audit Oracle Fusion SQL files against this project's standards - (+) joins, security context, ORA-01417 risk, date/NULL handling, performance - and propose fixes.
---

# /review-fusion-sql <path>

For every `.sql` file under the given path, check and report as a table
(file · line · rule · severity · fix):

| # | Rule | Severity |
|---|---|---|
| 1 | ANSI `JOIN` keyword present | High |
| 2 | Missing `ORG_ID` / `BU_ID` / `LEDGER_ID` / `SET_ID` filter on a multi-org table | High |
| 3 | Analytic function in same block as `(+)` join | High |
| 4 | `(+)` on only some columns of a composite outer join (silently becomes inner) | High |
| 5 | Translated `_TL` join without `LANGUAGE = USERENV('LANG')` | Medium |
| 6 | Implicit date/number conversion, missing `TO_DATE` mask | Medium |
| 7 | Function on indexed column in WHERE (`TRUNC(creation_date) = ...`) | Medium |
| 8 | `COALESCE` in an outer-join query | Low |
| 9 | Scalar subquery that can return >1 row (ORA-01427 risk) | Medium |
| 10 | Missing header block or SQL Walkthrough | Low |
| 11 | Table/column not known in Fusion 26A | High — mark `VERIFY` |

Then offer to apply the fixes. Never change business logic without saying so.
