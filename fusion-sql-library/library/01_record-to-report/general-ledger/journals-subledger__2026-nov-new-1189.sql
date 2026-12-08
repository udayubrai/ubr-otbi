-- ============================================================
-- REPORT  : Journals Subledger (general-ledger)
-- MODULE  : 01_record-to-report / general-ledger
-- TABLES  : CST_TRANSACTIONS, EGP_CATEGORIES_VL, EGP_SYSTEM_ITEMS_VL, GL_CODE_COMBINATIONS, GL_IMPORT_REFERENCES, GL_JE_ACTION_LOG, GL_JE_BATCHES, GL_JE_CATEGORIES, GL_JE_HEADERS, GL_JE_LINES, GL_JE_SOURCES, GL_LEDGERS, GL_PERIODS, PO_CATEGORY, PO_LINES_ALL, PO_SYSTEM_PARAMETERS_ALL, XLA_AE_HEADERS, XLA_AE_LINES, XLA_DISTRIBUTION_LINKS, XLA_EVENTS, XLA_TRANSACTION_ENTITIES
-- PARAMS  : :P_LEDGER_NAME, :P_PERIOD_FROM, :P_PERIOD_TO, :P_SOURCE
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 1189.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : journals, subledger
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
WITH valid_periods AS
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
                          WHERE  glp_to.period_name = :p_period_to), glp.end_date) )
   , -- ===== CTE: je_source_lkp =====
     je_source_lkp AS
     (
            SELECT
                   /*+ MATERIALIZE */
                   je_source_name
                 , user_je_source_name
            FROM   gl_je_sources )
   , je_category_lkp AS
     (
            SELECT
                   /*+ MATERIALIZE */
                   je_category_name
                 , user_je_category_name
            FROM   gl_je_categories )
   , latest_approver AS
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
            WHERE  rn = 1 )
   , po_category AS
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
            AND    POL.PRC_BU_ID = POSP.PRC_BU_ID )
   , cst_item AS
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
                            
                            , geh.ledger_id
                            , gll.currency_code gll_currency_code
                            -- , cst_item.CategoryName AS Product_Category
                            -- , cst_item.item_number AS Item
                            -- , cst_item.DESCRIPTION AS Item_Description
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
                            -- , cst_item
                       WHERE  1 = 1
                       -- AND    cst_item.transaction_number(+) = xte.transaction_number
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
                       -- AND    geh.je_source NOT IN ('Receivables'
                                                  -- , 'Cash Management')
                       -- AND    (
                                -- (
                                  -- geh.je_source = 'Payables'
                                  -- AND gjb.name LIKE 'Reverses%')
                                -- OR (
                                  -- geh.je_source = 'Assets'
                                  -- AND gjb.name LIKE 'Reverses%')
                                -- OR (
                                  -- geh.je_source != 'Payables'
                                  -- AND geh.je_source != 'Assets') )
                       AND    geh.period_name IN
                              (
                                     SELECT
                                            period_name
                                     FROM   valid_periods )
                       AND    (
                                geh.je_source IN ( :p_source)
                                OR COALESCE(NULL, :p_source) IS NULL)