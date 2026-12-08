-- ============================================================
-- REPORT  : Journals Accounting (general-ledger)
-- MODULE  : 01_record-to-report / general-ledger
-- TABLES  : AP_CHECKS_ALL, AP_INVOICES_ALL, AR_CASH_RECEIPTS_ALL, FA_ADDITIONS_VL, FND_LOOKUP_VALUES, GL_CODE_COMBINATIONS, GL_IMPORT_REFERENCES, GL_JE_BATCHES, GL_JE_HEADERS, GL_JE_LINES, GL_JE_SOURCES, GL_JE_SOURCES_B, GL_LEDGERS, HZ_CUST_ACCOUNTS, HZ_PARTIES, JE_BATCH_ID, JE_HEADER_ID, JE_SOURCE, POZ_SUPPLIERS, RA_CUSTOMER_TRX_ALL, XLA_AE_HEADERS, XLA_AE_LINES, XLA_EVENTS, XLA_TRANSACTION_ENTITIES
-- PARAMS  : :P_ACCOUNT, :P_COM, :P_CUSTID, :P_FROM_PERIOD, :P_LEDGER, :P_SOURCE, :P_STATUS
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/new 400.sql (last saved 2026-11-13)
-- FAMILY  : none (single query)
-- TAGS    : journals, accounting
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
--Receivables
SELECT
       main.je_source_key "SOURCE OF TRANSACTION"
     , main.j_batch "JE_BATCH"
     , main.je_status
     , main.net_amount
     , main.j_name "TRANSACTION HEADER"
     , main.date_o_tra "EFFECTIVE DATE OF TRANSACTION"
     , main.period_name "ACCOUNTING PERIOD"
     , main.company
     , main.lob "LINE OF BUSINESS"
     , main.department
     , main.account
     , main.location
     , main.pl "PRODUCT LINE"
     , main.intercompany
     , main.future1
     , main.future2
     , main.acc_desc "ACCOUNT DESCRIPTION"
     , main.jl_desc "JE LINE DESCRIPTION"
     , main.cus_id "CUSTOMER ID"
     , main.cus_name "CUSTOMER NAME"
     , main.vendor_id "VENDOR ID"
     , main.vendor_name "VENDOR NAME"
     , main.master_id "MASTER ID"
     , main.master_name "MASTER NAME"
     , main.project_id "PROJECT ID"
     , main.invoice_numberar "INVOICE NUMBER(AR)"
     , main.invoice_numberap "INVOICE NUMBER(AP)"
     , main.doc_name "DOCUMENT NUMBER"
     , main.legacy_je "LEGACY JE #"
     , main.created_by "TRANSACTION CREATED BY"
     , main.currency_code
     , main.Project_Number
     , main.Asset_Number
     , main.Subscription_contract
     , main.Inv_Trx_Number
     , main.CM_Trx_Number
