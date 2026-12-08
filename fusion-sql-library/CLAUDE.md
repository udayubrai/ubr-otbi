# Oracle Fusion Reporting Factory — Claude Instructions

This project holds Oracle Fusion Cloud (26A) BIP data models, SQL, RTF/eText layouts,
OTBI analysis designs, dashboards, and AI agents that run on top of them.
Claude: read this file fully before writing any SQL, data model, layout or agent.

## 1. SQL standards (non-negotiable)
- Outer joins ONLY with Oracle `(+)`. Never `LEFT/RIGHT/FULL OUTER JOIN`.
- Every table has a short alias. No `SELECT *` in final queries.
- Analytics (`OVER (PARTITION BY ...)`) live in a `WITH` CTE, never in the same block as `(+)` joins (ORA-01417).
- Dates: `TRUNC()` on comparisons, `TO_DATE('2026-01-31','YYYY-MM-DD')` with explicit masks.
- NULLs: `NVL()` / `CASE`. No `COALESCE` in outer-join queries.
- Optional params: `AND (:P_X IS NULL OR col = :P_X)`.
- Multi-select params: `AND (col IN (:P_LIST) OR 'All' IN (:P_LIST || 'All'))`.
- Translated tables: `tl.language (+) = USERENV('LANG')`.
- Always filter by security context: `ORG_ID` / `BU_ID` / `LEDGER_ID` / `SET_ID`.
- Never invent tables/columns. If unsure, write `-- VERIFY:` and ask.
- Fusion supplier master = `POZ_SUPPLIERS` + `HZ_PARTIES` (name), sites = `POZ_SUPPLIER_SITES_ALL_M`.

## 2. File header (every .sql)
```
-- =============================================
-- REPORT  : <name>
-- MODULE  : <SCM / Procurement / Financials / HCM>
-- TABLES  : <list>
-- PARAMS  : <bind variables>
-- VERSION : Oracle Fusion 26A
-- AI-USE  : <how an agent consumes this output, or "none">
-- =============================================
```
After any new SQL, add a short "SQL Walkthrough" comment block at the end.

## 3. Naming
| Object | Pattern | Example |
|---|---|---|
| Data model | `XX_<MOD>_<NAME>_DM` | `XX_AP_SUPPLIER_RISK_DM` |
| Report | `XX_<MOD>_<NAME>_RPT` | `XX_AP_SUPPLIER_RISK_RPT` |
| Parameter | `P_<NAME>` | `P_BU_NAME`, `P_AS_OF_DATE` |
| OTBI analysis | `XX <Module> - <Purpose>` | `XX AP - Aging Heatmap` |
| Catalog folder | `/Shared Folders/Custom/XX/<Module>/` | |

## 4. Folder map
| Folder | Contents |
|---|---|
| `library/<process>/<area>/` | Legacy SQL library (3,189 queries): `F###_*` family folders with `00_master__*` + variants. Reuse before writing new SQL (`/find-sql`) |
| `manifest/` | Source file → library path map, families |
| `catalog/` | Generated index (`tools/Build-SqlCatalog.ps1 -Root . -SqlDir .\library -OutDir .\catalog`) |
| `sql/<module>/` | New, standards-compliant SQL |
| `datamodels/` | Data model specs (+ exported `.xdm`/`.catalog` once built) |
| `templates/` | RTF / eText / Excel layout specs |
| `otbi/` | OTBI analysis & dashboard designs (columns, filters, prompts, views) |
| `agents/` | Agentic AI designs + Python code that runs reports and reasons on output |
| `ideas/` | Idea catalog and backlog |
| `docs/` | Technical design documents |

## 5. Security & data handling
- Never store Fusion passwords, tokens or real customer/supplier/employee data in this repo.
- Agents read credentials from environment variables only (`FUSION_HOST`, `FUSION_USER`, `FUSION_PASSWORD`).
- Data sent to an LLM must be aggregated or masked (no bank accounts, tax IDs, salaries, personal emails).
- Agents RECOMMEND; humans APPROVE. No agent posts journals, releases holds or pays invoices.

## 6. Definition of done for a report
1. SQL runs standalone in DEV with params bound.
2. Data model spec written (params, LOVs, groups, bursting if any).
3. Layout spec written.
4. Row-count reconciled against a standard Oracle report or OTBI.
5. Design doc in `docs/` updated.
