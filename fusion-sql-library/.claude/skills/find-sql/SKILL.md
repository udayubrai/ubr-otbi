---
name: find-sql
description: Find and reuse existing Fusion SQL from this library before writing new SQL. Searches catalog/catalog.json by need, tables, binds and tags, ranks the best matches, and adapts the closest one.
---

# /find-sql <what you need>

1. If `catalog/catalog.json` is missing or older than the newest file in `library/` or `sql/`, run
   `powershell -File tools/Build-SqlCatalog.ps1 -Root . -SqlDir .\library -OutDir .\catalog` first.
   In `library/`, prefer a family's `00_master__*` file over its `v##__*` variants.
2. Translate the need into the Fusion tables it must touch (e.g. "unapplied receipts" →
   `AR_CASH_RECEIPTS_ALL`, `AR_RECEIVABLE_APPLICATIONS_ALL`).
3. Search `catalog.json` by tables, name, tags and folder. Prefer STATUS = PROD, then DEV.
   Skip RETIRED and anything under `_archive`.
4. Show the top 3 candidates as a table: file · why it matches · what is missing · issues.
5. Open the best one, then either:
   - **reuse as-is** (say which binds to supply), or
   - **adapt** into a new file under the right module folder, keeping the original untouched
     and noting `-- DERIVED-FROM: <original file>` in the header.
6. If nothing fits, say so and fall back to `/new-bip-report`.
Never copy a query that the catalog flags with "ANSI outer join" without fixing it.
