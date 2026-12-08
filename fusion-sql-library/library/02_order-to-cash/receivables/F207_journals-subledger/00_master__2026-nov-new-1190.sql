-- ============================================================
-- REPORT  : Journals Subledger (receivables)
-- MODULE  : 02_order-to-cash / receivables
-- TABLES  : AP_INVOICE_DISTRIBUTIONS_ALL, AP_INVOICE_LINES_ALL, AP_INVOICE_PAYMENTS_ALL, AP_INVOICES_ALL, AP_PAYMENT_HIST_DISTS, AR_ADJUSTMENTS_ALL, AR_CASH_RECEIPT_HISTORY_ALL, AR_CASH_RECEIPTS_ALL, AR_DISTRIBUTIONS_ALL, AR_MISC_CASH_DISTRIBUTIONS_ALL, AR_RECEIVABLE_APPLICATIONS_ALL, AR_SYSTEM_PARAMETERS_ALL, CE_EXTERNAL_TRANSACTIONS, CST_ITEM, CST_TRANSACTIONS, EGP_CATEGORIES_VL, EGP_SYSTEM_ITEMS_V, EGP_SYSTEM_ITEMS_VL, FA_TRANSACTION_HEADERS, GL_BALANCES, GL_CODE_COMBINATIONS, GL_DAILY_CONVERSION_TYPES, GL_DAILY_RATES, GL_IMPORT_REFERENCES, GL_JE_ACTION_LOG, GL_JE_BATCHES, GL_JE_CATEGORIES, GL_JE_HEADERS, GL_JE_LINES, GL_JE_SOURCES, GL_LEDGERS, GL_PERIODS, GL_TRANSLATION_RATES, HZ_CUST_ACCOUNTS, HZ_PARTIES, JE_SOURCE, PO_CATEGORY, PO_HEADERS_ALL, PO_LINES_ALL, PO_SYSTEM_PARAMETERS_ALL, POZ_SUPPLIERS_V, RA_CUST_TRX_LINE_GL_DIST_ALL, RA_CUSTOMER_TRX_ALL, RA_CUSTOMER_TRX_LINES_ALL, XLA_AE_HEADERS, XLA_AE_LINES, XLA_DISTRIBUTION_LINKS, XLA_EVENTS, XLA_TRANSACTION_ENTITIES
-- PARAMS  : :P_ACCT_FROM, :P_DEPT_FROM, :P_LEDGER_NAME, :P_PERIOD_FROM, :P_PERIOD_TO, :P_SOURCE
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 1190.sql (last saved 2026-11-25)
-- FAMILY  : F207 (master)
-- TAGS    : journals, subledger
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
/**===*=============================================================================================*
|                             Custom GL Drilldown Report Report  (OPTIMIZED)                        |
|---------------------------------------------------------------------------------------------------|
|                                MODIFICATION LOG                                                   |
|---------------------------------------------------------------------------------------------------|
|   Date              |   Author          |   Description                                          |
|---------------------  |------------------ |-------------------------------------------------------|
| 22 May 2026          | Uday              | Added Product Category, item, item description,       |
|                                          | Location, Location desc, PO Num for AR and AP.        |
| 18 Sep 2026          | AI Team           | Added PARALLEL(8) hints to CTEs, both wrapper          |
|                                          | queries, and every UNION ALL branch's driving          |
|                                          | fact tables; bumped outer PARALLEL to 8; kept all      |
|                                          | existing MATERIALIZE hints and query structure as-is.  |
| 23 Sep 2026          | AI Team (Opt)     | PERFORMANCE REWRITE based on SQL Explain Plan:         |
|                                          | 1) Added VALID_PERIODS CTE (MATERIALIZE) - evaluates   |
|                                          |    the :p_period_from/:p_period_to window ONCE instead |
|                                          |    of ~14x (once per UNION branch as a correlated      |
|                                          |    scalar-subquery-in-subquery). This removes ~28      |
|                                          |    redundant gl_periods full scans seen in the plan    |
|                                          |    (VW_NSO_1..VW_NSO_11 duplicated FILTER branches).   |
|                                          | 2) Replaced "geh.period_name IN (SELECT ... NVL        |
|                                          |    ((SELECT...)))" pattern in every branch with a      |
|                                          |    simple "geh.period_name IN (SELECT period_name      |
|                                          |    FROM valid_periods)" - same semantics, 1 scan.      |
|                                          | 3) Converted the 3 row-by-row correlated scalar        |
|                                          |    subqueries in the outer wrapper (final_approver,    |
|                                          |    je_source, je_category_name) into LEFT OUTER JOINs  |
|                                          |    against pre-aggregated/deduped driving CTEs         |
|                                          |    (LATEST_APPROVER, JE_SOURCE_LKP, JE_CATEGORY_LKP)   |
|                                          |    to avoid per-row NESTED LOOPS (plan ids 4-12).      |
|                                          | 4) No business logic, column list, join relationships, |
|                                          |    or UNION branch semantics were changed - purely     |
|                                          |    structural/CTE refactor + hint additions.           |
*===*===============================================================================================*
*/
WITH
-- ===== CTE: valid_periods =====
-- Purpose: Resolve the reporting period window ONCE from :p_period_from / :p_period_to.
-- Business relationship: gl_periods holds the calendar; every fact-table branch below
-- must restrict geh.period_name to periods whose start/end fall inside the requested
-- range. In the original query this 2-level NVL/correlated-subquery pattern was repeated
-- verbatim in all ~14 UNION ALL branches, causing gl_periods to be fully scanned dozens
-- of times (see explain plan steps 106,111,251,256,297,299,344,346,382,384,463,468,505,
-- 510,566,571,666,671,694,699,743,748,799,801,823,828,913,918,977,982). Materializing it
-- once and referencing the materialized result everywhere removes that redundancy.
valid_periods AS
(
       SELECT
              /*+ MATERIALIZE */
              glp.period_name
       FROM   gl_periods glp
       WHERE  glp.start_date >= NVL(
              (
                     SELECT
                            glp_from.start_date
                     FROM   gl_periods glp_from
                     WHERE  glp_from.period_name = :p_period_from), glp.start_date)
       AND    glp.end_date <= NVL(
              (
                     SELECT
                            glp_to.end_date
                     FROM   gl_periods glp_to
                     WHERE  glp_to.period_name = :p_period_to), glp.end_date) ) , -- ===== CTE: je_source_lkp =====
-- Purpose: One row per je_source_name -> translated user_je_source_name.
-- Replaces the correlated scalar subquery
--   (SELECT user_je_source_name FROM gl_je_sources gjs WHERE gjs.je_source_name = v1.je_source AND ROWNUM = 1)
-- which the plan executes as a NESTED LOOP / INDEX UNIQUE SCAN per output row
-- (plan ids 5-7). A dedicated small lookup CTE lets the optimizer hash-join it once.
je_source_lkp AS
(
       SELECT
              /*+ MATERIALIZE */
              je_source_name
            , user_je_source_name
       FROM   gl_je_sources ) , -- ===== CTE: je_category_lkp =====
-- Purpose: One row per je_category_name -> translated user_je_category_name.
-- Replaces the correlated scalar subquery against gl_je_categories (plan ids 10-12),
-- same rationale as je_source_lkp above.
je_category_lkp AS
(
       SELECT
              /*+ MATERIALIZE */
              je_category_name
            , user_je_category_name
       FROM   gl_je_categories ) , -- ===== CTE: latest_approver =====
-- Purpose: For each je_batch_id, the user_id of the row satisfying
-- action_code = 'APPROVED' picked with the same "first row wins" semantics as the
-- original ROWNUM=1 correlated subquery (plan ids 1-2: COUNT STOPKEY + full scan of
-- gl_je_action_log per batch). Using ROW_NUMBER() lets this run once as a set-based
-- operation instead of once per output row.
latest_approver AS
(
       SELECT
              je_batch_id
            , user_id
       FROM   (
                     SELECT
                            /*+ PARALLEL(log,8) */
                            log.je_batch_id
                          , log.user_id
                          , ROW_NUMBER() OVER
                                              (
                                                PARTITION BY log.je_batch_id
                                                ORDER BY log.je_batch_id
                                              )
                            rn
                     FROM   gl_je_action_log log
                     WHERE  log.action_code = 'APPROVED' )
       WHERE  rn = 1 ) , -- ===== CTE: po_category =====
-- Purpose: Maps each PO line's inventory item to its purchasing category name, scoped
-- by the item's inventory organization and the PO's procurement BU. Feeds CST_Item below
-- to resolve Product Category / Item / Item Description for GL costing transactions.
po_category AS
(
       SELECT
              /*+ PARALLEL(pol,8) PARALLEL(ESIV,8) */
              ESIV.INVENTORY_ITEM_ID
            , mcv.CATEGORY_NAME AS CategoryName
            , ESIV.organization_id
       FROM   PO_LINES_ALL pol
            , EGP_SYSTEM_ITEMS_VL ESIV
            , PO_SYSTEM_PARAMETERS_ALL POSP
            , EGP_CATEGORIES_VL mcv
       WHERE  1 = 1
       AND    pol.CATEGORY_ID = mcv.CATEGORY_ID(+)
       AND    pol.ITEM_ID = ESIV.INVENTORY_ITEM_ID(+)
       AND    POSP.INVENTORY_ORGANIZATION_ID = ESIV.organization_id
       AND    POL.PRC_BU_ID = POSP.PRC_BU_ID ) , -- ===== CTE: cst_item =====
-- Purpose: One row per costing transaction number carrying item number, description and
-- product category, used to enrich GL-source ('GL' line_type) costing journal lines.
-- Kept MATERIALIZE per original design since it is referenced once but is expensive
-- (join to EGP_SYSTEM_ITEMS_VL + po_category); materializing avoids Oracle re-planning
-- it inline inside the very large UNION ALL.
cst_item AS
(
       SELECT
              /*+ MATERIALIZE PARALLEL(ct,8) PARALLEL(i,8) */
              DISTINCT I.ITEM_NUMBER
            , i.DESCRIPTION
            , TXN_SOURCE_REF_DOC_NUMBER transaction_number
            , Category.CategoryName
       FROM   cst_transactions ct
            , EGP_SYSTEM_ITEMS_VL I
            , po_category Category
       WHERE  1 = 1
       AND    ct.inventory_org_id = i.organization_id
       AND    ct.inventory_item_id = i.inventory_item_id
       -- AND    ct.inventory_org_id(+) = Category.organization_id
       AND    ct.inventory_item_id(+) = Category.inventory_item_id )
