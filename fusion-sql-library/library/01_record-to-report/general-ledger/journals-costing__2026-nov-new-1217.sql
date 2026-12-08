-- ============================================================
-- REPORT  : Journals Costing (general-ledger)
-- MODULE  : 01_record-to-report / general-ledger
-- TABLES  : CST_ITEM, CST_TRANSACTIONS, EGP_CATEGORIES_VL, EGP_SYSTEM_ITEMS_VL, GL_CODE_COMBINATIONS, GL_IMPORT_REFERENCES, GL_JE_BATCHES, GL_JE_CATEGORIES, GL_JE_HEADERS, GL_JE_LINES, GL_JE_SOURCES, GL_LEDGERS, GL_PERIODS, PO_LINES_ALL, POZ_SUPPLIERS_V
-- PARAMS  : :P_ACCT_FROM, :P_DEPT_FROM, :P_LEDGER_NAME, :P_PERIOD_FROM, :P_PERIOD_TO, :P_SOURCE
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 1217.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : journals, costing
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
/**===*=============================================================================================*
|        Custom GL Drilldown Report  (OPTIMIZED, Oracle (+) join syntax, Cost Accounting enriched)   |
|---------------------------------------------------------------------------------------------------|
| Same logic, FIX 1-7 and output columns as before. NEW (FIX 8): the subledger-backed GL block now  |
| returns Product_Category, Item, Item_Description, Location and PO_Number for Cost Accounting      |
| journals through the cst_item CTE (one row per cost transaction, so no row multiplication).        |
|                                                                                                   |
| NEW: P_VENDOR and P_TRX_NUM parameters; Cost Accounting now has its own strict branch (see CA).       |
|                                                                                                   |
| FIX 8 join key: xla_transaction_entities.source_id_int_1 = cst_transactions.transaction_id       |
| (confirmed by the XLA trace; transaction_number is not unique, so it is not used).                |
|                                                                                                   |
| (+) syntax constraints handled in this version:                                                   |
|  - A table can be outer joined to only ONE other table (ORA-01417). Item master (esi / eitem) is  |
|    needed through an org lookup AND an item id, so each is wrapped in an inline view (itm).       |
|  - (+) cannot be used with OR / IN. ADJ uses DECODE(ada.source_table,'ADJ',ada.source_id) so     |
|    that adjustments match only 'ADJ' distributions while 'RA' rows are still kept (FIX 5).        |
|  - cst_item (ci) is outer joined only to xte, via DECODE on the non-outer side (FIX 8).         |
|  - PO + PO line + category wrapped in one inline view (pov) outer joined only to cst_transactions.|
*===*===============================================================================================*/
WITH
  led AS (
    SELECT /*+ MATERIALIZE */
           gll.ledger_id
         , gll.chart_of_accounts_id
    FROM   gl_ledgers gll
    WHERE  gll.name = :p_ledger_name
    OR     :p_ledger_name IS NULL
  )
, per AS (
    SELECT /*+ MATERIALIZE */ DISTINCT
           glp.period_name
    FROM   gl_periods glp
    WHERE  glp.start_date >= NVL((SELECT MIN(f.start_date) FROM gl_periods f WHERE f.period_name = :p_period_from), glp.start_date)
    AND    glp.end_date   <= NVL((SELECT MAX(t.end_date)   FROM gl_periods t WHERE t.period_name = :p_period_to  ), glp.end_date)
  )
, srcs AS (
    SELECT /*+ MATERIALIZE */
           gjs.je_source_name
         , MAX(gjs.user_je_source_name) AS user_je_source_name
    FROM   gl_je_sources gjs
    GROUP  BY gjs.je_source_name
  )
, cats AS (
    SELECT /*+ MATERIALIZE */
           gjc.je_category_name
         , MAX(gjc.user_je_category_name) AS user_je_category_name
    FROM   gl_je_categories gjc
    GROUP  BY gjc.je_category_name
  )
, src_sel AS (
    SELECT /*+ MATERIALIZE */
           s.je_source_name
    FROM   srcs s
    WHERE  COALESCE(NULL, :p_source) IS NULL
    OR     s.user_je_source_name IN (:p_source)
    OR     s.je_source_name      IN (:p_source)
  )
, src_flags AS (
    SELECT /*+ MATERIALIZE */
           CASE WHEN COALESCE(NULL, :p_source) IS NULL THEN 'Y' ELSE 'N' END                  AS all_f
         , NVL(MAX(CASE WHEN ss.je_source_name = 'Payables'        THEN 'Y' END), 'N')        AS pay_f
         , NVL(MAX(CASE WHEN ss.je_source_name = 'Receivables'     THEN 'Y' END), 'N')        AS rec_f
         , NVL(MAX(CASE WHEN ss.je_source_name = 'Assets'          THEN 'Y' END), 'N')        AS fa_f
         , NVL(MAX(CASE WHEN ss.je_source_name = 'Cash Management' THEN 'Y' END), 'N')        AS cm_f
         , NVL(MAX(CASE WHEN ss.je_source_name = 'Adjustment'      THEN 'Y' END), 'N')        AS adj_f
         , NVL(MAX(CASE WHEN ss.je_source_name = 'Cost Accounting' THEN 'Y' END), 'N')        AS cst_f
    FROM   src_sel ss
  )