FROM   (
       (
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
                   , gjh.currency_code
                   , NULL AS Project_Number
                   , NULL AS Asset_Number
                   , NULL AS Subscription_contract
                   , NULL AS Inv_Trx_Number
                   , NULL AS CM_Trx_Number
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
              AND    gjs.je_source_name = 'Receivables' )

UNION ALL

(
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
            , acr.receipt_number invoice_numberar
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
            , nvl(acr.created_by, gjh.created_by) created_by
            , gl.name
            , --ledger name for parameters
              '14REC' source
            , gjl.je_line_num
            , nvl(xal.accounted_dr, 0) debit_amount
            , nvl(xal.accounted_cr, 0) credit_amount
            , gjh.posted_date
            , gjh.currency_code
            , NULL AS Project_Number
            , NULL AS Asset_Number
            , NULL AS Subscription_contract
            , NULL AS Inv_Trx_Number
            , NULL AS CM_Trx_Number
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
            , ar_cash_receipts_all acr
            , hz_cust_accounts hca_bill
            , hz_parties hp_bill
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
       AND    xte.source_id_int_1 = acr.cash_receipt_id (+)
       AND    acr.pay_from_customer = hca_bill.cust_account_id (+)
       AND    hp_bill.party_id (+) = hca_bill.party_id
       AND    gjs.je_source_name = 'Receivables'
       AND    nvl(xte.entity_code, 'RECEIPTS') = 'RECEIPTS'
       --AND xte.application_id = 222
)

UNION ALL
--Payables
(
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
            , nvl(poz.segment1, hp1.party_number) vendor_id
            , --supplier number
              nvl(hp.party_name, hp1.party_name) vendor_name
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
                END ) master_name
            , gjl.attribute1 project_id
            , NULL invoice_numberar
            , aia.invoice_num invoice_numberap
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
            , nvl(aia.created_by, gjh.created_by) created_by
            , gl.name
            , --ledger name for parameters
              '2' source
            , gjl.je_line_num
            , nvl(xal.accounted_dr, 0) debit_amount
            , nvl(xal.accounted_cr, 0) credit_amount
            , gjh.posted_date
            , gjh.currency_code
            , NULL AS Project_Number
            , NULL AS Asset_Number
            , NULL AS Subscription_contract
            , NULL AS Inv_Trx_Number
            , NULL AS CM_Trx_Number
       FROM   ap_invoices_all aia
            , xla_transaction_entities xte
            , xla_events xev
            , xla_ae_headers xah
            , xla_ae_lines xal
            , gl_import_references gir
            , gl_je_headers gjh
            , gl_je_lines gjl
            , gl_code_combinations gcc
            , gl_je_sources gjs
            , poz_suppliers poz
            , gl_ledgers gl
            , hz_parties hp
            , hz_parties hp1
            , gl_je_batches gjb
       WHERE  1 = 1
       AND    gcc.code_combination_id = gjl.code_combination_id
       AND    gjh.je_source = gjs.je_source_name
       AND    gjs.je_source_name = 'Payables'
       AND    gjl.je_header_id = gjh.je_header_id
       AND    gjl.je_header_id = gir.je_header_id (+)
       AND    gjl.je_line_num = gir.je_line_num (+)
       AND    gir.gl_sl_link_table = xal.gl_sl_link_table (+)
       AND    gir.gl_sl_link_id = xal.gl_sl_link_id (+)
       AND    xal.ae_header_id = xah.ae_header_id (+)
       AND    xah.entity_id = xte.entity_id (+)
       AND    xah.event_id = xev.event_id (+)
       AND    xte.entity_id = xev.entity_id (+)
       AND    xte.source_id_int_1 = aia.invoice_id (+)
       AND    gl.ledger_id = gjh.ledger_id
       AND    gjh.je_batch_id = gjb.je_batch_id
       AND    xah.je_category_name NOT IN ( 'Payments'
                                          , 'Reconciled Payments' )
       AND    aia.vendor_id = poz.vendor_id (+)
       AND    poz.party_id = hp.party_id (+)
       AND    aia.party_id = hp1.party_id (+) )

UNION ALL

(
          --payments		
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
               , poz.segment1 vendor_id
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
                   END ) master_name
               , gjl.attribute1 project_id
               , NULL invoice_numberar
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
                   END ) legacy_je
               , nvl(aca.created_by, gjh.created_by) created_by
               , gl.name
               , --ledger name for parameters
                 '2' source
               , gjl.je_line_num
               , nvl(xal.accounted_dr, 0) debit_amount
               , nvl(xal.accounted_cr, 0) credit_amount
               , gjh.posted_date
               , gjh.currency_code
               , NULL AS Project_Number
               , NULL AS Asset_Number
               , NULL AS Subscription_contract
               , NULL AS Inv_Trx_Number
               , NULL AS CM_Trx_Number
          FROM   ap_checks_all aca
               , xla_transaction_entities xte
               , xla_events xev
               , xla_ae_headers xah
               , xla_ae_lines xal
               , gl_import_references gir
               , gl_je_headers gjh
               , gl_je_lines gjl
               , gl_code_combinations gcc
               , gl_je_sources gjs
               , poz_suppliers poz
               , gl_ledgers gl
               , hz_parties hp
               , gl_je_batches gjb
          WHERE  1 = 1
          AND    gl.ledger_id = gjh.ledger_id
          AND    gjh.je_batch_id = gjb.je_batch_id
          AND    gjl.je_header_id = gjh.je_header_id
          AND    gjh.je_source = gjs.je_source_name
          AND    gjs.je_source_name = 'Payables'
          AND    gjl.je_header_id = gir.je_header_id
          AND    gjl.je_line_num = gir.je_line_num
          AND    gcc.code_combination_id = gjl.code_combination_id
          AND    gir.gl_sl_link_table = xal.gl_sl_link_table
          AND    gir.gl_sl_link_id = xal.gl_sl_link_id
          AND    xal.ae_header_id = xah.ae_header_id
          AND    xah.je_category_name IN ( 'Payments'
                                         , 'Reconciled Payments' )
          AND    xah.entity_id = xte.entity_id (+)
          AND    xah.event_id = xev.event_id (+)
          AND    xev.entity_id = xte.entity_id (+)
          AND    xte.source_id_int_1 = aca.check_id (+)
          AND    aca.vendor_id = poz.vendor_id (+)
          AND    poz.party_id = hp.party_id (+) )

