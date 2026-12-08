-- ============================================================
-- REPORT  : Journals Assets (subledger-accounting)
-- MODULE  : 01_record-to-report / subledger-accounting
-- TABLES  : CST_COST_ORGS_V, CST_TRANSACTIONS, FND_LOOKUP_VALUES, GL_CODE_COMBINATIONS, GL_IMPORT_REFERENCES, GL_JE_BATCHES, GL_JE_HEADERS, GL_JE_LINES, GL_JE_SOURCES, GL_LEDGERS, HZ_CUST_ACCOUNTS, HZ_PARTIES, XLA_AE_HEADERS, XLA_AE_LINES, XLA_DISTRIBUTION_LINKS, XLA_EVENTS, XLA_TRANSACTION_ENTITIES
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 653.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : journals, assets
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
       gjs.je_source_key
     , gjb.name j_batch
     , (
              SELECT
                     s.meaning
              FROM   fnd_lookup_values s
              WHERE  1 = 1
              AND    gjh.status = s.lookup_code
              AND    s.lookup_type = 'JL_INQ_STATUS'
              AND    s.language = userenv('lang') ) je_status
     , ( coalesce(xal.accounted_dr, gjl.accounted_dr, 0) - coalesce(xal.accounted_cr, gjl.accounted_cr, 0) ) net_amount
     , gjh.name j_name
     , to_char(xal.accounting_date, 'MM/DD/YYYY') date_o_tra
     , gjh.period_name
     , gcc.segment1 "COMPANY"
     , gcc.segment2 lob
     , gcc.segment3 "DEPARTMENT"
     , gcc.segment4 "ACCOUNT"
     , gcc.segment5 "LOCATION"
     , gcc.segment6 pl
     , gcc.segment7 "INTERCOMPANY"
     , gcc.segment8 future1
     , gcc.segment9 future2
     , ( gl_flexfields_pkg.get_description_sql(gcc.chart_of_accounts_id, 1, gcc.segment1)
       ||'-'
       ||gl_flexfields_pkg.get_description_sql(gcc.chart_of_accounts_id, 2, gcc.segment2)
       ||'-'
       ||gl_flexfields_pkg.get_description_sql(gcc.chart_of_accounts_id, 3, gcc.segment3)
       ||'-'
       ||gl_flexfields_pkg.get_description_sql(gcc.chart_of_accounts_id, 4, gcc.segment4)
       ||'-'
       ||gl_flexfields_pkg.get_description_sql(gcc.chart_of_accounts_id, 5, gcc.segment5)
       ||'-'
       ||gl_flexfields_pkg.get_description_sql(gcc.chart_of_accounts_id, 6, gcc.segment6)
       ||'-'
       ||gl_flexfields_pkg.get_description_sql(gcc.chart_of_accounts_id, 7, gcc.segment7)
       ||'-'
       ||gl_flexfields_pkg.get_description_sql(gcc.chart_of_accounts_id, 8, gcc.segment8)
       ||'-'
       ||gl_flexfields_pkg.get_description_sql(gcc.chart_of_accounts_id, 9, gcc.segment9) ) acc_desc
     , gjl.description jl_desc
     , xal.sr6 cus_id
     , (
              SELECT
                     hp.party_name
              FROM   hz_cust_accounts acc
                   , hz_parties hp
              WHERE  1 = 1
              AND    xal.sr6 = acc.account_number
              AND    acc.party_id = hp.party_id ) cus_name
     , NULL vendor_id
     , NULL vendor_name
     , (
         CASE
         WHEN
           xal.accounting_date <= TO_DATE('04-01-2025', 'MM-DD-YYYY')
         THEN
           gjl.attribute6
         ELSE
           gjl.attribute3
         END ) master_id
     , (
         CASE
         WHEN
           xal.accounting_date <= TO_DATE('04-01-2025', 'MM-DD-YYYY')
         THEN
           gjl.attribute5
         ELSE
           gjl.attribute4
         END ) master_name
     , gjl.attribute1 project_id
     , NULL invoice_numberar
     , NULL invoice_numberap
     , (
         CASE
         WHEN
           xal.accounting_date <= TO_DATE('04-01-2025', 'MM-DD-YYYY')
         THEN
           gjl.attribute7
         ELSE
           gjl.attribute5
         END ) doc_name
     , (
         CASE
         WHEN
           xal.accounting_date <= TO_DATE('04-01-2025', 'MM-DD-YYYY')
         THEN
           gjl.attribute9
         ELSE
           gjl.attribute8
         END ) legacy_je
     , gjh.created_by
     , gl.name
     , --ledger name for parameters
       '9' source
     , gjl.je_line_num
     , nvl(xal.accounted_dr, 0) debit_amount
     , nvl(xal.accounted_cr, 0) credit_amount
     , gjh.posted_date
     , gjh.currency_code
     , NULL asset_number
     , --Added by sagar on 29-jan-2026
       NULL cash_management_transaction_number
     , --Added by sagar on 2-feb-2026
       NULL project_contract_num
     , --Added by sagar on 03-feb-2026
       NULL subscription_contract_num
     , --Added by sagar on 03-feb-2026
       (
              SELECT
                     xte.transaction_number
              FROM   xla_events xe
                   , xla_transaction_entities xte
              WHERE  1 = 1
              AND    xah.event_id = xe.event_id
              AND    xah.application_id = xe.application_id
              AND    xe.entity_id = xte.entity_id
              AND    xe.application_id = xte.application_id ) inv_transaction_number
     , NULL AS Transaction_number
     , NULL AS Business_Unit
     , xal.ACCOUNTING_CLASS_CODE
     , NULL AS Asset_book
     , xdl.source_distribution_id_num_1
     , CCOP.COST_ORG_NAME
FROM   gl_ledgers gl
     , gl_je_batches gjb
     , gl_je_headers gjh
     , gl_je_lines gjl
     , gl_code_combinations gcc
     , gl_import_references gir
     , xla_ae_headers xah
     , xla_ae_lines xal
     , gl_je_sources gjs
     ,
       ----------------Added by sagar on 2-feb-2026-----------------------
       xla_distribution_links xdl
     , cst_transactions CT
     , CST_COST_ORGS_V CCOP
WHERE  gl.ledger_id = gjh.ledger_id
AND    gjb.je_batch_id = gjh.je_batch_id
AND    gjh.je_header_id = gjl.je_header_id
AND    gjl.code_combination_id = gcc.code_combination_id
AND    gjb.je_batch_id = gir.je_batch_id (+)
AND    gjh.je_header_id = gir.je_header_id (+)
AND    gjl.je_line_num = gir.je_line_num (+)
AND    gir.gl_sl_link_id = xal.gl_sl_link_id (+)
AND    xal.code_combination_id (+) = gcc.code_combination_id
AND    xal.ae_header_id = xah.ae_header_id (+)
AND    gjh.je_source = gjs.je_source_name
AND    gjh.je_source = 'Cost Accounting'
AND    xal.ae_header_id = xdl.ae_header_id
AND    xal.ae_line_num = xdl.ae_line_num
AND    xdl.source_distribution_id_num_1=ct.transaction_id(+)
AND    ct.COST_ORG_ID = ccop.COST_ORG_ID(+)