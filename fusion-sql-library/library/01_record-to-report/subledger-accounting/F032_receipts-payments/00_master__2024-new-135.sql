-- ============================================================
-- REPORT  : Receipts Payments (subledger-accounting)
-- MODULE  : 01_record-to-report / subledger-accounting
-- TABLES  : AR_CASH_RECEIPTS_ALL, AR_PAYMENT_SCHEDULES_ALL, FUN_ALL_BUSINESS_UNITS_V, GL_CODE_COMBINATIONS, GL_LEDGERS, HZ_CUST_ACCOUNTS, HZ_PARTIES, XLA_AE_HEADERS, XLA_AE_LINES, XLA_EVENTS, XLA_TRANSACTION_ENTITIES
-- PARAMS  : :P_AS_OF_DATE
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 135.sql (last saved 2025-07-28)
-- FAMILY  : F032 (master)
-- TAGS    : receipts, payments
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
WITH ragcc AS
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
                                     , xah.gl_transfer_status_code
                             FROM
                                       xla_transaction_entities xte
                                     , xla_events               xev
                                     , xla_ae_headers           xah
                                     , xla_ae_lines             xal
                                     , gl_code_combinations     gcc
                                     , GL_ledgers               gl
                             WHERE
                                       1                    = 1
                                       AND xev.entity_id    = xte.entity_id
                                       AND xah.event_id     = xev.event_id
                                       AND xah.ae_header_id = xal.ae_header_id
                                       -- AND xah.je_category_name IN ('Sales Invoices'
                                       -- ,'Receipts'
                                       -- ,'Credit Memos'
                                       -- ,'Debit Memos')
                                       ---AND xah.gl_transfer_status_code = 'Y'
                                       AND xah.ledger_id             = xal.ledger_id
                                       AND xal.accounting_class_code = 'RECEIVABLE'
                                       AND xal.code_combination_id   = gcc.code_combination_id
                                       AND xev.EVENT_NUMBER          = '1'
                                       AND xah.ledger_id             = gl.ledger_id
                                       -- AND GL.name IN (:p_ledger)
                                       AND name IN ( 'METCO MX PL MXN'
                                                  ,'TTI MEX PL MXN' )
                   )
            WHERE
                   rownumber = 1
     ) ----Jumpstart
   , argcc AS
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
   , ARCASH AS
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
                                       AND xah.ledger_id        = xal.ledger_id
                                       AND xal.accounting_class_code IN ('UNAPP')
                                       AND xal.code_combination_id = gcc.code_combination_id
                                       AND XTE.ENTITY_CODE         = 'RECEIPTS'
                                       AND xah.ledger_id           = gl.ledger_id
                                       -- AND GL.name      IN (:p_ledger)
                                       AND name IN ( 'METCO MX PL MXN'
                                                  ,'TTI MEX PL MXN' )
                   )
                   -- AND gcc.segment2 IN ('120159')
                   -- AND gcc.segment1 IN ('200')
            WHERE
                   rownumber = 1
     )
 , ARUNID AS
        (
                SELECT
                        *
                FROM
                        (
                                SELECT
                                        xte.source_id_int_1
                                      , ROW_NUMBER() OVER
                                                          (
                                                                  PARTITION BY source_id_int_1
                                                                  ORDER BY gl_sl_link_id ASC
                                                          )
                                        AS rownumber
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
                                      , xla_events xev
                                      , xla_ae_headers xah
                                      , xla_ae_lines xal
                                      , gl_code_combinations gcc
                                      , GL_ledgers gl
                                WHERE
                                        1                    = 1
                                AND     xev.entity_id        = xte.entity_id
                                AND     xah.event_id         = xev.event_id
                                AND     xah.ae_header_id     = xal.ae_header_id
                                AND     xah.je_category_name = 'Receipts'
                                AND     xah.ledger_id        = xal.ledger_id
                                AND     xal.accounting_class_code IN ('UNID')
                                AND     xal.code_combination_id = gcc.code_combination_id
                                AND     XTE.ENTITY_CODE         = 'RECEIPTS'
                                AND     xah.ledger_id           = gl.ledger_id
                                        -- AND GL.name      IN (:p_ledger)
                                AND     name IN ( 'METCO MX PL MXN'
                                              ,'TTI MEX PL MXN' ) )
                        -- AND gcc.segment2 IN ('120159')
                        -- AND gcc.segment1 IN ('200')
                WHERE
                        rownumber = 1 )