UNION ALL

(--Reverses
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
               , ( nvl(gjl.accounted_dr, 0) - nvl(gjl.accounted_cr, 0) ) net_amount
               , gjh.rev_je_name j_name
               , to_char(gjh.default_effective_date, 'MM/DD/YYYY') date_o_tra
               , gjh.rev_period_name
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
                     gjh.default_effective_date <= TO_DATE('04-01-2025', 'MM-DD-YYYY')
                   THEN
                     gjl.attribute6
                   ELSE
                     gjl.attribute3
                   END ) master_id
               , (
                   CASE
                   WHEN
                     gjh.default_effective_date <= TO_DATE('04-01-2025', 'MM-DD-YYYY')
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
                     gjh.default_effective_date <= TO_DATE('04-01-2025', 'MM-DD-YYYY')
                   THEN
                     gjl.attribute7
                   ELSE
                     gjl.attribute5
                   END ) doc_name
               , (
                   CASE
                   WHEN
                     gjh.default_effective_date <= TO_DATE('04-01-2025', 'MM-DD-YYYY')
                   THEN
                     gjl.attribute9
                   ELSE
                     gjl.attribute8
                   END ) legacy_je
               , gjh.created_by
               , gl.name
               , --ledger name for parameters
                 'rev16' source
               , gjl.je_line_num
               , NULL debit_amount
               , NULL credit_amount
               , gjh.posted_date
               , gjh.currency_code
               , NULL AS Project_Number
               , NULL AS Asset_Number
               , NULL AS Subscription_contract
               , NULL AS Inv_Trx_Number
               , NULL AS CM_Trx_Number
          FROM   gl_ledgers gl
               , gl_je_batches gjb
               , (
                        SELECT
                               glhr.ledger_id rev_ledger_id
                             , glhr.default_effective_date
                             , glhr.je_batch_id rev_batch_id
                             , glhr.name rev_je_name
                             , glhr.je_header_id rev_header_id
                             , glhr.period_name rev_period_name
                             , glhr.je_source
                             , glhr.posted_date
                             , glhr.currency_code
                             , glhr.created_by
                             , glhr.status
                        FROM   gl_je_headers glho
                             , gl_je_headers glhr
                        WHERE  glho.accrual_rev_je_header_id = glhr.je_header_id
                        AND    glho.accrual_rev_je_header_id IS NOT NULL ) gjh
               , gl_je_lines gjl
               , gl_code_combinations gcc
               , gl_import_references gir
               , xla_ae_headers xah
               , xla_ae_lines xal
               , gl_je_sources gjs
          WHERE  gl.ledger_id = gjh.rev_ledger_id
          AND    gjb.je_batch_id = gjh.rev_batch_id
          AND    gjh.rev_header_id = gjl.je_header_id
          AND    gjl.code_combination_id = gcc.code_combination_id
          AND    gjh.rev_header_id = gir.je_header_id (+)
          AND    gjl.je_line_num = gir.je_line_num (+)
          AND    gir.gl_sl_link_id = xal.gl_sl_link_id (+)
          AND    xal.ae_header_id = xah.ae_header_id (+)
          AND    gjh.je_source = gjs.je_source_name
          AND    gjh.je_source = 'Payables' )

UNION ALL

(
          --asset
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
                 '3' source
               , gjl.je_line_num
               , nvl(xal.accounted_dr, 0) debit_amount
               , nvl(xal.accounted_cr, 0) credit_amount
               , gjh.posted_date
               , gjh.currency_code
               , NULL AS Project_Number
               , fa.asset_number AS Asset_Number
               , NULL AS Subscription_contract
               , NULL AS Inv_Trx_Number
               , NULL AS CM_Trx_Number
          FROM   gl_ledgers gl
               , gl_je_batches gjb
               , gl_je_headers gjh
               , gl_je_lines gjl
               , gl_code_combinations gcc
               , gl_import_references gir
               , xla_ae_headers xah
               , xla_ae_lines xal
               , gl_je_sources gjs
               , fa_additions_vl fa
               , xla_transaction_entities xte
          WHERE  gl.ledger_id = gjh.ledger_id
          AND    gjb.je_batch_id = gjh.je_batch_id
          AND    gjh.je_header_id = gjl.je_header_id
          AND    gjl.code_combination_id = gcc.code_combination_id
          AND    gjh.je_header_id = gir.je_header_id (+)
          AND    gjl.je_line_num = gir.je_line_num (+)
          AND    gir.gl_sl_link_id = xal.gl_sl_link_id (+)
          AND    xal.ae_header_id = xah.ae_header_id (+)
          AND    gjh.je_source = gjs.je_source_name
          AND    gjh.je_source = 'Assets'
          AND    xte.source_id_int_1 = fa.asset_id(+)
          AND    xah.entity_id = xte.entity_id(+)
          AND    xah.application_id = xte.application_id(+) )