/* ---------------- GL spine, read once ---------------- */
, jl AS (
    SELECT /*+ MATERIALIZE */
           geh.je_header_id
         , gel.je_line_num
         , geh.je_batch_id
         , geh.je_source
         , geh.je_category
         , geh.period_name
         , geh.name                                 AS journal_name
         , geh.description                          AS je_hdr_description
         , geh.currency_code                        AS hdr_currency_code
         , geh.posting_acct_seq_value
         , TO_CHAR(geh.posted_date,   'MM/DD/YY')   AS geh_posted_date
         , TO_CHAR(geh.creation_date, 'MM/DD/YY')   AS geh_creation_date
         , gjb.name                                 AS batch_name
         , gjb.description                          AS batch_description
         , gjb.created_by                           AS batch_created_by
         , gel.description                          AS je_line_description
         , gel.attribute1                           AS gel_attribute1
         , gel.effective_date
         , gel.code_combination_id
         , geh.ledger_id
         , led.chart_of_accounts_id
         , gir.gl_sl_link_id
         , gir.gl_sl_link_table
         , gir.reference_7
         , gir.reference_8
    FROM   gl_je_headers geh
         , led
         , gl_je_lines gel
         , gl_je_batches gjb
         , gl_import_references gir
         , gl_code_combinations gcc
    WHERE  geh.ledger_id            = led.ledger_id
    AND    gel.je_header_id         = geh.je_header_id
    AND    gel.ledger_id            = geh.ledger_id
    AND    gjb.je_batch_id          = geh.je_batch_id
    AND    gir.je_header_id         = gel.je_header_id
    AND    gir.je_line_num          = gel.je_line_num
    AND    gcc.code_combination_id  = gel.code_combination_id
    AND    gcc.chart_of_accounts_id = led.chart_of_accounts_id
    AND    geh.status = 'P'
    AND    geh.period_name IN (SELECT p.period_name FROM per p)
    AND    geh.je_source   IN (SELECT ss.je_source_name FROM src_sel ss)
    AND    ( COALESCE(NULL, :p_acct_from) IS NULL OR gcc.segment3 IN (:p_acct_from) )
    AND    ( COALESCE(NULL, :p_dept_from) IS NULL OR gcc.segment2 IN (:p_dept_from) )
  )

, cst_item AS (
    SELECT /*+ MATERIALIZE PARALLEL(ct 8) PARALLEL(i 8) */
           ct.transaction_id                                              AS transaction_id
         , MAX(i.item_number)                                             AS item_number
         , MAX(i.description)                                             AS item_description
         , MAX(pov.category_name)                                         AS category_name
         , MAX(pov.po_number)                                             AS po_number
         , MAX(pov.vendor_name)                                           AS vendor_name
    FROM   cst_transactions ct
         , egp_system_items_vl i
         , ( SELECT pha.segment1       AS po_number
                  , pol.item_id        AS inventory_item_id
                  , mcv.category_name  AS category_name
                  , sup.vendor_name    AS vendor_name
             FROM   po_headers_all pha
                  , po_lines_all pol
                  , egp_categories_vl mcv
                  , poz_suppliers_v sup
             WHERE  pol.po_header_id      = pha.po_header_id
             AND    mcv.category_id(+)    = pol.category_id
             AND    sup.vendor_id(+)      = pha.vendor_id ) pov
    WHERE  i.organization_id        = ct.inventory_org_id
    AND    i.inventory_item_id      = ct.inventory_item_id
    AND    pov.po_number(+)         = ct.txn_source_ref_doc_number
    AND    pov.inventory_item_id(+) = ct.inventory_item_id
    AND    EXISTS (SELECT /*+ NO_UNNEST */ 1 FROM src_flags f WHERE f.all_f = 'Y' OR f.cst_f = 'Y')
/*     AND    ct.transaction_id IN
           ( SELECT xte2.source_id_int_1
             FROM   jl s2
                  , xla_ae_lines xal2
                  , xla_ae_headers xah2
                  , xla_transaction_entities xte2
             WHERE  s2.je_source             = 'Cost Accounting'
             AND    xal2.gl_sl_link_id       = s2.gl_sl_link_id
             AND    xal2.gl_sl_link_table    = s2.gl_sl_link_table
             AND    xal2.application_id      = 707
             AND    xah2.ae_header_id        = xal2.ae_header_id
             AND    xah2.application_id      = 707
             AND    xah2.ledger_id           = s2.ledger_id
             AND    xte2.entity_id           = xah2.entity_id
             AND    xte2.application_id      = 707 ) */
    GROUP  BY ct.transaction_id
  )
  SELECT * FROM cst_item where po_number='329213'