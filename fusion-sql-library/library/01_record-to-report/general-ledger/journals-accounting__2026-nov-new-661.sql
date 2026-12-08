-- ============================================================
-- REPORT  : Journals Accounting (general-ledger)
-- MODULE  : 01_record-to-report / general-ledger
-- TABLES  : FND_LOOKUP_VALUES, FUN_ALL_BUSINESS_UNITS_V, GL_CODE_COMBINATIONS, GL_IMPORT_REFERENCES, GL_JE_BATCHES, GL_JE_HEADERS, GL_JE_LINES, GL_JE_SOURCES_B, GL_LEDGERS, HZ_CUST_ACCOUNTS, HZ_PARTIES, RA_BATCH_SOURCES_ALL, RA_CUSTOMER_TRX_ALL, XLA_AE_HEADERS, XLA_AE_LINES, XLA_EVENTS, XLA_TRANSACTION_ENTITIES
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 661.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : journals, accounting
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
                   , nvl(hca_bill.account_number, xal.sr6) cus_id
                   , nvl(hp_bill.party_name,(
                            SELECT
                                   hp.party_name
                            FROM   hz_cust_accounts acc
                                 , hz_parties hp
                            WHERE  1 = 1
                            AND    xal.sr6 = acc.account_number
                            AND    acc.party_id = hp.party_id )) cus_name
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
                   , trx.trx_number invoice_numberar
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
                   , nvl(trx.created_by, gjh.created_by) created_by
                   , gl.name
                   , --ledger name for parameters
                     '1' source
                   , gjl.je_line_num
                   , nvl(xal.accounted_dr, 0) debit_amount
                   , nvl(xal.accounted_cr, 0) credit_amount
                   , gjh.posted_date
                   , xal.currency_code
                   , NULL asset_number
                   , --Added by sagar on 29-jan-2026
                     NULL cash_management_transaction_number
                   , --Added by sagar on 2-feb-2026
                     (
                            SELECT
                                   trx.ct_reference
                            FROM   ra_batch_sources_all rbs
                            WHERE  rbs.batch_source_seq_id = trx.batch_source_seq_id
                            AND    rbs.name IN ( 'CONTRACT INVOICES'
                                               , 'CONTRACT INTERNAL INVOICES' ) ) project_contract_num
                   , --Added by sagar on 03-feb-2026
                     (
                            SELECT
                                   trx.ct_reference
                            FROM   ra_batch_sources_all rbs
                            WHERE  rbs.batch_source_seq_id = trx.batch_source_seq_id
                            AND    rbs.name IN ( 'Oracle DOO Integrated Subscriptions'
                                               , 'ORA_Subscriptions' ) ) subscription_contract_num
                   , --Added by sagar on 03-feb-2026
                     NULL inv_transaction_number --Added by sagar on 04-feb-2026
                     --,gcc.CONCATENATED_SEGMENTS
                   , NULL AS transaction_number
                   , BU.BU_NAME AS Business_Unit
                   , xal.ACCOUNTING_CLASS_CODE
                   , NULL AS Asset_book
                   , NULL AS COST_ORG_NAME
                   , NVL(XAL.ENTERED_DR,gjl.ENTERED_DR) AS Entered_debit_amount
                   , NVL(XAL.ENTERED_CR,gjl.ENTERED_CR) AS Entered_credit_amount
              FROM   gl_je_headers gjh
                   , gl_je_batches gjb
                   , gl_je_sources_b gjs
                   , gl_je_lines gjl
                   , gl_code_combinations gcc
                   , gl_ledgers gl
                   , gl_import_references imp
                   , xla_ae_lines xal
                   , xla_ae_headers xah
                   , xla_events xe
                   , xla_transaction_entities xte
                   , ra_customer_trx_all trx
                   , hz_cust_accounts hca_bill
                   , hz_parties hp_bill
                   , FUN_ALL_BUSINESS_UNITS_V BU
              WHERE  1 = 1
              AND    gjh.je_batch_id = gjb.je_batch_id
              AND    gjh.je_source = gjs.je_source_name
              AND    gjh.je_header_id = gjl.je_header_id
              AND    gjl.code_combination_id = gcc.code_combination_id
              AND    gjh.ledger_id = gl.ledger_id
              AND    gjl.je_header_id = imp.je_header_id (+)
              AND    gjl.je_line_num = imp.je_line_num (+)
              AND    imp.gl_sl_link_id = xal.gl_sl_link_id (+)
              AND    imp.gl_sl_link_table = xal.gl_sl_link_table (+)
              AND    xal.application_id = xah.application_id (+)
              AND    xal.ae_header_id = xah.ae_header_id (+)
              AND    xah.application_id = xe.application_id (+)
              AND    xah.event_id = xe.event_id (+)
              AND    xe.application_id = xte.application_id (+)
              AND    xe.entity_id = xte.entity_id (+)
              AND    xte.source_id_int_1 = trx.customer_trx_id (+)
              AND    trx.bill_to_customer_id = hca_bill.cust_account_id (+)
              AND    hp_bill.party_id (+) = hca_bill.party_id
              AND    xte.entity_code <> 'RECEIPTS'
              AND    gjs.je_source_name = 'Receivables'
              AND    trx.ORG_ID = BU.BU_ID(+)
			  AND gjb.name='Receivables A 3561402000003 3561401 N'
			  -- AND gjh.CURRENCY_CODE!= 'USD'
			  and gjh.name ='Mar-26 Sales Invoices'