UNION ALL

(
          --MANUAL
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
               , ( nvl(gjl.accounted_dr, 0) - nvl(gjl.accounted_cr, 0) ) net_amount
               , gjh.name j_name
               , to_char(gjh.default_effective_date, 'MM/DD/YYYY') date_o_tra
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
                     gjh.default_effective_date <= TO_DATE('04-01-2025', 'MM-DD-YYYY')
                   THEN
                     gjl.attribute6
                   ELSE
                     gjl.attribute3
                   END ) master_id
               , (
                   CASE
                   WHEN
                     gjh.default_effective_date <= TO_DATE('04-01-2025', 'MM-DD-YYYY')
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
                     gjh.default_effective_date <= TO_DATE('04-01-2025', 'MM-DD-YYYY')
                   THEN
                     gjl.attribute7
                   ELSE
                     gjl.attribute5
                   END ) doc_name
               , (
                   CASE
                   WHEN
                     gjh.default_effective_date <= TO_DATE('04-01-2025', 'MM-DD-YYYY')
                   THEN
                     gjl.attribute9
                   ELSE
                     gjl.attribute8
                   END ) legacy_je
               , gjh.created_by
               , gl.name
               , --ledger name for parameters
                 '4' source
               , gjl.je_line_num
               , NULL debit_amount
               , NULL credit_amount
               , gjh.posted_date
               , gjh.currency_code
               , NULL AS Project_Number
               , NULL AS Asset_Number
               , NULL AS Subscription_contract
               , NULL AS Inv_Trx_Number
               , NULL AS CM_Trx_Number
          FROM   gl_ledgers gl
               , gl_je_batches gjb
               , gl_je_headers gjh
               , gl_je_lines gjl
               , gl_code_combinations gcc
               , gl_import_references gir
               , xla_ae_headers xah
               , xla_ae_lines xal
               , gl_je_sources gjs
          WHERE  gl.ledger_id = gjh.ledger_id
          AND    gjb.je_batch_id = gjh.je_batch_id
          AND    gjh.je_header_id = gjl.je_header_id
          AND    gjl.code_combination_id = gcc.code_combination_id
          AND    gjb.je_batch_id = gir.je_batch_id (+)
          AND    gjh.je_header_id = gir.je_header_id (+)
          AND    gjl.je_line_num = gir.je_line_num (+)
          AND    gir.gl_sl_link_id = xal.gl_sl_link_id (+)
          AND    xal.ae_header_id = xah.ae_header_id (+)
          AND    gjh.je_source = gjs.je_source_name
          AND    gjh.je_source = 'Manual' )

UNION ALL

