-- ============================================================
-- REPORT  : Receipts Payments (subledger-accounting)
-- MODULE  : 01_record-to-report / subledger-accounting
-- TABLES  : AR_CASH_RECEIPTS_ALL, AR_PAYMENT_SCHEDULES_ALL, AR_RECEIVABLE_APPLICATIONS_ALL, FUN_ALL_BUSINESS_UNITS_V, GL_CODE_COMBINATIONS, GL_LEDGERS, HZ_CUST_ACCOUNTS, HZ_PARTIES, XLA_AE_HEADERS, XLA_AE_LINES, XLA_EVENTS, XLA_TRANSACTION_ENTITIES
-- PARAMS  : :P_AS_OF_DATE
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 132.sql (last saved 2025-07-28)
-- FAMILY  : F033 (variant)
-- TAGS    : receipts, payments
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
with argcc AS
     (
            SELECT *
            FROM
                   (
                             SELECT
                                       xte.source_id_int_1
                                     , ROW_NUMBER() OVER ( PARTITION BY source_id_int_1 ORDER BY
                                                          gl_sl_link_id ASC ) AS rownumber
                                     , gcc.segment1
                                     , gcc.segment2
                                     , gcc.segment3
                                     , gcc.segment4
                                     , gcc.segment5
                                     , gcc.segment6
                                     , gcc.segment7
                                     , gl.name
                             FROM
                                       xla_transaction_entities xte
                                     , xla_events               xev
                                     , xla_ae_headers           xah
                                     , xla_ae_lines             xal
                                     , gl_code_combinations     gcc
                                     , GL_ledgers               gl
                             WHERE
                                       1                        = 1
                                       AND xev.entity_id        = xte.entity_id
                                       AND xah.event_id         = xev.event_id
                                       AND xah.ae_header_id     = xal.ae_header_id
                                       AND xah.je_category_name = 'Receipts'
                                       -- AND xah.gl_transfer_status_code = 'Y'
                                       AND xah.ledger_id = xal.ledger_id
                                       AND xal.accounting_class_code IN ('ACC')
                                                                       -- ,'UNAPP')
                                       AND xal.code_combination_id = gcc.code_combination_id
                                       AND XTE.ENTITY_CODE         = 'RECEIPTS'
                                       AND xah.ledger_id           = gl.ledger_id
                                       -- AND GL.name IN (:p_ledger)
                                       AND name IN ( 'METCO MX PL MXN'
                                                  ,'TTI MEX PL MXN' )
                   )
            WHERE
                   rownumber = 1
     )
   SELECT
                                   '' "Transaction Type Name"
                                 , hp.party_name
                                 , hc.account_number                          Customer_Number
                                 , TRUNC(TO_DATE(aps.due_date, 'YYYY-MM-DD')) due_date
                                   -- , ''                                        PARTY_SITE_NUMBER
                                 , NULL SALESREP_ID
                                 , NULL Rep
                                 , NULL Sales
                                 , NULL Email_SM
                                 , NULL Milestone1
                                 , NULL Milestone2
                                 , NULL Milestone3
                                 , NULL Milestone4
                                 , NULL Milestone5
                                 , NULL "Payment Terms"
                                 , TRUNC(TO_DATE(aps.gl_date, 'YYYY-MM-DD'))    gl_date
                                 , to_date(TRUNC(:p_as_of_date)) - aps.due_date total_days
                                 , NULL "Transaction Date"
                                 , acr.receipt_number Transaction_Number
                                 ,''                  purchase_order
                                 , aps.invoice_currency_code
                                 , NVL(aps.exchange_rate, 1) exchange_rate
                                 , aps.amount_due_original
                                 , aps.amount_adjusted
                                 , NULL "CM Amount"
                                 , NULL "CASH Amount"
                                 ,( - NVL(
                                           (
                                                  SELECT
                                                         SUM(ara.amount_applied) --,ara.status ,
                                                          --nvl(ara.AMOUNT_APPLIED,0))- sum(nvl(acr1.amount,0) as  On_Account_Amount
                                                  FROM
                                                         ar_cash_receipts_all           acr1
                                                       , AR_RECEIVABLE_APPLICATIONS_ALL ara
                                                  WHERE
                                                         1                        = 1
                                                         AND rownum               = 1
                                                         AND acr1.CASH_RECEIPT_ID = ara.CASH_RECEIPT_ID
                                                         AND acr1.CASH_RECEIPT_ID = acr.cash_receipt_id
                                                         AND ara.status  IN ( 'ACC','UNAPP')
                                                         -- AND ara.STATUS IN ('ACC')
                                                         AND
                                                         (
                                                                (
                                                                       ara.REVERSAL_GL_DATE IS NULL
                                                                )
                                                                OR TRUNC(ara.reversal_GL_DATE) > :p_as_of_date
                                                         )
                                                         AND ara.gl_date <= :p_as_of_date
                                                         
                                          )
                                          , 0) ) amt_due_remaining
                                 , NULL "Orig_Sys_Bill_To_Cust_Ref"
                                 , NULL "Orig_Sys_Bill_to_Cus_Add_Ref"
                                 , NULL "Orig_Sys_Ship_to_Cus_Acc_Ref"
                                 , NULL "Orig_Ship_Cus_Acc_Add_Ref"
                                 , bu.bu_name
                                 , argcc.segment1
                                 , argcc.segment2
                                 , argcc.segment3
                                 , argcc.segment4
                                 , argcc.segment5
                                 , argcc.segment6
                                 , argcc.segment7
                                 , argcc.Name
                                 ,'AR' col
                            FROM
                                   ar_cash_receipts_all     acr
                                 , ar_payment_schedules_all aps
                                 , hz_cust_accounts         hc
                                 , hz_parties               hp
                                 , fun_all_business_units_v bu --Jumpstart
                                 , argcc                       --Jumpstart
                            WHERE
                                   1 = 1
                                  
                                   AND acr.set_of_books_id IN
                                   (
                                          SELECT
                                                 ledger_id
                                          FROM
                                                 gl_ledgers
                                          WHERE
                                                
                                                 name IN ( 'METCO MX PL MXN'
                                                        ,'TTI MEX PL MXN' )
                                   )
                                   AND acr.cash_receipt_id = aps.cash_receipt_id
                                   -- AND acr.status IN ('UNAPP'
                                   -- ,'APP','ACC')
                                   AND aps.gl_date          <= :p_as_of_date
                                   AND aps.gl_date_closed    > :p_as_of_date
                                   AND acr.pay_from_customer = hc.cust_account_id
                                   AND hc.STATUS             = 'A'
                                   AND hp.party_id           = hc.party_id
                                   AND bu.bu_id(+)           = acr.org_id               
                                   AND acr.cash_receipt_id   = argcc.source_id_int_1(+)
								    and acr.receipt_number = '0099394'