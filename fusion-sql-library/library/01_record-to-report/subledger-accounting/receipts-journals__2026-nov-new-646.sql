-- ============================================================
-- REPORT  : Receipts Journals (subledger-accounting)
-- MODULE  : 01_record-to-report / subledger-accounting
-- TABLES  : AR_CASH_RECEIPTS_ALL, AR_RECEIPT_METHODS, FUN_ALL_BUSINESS_UNITS_V, GL_CODE_COMBINATIONS, GL_IMPORT_REFERENCES, GL_JE_BATCHES, GL_JE_HEADERS, GL_JE_LINES, GL_JE_SOURCES_B, GL_LEDGERS, HZ_CUST_ACCOUNTS, HZ_PARTIES, XLA_AE_HEADERS, XLA_AE_LINES, XLA_EVENTS, XLA_LOOKUPS, XLA_TRANSACTION_ENTITIES
-- PARAMS  : :P_BU_NAME, :P_METHOD_NAME, :P_TRX_FROM_DATE, :P_TRX_TO_DATE
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 646.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : receipts, journals
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
         FUB.BU_NAME AS Business_Unit_Name
       , acr.receipt_number AS receipt_number
       , acr.RECEIPT_DATE
       , ( coalesce(xal.accounted_dr, gjl.accounted_dr, 0) - coalesce(xal.accounted_cr, gjl.accounted_cr, 0) ) net_amount
       , xal.accounting_date accounting_date
       , gjh.period_name
       , gcc.segment1 "COMPANY"
       , gcc.segment2 "lob"
       , gcc.segment3 "DEPARTMENT"
       , gcc.segment4 "ACCOUNT"
       , gcc.segment5 "LOCATION"
       , gcc.segment6 "pl"
       , gcc.segment7 "INTERCOMPANY"
       , gcc.segment8 "Future1"
       , gcc.segment9 "Future2"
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
         ||gcc.segment8
         ||'-'
         ||gcc.segment9 AS CONCAT_Segments
       , nvl(hca_bill.account_number, xal.sr6) cus_id
       , nvl(hp_bill.party_name,(
                SELECT
                       hp.party_name
                FROM   hz_cust_accounts acc
                     , hz_parties hp
                WHERE  1 = 1
                AND    xal.sr6 = acc.account_number
                AND    acc.party_id = hp.party_id )) cus_name
       , gl.name
       , nvl(xal.accounted_dr, 0) debit_amount
       , nvl(xal.accounted_cr, 0) credit_amount
       , NVL (XL1.meaning, xal.accounting_class_code) accounting_class
       , gjh.posted_date
       , XAL.currency_code
       , ARM.NAME RECEIPT_METHOD_NAME
FROM     gl_je_headers gjh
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
       , FUN_ALL_BUSINESS_UNITS_V FUB
       , AR_RECEIPT_METHODS ARM
       , xla_lookups XL1
WHERE    1 = 1
AND      gjh.je_batch_id = gjb.je_batch_id
AND      gjh.je_source = gjs.je_source_name
AND      gjh.je_header_id = gjl.je_header_id
AND      gjl.code_combination_id = gcc.code_combination_id
AND      gjh.ledger_id = gl.ledger_id
AND      gjl.je_header_id = imp.je_header_id (+)
AND      gjl.je_line_num = imp.je_line_num (+)
AND      imp.gl_sl_link_id = xal.gl_sl_link_id (+)
AND      imp.gl_sl_link_table = xal.gl_sl_link_table (+)
AND      xal.application_id = xah.application_id (+)
AND      xal.ae_header_id = xah.ae_header_id (+)
AND      xah.application_id = xe.application_id (+)
AND      xah.event_id = xe.event_id (+)
AND      xe.application_id = xte.application_id (+)
AND      xe.entity_id = xte.entity_id (+)
AND      xte.source_id_int_1 = acr.cash_receipt_id (+)
AND      acr.pay_from_customer = hca_bill.cust_account_id (+)
AND      hp_bill.party_id (+) = hca_bill.party_id
AND      gjs.je_source_name = 'Receivables'
AND      nvl(xte.entity_code, 'RECEIPTS') = 'RECEIPTS'
         -- and    acr.receipt_number='Project_DUMMY_1000062'
AND      FUB.BU_ID = acr.ORG_ID
AND      acr.RECEIPT_METHOD_ID= ARM.RECEIPT_METHOD_ID
AND      XL1.lookup_code(+) = xal.accounting_class_code
AND      XL1.lookup_type(+) = 'XLA_ACCOUNTING_CLASS'
AND      (
           (
             FUB.bu_name ) IN (:P_bu_name)
           OR COALESCE (:P_bu_name,NULL) IS NULL )
AND      (
           (
             ARM.NAME ) IN (:P_Method_name)
           OR COALESCE (:P_Method_name,NULL) IS NULL )
AND      (
           (
             trunc(acr.RECEIPT_DATE)) BETWEEN nvl(:P_TRX_FROM_DATE, trunc(acr.RECEIPT_DATE)) AND nvl(:P_TRX_TO_DATE, trunc(acr.RECEIPT_DATE))
           OR acr.RECEIPT_DATE IS NULL )
order by acr.receipt_number