(
          --AutoCopy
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
               , ( nvl(gjl.accounted_dr, 0) - nvl(gjl.accounted_cr, 0) ) net_amount
               , gjh.name j_name
               , to_char(gjh.default_effective_date, 'MM/DD/YYYY') date_o_tra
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
                     gjh.default_effective_date <= TO_DATE('04-01-2025', 'MM-DD-YYYY')
                   THEN
                     gjl.attribute6
                   ELSE
                     gjl.attribute3
                   END ) master_id
               , (
                   CASE
                   WHEN
                     gjh.default_effective_date <= TO_DATE('04-01-2025', 'MM-DD-YYYY')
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
                     gjh.default_effective_date <= TO_DATE('04-01-2025', 'MM-DD-YYYY')
                   THEN
                     gjl.attribute7
                   ELSE
                     gjl.attribute5
                   END ) doc_name
               , (
                   CASE
                   WHEN
                     gjh.default_effective_date <= TO_DATE('04-01-2025', 'MM-DD-YYYY')
                   THEN
                     gjl.attribute9
                   ELSE
                     gjl.attribute8
                   END ) legacy_je
               , gjh.created_by
               , gl.name
               , --ledger name for parameters
                 '5' source
               , gjl.je_line_num
               , NULL debit_amount
               , NULL credit_amount
               , gjh.posted_date
               , gjh.currency_code
               , NULL AS Project_Number
               , NULL AS Asset_Number
               , NULL AS Subscription_contract
               , NULL AS Inv_Trx_Number
               , NULL AS CM_Trx_Number
          FROM   gl_ledgers gl
               , gl_je_batches gjb
               , gl_je_headers gjh
               , gl_je_lines gjl
               , gl_code_combinations gcc
               , gl_import_references gir
               , xla_ae_headers xah
               , xla_ae_lines xal
               , gl_je_sources gjs
          WHERE  gl.ledger_id = gjh.ledger_id
          AND    gjb.je_batch_id = gjh.je_batch_id
          AND    gjh.je_header_id = gjl.je_header_id
          AND    gjl.code_combination_id = gcc.code_combination_id
          AND    gjb.je_batch_id = gir.je_batch_id (+)
          AND    gjh.je_header_id = gir.je_header_id (+)
          AND    gjl.je_line_num = gir.je_line_num (+)
          AND    gir.gl_sl_link_id = xal.gl_sl_link_id (+)
          AND    xal.ae_header_id = xah.ae_header_id (+)
          AND    gjh.je_source = gjs.je_source_name
          AND    gjh.je_source = 'AutoCopy' )

UNION ALL

(
          --Spreedsheet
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
               , ( nvl(gjl.accounted_dr, 0) - nvl(gjl.accounted_cr, 0) ) net_amount
               , gjh.name j_name
               , to_char(gjh.default_effective_date, 'MM/DD/YYYY') date_o_tra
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
                     gjh.default_effective_date <= TO_DATE('04-01-2025', 'MM-DD-YYYY')
                   THEN
                     gjl.attribute6
                   ELSE
                     gjl.attribute3
                   END ) master_id
               , (
                   CASE
                   WHEN
                     gjh.default_effective_date <= TO_DATE('04-01-2025', 'MM-DD-YYYY')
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
                     gjh.default_effective_date <= TO_DATE('04-01-2025', 'MM-DD-YYYY')
                   THEN
                     gjl.attribute7
                   ELSE
                     gjl.attribute5
                   END ) doc_name
               , (
                   CASE
                   WHEN
                     gjh.default_effective_date <= TO_DATE('04-01-2025', 'MM-DD-YYYY')
                   THEN
                     gjl.attribute9
                   ELSE
                     gjl.attribute8
                   END ) legacy_je
               , gjh.created_by
               , gl.name
               , --ledger name for parameters
                 '6' source
               , gjl.je_line_num
               , NULL debit_amount
               , NULL credit_amount
               , gjh.posted_date
               , gjh.currency_code
               , NULL AS Project_Number
               , NULL AS Asset_Number
               , NULL AS Subscription_contract
               , NULL AS Inv_Trx_Number
               , NULL AS CM_Trx_Number
          FROM   gl_ledgers gl
               , gl_je_batches gjb
               , gl_je_headers gjh
               , gl_je_lines gjl
               , gl_code_combinations gcc
               , gl_import_references gir
               , xla_ae_headers xah
               , xla_ae_lines xal
               , gl_je_sources gjs
          WHERE  gl.ledger_id = gjh.ledger_id
          AND    gjb.je_batch_id = gjh.je_batch_id
          AND    gjh.je_header_id = gjl.je_header_id
          AND    gjl.code_combination_id = gcc.code_combination_id
          AND    gjb.je_batch_id = gir.je_batch_id (+)
          AND    gjh.je_header_id = gir.je_header_id (+)
          AND    gjl.je_line_num = gir.je_line_num (+)
          AND    gir.gl_sl_link_id = xal.gl_sl_link_id (+)
          AND    xal.ae_header_id = xah.ae_header_id (+)
          AND    gjh.je_source = gjs.je_source_name
          AND    gjh.je_source = 'Spreadsheet' )

UNION ALL

(
          --Receipt Accounting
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
                 '7' source
               , gjl.je_line_num
               , nvl(xal.accounted_dr, 0) debit_amount
               , nvl(xal.accounted_cr, 0) credit_amount
               , gjh.posted_date
               , gjh.currency_code
               , NULL AS Project_Number
               , NULL AS Asset_Number
               , NULL AS Subscription_contract
               , NULL AS Inv_Trx_Number
               , NULL AS CM_Trx_Number
          FROM   gl_ledgers gl
               , gl_je_batches gjb
               , gl_je_headers gjh
               , gl_je_lines gjl
               , gl_code_combinations gcc
               , gl_import_references gir
               , xla_ae_headers xah
               , xla_ae_lines xal
               , gl_je_sources gjs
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
          AND    gjh.je_source = 'Receipt Accounting' )

