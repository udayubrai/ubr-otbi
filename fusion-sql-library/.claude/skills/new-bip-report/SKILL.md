---
name: new-bip-report
description: Turn a one-line Oracle Fusion reporting requirement into a complete BIP package - tested-style SQL, data model spec, layout spec and design doc - following this project's CLAUDE.md standards.
---

# /new-bip-report

Input: a business requirement in plain English (e.g. "Open POs not received after need-by date, by buyer").

## Steps
1. **Clarify silently** — module, grain (one row = ?), audience, delivery (online / scheduled / bursted), and the security context column.
   If grain or security context is genuinely ambiguous, ask ONE question, then proceed.
2. **Table chain** — list the Fusion 26A tables and join path. Mark each join INNER or OUTER `(+)`.
3. **SQL** → `sql/<module>/XX_<MOD>_<NAME>.sql`
   - Header block from CLAUDE.md, analytics in `WITH` CTEs, optional params, `(+)` only.
   - Add at least one *insight column* (rank, % of total, trend vs prior period, risk flag) — never just a raw dump.
   - End with a `SQL Walkthrough` comment.
4. **Data model spec** → `datamodels/XX_<MOD>_<NAME>_DM.md`
   - Parameters (name, type, default, LOV SQL), data sets, group hierarchy, bursting SQL if scheduled.
5. **Layout spec** → `templates/XX_<MOD>_<NAME>_RTF_SPEC.md`
   - Sections, field tags (`<?FIELD?>`), grouping (`<?for-each-group:...?>`), conditional formatting, totals.
6. **Design doc** → `docs/XX_<MOD>_<NAME>_TDD.md` — purpose, params, logic, test cases (at least 5), reconciliation approach.
7. **AI hook** — one paragraph: which agent in `agents/` could consume this output and what decision it would drive.
8. Summarize what was created and what must be validated in DEV.