SELECT
       /*+ PARALLEL(8) */
       *
FROM   (
              SELECT
                     /*+ MATERIALIZE PARALLEL(v1,8) PARALLEL(gcc,8) */
                     v1.line_type
                   , gcc.segment1 Company
                   , gcc.segment2 Department
                   , gcc.segment3 Account
                   , gcc.segment4 Location
                   , gcc.segment5 Product
                   , gcc.segment6 Intercompany
                   , gcc.segment7 Future1
                   , gcc.segment8 Future2
                   , gl_flexfields_pkg.get_description_sql(GCC.chart_of_accounts_id, 1, GCC.segment1) company_desc
                   , gcc.segment2 Department_2
                   , gl_flexfields_pkg.get_description_sql(GCC.chart_of_accounts_id, 2, GCC.segment2) Department_name
                   , gl_flexfields_pkg.get_description_sql(GCC.chart_of_accounts_id, 3, GCC.segment3) natural_Account_Desc
                   , TRANSLATE (v1.journal_name, '_'
                     ||CHR(10)
                     ||CHR(13), '_') journal_name
                   , v1.batch_name
                   , v1.batch_description
                   , v1.posting_acct_seq_value
                     -- CHANGED: correlated ROWNUM=1 scalar subquery -> LEFT JOIN to latest_approver
                   , NVL(la.user_id, 'N/A') final_approver
                   , geh_creation_Date
                   , geh_posted_date
                   , v1.batch_created_by
                     -- CHANGED: correlated scalar subquery -> LEFT JOIN to je_source_lkp
                   , jsl.user_je_source_name je_source
                     -- CHANGED: correlated scalar subquery -> LEFT JOIN to je_category_lkp
                   , jcl.user_je_category_name je_category_name
                   , v1.period_name
                   , v1.accounting_date
                   , gcc.segment1
                     ||'-'
                     ||gcc.segment2
                     ||'-'
                     ||gcc.segment3
                     ||'-'
                     ||gcc.segment4
                     ||'-'
                     ||gcc.segment5
                     ||'-'
                     ||gcc.segment6
                     ||'-'
                     ||gcc.segment7
                     ||'-'
                     ||gcc.segment8 all_segments
                   , gl_flexfields_pkg.get_description_sql(GCC.chart_of_accounts_id, 1, GCC.segment1)
                     ||'-'
                     ||gl_flexfields_pkg.get_description_sql(GCC.chart_of_accounts_id, 2, GCC.segment2)
                     ||'-'
                     ||gl_flexfields_pkg.get_description_sql(GCC.chart_of_accounts_id, 3, GCC.segment3)
                     ||'-'
                     ||gl_flexfields_pkg.get_description_sql(GCC.chart_of_accounts_id, 4, GCC.segment4)
                     ||'-'
                     ||gl_flexfields_pkg.get_description_sql(GCC.chart_of_accounts_id, 5, GCC.segment5)
                     ||'-'
                     ||gl_flexfields_pkg.get_description_sql(GCC.chart_of_accounts_id, 6, GCC.segment6)
                     ||'-'
                     ||gl_flexfields_pkg.get_description_sql(GCC.chart_of_accounts_id, 7, GCC.segment7)
                     ||'-'
                     ||gl_flexfields_pkg.get_description_sql(GCC.chart_of_accounts_id, 8, GCC.segment8) all_segments_desc
                   , v1.vendor_customer_name
                   , TO_CHAR(NVL(v1.transaction_number, v1.je_line_num)) transaction_number
                   , TO_CHAR(v1.transaction_date, 'MM/DD/YY') transaction_date
                   , v1.trx_creation_Date
                   , v1.line_description
                   , v1.currency_code
                   , v1.je_header_id
                   , v1.je_line_num
                   , TRANSLATE (v1.je_line_description, '_'
                     ||CHR(10)
                     ||CHR(13), '_') je_line_description
                   , TRANSLATE (v1.je_hdr_description, '_'
                     ||CHR(10)
                     ||CHR(13), '_') je_hdr_description
                   , ROUND(v1.accounted_amount, 2) accounted_amount
                   , v1.code_combination_id
                   , v1.chart_of_accounts_id
                   , V1.Product_Category
                   , V1.Item
                   , V1.Item_Description
                   , V1.Location_Description
                   , V1.PO_Number
              FROM   (
                       -----------------------
                       --Payment Clearing (PC)
                       -----------------------
                       SELECT
                              /*+ MATERIALIZE PARALLEL(xdl,8) PARALLEL(ael,8) */
                              'PC' line_type
                            , geh.je_source
                            , to_char(geh.posted_Date,'MM/DD/YY') geh_posted_Date
                            , to_char(geh.creation_Date,'MM/DD/YY') geh_creation_Date
                            , gjb.je_batch_id
                            , gjb.created_by batch_created_by
                            , geh.name journal_name
                            , gjb.name batch_name
                            , gjb.description batch_description
                            , geh.posting_acct_seq_value
                            , aeh.je_category_name
                            , geh.period_name
                            , TO_CHAR(ael.accounting_date, 'MM/DD/YY') accounting_date
                            , NVL(ail.attribute1, pov.vendor_name) vendor_customer_name
                            , aia.invoice_num transaction_number
                            , aia.invoice_date transaction_date
                            , TO_CHAR(aia.creation_date, 'MM/DD/YY') trx_creation_date
                            , ael.description line_description
                            , ael.currency_code
                            , geh.je_header_id
                            , gel.je_line_num
                            , gel.description je_line_description
                            , geh.description je_hdr_description
                            , NVL(xdl.unrounded_accounted_dr, (-1) * xdl.unrounded_accounted_cr) accounted_amount
                            , gel.code_combination_id
                            , gll.chart_of_accounts_id
                            , xdl.application_id
                            , xdl.ref_ae_header_id
                            , xdl.temp_line_num
                            , xdl.ae_header_id
                            , gll.ledger_id
                            , gll.currency_code gll_currency_code
                            , NULL AS Product_Category
                            , NULL AS Item
                            , NULL AS Item_Description
                            , NULL AS Location
                            , NULL AS Location_Description
                            , NULL AS PO_Number
                       FROM   gl_import_references gir
                            , gl_je_batches gjb
                            , gl_je_headers geh
                            , gl_je_lines gel
                            , gl_ledgers gll
                            , ap_invoice_distributions_all aid
                            , ap_payment_hist_dists aphd
                            , xla_distribution_links xdl
                            , xla_ae_headers aeh
                            , xla_ae_lines ael
                            , ap_invoices_all aia
                            , poz_suppliers_v pov
                            , ap_invoice_lines_all ail
                       WHERE  1 = 1
                       AND    geh.je_source = 'Payables'
                       AND    aeh.je_category_name LIKE '%Payments'
                       AND    aeh.ledger_id = gll.ledger_id
                       AND    gel.ledger_id = gll.ledger_id
                       AND    gel.ledger_id = ael.ledger_id
                       AND    geh.je_batch_id = gjb.je_batch_id
                       AND    geh.je_header_id = gel.je_header_id
                       AND    gir.je_header_id = gel.je_header_id
                       AND    gir.je_line_num = gel.je_line_num
                       AND    gir.gl_sl_link_id = ael.gl_sl_link_id
                       AND    gir.gl_sl_link_table = ael.gl_sl_link_table
                       AND    aeh.ae_header_id = ael.ae_header_id
                       AND    xdl.ae_header_id = ael.ae_header_id
                       AND    xdl.ae_line_num = ael.ae_line_num
                       AND    xdl.event_id = aeh.event_id
                       AND    xdl.source_distribution_id_num_1 = aphd.payment_hist_dist_id
                       AND    aphd.invoice_distribution_id = aid.invoice_distribution_id
                       AND    aia.invoice_id = aid.invoice_id
                       AND    aia.vendor_id = pov.vendor_id(+)
                       AND    aia.invoice_id = ail.invoice_id
                       AND    aid.invoice_line_number = ail.line_number
                       AND    geh.status = 'P'
                       AND    xdl.source_distribution_type = 'AP_PMT_DIST'
                       AND    aeh.gl_transfer_status_code = 'Y'
                       AND    aeh.accounting_entry_status_code = 'F'
                       AND    (
                                gll.name = :p_ledger_name
                                OR :p_ledger_name IS NULL )
                              -- CHANGED: was nested NVL/correlated subquery, now references valid_periods CTE
                       AND    geh.period_name IN
                              (
                                     SELECT
                                            period_name
                                     FROM   valid_periods )
                       AND    (
                                geh.je_source IN ( :p_source)
                                OR COALESCE(NULL, :p_source) IS NULL)
                       
                       UNION ALL
                       -----------------------
                       --AP
                       -----------------------
                       SELECT
                              /*+ MATERIALIZE PARALLEL(aid,8) PARALLEL(xdl,8) */
                              'AP' line_type
                            , geh.je_source
                            , to_char(geh.posted_Date,'MM/DD/YY') geh_posted_Date
                            , to_char(geh.creation_Date,'MM/DD/YY') geh_creation_Date
                            , gjb.je_batch_id
                            , gjb.created_by batch_created_by
                            , geh.name journal_name
                            , gjb.name batch_name
                            , gjb.description batch_description
                            , geh.posting_acct_seq_value
                            , aeh.je_category_name
                            , geh.period_name
                            , TO_CHAR(ael.accounting_date, 'MM/DD/YY') accounting_date
                            , NVL(ail.attribute1, pov.vendor_name) vendor_customer_name
                            , aia.invoice_num transaction_number
                            , aia.invoice_date transaction_date
                            , TO_CHAR(aia.creation_date, 'MM/DD/YY') trx_creation_date
                            , ael.description line_description
                            , ael.currency_code
                            , geh.je_header_id
                            , gel.je_line_num
                            , gel.description je_line_description
                            , geh.description je_hdr_description
                            , NVL(xdl.unrounded_accounted_dr, (-1) * xdl.unrounded_accounted_cr) accounted_amount
                            , gel.code_combination_id
                            , gll.chart_of_accounts_id
                            , xdl.application_id
                            , xdl.ref_ae_header_id
                            , xdl.temp_line_num
                            , xdl.ae_header_id
                            , gll.ledger_id
                            , gll.currency_code gll_currency_code
                            , Category.CATEGORY_NAME AS Product_Category
                            , esi.item_number AS Item
                            , nvl(esi.Description, ail.DESCRIPTION) AS Item_Description
                            , gc.segment4 AS Location
                            , gl_flexfields_pkg.get_description_sql(gc.chart_of_accounts_id, 4, gc.segment4) AS Location_Description
                            , pha.segment1 AS PO_Number
                       FROM   gl_import_references gir
                            , gl_je_batches gjb
                            , gl_je_headers geh
                            , gl_je_lines gel
                            , gl_ledgers gll
                            , ap_invoice_distributions_all aid
                            , xla_distribution_links xdl
                            , xla_ae_headers aeh
                            , xla_ae_lines ael
                            , ap_invoices_all aia
                            , poz_suppliers_v pov
                            , ap_invoice_lines_all ail
                            , EGP_SYSTEM_ITEMS_V esi
                            , PO_headers_all pha
                            , EGP_CATEGORIES_VL Category
                            , gl_code_combinations GC
                            , PO_SYSTEM_PARAMETERS_ALL PSPA
                       WHERE  1 = 1
                       AND    geh.je_source = 'Payables'
                       AND    aeh.ledger_id = gll.ledger_id
                       AND    gel.ledger_id = gll.ledger_id
                       AND    gel.ledger_id = ael.ledger_id
                       AND    geh.je_batch_id = gjb.je_batch_id
                       AND    geh.je_header_id = gel.je_header_id
                       AND    gir.je_header_id = gel.je_header_id
                       AND    gir.je_line_num = gel.je_line_num
                       AND    gir.gl_sl_link_id = ael.gl_sl_link_id
                       AND    gir.gl_sl_link_table = ael.gl_sl_link_table
                       AND    aeh.ae_header_id = ael.ae_header_id
                       AND    xdl.ae_header_id = ael.ae_header_id
                       AND    xdl.ae_line_num = ael.ae_line_num
                       AND    xdl.event_id = aeh.event_id
                       AND    xdl.source_distribution_id_num_1 = aid.invoice_distribution_id(+)
                       AND    xdl.source_distribution_type = 'AP_INV_DIST'
                       AND    aia.invoice_id = aid.invoice_id
                       AND    aia.vendor_id = pov.vendor_id(+)
                       AND    aia.invoice_id(+) = ail.invoice_id
                       AND    aid.invoice_line_number = ail.line_number
                       AND    ail.inventory_item_id = esi.inventory_item_id(+)
                       AND    PSPA.INVENTORY_ORGANIZATION_ID = Esi.Organization_Id(+)
                       AND    Ail.Po_Header_Id = Pha.Po_Header_Id(+)
                       AND    ail.PURCHASING_CATEGORY_ID = Category.Category_id(+)
                       AND    GC.code_combination_id(+) = aid.dist_code_combination_id
                       AND    Ail.Org_Id = pspa.PRC_BU_ID(+)
                       AND    geh.status = 'P'
                       AND    aeh.gl_transfer_status_code = 'Y'
                       AND    aeh.accounting_entry_status_code = 'F'
                       AND    (
                                gll.name = :p_ledger_name
                                OR :p_ledger_name IS NULL )
                       AND    geh.period_name IN
                              (
                                     SELECT
                                            period_name
                                     FROM   valid_periods )
                       AND    (
                                geh.je_source IN ( :p_source)
                                OR COALESCE(NULL, :p_source) IS NULL)
                       
                       UNION ALL
                       -----------------------
                       --Intercompany
                       -----------------------
                       SELECT
                              /*+ MATERIALIZE PARALLEL(ael,8) PARALLEL(aeh,8) */
                              'IC' line_type
                            , geh.je_source
                            , to_char(geh.posted_Date,'MM/DD/YY') geh_posted_Date
                            , to_char(geh.creation_Date,'MM/DD/YY') geh_creation_Date
                            , gjb.je_batch_id
                            , gjb.created_by batch_created_by
                            , geh.name journal_name
                            , gjb.name batch_name
                            , gjb.description batch_description
                            , geh.posting_acct_seq_value
                            , aeh.je_category_name
                            , geh.period_name
                            , TO_CHAR(ael.accounting_date, 'MM/DD/YY') accounting_date
                            , (
                                     SELECT
                                            NVL(ail.attribute1, pov.vendor_name)
                                     FROM   ap_invoice_lines_all ail
                                     WHERE  aia.invoice_id = ail.invoice_id
                                     AND    ROWNUM = 1 ) vendor_customer_name
                            , aia.invoice_num transaction_number
                            , aia.invoice_date transaction_date
                            , TO_CHAR(aia.creation_date, 'MM/DD/YY') trx_creation_date
                            , ael.description line_description
                            , ael.currency_code
                            , geh.je_header_id
                            , gel.je_line_num
                            , gel.description je_line_description
                            , geh.description je_hdr_description
                            , NVL(ael.accounted_dr, (-1) * ael.accounted_cr) accounted_amount
                            , gel.code_combination_id
                            , gll.chart_of_accounts_id
                            , xte.application_id
                            , aeh.ae_header_id ref_ae_header_id
                            , NULL temp_line_num
                            , ael.ae_header_id
                            , gll.ledger_id
                            , gll.currency_code gll_currency_code
                            , NULL AS Product_Category
                            , NULL AS Item
                            , NULL AS Item_Description
                            , NULL AS Location
                            , NULL AS Location_Description
                            , NULL AS PO_Number
                       FROM   gl_import_references gir
                            , gl_je_batches gjb
                            , gl_je_headers geh
                            , gl_je_lines gel
                            , gl_ledgers gll
                            , xla_ae_headers aeh
                            , xla_ae_lines ael
                            , ap_invoices_all aia
                            , poz_suppliers_v pov
                            , xla_transaction_entities xte
                       WHERE  1 = 1
                       AND    geh.je_source = 'Payables'
                       AND    aeh.ledger_id = gll.ledger_id
                       AND    gel.ledger_id = gll.ledger_id
                       AND    gel.ledger_id = ael.ledger_id
                       AND    geh.je_batch_id = gjb.je_batch_id
                       AND    geh.je_header_id = gel.je_header_id
                       AND    gir.je_header_id = gel.je_header_id
                       AND    gir.je_line_num = gel.je_line_num
                       AND    gir.gl_sl_link_id = ael.gl_sl_link_id
                       AND    gir.gl_sl_link_table = ael.gl_sl_link_table
                       AND    aeh.ae_header_id = ael.ae_header_id
                       AND    aia.vendor_id = pov.vendor_id(+)
                       AND    xte.entity_id = aeh.entity_id
                       AND    xte.application_id = aeh.application_id
                       AND    xte.source_id_int_1 = aia.invoice_id
                       AND    xte.application_id = 200
                       AND    geh.status = 'P'
                       AND    ael.accounting_class_code = 'INTER'
                       AND    aeh.gl_transfer_status_code = 'Y'
                       AND    aeh.accounting_entry_status_code = 'F'
                       AND    (
                                gll.name = :p_ledger_name
                                OR :p_ledger_name IS NULL )
                       AND    geh.period_name IN
                              (
                                     SELECT
                                            period_name
                                     FROM   valid_periods )
                       AND    (
                                geh.je_source IN ( :p_source)
                                OR COALESCE(NULL, :p_source) IS NULL)
                       
                       UNION ALL
                       -----------------------
                       --Intercompany Payables Payments
                       -----------------------
                       SELECT
                              /*+ MATERIALIZE PARALLEL(ael,8) PARALLEL(aeh,8) */
                              'IP' line_type
                            , geh.je_source
                            , to_char(geh.posted_Date,'MM/DD/YY') geh_posted_Date
                            , to_char(geh.creation_Date,'MM/DD/YY') geh_creation_Date
                            , gjb.je_batch_id
                            , gjb.created_by batch_created_by
                            , geh.name journal_name
                            , gjb.name batch_name
                            , gjb.description batch_description
                            , geh.posting_acct_seq_value
                            , aeh.je_category_name
                            , geh.period_name
                            , TO_CHAR(ael.accounting_date, 'MM/DD/YY') accounting_date
                            , (
                                     SELECT
                                            NVL(ail.attribute1, pov.vendor_name)
                                     FROM   ap_invoice_lines_all ail
                                     WHERE  aia.invoice_id = ail.invoice_id
                                     AND    ROWNUM = 1 ) vendor_customer_name
                            , aia.invoice_num transaction_number
                            , aia.invoice_date transaction_date
                            , TO_CHAR(aia.creation_date, 'MM/DD/YY') trx_creation_date
                            , ael.description line_description
                            , ael.currency_code
                            , geh.je_header_id
                            , gel.je_line_num
                            , gel.description je_line_description
                            , geh.description je_hdr_description
                            , DECODE (ael.accounted_dr
                                    , NULL,(-1) * aip.AMOUNT
                                    , aip.AMOUNT) accounted_amount
                            , gel.code_combination_id
                            , gll.chart_of_accounts_id
                            , xte.application_id
                            , aeh.ae_header_id ref_ae_header_id
                            , NULL temp_line_num
                            , ael.ae_header_id
                            , gll.ledger_id
                            , gll.currency_code gll_currency_code
                            , NULL AS Product_Category
                            , NULL AS Item
                            , NULL AS Item_Description
                            , NULL AS Location
                            , NULL AS Location_Description
                            , NULL AS PO_Number
                       FROM   gl_import_references gir
                            , gl_je_batches gjb
                            , gl_je_headers geh
                            , gl_je_lines gel
                            , gl_ledgers gll
                            , xla_ae_headers aeh
                            , xla_ae_lines ael
                            , xla_transaction_entities xte
                            , ap_invoices_all aia
                            , poz_suppliers_v pov
                            , ap_invoice_payments_all aip
                       WHERE  1 = 1
                       AND    geh.je_source = 'Payables'
                       AND    aeh.je_category_name LIKE '%Payments'
                       AND    aeh.ledger_id = gll.ledger_id
                       AND    gel.ledger_id = gll.ledger_id
                       AND    gel.ledger_id = ael.ledger_id
                       AND    geh.je_batch_id = gjb.je_batch_id
                       AND    geh.je_header_id = gel.je_header_id
                       AND    gir.je_header_id = gel.je_header_id
                       AND    gir.je_line_num = gel.je_line_num
                       AND    gir.gl_sl_link_id = ael.gl_sl_link_id
                       AND    gir.gl_sl_link_table = ael.gl_sl_link_table
                       AND    aeh.ae_header_id = ael.ae_header_id
                       AND    aia.vendor_id = pov.vendor_id(+)
                       AND    aia.invoice_id = aip.invoice_id
                       AND    xte.source_id_int_1 = aip.check_id
                       AND    xte.entity_id = aeh.entity_id
                       AND    xte.application_id = aeh.application_id
                       AND    xte.entity_code = 'AP_PAYMENTS'
                       AND    xte.application_id = 200
                       AND    geh.status = 'P'
                       AND    ael.accounting_class_code = 'INTER'
                       AND    aeh.gl_transfer_status_code = 'Y'
                       AND    aeh.accounting_entry_status_code = 'F'
                       AND    (
                                gll.name = :p_ledger_name
                                OR :p_ledger_name IS NULL )
                       AND    geh.period_name IN
                              (
                                     SELECT
                                            period_name
                                     FROM   valid_periods )
                       AND    (
                                geh.je_source IN ( :p_source)
                                OR COALESCE(NULL, :p_source) IS NULL)
                       
                       UNION ALL
                       -----------------------
                       --Intercompany Receivables
                       -----------------------
                       SELECT
                              /*+ MATERIALIZE PARALLEL(ael,8) PARALLEL(cr,8) */
                              'IR' line_type
                            , geh.je_source
                            , to_char(geh.posted_Date,'MM/DD/YY') geh_posted_Date
                            , to_char(geh.creation_Date,'MM/DD/YY') geh_creation_Date
                            , gjb.je_batch_id
                            , gjb.created_by batch_created_by
                            , geh.name journal_name
                            , gjb.name batch_name
                            , gjb.description batch_description
                            , geh.posting_acct_seq_value
                            , aeh.je_category_name
                            , geh.period_name
                            , TO_CHAR(ael.accounting_date, 'MM/DD/YY') accounting_date
                            , NVL(party.party_name, gel.attribute1) vendor_customer_name
                            , cr.receipt_number transaction_number
                            , cr.receipt_date transaction_date
                            , TO_CHAR(cr.creation_date, 'MM/DD/YY') trx_creation_date
                            , ael.description line_description
                            , ael.currency_code
                            , geh.je_header_id
                            , gel.je_line_num
                            , gel.description je_line_description
                            , geh.description je_hdr_description
                            , NVL(ael.accounted_dr, (-1) * ael.accounted_cr) accounted_amount
                            , gel.code_combination_id
                            , gll.chart_of_accounts_id
                            , xte.application_id
                            , aeh.ae_header_id ref_ae_header_id
                            , NULL temp_line_num
                            , ael.ae_header_id
                            , gll.ledger_id
                            , gll.currency_code gll_currency_code
                            , NULL AS Product_Category
                            , NULL AS Item
                            , NULL AS Item_Description
                            , NULL AS Location
                            , NULL AS Location_Description
                            , NULL AS PO_Number
                       FROM   gl_import_references gir
                            , gl_je_batches gjb
                            , gl_je_headers geh
                            , gl_je_lines gel
                            , gl_ledgers gll
                            , xla_ae_headers aeh
                            , xla_ae_lines ael
                            , xla_transaction_entities xte
                            , hz_parties party
                            , hz_cust_accounts cust
                            , ar_cash_receipts_all cr
                       WHERE  1 = 1
                       AND    geh.je_source = 'Receivables'
                       AND    aeh.je_category_name LIKE '%Receipts'
                       AND    aeh.ledger_id = gll.ledger_id
                       AND    gel.ledger_id = gll.ledger_id
                       AND    gel.ledger_id = ael.ledger_id
                       AND    geh.je_batch_id = gjb.je_batch_id
                       AND    geh.je_header_id = gel.je_header_id
                       AND    gir.je_header_id = gel.je_header_id
                       AND    gir.je_line_num = gel.je_line_num
                       AND    gir.gl_sl_link_id = ael.gl_sl_link_id
                       AND    gir.gl_sl_link_table = ael.gl_sl_link_table
                       AND    aeh.ae_header_id = ael.ae_header_id
                       AND    xte.entity_id = aeh.entity_id
                       AND    xte.application_id = aeh.application_id
                       AND    NVL(xte.source_id_int_1, -99) = cr.cash_receipt_id
                       AND    cr.pay_from_customer = cust.cust_account_id(+)
                       AND    cust.party_id = party.party_id(+)
                       AND    geh.status = 'P'
                       AND    xte.entity_code = 'RECEIPTS'
                       AND    ael.accounting_class_code = 'INTER'
                       AND    aeh.gl_transfer_status_code = 'Y'
                       AND    aeh.accounting_entry_status_code = 'F'
                       AND    (
                                gll.name = :p_ledger_name
                                OR :p_ledger_name IS NULL )
                       AND    geh.period_name IN
                              (
                                     SELECT
                                            period_name
                                     FROM   valid_periods )
                       AND    (
                                geh.je_source IN ( :p_source)
                                OR COALESCE(NULL, :p_source) IS NULL)
                       
                       UNION ALL
                       -----------------------
                       --AR  Receivables
                       -----------------------
                       SELECT
                              /*+ MATERIALIZE PARALLEL(xdl,8) PARALLEL(dist,8) */
                              'AR' line_type
                            , geh.je_source
                            , to_char(geh.posted_Date,'MM/DD/YY') geh_posted_Date
                            , to_char(geh.creation_Date,'MM/DD/YY') geh_creation_Date
                            , gjb.je_batch_id
                            , gjb.created_by batch_created_by
                            , geh.name journal_name
                            , gjb.name batch_name
                            , gjb.description batch_description
                            , geh.posting_acct_seq_value
                            , aeh.je_category_name
                            , geh.period_name
                            , TO_CHAR(ael.accounting_date, 'MM/DD/YY') accounting_date
                            , NVL(party.party_name, gel.attribute1) vendor_customer_name
                            , trx.trx_number transaction_number
                            , trx.trx_date transaction_date
                            , TO_CHAR(trx.creation_date, 'MM/DD/YY') trx_creation_date
                            , trxl.DESCRIPTION line_description
                            , ael.currency_code
                            , geh.je_header_id
                            , gel.je_line_num
                            , gel.description je_line_description
                            , geh.description je_hdr_description
                            , NVL(xdl.unrounded_accounted_dr, (-1) * xdl.unrounded_accounted_cr) accounted_amount
                            , gel.code_combination_id
                            , gll.chart_of_accounts_id
                            , xdl.application_id
                            , xdl.ref_ae_header_id
                            , xdl.temp_line_num
                            , xdl.ae_header_id
                            , gll.ledger_id
                            , gll.currency_code gll_currency_code
                            , NULL AS Product_Category
                            , eitem.item_number AS Item
                            , nvl(eitem.Description, trxl.DESCRIPTION) AS Item_Description
                            , gc.segment4 AS Location
                            , gl_flexfields_pkg.get_description_sql(gc.chart_of_accounts_id, 4, gc.segment4) AS Location_Description
                            , trx.PURCHASE_ORDER AS PO_Number
                       FROM   xla_distribution_links xdl
                            , xla_ae_headers aeh
                            , xla_ae_lines ael
                            , gl_import_references gir
                            , gl_je_lines gel
                            , gl_ledgers gll
                            , gl_je_batches gjb
                            , gl_je_headers geh
                            , ra_cust_trx_line_gl_dist_all dist
                            , ra_customer_trx_all trx
                            , ra_customer_trx_lines_all trxl
                            , hz_parties party
                            , hz_cust_accounts cust
                            , egp_system_items_vl eitem
                            , ar_system_parameters_all sysp
                            , gl_code_combinations GC
                       WHERE  1 = 1
                       AND    dist.cust_trx_line_gl_dist_id(+) = xdl.source_distribution_id_num_1
                       AND    dist.customer_trx_id = trx.customer_trx_id(+)
                       AND    trxl.customer_trx_id(+) = dist.customer_trx_id
                       AND    trxl.customer_trx_line_id(+) = dist.customer_trx_line_id
                       AND    trx.bill_to_customer_id = cust.cust_account_id(+)
                       AND    cust.party_id = party.party_id(+)
                       AND    xdl.ae_header_id = ael.ae_header_id
                       AND    xdl.ae_line_num = ael.ae_line_num
                       AND    xdl.event_id = aeh.event_id
                       AND    aeh.ae_header_id = ael.ae_header_id
                       AND    aeh.ledger_id = gll.ledger_id
                       AND    gel.ledger_id = gll.ledger_id
                       AND    geh.status = 'P'
                       AND    ael.gl_sl_link_id = gir.gl_sl_link_id
                       AND    ael.gl_sl_link_table = gir.gl_sl_link_table
                       AND    geh.je_source = 'Receivables'
                       AND    xdl.source_distribution_type = 'RA_CUST_TRX_LINE_GL_DIST_ALL'
                       AND    gir.je_header_id = gel.je_header_id
                       AND    gir.je_line_num = gel.je_line_num
                       AND    geh.je_header_id = gel.je_header_id
                       AND    gjb.je_batch_id = geh.je_batch_id
                       AND    gel.ledger_id = gll.ledger_id
                       AND    aeh.gl_transfer_status_code = 'Y'
                       AND    aeh.accounting_entry_status_code = 'F'
                       AND    (
                                gll.name = :p_ledger_name
                                OR :p_ledger_name IS NULL )
                       AND    TO_NUMBER(gir.reference_7) = ael.ae_header_id
                       AND    TO_NUMBER(gir.reference_8) = ael.ae_line_num
                       AND    gel.ledger_id = ael.ledger_id
                       AND    trxl.inventory_item_id = eitem.inventory_item_id (+)
                       AND    trxl.org_id = sysp.org_id
                       AND    ael.CODE_COMBINATION_ID = gc.CODE_COMBINATION_ID(+)
                       AND    (
                                trxl.inventory_item_id IS NOT NULL
                                AND sysp.item_validation_org_id = eitem.organization_id )
                       AND    geh.period_name IN
                              (
                                     SELECT
                                            period_name
                                     FROM   valid_periods )
                       AND    (
                                geh.je_source IN ( :p_source)
                                OR COALESCE(NULL, :p_source) IS NULL)
                       
                       UNION ALL
                       -----------------------
                       -- AR Receipts
                       -----------------------
                       SELECT
                              /*+ MATERIALIZE PARALLEL(xdl,8) PARALLEL(dist,8) */
                              'RC' line_type
                            , geh.je_source
                            , to_char(geh.posted_Date,'MM/DD/YY') geh_posted_Date
                            , to_char(geh.creation_Date,'MM/DD/YY') geh_creation_Date
                            , gjb.je_batch_id
                            , gjb.created_by batch_created_by
                            , geh.name journal_name
                            , gjb.name batch_name
                            , gjb.description batch_description
                            , geh.posting_acct_seq_value
                            , aeh.je_category_name
                            , geh.period_name
                            , TO_CHAR(ael.accounting_date, 'MM/DD/YY') accounting_date
                            , NVL(party.party_name, gel.attribute1) vendor_customer_name
                            , cr.receipt_number transaction_number
                            , cr.receipt_date transaction_date
                            , TO_CHAR(cr.creation_date, 'MM/DD/YY') trx_creation_date
                            , ael.description line_description
                            , ael.currency_code
                            , geh.je_header_id
                            , gel.je_line_num
                            , gel.description je_line_description
                            , geh.description je_hdr_description
                            , NVL(xdl.unrounded_accounted_dr, (-1) * xdl.unrounded_accounted_cr) accounted_amount
                            , gel.code_combination_id
                            , gll.chart_of_accounts_id
                            , xdl.application_id
                            , xdl.ref_ae_header_id
                            , xdl.temp_line_num
                            , xdl.ae_header_id
                            , gll.ledger_id
                            , gll.currency_code gll_currency_code
                            , NULL AS Product_Category
                            , NULL AS Item
                            , NULL AS Item_Description
                            , NULL AS Location
                            , NULL AS Location_Description
                            , NULL AS PO_Number
                       FROM   xla_distribution_links xdl
                            , xla_ae_headers aeh
                            , xla_ae_lines ael
                            , gl_import_references gir
                            , gl_je_lines gel
                            , gl_ledgers gll
                            , gl_je_batches gjb
                            , gl_je_headers geh
                            , ar_distributions_all dist
                            , hz_parties party
                            , hz_cust_accounts cust
                            , ar_cash_receipt_history_all crh
                            , ar_cash_receipts_all cr
                       WHERE  1 = 1
                       AND    cr.pay_from_customer = cust.cust_account_id(+)
                       AND    cust.party_id = party.party_id(+)
                       AND    dist.source_table = 'CRH'
                       AND    dist.source_id = crh.cash_receipt_history_id
                       AND    xdl.application_id = 222
                       AND    ael.application_id = 222
                       AND    crh.cash_receipt_id = cr.cash_receipt_id
                       AND    cr.set_of_books_id = aeh.ledger_id
                       AND    crh.event_id IS NOT NULL
                       AND    xdl.ae_header_id = ael.ae_header_id
                       AND    xdl.ae_line_num = ael.ae_line_num
                       AND    xdl.event_id = aeh.event_id
                       AND    aeh.ae_header_id = ael.ae_header_id
                       AND    aeh.ledger_id = gll.ledger_id
                       AND    gel.ledger_id = gll.ledger_id
                       AND    geh.status = 'P'
                       AND    ael.gl_sl_link_id = gir.gl_sl_link_id
                       AND    ael.gl_sl_link_table = gir.gl_sl_link_table
                       AND    geh.je_source = 'Receivables'
                       AND    xdl.source_distribution_type = 'AR_DISTRIBUTIONS_ALL'
                       AND    dist.line_id(+) = xdl.source_distribution_id_num_1
                       AND    gir.je_header_id = gel.je_header_id
                       AND    gir.je_line_num = gel.je_line_num
                       AND    geh.je_header_id = gel.je_header_id
                       AND    gjb.je_batch_id = geh.je_batch_id
                       AND    gel.ledger_id = gll.ledger_id
                       AND    aeh.gl_transfer_status_code = 'Y'
                       AND    aeh.accounting_entry_status_code = 'F'
                       AND    TO_NUMBER(gir.reference_7) = ael.ae_header_id
                       AND    TO_NUMBER(gir.reference_8) = ael.ae_line_num
                       AND    gel.ledger_id = ael.ledger_id
                       AND    aeh.je_category_name = 'Receipts'
                       AND    (
                                gll.name = :p_ledger_name
                                OR :p_ledger_name IS NULL )
                       AND    geh.period_name IN
                              (
                                     SELECT
                                            period_name
                                     FROM   valid_periods )
                       AND    (
                                geh.je_source IN ( :p_source)
                                OR COALESCE(NULL, :p_source) IS NULL)
                       
                       UNION ALL
                       
                       SELECT
                              /*+ MATERIALIZE PARALLEL(xdl,8) PARALLEL(ra,8) */
                              'RA' line_type
                            , geh.je_source
                            , to_char(geh.posted_Date,'MM/DD/YY') geh_posted_Date
                            , to_char(geh.creation_Date,'MM/DD/YY') geh_creation_Date
                            , gjb.je_batch_id
                            , gjb.created_by batch_created_by
                            , geh.name journal_name
                            , gjb.name batch_name
                            , gjb.description batch_description
                            , geh.posting_acct_seq_value
                            , aeh.je_category_name
                            , geh.period_name
                            , TO_CHAR(ael.accounting_date, 'MM/DD/YY') accounting_date
                            , NVL(party.party_name, gel.attribute1) vendor_customer_name
                            , cr.receipt_number transaction_number
                            , trx.trx_date transaction_date
                            , TO_CHAR(trx.creation_date, 'MM/DD/YY') trx_creation_date
                            , nvl(ael.description,trxl.description) line_description
                            , ael.currency_code
                            , geh.je_header_id
                            , gel.je_line_num
                            , gel.description je_line_description
                            , geh.description je_hdr_description
                            , NVL(xdl.unrounded_accounted_dr, (-1) * xdl.unrounded_accounted_cr) accounted_amount
                            , gel.code_combination_id
                            , gll.chart_of_accounts_id
                            , xdl.application_id
                            , xdl.ref_ae_header_id
                            , xdl.temp_line_num
                            , xdl.ae_header_id
                            , gll.ledger_id
                            , gll.currency_code gll_currency_code
                            , NULL AS Product_Category
                            , NULL AS Item
                            , NULL AS Item_Description
                            , NULL AS Location
                            , NULL AS Location_Description
                            , NULL AS PO_Number
                       FROM   xla_distribution_links xdl
                            , xla_ae_headers aeh
                            , xla_ae_lines ael
                            , gl_import_references gir
                            , gl_je_lines gel
                            , gl_ledgers gll
                            , gl_je_batches gjb
                            , gl_je_headers geh
                            , ar_distributions_all dist
                            , ar_receivable_applications_all ra
                            , ra_customer_trx_all trx
                            , RA_CUSTOMER_TRX_LINES_ALL trxl
                            , hz_parties party
                            , hz_cust_accounts cust
                            , ar_cash_receipt_history_all crh
                            , ar_cash_receipts_all cr
                       WHERE  1 = 1
                       AND    cr.pay_from_customer = cust.cust_account_id(+)
                       AND    cust.party_id = party.party_id(+)
                       AND    dist.source_table = 'RA'
                       AND    ra.applied_customer_trx_id = trx.customer_trx_id(+)
                       AND    ra.applied_customer_trx_id = trxl.customer_trx_id(+)
                       AND    ra.APPLIED_CUSTOMER_TRX_LINE_ID = trxl.CUSTOMER_TRX_LINE_ID(+)
                       AND    dist.source_id = ra.receivable_application_id
                       AND    cr.cash_receipt_id(+) = ra.cash_receipt_id
                       AND    xdl.application_id = 222
                       AND    ael.application_id = 222
                       AND    crh.cash_receipt_id = cr.cash_receipt_id
                       AND    cr.set_of_books_id = aeh.ledger_id
                       AND    crh.event_id IS NOT NULL
                       AND    xdl.ae_header_id = ael.ae_header_id
                       AND    xdl.ae_line_num = ael.ae_line_num
                       AND    xdl.event_id = aeh.event_id
                       AND    aeh.ae_header_id = ael.ae_header_id
                       AND    aeh.ledger_id = gll.ledger_id
                       AND    gel.ledger_id = gll.ledger_id
                       AND    geh.status = 'P'
                       AND    ael.gl_sl_link_id = gir.gl_sl_link_id
                       AND    ael.gl_sl_link_table = gir.gl_sl_link_table
                       AND    geh.je_source = 'Receivables'
                       AND    xdl.source_distribution_type = 'AR_DISTRIBUTIONS_ALL'
                       AND    dist.line_id(+) = xdl.source_distribution_id_num_1
                       AND    gir.je_header_id = gel.je_header_id
                       AND    gir.je_line_num = gel.je_line_num
                       AND    geh.je_header_id = gel.je_header_id
                       AND    gjb.je_batch_id = geh.je_batch_id
                       AND    gel.ledger_id = gll.ledger_id
                       AND    aeh.gl_transfer_status_code = 'Y'
                       AND    aeh.accounting_entry_status_code = 'F'
                       AND    TO_NUMBER(gir.reference_7) = ael.ae_header_id
                       AND    TO_NUMBER(gir.reference_8) = ael.ae_line_num
                       AND    gel.ledger_id = ael.ledger_id
                       AND    aeh.je_category_name = 'Receipts'
                       AND    (
                                gll.name = :p_ledger_name
                                OR :p_ledger_name IS NULL )
                       AND    geh.period_name IN
                              (
                                     SELECT
                                            period_name
                                     FROM   valid_periods )
                       AND    (
                                geh.je_source IN ( :p_source)
                                OR COALESCE(NULL, :p_source) IS NULL)
                       
                       UNION ALL
                       -----------------------
                       -- AR MISC Receipts
                       -----------------------
                       SELECT
                              /*+ MATERIALIZE PARALLEL(xdl,8) PARALLEL(msd,8) */
                              'MC' line_type
                            , geh.je_source
                            , to_char(geh.posted_Date,'MM/DD/YY') geh_posted_Date
                            , to_char(geh.creation_Date,'MM/DD/YY') geh_creation_Date
                            , gjb.je_batch_id
                            , gjb.created_by batch_created_by
                            , geh.name journal_name
                            , gjb.name batch_name
                            , gjb.description batch_description
                            , geh.posting_acct_seq_value
                            , aeh.je_category_name
                            , geh.period_name
                            , TO_CHAR(ael.accounting_date, 'MM/DD/YY') accounting_date
                            , NVL(party.party_name, gel.attribute1) vendor_customer_name
                            , cr.receipt_number transaction_number
                            , cr.receipt_date transaction_date
                            , TO_CHAR(cr.creation_date, 'MM/DD/YY') trx_creation_date
                            , ael.description line_description
                            , ael.currency_code
                            , geh.je_header_id
                            , gel.je_line_num
                            , gel.description je_line_description
                            , geh.description je_hdr_description
                            , NVL(xdl.unrounded_accounted_dr, (-1) * xdl.unrounded_accounted_cr) accounted_amount
                            , gel.code_combination_id
                            , gll.chart_of_accounts_id
                            , xdl.application_id
                            , xdl.ref_ae_header_id
                            , xdl.temp_line_num
                            , xdl.ae_header_id
                            , gll.ledger_id
                            , gll.currency_code gll_currency_code
                            , NULL AS Product_Category
                            , NULL AS Item
                            , NULL AS Item_Description
                            , NULL AS Location
                            , NULL AS Location_Description
                            , NULL AS PO_Number
                       FROM   xla_distribution_links xdl
                            , xla_ae_headers aeh
                            , xla_ae_lines ael
                            , gl_import_references gir
                            , gl_je_lines gel
                            , gl_ledgers gll
                            , gl_je_batches gjb
                            , gl_je_headers geh
                            , ar_distributions_all dist
                            , hz_parties party
                            , hz_cust_accounts cust
                            , ar_misc_cash_distributions_all msd
                            , ar_cash_receipts_all cr
                       WHERE  1 = 1
                       AND    cr.pay_from_customer = cust.cust_account_id(+)
                       AND    cust.party_id = party.party_id(+)
                       AND    xdl.application_id = 222
                       AND    ael.application_id = 222
                       AND    dist.source_id = msd.misc_cash_distribution_id
                       AND    msd.cash_receipt_id = cr.cash_receipt_id
                       AND    cr.set_of_books_id = aeh.ledger_id
                       AND    xdl.ae_header_id = ael.ae_header_id
                       AND    xdl.ae_line_num = ael.ae_line_num
                       AND    xdl.event_id = aeh.event_id
                       AND    msd.event_id = aeh.event_id
                       AND    msd.event_id IS NOT NULL
                       AND    aeh.ae_header_id = ael.ae_header_id
                       AND    aeh.ledger_id = gll.ledger_id
                       AND    gel.ledger_id = gll.ledger_id
                       AND    ael.gl_sl_link_id = gir.gl_sl_link_id
                       AND    ael.gl_sl_link_table = gir.gl_sl_link_table
                       AND    xdl.source_distribution_type = 'AR_DISTRIBUTIONS_ALL'
                       AND    gir.je_header_id = gel.je_header_id
                       AND    gir.je_line_num = gel.je_line_num
                       AND    geh.je_header_id = gel.je_header_id
                       AND    gjb.je_batch_id = geh.je_batch_id
                       AND    gel.ledger_id = gll.ledger_id
                       AND    TO_NUMBER(gir.reference_7) = ael.ae_header_id
                       AND    TO_NUMBER(gir.reference_8) = ael.ae_line_num
                       AND    gel.ledger_id = ael.ledger_id
                       AND    geh.status = 'P'
                       AND    aeh.gl_transfer_status_code = 'Y'
                       AND    aeh.accounting_entry_status_code = 'F'
                       AND    geh.je_source = 'Receivables'
                       AND    aeh.je_category_name = 'Misc Receipts'
                       AND    cr.TYPE = 'MISC'
                       AND    dist.source_table = 'MCD'
                       AND    (
                                gll.name = :p_ledger_name
                                OR :p_ledger_name IS NULL )
                       AND    geh.period_name IN
                              (
                                     SELECT
                                            period_name
                                     FROM   valid_periods )
                       AND    (
                                geh.je_source IN ( :p_source)
                                OR COALESCE(NULL, :p_source) IS NULL)
                       
                       UNION ALL
                       -----------------------
                       --FA
                       -----------------------
                       SELECT
                              /*+ MATERIALIZE PARALLEL(xdl,8) PARALLEL(fth,8) */
                              'FA' line_type
                            , geh.je_source
                            , to_char(geh.posted_Date,'MM/DD/YY') geh_posted_Date
                            , to_char(geh.creation_Date,'MM/DD/YY') geh_creation_Date
                            , gjb.je_batch_id
                            , gjb.created_by batch_created_by
                            , geh.name journal_name
                            , gjb.name batch_name
                            , gjb.description batch_description
                            , geh.posting_acct_seq_value
                            , aeh.je_category_name
                            , geh.period_name
                            , TO_CHAR(ael.accounting_date, 'MM/DD/YY') accounting_date
                            , NVL(TO_CHAR(fth.asset_id), gel.attribute1) vendor_customer_name
                            , TO_CHAR(fth.transaction_header_id) transaction_number
                            , fth.transaction_date_entered transaction_date
                            , TO_CHAR(fth.creation_date, 'MM/DD/YY') trx_creation_date
                            , ael.description line_description
                            , ael.currency_code
                            , geh.je_header_id
                            , gel.je_line_num
                            , gel.description je_line_description
                            , geh.description je_hdr_description
                            , NVL(xdl.unrounded_accounted_dr, (-1) * xdl.unrounded_accounted_cr) accounted_amount
                            , gel.code_combination_id
                            , gll.chart_of_accounts_id
                            , xdl.application_id
                            , xdl.ref_ae_header_id
                            , xdl.temp_line_num
                            , xdl.ae_header_id
                            , gll.ledger_id
                            , gll.currency_code gll_currency_code
                            , NULL AS Product_Category
                            , NULL AS Item
                            , NULL AS Item_Description
                            , NULL AS Location
                            , NULL AS Location_Description
                            , NULL AS PO_Number
                       FROM   xla_distribution_links xdl
                            , xla_ae_headers aeh
                            , xla_ae_lines ael
                            , gl_import_references gir
                            , gl_je_lines gel
                            , gl_ledgers gll
                            , gl_je_batches gjb
                            , gl_je_headers geh
                            , fa_transaction_headers fth
                       WHERE  1 = 1
                       AND    xdl.accounting_line_code LIKE 'FA%'
                       AND    geh.je_source = 'Assets'
                       AND    fth.transaction_header_id(+) = xdl.source_distribution_id_num_1
                       AND    xdl.ae_header_id = ael.ae_header_id
                       AND    xdl.ae_line_num = ael.ae_line_num
                       AND    xdl.event_id = aeh.event_id
                       AND    aeh.ae_header_id = ael.ae_header_id
                       AND    aeh.ledger_id = gll.ledger_id
                       AND    gel.ledger_id = gll.ledger_id
                       AND    geh.status = 'P'
                       AND    ael.gl_sl_link_id = gir.gl_sl_link_id
                       AND    ael.gl_sl_link_table = gir.gl_sl_link_table
                       AND    gir.je_header_id = gel.je_header_id
                       AND    gir.je_line_num = gel.je_line_num
                       AND    geh.je_header_id = gel.je_header_id
                       AND    gjb.je_batch_id = geh.je_batch_id
                       AND    aeh.gl_transfer_status_code = 'Y'
                       AND    aeh.accounting_entry_status_code = 'F'
                       AND    (
                                gll.name = :p_ledger_name
                                OR :p_ledger_name IS NULL )
                       AND    gel.ledger_id = ael.ledger_id
                       AND    geh.period_name IN
                              (
                                     SELECT
                                            period_name
                                     FROM   valid_periods )
                       AND    (
                                geh.je_source IN ( :p_source)
                                OR COALESCE(NULL, :p_source) IS NULL)
                       
                       UNION ALL
                       -----------------------
                       --Cash Management
                       -----------------------
                       SELECT
                              /*+ MATERIALIZE PARALLEL(xdl,8) PARALLEL(cet,8) */
                              'CM' line_type
                            , geh.je_source
                            , to_char(geh.posted_Date,'MM/DD/YY') geh_posted_Date
                            , to_char(geh.creation_Date,'MM/DD/YY') geh_creation_Date
                            , gjb.je_batch_id
                            , gjb.created_by batch_created_by
                            , geh.name journal_name
                            , gjb.name batch_name
                            , gjb.description batch_description
                            , geh.posting_acct_seq_value
                            , aeh.je_category_name
                            , geh.period_name
                            , TO_CHAR(ael.accounting_date, 'MM/DD/YY') accounting_date
                            , NVL(cet.attribute1, gel.attribute1) vendor_customer_name
                            , TO_CHAR(cet.transaction_id) transaction_number
                            , cet.transaction_date transaction_date
                            , TO_CHAR(cet.creation_date, 'MM/DD/YY') trx_creation_date
                            , ael.description line_description
                            , ael.currency_code
                            , geh.je_header_id
                            , gel.je_line_num
                            , gel.description je_line_description
                            , geh.description je_hdr_description
                            , NVL(xdl.unrounded_accounted_dr, (-1) * xdl.unrounded_accounted_cr) accounted_amount
                            , gel.code_combination_id
                            , gll.chart_of_accounts_id
                            , xdl.application_id
                            , xdl.ref_ae_header_id
                            , xdl.temp_line_num
                            , xdl.ae_header_id
                            , gll.ledger_id
                            , gll.currency_code gll_currency_code
                            , NULL AS Product_Category
                            , NULL AS Item
                            , NULL AS Item_Description
                            , gcc.segment4 AS Location
                            , gl_flexfields_pkg.get_description_sql(gcc.chart_of_accounts_id, 4, gcc.segment4) AS Location_Description
                            , NULL AS PO_Number
                       FROM   xla_distribution_links xdl
                            , xla_ae_headers aeh
                            , xla_ae_lines ael
                            , gl_import_references gir
                            , gl_je_lines gel
                            , gl_code_combinations gcc
                            , gl_ledgers gll
                            , gl_je_batches gjb
                            , gl_je_headers geh
                            , ce_external_transactions cet
                       WHERE  1 = 1
                       AND    xdl.accounting_line_code LIKE 'EXT%'
                       AND    geh.je_source = 'Cash Management'
                       AND    cet.transaction_id(+) = xdl.source_distribution_id_num_1
                       AND    xdl.ae_header_id = ael.ae_header_id
                       AND    xdl.ae_line_num = ael.ae_line_num
                       AND    xdl.event_id = aeh.event_id
                       AND    aeh.ae_header_id = ael.ae_header_id
                       AND    aeh.ledger_id = gll.ledger_id
                       AND    gel.ledger_id = gll.ledger_id
                       AND    geh.status = 'P'
                       AND    ael.gl_sl_link_id = gir.gl_sl_link_id
                       AND    ael.gl_sl_link_table = gir.gl_sl_link_table
                       AND    gir.je_header_id = gel.je_header_id
                       AND    gir.je_line_num = gel.je_line_num
                       AND    geh.je_header_id = gel.je_header_id
                       AND    gjb.je_batch_id = geh.je_batch_id
                       AND    (
                                gll.name = :p_ledger_name
                                OR :p_ledger_name IS NULL )
                       AND    aeh.gl_transfer_status_code = 'Y'
                       AND    aeh.accounting_entry_status_code = 'F'
                       AND    gel.ledger_id = ael.ledger_id
                       AND    geh.period_name IN
                              (
                                     SELECT
                                            period_name
                                     FROM   valid_periods )
                       AND    (
                                geh.je_source IN ( :p_source)
                                OR COALESCE(NULL, :p_source) IS NULL)
                       
                       UNION ALL
                       -----------------------
                       --Non Subledger(Costing,Receipting)
                       -----------------------
                       SELECT
                              /*+ MATERIALIZE PARALLEL(xdl,8) PARALLEL(xal,8) PARALLEL(gel,8) */
                              'GL' line_type
                            , geh.je_source
                            , to_char(geh.posted_Date,'MM/DD/YY') geh_posted_Date
                            , to_char(geh.creation_Date,'MM/DD/YY') geh_creation_Date
                            , gjb.je_batch_id
                            , gjb.created_by batch_created_by
                            , geh.name journal_name
                            , gjb.name batch_name
                            , gjb.description batch_description
                            , geh.posting_acct_seq_value
                            , geh.je_category je_category_name
                            , geh.period_name
                            , TO_CHAR(gel.effective_date, 'MM/DD/YY') accounting_date
                            , gel.attribute1 vendor_customer_name
                            , xte.transaction_number transaction_number
                            , xe.transaction_date transaction_date
                            , null trx_creation_date
                            , nvl(gel.description,xal.description) line_description
                            , geh.currency_code
                            , geh.je_header_id
                            , gel.je_line_num
                            , gel.description je_line_description
                            , geh.description je_hdr_description
                            , NVL(xdl.unrounded_accounted_dr, (-1) * xdl.unrounded_accounted_cr) accounted_amount
                            , gel.code_combination_id
                            , gll.chart_of_accounts_id
                            , 5
                            , 5
                            , 5
                            , 5
                            , geh.ledger_id
                            , gll.currency_code gll_currency_code
                            , cst_item.CategoryName AS Product_Category
                            , cst_item.item_number AS Item
                            , cst_item.DESCRIPTION AS Item_Description
                            , gc.segment4 AS Location
                            , gl_flexfields_pkg.get_description_sql(gc.chart_of_accounts_id, 4, gc.segment4) AS Location_Description
                            , NULL AS PO_Number
                       FROM   xla_transaction_entities xte
                            , xla_events xe
                            , xla_ae_headers xah
                            , xla_ae_lines xal
                            , xla_distribution_links xdl
                            , gl_import_references gir
                            , gl_je_lines gel
                            , gl_je_headers geh
                            , gl_je_batches gjb
                            , gl_ledgers gll
                            , gl_code_combinations GC
                            , cst_item
                       WHERE  1 = 1
                       AND    cst_item.transaction_number(+) = xte.transaction_number
                       AND    xe.entity_id = xte.entity_id
                       AND    xah.event_id = xe.event_id
                       AND    xah.ledger_id = gll.ledger_id
                       AND    xah.ae_header_id = xal.ae_header_id
                       AND    xal.ae_header_id = xdl.ae_header_id
                       AND    xal.ae_line_num = xdl.ae_line_num
                       AND    xal.gl_sl_link_id = gir.gl_sl_link_id
                       AND    gir.je_header_id = gel.je_header_id
                       AND    gir.je_line_num = gel.je_line_num
                       AND    gel.ledger_id = gll.ledger_id
                       AND    gel.je_header_id = geh.je_header_id
                       AND    geh.je_batch_id = gjb.je_batch_id
                       AND    geh.status = 'P'
                       AND    gel.code_combination_id = gc.code_combination_id
                       AND    (
                                gll.name = :p_ledger_name
                                OR :p_ledger_name IS NULL )
                       AND    geh.je_source NOT IN ('Receivables'
                                                  , 'Cash Management')
                       AND    (
                                (
                                  geh.je_source = 'Payables'
                                  AND gjb.name LIKE 'Reverses%')
                                OR (
                                  geh.je_source = 'Assets'
                                  AND gjb.name LIKE 'Reverses%')
                                OR (
                                  geh.je_source != 'Payables'
                                  AND geh.je_source != 'Assets') )
                       AND    geh.period_name IN
                              (
                                     SELECT
                                            period_name
                                     FROM   valid_periods )
                       AND    (
                                geh.je_source IN ( :p_source)
                                OR COALESCE(NULL, :p_source) IS NULL)
                       --Conversion and Reverses
                       
                       UNION ALL
                       
                       SELECT
                              /*+ MATERIALIZE PARALLEL(gel,8) PARALLEL(geh,8) */
                              'GL' line_type
                            , geh.je_source
                            , to_char(geh.posted_date, 'MM/DD/YY') geh_posted_date
                            , to_char(geh.creation_date, 'MM/DD/YY') geh_creation_date
                            , gjb.je_batch_id
                            , gjb.created_by batch_created_by
                            , geh.name journal_name
                            , gjb.name batch_name
                            , gjb.description batch_description
                            , geh.posting_acct_seq_value
                            , geh.je_category je_category_name
                            , geh.period_name
                            , to_char(gel.effective_date, 'MM/DD/YY') accounting_date
                            , gel.attribute1 vendor_customer_name
                            , NULL transaction_number
                            , NULL transaction_date
                            , NULL trx_creation_date
                            , gel.description line_description
                            , geh.currency_code
                            , geh.je_header_id
                            , gel.je_line_num
                            , gel.description je_line_description
                            , geh.description je_hdr_description
                            , nvl(gel.accounted_dr, 0) - nvl(gel.accounted_cr, 0) accounted_amount
                            , gel.code_combination_id
                            , gll.chart_of_accounts_id
                            , 5
                            , 5
                            , 5
                            , 5
                            , geh.ledger_id
                            , gll.currency_code gll_currency_code
                            , NULL AS Product_Category
                            , NULL AS Item
                            , NULL AS Item_Description
                            , NULL AS Location
                            , NULL AS Location_Description
                            , NULL AS PO_Number
                       FROM   gl_je_lines gel
                            , gl_je_headers geh
                            , gl_je_batches gjb
                            , gl_ledgers gll
                            , gl_je_sources gjs
                       WHERE  gel.je_header_id = geh.je_header_id
                       AND    geh.je_batch_id = gjb.je_batch_id
                       AND    gel.ledger_id = gll.ledger_id
                       AND    geh.status = 'P'
                       AND    geh.je_source = gjs.je_source_name
                       AND    geh.je_source NOT IN ( 'Cash Management' )
                       AND    (
                                (
                                  geh.je_source = 'Payables'
                                  AND gjb.name LIKE 'Reverses%' )
                                OR (
                                  geh.je_source = 'Assets'
                                  AND gjb.name LIKE 'Reverses%' )
                                OR (
                                  geh.je_source = 'Receivables'
                                  AND gjb.name LIKE 'Reverses%' )
                                OR (
                                  gjs.user_je_source_name = 'Conversion' )
                                OR (
                                  gjs.user_je_source_name = 'Manual' ) )
                       AND    geh.period_name IN
                              (
                                     SELECT
                                            period_name
                                     FROM   valid_periods )
                       AND    (
                                geh.je_source IN ( :p_source)
                                OR COALESCE(NULL, :p_source) IS NULL)
                       /* currency conversion adjustment */
                       UNION ALL
                       
                       -- SELECT
                              -- *
                       -- FROM   (
                                     select
                                            /*+ MATERIALIZE PARALLEL(gb_tr,8) PARALLEL(gb,8) */
                                            'CURRADJ' line_type
                                          , 'Adjustment' je_source
                                          , to_char(sysdate,'MM/DD/YY') geh_posted_Date
                                          , to_char(sysdate,'MM/DD/YY') geh_creation_Date
                                          , null je_batch_id
                                          , null batch_created_by
                                          , 'ADJ-'
                                            ||gcc.segment1
                                            ||'-'
                                            ||gcc.segment2 journal_name
                                          , 'ADJ-'
                                            ||gcc.segment1
                                            ||'-'
                                            ||gcc.segment2 batch_name
                                          , null batch_description
                                          , null posting_acct_seq_value
                                          , 'Adjustment' je_category_name
                                          , gb.period_name
                                          , to_char(glp.end_date,'MM/DD/YY') acct_date_disp
                                          , 'Currency Conversion Adj'
                                          , null transaction_number
                                          , glp.end_date transaction_date
                                          , TO_CHAR(glp.end_date, 'MM/DD/YY') transaction_cr_Date
                                          , 'ADJ-'
                                            ||gcc.segment1
                                            ||'-'
                                            ||gcc.segment2 line_description
                                          , gb.currency_code
                                          , null je_header_id
                                          , null je_line_num
                                          , 'ADJ-'
                                            ||gcc.segment1
                                            ||'-'
                                            ||gcc.segment2 je_hdr_description
                                          , 'ADJ-'
                                            ||gcc.segment1
                                            ||'-'
                                            ||gcc.segment2 je_line_description
                                          , round(( (gb_tr.period_net_dr-gb_tr.period_net_cr)-((gb.period_net_dr-gb.period_net_cr) * (
                                              case
                                              when
                                                gcc.segment2 LIKE '1%'
                                                OR gcc.segment2 LIKE '2%'
                                                OR gcc.segment2 LIKE '3%'
                                              then
                                                (
                                                       SELECT
                                                              conversion_rate
                                                       FROM   gl_daily_rates gdr
                                                       WHERE  gdr.from_currency = gb.currency_code
                                                              AND gdr.to_currency = 'USD'
                                                              AND conversion_type = 'Corporate'
                                                              AND conversion_date = glp.end_date)
                                              when
                                                gcc.segment2 LIKE '4%'
                                                OR gcc.segment2 LIKE '5%'
                                                OR gcc.segment2 LIKE '6%'
                                                OR gcc.segment2 LIKE '7%'
                                                OR gcc.segment2 LIKE '8%'
                                                OR gcc.segment2 LIKE '9%'
                                              then
                                                (
                                                       select
                                                              round(gdr.conversion_rate,5)
                                                       from   gl_daily_conversion_types gdct
                                                            , gl_daily_rates gdr
                                                            , gl_periods gp1
                                                       where  gdct.user_conversion_type = 'Period Average'
                                                              and gdct.conversion_type = gdr.conversion_type
                                                              and gdr.conversion_date = gp1.end_date
                                                              and gp1.period_name = gb.period_name
                                                              and gdr.from_currency = gb.currency_code
                                                              AND gdr.to_currency = 'USD')
                                              else
                                                1
                                              end)) ),2) accounted_amount
                                          , gcc.code_combination_id
                                          , gcc.chart_of_accounts_id
                                          , 99,99
                                          , 99,99
                                          , gl.ledger_id
                                          , 'USD'
                                          , NULL AS Product_Category
                                          , NULL AS Item
                                          , NULL AS Item_Description
                                          , NULL AS Location
                                          , NULL AS Location_Description
                                          , NULL AS PO_Number
                                     from   gl_balances gb_tr
                                          , gl_balances gb
                                          , gl_code_combinations gcc
                                          , gl_translation_rates gtr
                                          , gl_periods glp
                                          , gl_ledgers gl
                                     where  gb_tr.translated_flag = 'Y'
                                     and    gb_tr.ledger_id = gb.ledger_id
                                     and    gb_tr.period_name = gb.period_name
                                     and    gb_tr.code_combination_id = gb.code_combination_id
                                     and    gb.translated_flag is null
                                     and    gtr.to_currency_code = 'USD'
                                     and    gtr.period_name = gb.period_name
                                     and    gtr.set_of_books_id = gb.ledger_id
                                     and    gb.code_combination_id = gcc.code_combination_id
                                     and    gb.period_name = glp.period_name
                                     and    gb.ledger_id = gl.ledger_id
                                     AND    (
                                              gl.name = :p_ledger_name
                                              OR :p_ledger_name IS NULL )
                                     AND    gb.period_name IN
                                            (
                                                   SELECT
                                                          period_name
                                                   FROM   valid_periods ) 
												   /* )A
                       WHERE  1=1
                       AND    (
                                a.je_source IN ( :p_source)
                                OR COALESCE ( NULL, :p_source) IS NULL) */
                       
                       UNION ALL
                       
                       SELECT
                              /*+ MATERIALIZE PARALLEL(xdl,8) PARALLEL(ada,8) */
                              'ADJ' line_type
                            , geh.je_source
                            , to_char(geh.posted_date,'MM/DD/YY') geh_posted_Date
                            , to_char(geh.creation_Date,'MM/DD/YY') geh_creation_Date
                            , gjb.je_batch_id
                            , gjb.created_by batch_created_by
                            , geh.name journal_name
                            , gjb.name batch_name
                            , gjb.description batch_description
                            , geh.posting_acct_seq_value
                            , aeh.je_category_name
                            , geh.period_name
                            , TO_CHAR(ael.accounting_date, 'MM/DD/YY') accounting_date
                            , NVL(party.party_name, gel.attribute1) vendor_customer_name
                            , adj.adjustment_number transaction_number
                            , adj.apply_date transaction_date
                            , TO_CHAR(adj.creation_date, 'MM/DD/YY') trx_creation_date
                            , nvl(ael.description,trxl.description) line_description
                            , ael.currency_code
                            , geh.je_header_id
                            , gel.je_line_num
                            , gel.description je_line_description
                            , geh.description je_hdr_description
                            , NVL(xdl.unrounded_accounted_dr, (-1) * xdl.unrounded_accounted_cr) accounted_amount
                            , gel.code_combination_id
                            , gll.chart_of_accounts_id
                            , xdl.application_id
                            , xdl.ref_ae_header_id
                            , xdl.temp_line_num
                            , xdl.ae_header_id
                            , gll.ledger_id
                            , gll.currency_code gll_currency_code
                            , NULL AS Product_Category
                            , NULL AS Item
                            , NULL AS Item_Description
                            , NULL AS Location
                            , NULL AS Location_Description
                            , NULL AS PO_Number
                       FROM   xla_distribution_links xdl
                            , xla_ae_headers aeh
                            , xla_ae_lines ael
                            , gl_import_references gir
                            , gl_je_lines gel
                            , gl_ledgers gll
                            , gl_je_batches gjb
                            , gl_je_headers geh
                            , ra_customer_trx_all trx
                            , ra_customer_trx_lines_all trxl
                            , hz_parties party
                            , hz_cust_accounts cust
                            , ar_adjustments_all adj
                            , ar_distributions_all ada
                       WHERE  1 = 1
                       AND    (
                                geh.je_source IN ( :p_source)
                                OR COALESCE(NULL, :p_source) IS NULL)
                       AND    trx.customer_trx_id(+) = adj.customer_trx_id
                       AND    adj.customer_trx_id = trxl.customer_trx_id(+)
                       AND    adj.CUSTOMER_TRX_LINE_ID = trxl.CUSTOMER_TRX_LINE_ID(+)
                       AND    xdl.source_distribution_id_num_1 = ada.line_id
                       AND    (
                                ada.source_id = adj.adjustment_id(+))
                       AND    NVL(ada.org_id, -99) = NVL(adj.org_id(+), -99)
                       AND    ada.source_table IN ('ADJ'
                                                 , 'RA')
                       AND    xdl.source_distribution_type = 'AR_DISTRIBUTIONS_ALL'
                       AND    trx.bill_to_customer_id = cust.cust_account_id(+)
                       AND    cust.party_id = party.party_id(+)
                       AND    xdl.ae_header_id = ael.ae_header_id
                       AND    xdl.ae_line_num = ael.ae_line_num
                       AND    xdl.event_id = aeh.event_id
                       AND    aeh.ae_header_id = ael.ae_header_id
                       AND    aeh.ledger_id = gll.ledger_id
                       AND    gel.ledger_id = gll.ledger_id
                       AND    ael.gl_sl_link_id = gir.gl_sl_link_id
                       AND    ael.gl_sl_link_table = gir.gl_sl_link_table
                       AND    geh.je_source = 'Receivables'
                       AND    gir.je_header_id = gel.je_header_id
                       AND    gir.je_line_num = gel.je_line_num
                       AND    geh.je_header_id = gel.je_header_id
                       AND    gjb.je_batch_id = geh.je_batch_id
                       AND    gel.ledger_id = gll.ledger_id
                       AND    AEH.GL_TRANSFER_STATUS_CODE = 'Y'
                       AND    AEH.accounting_entry_status_code = 'F'
                       AND    GEH.STATUS = 'P'
                       AND    aeh.je_category_name IN ('Adjustment'
                                                     , 'Credit Memos')
                       AND    (
                                gll.name = :p_ledger_name
                                OR :p_ledger_name IS NULL )
                       AND    TO_NUMBER(gir.reference_7) = ael.ae_header_id
                       AND    TO_NUMBER(gir.reference_8) = ael.ae_line_num
                       AND    gel.ledger_id = ael.ledger_id
                       AND    geh.period_name IN
                              (
                                     SELECT
                                            period_name
                                     FROM   valid_periods ) ) v1
                   , gl_code_combinations gcc
                   , je_source_lkp jsl
                   , je_category_lkp jcl
                   , latest_approver la
              WHERE  1 = 1
              AND    v1.code_combination_id = gcc.code_combination_id
              AND    gcc.chart_of_accounts_id = v1.chart_of_accounts_id
                     -- CHANGED: LEFT (outer) JOIN replaces correlated scalar subquery to gl_je_sources
              AND    jsl.je_source_name(+) = v1.je_source
                     -- CHANGED: LEFT (outer) JOIN replaces correlated scalar subquery to gl_je_categories
              AND    jcl.je_category_name(+) = v1.je_category_name
                     -- CHANGED: LEFT (outer) JOIN replaces correlated ROWNUM=1 subquery to gl_je_action_log
              AND    la.je_batch_id(+) = v1.je_batch_id
              AND    (
                       (
                         COALESCE(NULL, :p_acct_from) IS NULL)
                       OR (
                         gcc.segment3 IN ( :p_acct_from)) )
              AND    (
                       (
                         COALESCE(NULL, :p_dept_from) IS NULL)
                       OR (
                         gcc.segment2 IN ( :p_dept_from)) ) )
WHERE  1=1
       -- AND    (
       -- (
       -- COALESCE(NULL, :p_source) IS NULL)
       -- OR (
       -- je_source IN ( :p_source)) )