UNION ALL

(
          --Cash Management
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
                 '8' source
               , gjl.je_line_num
               , nvl(xal.accounted_dr, 0) debit_amount
               , nvl(xal.accounted_cr, 0) credit_amount
               , gjh.posted_date
               , gjh.currency_code
               , NULL AS Project_Number
               , NULL AS Asset_Number
               , NULL AS Subscription_contract
               , NULL AS Inv_Trx_Number
               , NULL AS CM_Trx_Number
          FROM   gl_ledgers gl
               , gl_je_batches gjb
               , gl_je_headers gjh
               , gl_je_lines gjl
               , gl_code_combinations gcc
               , gl_import_references gir
               , xla_ae_headers xah
               , xla_ae_lines xal
               , gl_je_sources gjs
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
          AND    gjh.je_source = 'Cash Management' )

UNION ALL

(
          --Cost Accounting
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
               , NULL AS Project_Number
               , NULL AS Asset_Number
               , NULL AS Subscription_contract
               , NULL AS Inv_Trx_Number
               , NULL AS CM_Trx_Number
          FROM   gl_ledgers gl
               , gl_je_batches gjb
               , gl_je_headers gjh
               , gl_je_lines gjl
               , gl_code_combinations gcc
               , gl_import_references gir
               , xla_ae_headers xah
               , xla_ae_lines xal
               , gl_je_sources gjs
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
          AND    gjh.je_source = 'Cost Accounting' )

UNION ALL

(
          --Revaluation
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
               , ( nvl(gjl.accounted_dr, 0) - nvl(gjl.accounted_cr, 0) ) net_amount
               , gjh.name j_name
               , to_char(gjh.default_effective_date, 'MM/DD/YYYY') date_o_tra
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
                     gjh.default_effective_date <= TO_DATE('04-01-2025', 'MM-DD-YYYY')
                   THEN
                     gjl.attribute6
                   ELSE
                     gjl.attribute3
                   END ) master_id
               , (
                   CASE
                   WHEN
                     gjh.default_effective_date <= TO_DATE('04-01-2025', 'MM-DD-YYYY')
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
                     gjh.default_effective_date <= TO_DATE('04-01-2025', 'MM-DD-YYYY')
                   THEN
                     gjl.attribute7
                   ELSE
                     gjl.attribute5
                   END ) doc_name
               , (
                   CASE
                   WHEN
                     gjh.default_effective_date <= TO_DATE('04-01-2025', 'MM-DD-YYYY')
                   THEN
                     gjl.attribute9
                   ELSE
                     gjl.attribute8
                   END ) legacy_je
               , gjh.created_by
               , gl.name
               , --ledger name for parameters
                 '10' source
               , gjl.je_line_num
               , NULL debit_amount
               , NULL credit_amount
               , gjh.posted_date
               , gjh.currency_code
               , NULL AS Project_Number
               , NULL AS Asset_Number
               , NULL AS Subscription_contract
               , NULL AS Inv_Trx_Number
               , NULL AS CM_Trx_Number
          FROM   gl_ledgers gl
               , gl_je_batches gjb
               , gl_je_headers gjh
               , gl_je_lines gjl
               , gl_code_combinations gcc
               , gl_import_references gir
               , xla_ae_headers xah
               , xla_ae_lines xal
               , gl_je_sources gjs
          WHERE  gl.ledger_id = gjh.ledger_id
          AND    gjb.je_batch_id = gjh.je_batch_id
          AND    gjh.je_header_id = gjl.je_header_id
          AND    gjl.code_combination_id = gcc.code_combination_id
          AND    gjb.je_batch_id = gir.je_batch_id (+)
          AND    gjh.je_header_id = gir.je_header_id (+)
          AND    gjl.je_line_num = gir.je_line_num (+)
          AND    gir.gl_sl_link_id = xal.gl_sl_link_id (+)
          AND    xal.ae_header_id = xah.ae_header_id (+)
          AND    gjh.je_source = gjs.je_source_name
          AND    gjh.je_source = 'Revaluation' )

UNION ALL

