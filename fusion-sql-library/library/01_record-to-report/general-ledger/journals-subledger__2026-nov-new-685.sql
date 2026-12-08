-- ============================================================
-- REPORT  : Journals Subledger (general-ledger)
-- MODULE  : 01_record-to-report / general-ledger
-- TABLES  : AP_CHECKS_ALL, GL_CODE_COMBINATIONS, GL_IMPORT_REFERENCES, GL_JE_BATCHES, GL_JE_HEADERS, GL_JE_LINES, GL_JE_SOURCES, GL_LEDGERS, HZ_PARTIES, POZ_SUPPLIERS, XLA_AE_HEADERS, XLA_AE_LINES, XLA_EVENTS, XLA_TRANSACTION_ENTITIES
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 685.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : journals, subledger
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
      /*  gjs.je_source_key
     , gjb.name j_batch
     , (
              SELECT
                     s.meaning
              FROM   fnd_lookup_values s
              WHERE  1             = 1
              AND    gjh.status    = s.lookup_code
              AND    s.lookup_type = 'JL_INQ_STATUS'
              AND    s.language    = userenv('lang') )                                                       je_status
     , ( coalesce(xal.accounted_dr, gjl.accounted_dr, 0) - coalesce(xal.accounted_cr, gjl.accounted_cr, 0) ) net_amount
     , gjh.name                                                                                              j_name
     , to_char(xal.accounting_date, 'MM/DD/YYYY')                                                            date_o_tra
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
     , gjl.description                                                                      jl_desc
     , xal.sr6                                                                              cus_id
     , (
              SELECT
                     hp.party_name
              FROM   hz_cust_accounts acc
                   , hz_parties       hp
              WHERE  1            = 1
              AND    xal.sr6      = acc.account_number
              AND    acc.party_id = hp.party_id ) cus_name
     , poz.segment1                               vendor_id
     , --supplier number
       hp.party_name vendor_name
     , --supplier name
       (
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
         END )                   master_name
     , gjl.attribute1            project_id
     , NULL                      invoice_numberar
     , to_char(aca.check_number) invoice_numberap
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
         END )                             legacy_je
     , nvl(aca.created_by, gjh.created_by) created_by
     , gl.name
     , --ledger name for parameters
       '2' source
     , gjl.je_line_num
     , nvl(xal.accounted_dr, 0) debit_amount
     , nvl(xal.accounted_cr, 0) credit_amount
     , gjh.posted_date
     , xal.currency_code
     , NULL asset_number
     , --Added by sagar on 29-jan-2026
       NULL cash_management_transaction_number
     , --Added by sagar on 2-feb-2026
       NULL project_contract_num
     ,--Added by sagar on 03-feb-2026
       NULL subscription_contract_num
     ,                             --Added by sagar on 03-feb-2026
       NULL inv_transaction_number --Added by sagar on 04-feb-2026
     , NULL AS Transaction_number
     , NULL AS Business_Unit
     , xal.ACCOUNTING_CLASS_CODE
     , NULL                     AS Asset_book
     , NULL                     AS COST_ORG_NAME
     , gjl.ENTERED_DR           AS Entered_debit_amount
     , gjl.ENTERED_CR           AS Entered_credit_amount */
	 xal.*
FROM   ap_checks_all            aca
     , xla_transaction_entities xte
     , xla_events               xev
     , xla_ae_headers           xah
     , xla_ae_lines             xal
     , gl_import_references     gir
     , gl_je_headers            gjh
     , gl_je_lines              gjl
     , gl_code_combinations     gcc
     , gl_je_sources            gjs
     , poz_suppliers            poz
     , gl_ledgers               gl
     , hz_parties               hp
     , gl_je_batches            gjb
WHERE  1                       = 1
AND    gl.ledger_id            = gjh.ledger_id
AND    gjh.je_batch_id         = gjb.je_batch_id
AND    gjl.je_header_id        = gjh.je_header_id
AND    gjh.je_source           = gjs.je_source_name
AND    gjs.je_source_name      = 'Payables'
AND    gjl.je_header_id        = gir.je_header_id
AND    gjl.je_line_num         = gir.je_line_num
AND    gcc.code_combination_id = gjl.code_combination_id
AND    gir.gl_sl_link_table    = xal.gl_sl_link_table
AND    gir.gl_sl_link_id       = xal.gl_sl_link_id
AND    xal.ae_header_id        = xah.ae_header_id
AND    xah.je_category_name IN ( 'Payments'
                               , 'Reconciled Payments' )
AND    xah.entity_id       = xte.entity_id (+)
AND    xah.event_id        = xev.event_id ( +)
AND    xev.entity_id       = xte.entity_id (+)
AND    xte.source_id_int_1 = aca.check_id ( +)
AND    aca.vendor_id       = poz.vendor_id (+)
AND    poz.party_id        = hp.party_id (  +)
AND    gjb.name            ='Payables A 3589808000001 3589807 N'
AND gjh.period_name='Feb-26'