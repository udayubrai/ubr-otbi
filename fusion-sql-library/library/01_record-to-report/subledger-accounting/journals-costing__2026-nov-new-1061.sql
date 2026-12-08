-- ============================================================
-- REPORT  : Journals Costing (subledger-accounting)
-- MODULE  : 01_record-to-report / subledger-accounting
-- TABLES  : CST_ITEM, CST_TRANSACTIONS, EGP_SYSTEM_ITEMS_VL, GL_CODE_COMBINATIONS, GL_IMPORT_REFERENCES, GL_JE_BATCHES, GL_JE_HEADERS, GL_JE_LINES, GL_LEDGERS, GL_PERIODS, XLA_AE_HEADERS, XLA_AE_LINES, XLA_DISTRIBUTION_LINKS, XLA_EVENTS, XLA_TRANSACTION_ENTITIES
-- PARAMS  : :P_LEDGER_NAME, :P_PERIOD_FROM, :P_PERIOD_TO
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 1061.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : journals, costing
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
WITH CST_Item AS
     (
                     SELECT DISTINCT
                                     I.ITEM_NUMBER
                                   , i.DESCRIPTION
                                   , TXN_SOURCE_REF_DOC_NUMBER transaction_number
                     FROM            cst_transactions          ct
                                   , EGP_SYSTEM_ITEMS_VL       I
                     WHERE           1                    =1
                     AND             ct.inventory_org_id  = i.organization_id
                     AND             ct.inventory_item_id = i.inventory_item_id)
SELECT
       'GL' line_type
     , geh.je_source
     , to_char(geh.posted_Date,'MM/DD/YY')   geh_posted_Date
     , to_char(geh.creation_Date,'MM/DD/YY') geh_creation_Date
     , gjb.je_batch_id
     , gjb.created_by  batch_created_by
     , geh.name        journal_name
     , gjb.name        batch_name
     , gjb.description batch_description
     , geh.posting_acct_seq_value
     , geh.je_category je_category_name
     , geh.period_name
     , TO_CHAR(gel.effective_date, 'MM/DD/YY') accounting_date
     , gel.attribute1                          vendor_customer_name
     , xte.transaction_number                  transaction_number
     , xe.transaction_date                     transaction_date
     , null                                    trx_creation_date
     , nvl(gel.description,xal.description)    line_description
     , geh.currency_code
     , geh.je_header_id
     , gel.je_line_num
     , gel.description                                                    je_line_description
     , geh.description                                                    je_hdr_description
     , NVL(xdl.unrounded_accounted_dr, (-1) * xdl.unrounded_accounted_cr) accounted_amount
     , gel.code_combination_id
     , gll.chart_of_accounts_id
     , geh.ledger_id
     , gll.currency_code gll_currency_code
       -- ADDED on 25-May-2026
     , NULL                                                                           AS Product_Category
     , CST_Item.item_number                                                           AS Item
     , CST_Item.DESCRIPTION                                                           AS Item_Description
     , gc.segment4                                                                    AS Location
     , gl_flexfields_pkg.get_description_sql(gc.chart_of_accounts_id, 4, gc.segment4) AS Location_Description
     , NULL                                                                           AS PO_Number
FROM   xla_transaction_entities                                                       xte
     , xla_events                                                                     xe
     , xla_ae_headers                                                                 xah
     , xla_ae_lines                                                                   xal
     , xla_distribution_links                                                         xdl
     , gl_import_references                                                           gir
     , gl_je_lines                                                                    gel
     , gl_je_headers                                                                  geh
     , gl_je_batches                                                                  gjb
     , gl_ledgers                                                                     gll
     , gl_code_combinations                                                           GC --Added on 31 Aug
     , CST_Item
WHERE  1                          = 1
AND    CST_Item.transaction_number= xte.transaction_number
AND    xe.entity_id               = xte.entity_id
AND    xah.event_id               = xe.event_id
AND    xah.ledger_id              = gll.ledger_id
AND    xah.ae_header_id           = xal.ae_header_id
AND    xal.ae_header_id           = xdl.ae_header_id
AND    xal.ae_line_num            = xdl.ae_line_num
AND    xal.gl_sl_link_id          = gir.gl_sl_link_id
AND    gir.je_header_id           = gel.je_header_id
AND    gir.je_line_num            = gel.je_line_num
AND    gel.ledger_id              = gll.ledger_id
AND    gel.je_header_id           = geh.je_header_id
AND    geh.je_batch_id            = gjb.je_batch_id
AND    geh.status                 = 'P'
AND    gel.code_combination_id    =gc.code_combination_id --Added on 31 Aug
       --    AND     gll.ledger_id in (300000007263022)
AND    (
         gll.name = :p_ledger_name
         OR :p_ledger_name IS NULL )
AND    geh.je_source NOT IN ('Receivables'
                           , 'Cash Management')
AND    (
         (
           geh.je_source = 'Payables'
           AND gjb.name  LIKE 'Reverses%')
         OR (
           geh.je_source = 'Assets'
           AND gjb.name  LIKE 'Reverses%')
         OR (
           geh.je_source     != 'Payables'
           AND geh.je_source != 'Assets'))
AND    geh.period_name IN
       (
              SELECT
                     glp.period_name
              FROM   gl_periods glp
              WHERE  glp.start_date >= NVL(
                     (
                            SELECT
                                   glp_from.start_date
                            FROM   gl_periods glp_from
                            WHERE  glp_from.period_name = :p_period_from) ,glp.start_date)
              AND    glp.end_date <= NVL(
                     (
                            SELECT
                                   glp_to.end_date
                            FROM   gl_periods glp_to
                            WHERE  glp_to.period_name = :p_period_to) ,glp.end_date))
       -- AND xte.transaction_number = ''
AND    geh.name='Jul-27 PO Delivery'