(
          --	GP MESA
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
               , ( nvl(gjl.accounted_dr, 0) - nvl(gjl.accounted_cr, 0) ) net_amount
               , gjh.name j_name
               , to_char(gjh.default_effective_date, 'MM/DD/YYYY') date_o_tra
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
                     gjh.default_effective_date >= TO_DATE('04-01-2025', 'MM-DD-YYYY')
                   THEN
                     gjl.attribute6
                   ELSE
                     gjl.attribute3
                   END ) master_id
               , (
                   CASE
                   WHEN
                     gjh.default_effective_date >= TO_DATE('04-01-2025', 'MM-DD-YYYY')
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
                     gjh.default_effective_date >= TO_DATE('04-01-2025', 'MM-DD-YYYY')
                   THEN
                     gjl.attribute7
                   ELSE
                     gjl.attribute5
                   END ) doc_name
               , (
                   CASE
                   WHEN
                     gjh.default_effective_date >= TO_DATE('04-01-2025', 'MM-DD-YYYY')
                   THEN
                     gjl.attribute9
                   ELSE
                     gjl.attribute8
                   END ) legacy_je
               , gjh.created_by
               , gl.name
               , --ledger name for parameters
                 '11' source
               , gjl.je_line_num
               , NULL debit_amount
               , NULL credit_amount
               , gjh.posted_date
               , gjh.currency_code
               , NULL AS Project_Number
               , NULL AS Asset_Number
               , NULL AS Subscription_contract
               , NULL AS Inv_Trx_Number
               , NULL AS CM_Trx_Number
          FROM   gl_ledgers gl
               , gl_je_batches gjb
               , gl_je_headers gjh
               , gl_je_lines gjl
               , gl_code_combinations gcc
               , gl_import_references gir
               , xla_ae_headers xah
               , xla_ae_lines xal
               , gl_je_sources gjs
          WHERE  gl.ledger_id = gjh.ledger_id
          AND    gjb.je_batch_id = gjh.je_batch_id
          AND    gjh.je_header_id = gjl.je_header_id
          AND    gjl.code_combination_id = gcc.code_combination_id
          AND    gjh.je_header_id = gir.je_header_id (+)
          AND    gjl.je_line_num = gir.je_line_num (+)
          AND    gir.gl_sl_link_id = xal.gl_sl_link_id (+)
          AND    xal.ae_header_id = xah.ae_header_id (+)
          AND    gjh.je_source = gjs.je_source_name
          AND    gjs.user_je_source_name = 'GP MESA' --	GP MESA
)

UNION ALL

(
          --SAP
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
               , ( nvl(gjl.accounted_dr, 0) - nvl(gjl.accounted_cr, 0) ) net_amount
               , gjh.name j_name
               , to_char(gjh.default_effective_date, 'MM/DD/YYYY') date_o_tra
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
                     gjh.default_effective_date <= TO_DATE('04-01-2025', 'MM-DD-YYYY')
                   THEN
                     gjl.attribute6
                   ELSE
                     gjl.attribute3
                   END ) master_id
               , (
                   CASE
                   WHEN
                     gjh.default_effective_date <= TO_DATE('04-01-2025', 'MM-DD-YYYY')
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
                     gjh.default_effective_date <= TO_DATE('04-01-2025', 'MM-DD-YYYY')
                   THEN
                     gjl.attribute7
                   ELSE
                     gjl.attribute5
                   END ) doc_name
               , (
                   CASE
                   WHEN
                     gjh.default_effective_date <= TO_DATE('04-01-2025', 'MM-DD-YYYY')
                   THEN
                     gjl.attribute9
                   ELSE
                     gjl.attribute8
                   END ) legacy_je
               , gjh.created_by
               , gl.name
               , --ledger name for parameters
                 '12' source
               , gjl.je_line_num
               , NULL debit_amount
               , NULL credit_amount
               , gjh.posted_date
               , gjh.currency_code
               , NULL AS Project_Number
               , NULL AS Asset_Number
               , NULL AS Subscription_contract
               , NULL AS Inv_Trx_Number
               , NULL AS CM_Trx_Number
          FROM   gl_ledgers gl
               , gl_je_batches gjb
               , gl_je_headers gjh
               , gl_je_lines gjl
               , gl_code_combinations gcc
               , gl_import_references gir
               , xla_ae_headers xah
               , xla_ae_lines xal
               , gl_je_sources gjs
          WHERE  gl.ledger_id = gjh.ledger_id
          AND    gjb.je_batch_id = gjh.je_batch_id
          AND    gjh.je_header_id = gjl.je_header_id
          AND    gjl.code_combination_id = gcc.code_combination_id
          AND    gjb.je_batch_id = gir.je_batch_id (+)
          AND    gjh.je_header_id = gir.je_header_id (+)
          AND    gjl.je_line_num = gir.je_line_num (+)
          AND    gir.gl_sl_link_id = xal.gl_sl_link_id (+)
          AND    xal.ae_header_id = xah.ae_header_id (+)
          AND    gjh.je_source = gjs.je_source_name
          AND    gjs.je_source_key = 'SAP' --SAP
)