select * from (
                                
                              SELECT
                                        NULL Transaction_Type_Name
                                      , hp.party_name party_name
                                      , hc.account_number Customer_Number
                                      , NULL due_date
                                        -- , NULL                     PARTY_SITE_NUMBER
                                      , NULL SALESREP_ID
                                      , NULL Rep
                                      , NULL Sales
                                      , NULL Email_SM
                                      , NULL Milestone1
                                      , NULL Milestone2
                                      , NULL Milestone3
                                      , NULL Milestone4
                                      , NULL Milestone5
                                      , NULL Payment_Terms
                                      , NULL gl_date
                                      , NULL total_days
                                      , NULL Transaction_Date
                                      , acr.receipt_number Transaction_Number
                                      , NULL purchase_order
                                      , acr.currency_code invoice_currency_code
                                      , NVL(acr.exchange_rate, 1) exchange_rate
                                      , aps.amount_due_original amount_due_original
									  , amount_applied
									  , AMOUNT_DUE_REMAINING
                                      , NULL amount_adjusted
                                      , NULL CM_Amount
                                      , NULL CASH_Amount
                                      , SUM(aps.AMOUNT_DUE_REMAINING+ NVL(amount_applied,0)) amt_due_remaining
                                      , NULL Orig_Sys_Bill_To_Cust_Ref
                                      , NULL Orig_Sys_Bill_to_Cus_Add_Ref
                                      , NULL Orig_Sys_Ship_to_Cus_Acc_Ref
                                      , NULL Orig_Ship_Cus_Acc_Add_Ref
                                      , bu.bu_name
                                      , argcc.segment1
                                      , argcc.segment2
                                      , argcc.segment3
                                      , argcc.segment4
                                      , argcc.segment5
                                      , argcc.segment6
                                      , argcc.segment7
                                      , argcc.Name
                                      ,'UNAPP' col
                                FROM
                                        ar_cash_receipts_all acr
                                      , ar_payment_schedules_all aps
                                      , hz_cust_accounts hc
                                      , hz_parties hp
                                      , fun_all_business_units_v bu
                                      , ARCASH argcc
                                WHERE
                                        1 = 1
                                AND     acr.set_of_books_id IN
                                        (
                                                SELECT
                                                        ledger_id
                                                FROM
                                                        gl_ledgers
                                                WHERE
                                                        -- name IN (:P_LEDGER)
                                                        name IN ( 'METCO MX PL MXN'
                                                              ,'TTI MEX PL MXN' ) )
                                AND     aps.CASH_RECEIPT_ID = acr.cash_receipt_id
                                AND     acr.STATUS IN ('UNAPP')
                                AND     aps.gl_date_closed    > :p_as_of_date
                                AND     aps.gl_date           <= :p_as_of_date
                                AND     acr.pay_from_customer = hc.cust_account_id
                                AND     hc.STATUS             = 'A'
                                AND     hp.party_id           = hc.party_id
                                AND     bu.bu_id(+)           = acr.org_id
                                AND     acr.cash_receipt_id   = argcc.source_id_int_1
                                GROUP BY
                                        hp.party_name
                                      , hc.account_number
                                      , acr.receipt_number
                                      , acr.currency_code
                                      , NVL(acr.exchange_rate, 1)
                                      , bu.bu_name
                                      , argcc.segment1
                                      , argcc.segment2
                                      , argcc.segment3
                                      , argcc.segment4
                                      , argcc.segment5
                                      , argcc.segment6
                                      , argcc.segment7
                                      , argcc.Name 
									  , aps.amount_due_original
									  , amount_applied
									  , AMOUNT_DUE_REMAINING
									  
								
								)
								where Transaction_Number in ( '0099394','8335183')