UNION ALL

(
          --T2 GL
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
               , ( nvl(gjl.accounted_dr, 0) - nvl(gjl.accounted_cr, 0) ) net_amount
               , gjh.name j_name
               , to_char(gjh.default_effective_date, 'MM/DD/YYYY') date_o_tra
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
                 ||gl_flexfields_pkg.get_description_sql(gcc.chart_of_accounts_id, 9, gcc.segment9) ) --
				 acc_desc
               , gjl.description jl_desc
               , xal.sr6 cus_id
               , (
                        SELECT
                               hp.party_name
                        FROM   hz_cust_accounts acc
                             , hz_parties hp
                        WHERE  1 = 1
                        AND    xal.sr6 = acc.account_number
                        AND    acc.party_id = hp.party_id ) --
						cus_name
               , NULL vendor_id
               , NULL vendor_name
               , (
                   CASE
                   WHEN
                     gjh.default_effective_date <= TO_DATE('04-01-2025', 'MM-DD-YYYY')
                   THEN
                     gjl.attribute6
                   ELSE
                     gjl.attribute3
                   END ) master_id
               , (
                   CASE
                   WHEN
                     gjh.default_effective_date <= TO_DATE('04-01-2025', 'MM-DD-YYYY')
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
                     gjh.default_effective_date <= TO_DATE('04-01-2025', 'MM-DD-YYYY')
                   THEN
                     gjl.attribute7
                   ELSE
                     gjl.attribute5
                   END ) doc_name
               , (
                   CASE
                   WHEN
                     gjh.default_effective_date <= TO_DATE('04-01-2025', 'MM-DD-YYYY')
                   THEN
                     gjl.attribute9
                   ELSE
                     gjl.attribute8
                   END ) legacy_je
               , gjh.created_by
               , gl.name
               , --ledger name for parameters
                 '13' source
               , gjl.je_line_num
               , NULL debit_amount
               , NULL credit_amount
               , gjh.posted_date
               , gjh.currency_code
               , NULL AS Project_Number
               , NULL AS Asset_Number
               , NULL AS Subscription_contract
               , NULL AS Inv_Trx_Number
               , NULL AS CM_Trx_Number
          FROM   gl_ledgers gl
               , gl_je_batches gjb
               , gl_je_headers gjh
               , gl_je_lines gjl
               , gl_code_combinations gcc
               , gl_import_references gir
               , xla_ae_headers xah
               , xla_ae_lines xal
               , gl_je_sources gjs
          WHERE  gl.ledger_id = gjh.ledger_id
          AND    gjb.je_batch_id = gjh.je_batch_id
          AND    gjh.je_header_id = gjl.je_header_id
          AND    gjl.code_combination_id = gcc.code_combination_id
          AND    gjh.je_header_id = gir.je_header_id (+)
          AND    gjl.je_line_num = gir.je_line_num (+)
          AND    gir.gl_sl_link_id = xal.gl_sl_link_id (+)
          AND    xal.ae_header_id = xah.ae_header_id (+)
          AND    gjh.je_source = gjs.je_source_name
          AND    gjs.je_source_key = 'T2 GL'--T2 GL
) ) main WHERE 1 = 1
       AND (
         (
           coalesce(NULL, :p_ledger) IN nvl('VRRM All Ledgers', NULL) )
         OR (
           main.name IN ( :p_ledger ) ) )
       AND (
         main.je_source_key IN ( :p_source )
         OR least(:p_source) IS NULL )
       AND (
         main.je_status IN ( :p_status )
         OR least(:p_status) IS NULL )
       AND (
         main.period_name IN ( :p_from_period )
         OR least(:p_from_period) IS NULL )
       AND (
         main.account IN ( :p_account )
         OR least(:p_account) IS NULL )
       AND (
         main.company IN ( :p_com )
         OR least(:p_com) IS NULL )
       AND (
         main.cus_id IN ( :p_custid )
         OR least(:p_custid) IS NULL ) ORDER BY main.account, main.je_line_num ASC