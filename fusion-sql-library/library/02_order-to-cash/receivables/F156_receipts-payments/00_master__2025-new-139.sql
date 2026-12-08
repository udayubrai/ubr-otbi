-- ============================================================
-- REPORT  : Receipts Payments (receivables)
-- MODULE  : 02_order-to-cash / receivables
-- TABLES  : AR_ADJUSTMENTS_ALL, AR_CASH_RECEIPTS_ALL, AR_PAYMENT_SCHEDULES_ALL, AR_RECEIVABLE_APPLICATIONS_ALL, DOO_HEADERS_ALL, DOO_HEADERS_EFF_B, FUN_ALL_BUSINESS_UNITS_V, GL_CODE_COMBINATIONS, GL_DATE, GL_LEDGERS, HZ_CUST_ACCOUNTS, HZ_PARTIES, RA_CUST_TRX_TYPES_ALL, RA_CUSTOMER_TRX_ALL, RA_CUSTOMER_TRX_LINES_ALL, RA_TERMS, XLA_AE_HEADERS, XLA_AE_LINES, XLA_EVENTS, XLA_TRANSACTION_ENTITIES
-- PARAMS  : :P_AS_OF_DATE
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2025/new 139.sql@2024-09-24_154701 (last saved 2025-07-28)
-- FAMILY  : F156 (master)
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

SELECT

       segment1                   ENTITY
     , segment2                   ACCOUNT
     , segment3                   COST_CENTER
     , segment5                   INTERCOMPANY
     -- , SUM(amt_due_remaining_new) FUNCTIONAL_AMOUNT
       -- , SUM(amount_due_remaining_USD) FUNCTIONAL_AMOUNT_2
       -- , SUM(amt_due_remaining_new) FUNCTIONAL_AMOUNT_3
     , invoice_currency_code_new FUNCTIONAL_CURRENCY
       -- amt_due_remaining
	   , amt_due_remaining_new
       -- , Customer_Number
       -- , party_name
       -- , Transaction_Number
FROM
       (
              SELECT
                     "Transaction Type Name"
                   , party_name
                   , Customer_Number
                     -- , PARTY_SITE_NUMBER
                   ,"SALESREP_ID"
                   , Rep
                   , Sales
                   , Email_SM
                   , Milestone1
                   , Milestone2
                   , Milestone3
                   , Milestone4
                   , Milestone5
                   ,"Payment Terms"
                   , purchase_order
                   , gl_date
                   , due_date
                   , total_days
                   , CASE
                            WHEN total_days < 1
                                   THEN amt_due_remaining * exchange_rate
                     END "Not Due Amount"
                   , - 1 * "CM Amount" * exchange_rate "CM Amount"
                   , - 1 * "CASH Amount" * exchange_rate "CASH Amount"
                   , CASE
                            WHEN total_days BETWEEN 1 AND 30
                                   THEN amt_due_remaining * exchange_rate
                     END "0 to 30"
                   , CASE
                            WHEN total_days BETWEEN 31 AND 60
                                   THEN amt_due_remaining * exchange_rate
                     END "31 to 60"
                   , CASE
                            WHEN total_days BETWEEN 61 AND 90
                                   THEN amt_due_remaining * exchange_rate
                     END "61 to 90"
                   , CASE
                            WHEN total_days BETWEEN 91 AND 120
                                   THEN amt_due_remaining * exchange_rate
                     END "91 to 120"
                   , CASE
                            WHEN total_days > to_number('120')
                                   THEN amt_due_remaining * exchange_rate
                     END "More than 120"
                   , CASE
                            WHEN total_days BETWEEN 121 AND 150
                                   THEN amt_due_remaining * exchange_rate
                     END "121 to 150"
                   , CASE
                            WHEN total_days > to_number('150')
                                   THEN amt_due_remaining * exchange_rate
                     END "More than 150"
                   ,"Transaction Date"
                   , Transaction_Number
                   , invoice_currency_code
                   , exchange_rate
                   , amount_due_original
                   , amount_adjusted
                   ,(NVL(amount_due_original, '0') + NVL(amount_adjusted, '0')) "Open_amount_adjusted"
                   ,(NVL(amount_due_original, '0') + NVL(amount_adjusted, '0')) * exchange_rate "amount_due_adjusted"
                   , NVL(amt_due_remaining, '0')                 amt_due_remaining
                   , NVL(amt_due_remaining, '0') * exchange_rate amount_due_remaining_USD
                   , bu_name
                   , segment1
                   , segment2
                   , segment3
                   , segment4
                   , segment5
                   , segment6
                   , segment7
                   , col
                   , name
                   , CASE
                            WHEN invoice_currency_code = 'MXN'
                                   THEN NVL(amt_due_remaining, '0')
                                   ELSE NVL(amt_due_remaining, '0') * exchange_rate
                     END amt_due_remaining_new
                   , CASE
                            WHEN invoice_currency_code = 'USD'
                                   THEN 'MXN'
                                   ELSE 'MXN'
                     END invoice_currency_code_new
              FROM
                     (
                            SELECT
                                   RT.NAME "Transaction Type Name"
                                 , hp.party_name
                                 , hc.account_number                          Customer_Number
                                 , TRUNC(TO_DATE(aps.due_date, 'YYYY-MM-DD')) due_date
                                   -- , hps_bill.PARTY_SITE_NUMBER
                                 , NVL(ra.PRIMARY_RESOURCE_SALESREP_ID, NULL) "SALESREP_ID"
                                 , NVL(
                                        (
                                               SELECT
                                                      heb11.Attribute_char1
                                               FROM
                                                      ra_customer_trx_lines_all rl11
                                                    , doo_headers_all           ha11
                                                    , doo_headers_eff_b         heb11
                                               WHERE
                                                      1                                  = 1
                                                      AND ROWNUM                         = 1
                                                      AND ra.customer_trx_id             = rl11.customer_trx_id
                                                      AND rl11.interface_line_attribute1 = TO_CHAR(ha11.order_number)
                                                      --AND ha2.order_type_code = 'SO'
                                                      AND heb11.header_id    = ha11.header_id
                                                      AND heb11.CONTEXT_CODE = 'Sales'
                                       )
                                       , NULL) Rep
                                 , NVL(
                                        (
                                               SELECT
                                                      LISTAGG(T2.SALES_ORDER, ';') WITHIN GROUP ( ORDER BY T2.CUSTOMER_TRX_ID ,T2.SALES_ORDER ) "Sales"
                                               FROM
                                                      (
                                                             SELECT DISTINCT
                                                                    RAL.CUSTOMER_TRX_ID
                                                                  , RAL.SALES_ORDER
                                                             FROM
                                                                    RA_CUSTOMER_TRX_LINES_ALL RAL
                                                             WHERE
                                                                    RAL.CUSTOMER_TRX_ID = ra.customer_trx_id
                                                      )
                                                      T2
                                       )
                                       , NULL) Sales
                                 , NVL(
                                        (
                                               SELECT
                                                      heb9.Attribute_char3
                                               FROM
                                                      ra_customer_trx_lines_all rl9
                                                    , doo_headers_all           ha9
                                                    , doo_headers_eff_b         heb9
                                               WHERE
                                                      1                                 = 1
                                                      AND ROWNUM                        = 1
                                                      AND ra.customer_trx_id            = rl9.customer_trx_id
                                                      AND rl9.interface_line_attribute1 = TO_CHAR(ha9.order_number)
                                                      --AND ha2.order_type_code = 'SO'
                                                      AND heb9.header_id    = ha9.header_id
                                                      AND heb9.CONTEXT_CODE = 'Sales'
                                       )
                                       , NULL) Email_SM
                                 , NVL(
                                        (
                                               SELECT
                                                      heb1.ATTRIBUTE_NUMBER1      ||
                                                      '% at '                     ||
                                                             heb1.ATTRIBUTE_CHAR1 ||
                                                      ', within '                 ||
                                                             ATTRIBUTE_CHAR2
                                               FROM
                                                      ra_customer_trx_lines_all rl1
                                                    , doo_headers_all           ha1
                                                    , doo_headers_eff_b         heb1
                                               WHERE
                                                      1                                 = 1
                                                      AND ROWNUM                        = 1
                                                      AND ra.customer_trx_id            = rl1.customer_trx_id
                                                      AND rl1.interface_line_attribute1 = TO_CHAR(ha1.order_number)
                                                      --AND ha2.order_type_code = 'SO'
                                                      AND heb1.header_id    = ha1.header_id
                                                      AND heb1.CONTEXT_CODE = 'Billing Stage 1'
                                       )
                                       , NULL) Milestone1
                                 , NVL(
                                        (
                                               SELECT
                                                      heb2.ATTRIBUTE_NUMBER1      ||
                                                      '% at '                     ||
                                                             heb2.ATTRIBUTE_CHAR1 ||
                                                      ', within '                 ||
                                                             heb2.ATTRIBUTE_CHAR2
                                               FROM
                                                      ra_customer_trx_lines_all rl2
                                                    , doo_headers_all           ha2
                                                    , doo_headers_eff_b         heb2
                                               WHERE
                                                      1                                 = 1
                                                      AND ROWNUM                        = 1
                                                      AND ra.customer_trx_id            = rl2.customer_trx_id
                                                      AND rl2.interface_line_attribute1 = TO_CHAR(ha2.order_number)
                                                      --AND ha2.order_type_code = 'SO'
                                                      AND heb2.header_id    = ha2.header_id
                                                      AND heb2.CONTEXT_CODE = 'Billing Stage 2'
                                       )
                                       , NULL) Milestone2
                                 , NVL(
                                        (
                                               SELECT
                                                      heb3.ATTRIBUTE_NUMBER1      ||
                                                      '% at '                     ||
                                                             heb3.ATTRIBUTE_CHAR1 ||
                                                      ', within '                 ||
                                                             heb3.ATTRIBUTE_CHAR2
                                               FROM
                                                      ra_customer_trx_lines_all rl3
                                                    , doo_headers_all           ha3
                                                    , doo_headers_eff_b         heb3
                                               WHERE
                                                      1                                 = 1
                                                      AND ROWNUM                        = 1
                                                      AND ra.customer_trx_id            = rl3.customer_trx_id
                                                      AND rl3.interface_line_attribute1 = TO_CHAR(ha3.order_number)
                                                      --AND ha2.order_type_code = 'SO'
                                                      AND heb3.header_id    = ha3.header_id
                                                      AND heb3.CONTEXT_CODE = 'Billing Stage 3'
                                       )
                                       , NULL) Milestone3
                                 , NVL(
                                        (
                                               SELECT
                                                      heb4.ATTRIBUTE_NUMBER1      ||
                                                      '% at '                     ||
                                                             heb4.ATTRIBUTE_CHAR1 ||
                                                      ', within '                 ||
                                                             heb4.ATTRIBUTE_CHAR2
                                               FROM
                                                      ra_customer_trx_lines_all rl4
                                                    , doo_headers_all           ha4
                                                    , doo_headers_eff_b         heb4
                                               WHERE
                                                      1                                 = 1
                                                      AND ROWNUM                        = 1
                                                      AND ra.customer_trx_id            = rl4.customer_trx_id
                                                      AND rl4.interface_line_attribute1 = TO_CHAR(ha4.order_number)
                                                      --AND ha2.order_type_code = 'SO'
                                                      AND heb4.header_id    = ha4.header_id
                                                      AND heb4.CONTEXT_CODE = 'Billing Stage 4'
                                       )
                                       , NULL) Milestone4
                                 , NVL(
                                        (
                                               SELECT
                                                      heb5.ATTRIBUTE_NUMBER1      ||
                                                      '% at '                     ||
                                                             heb5.ATTRIBUTE_CHAR1 ||
                                                      ', within '                 ||
                                                             heb5.ATTRIBUTE_CHAR2
                                               FROM
                                                      ra_customer_trx_lines_all rl5
                                                    , doo_headers_all           ha5
                                                    , doo_headers_eff_b         heb5
                                               WHERE
                                                      1                                 = 1
                                                      AND ROWNUM                        = 1
                                                      AND ra.customer_trx_id            = rl5.customer_trx_id
                                                      AND rl5.interface_line_attribute1 = TO_CHAR(ha5.order_number)
                                                      --AND ha2.order_type_code = 'SO'
                                                      AND heb5.header_id    = ha5.header_id
                                                      AND heb5.CONTEXT_CODE = 'Billing Stage 5'
                                       )
                                       , NULL) Milestone5
                                 , NVL(pt.name, NULL) "Payment Terms"
                                 , TRUNC(TO_DATE(aps.gl_date, 'YYYY-MM-DD'))    gl_date
                                 , to_date(TRUNC(:p_as_of_date)) - aps.due_date total_days
                                 , NVL(TRUNC(ra.trx_date), NULL) "Transaction Date"
                                 , ra.trx_number                Transaction_Number
                                 , NVL(ra.purchase_order, NULL) purchase_order
                                 , aps.invoice_currency_code
                                 , NVL(aps.exchange_rate, 2) exchange_rate
                                 , aps.amount_due_original
                                 , aps.amount_adjusted
                                 , NVL(
                                        (
                                               SELECT
                                                      SUM(app1.amount_applied)
                                               FROM
                                                      ar_receivable_applications_all app1
                                                    , ra_customer_trx_all            rct1
                                                    , ar_payment_schedules_all       ps_cm1
                                               WHERE
                                                      app1.application_type            = 'CM'
                                                      AND app1.applied_customer_trx_id = rct1.customer_trx_id
                                                      AND app1.payment_schedule_id     = ps_cm1.payment_schedule_id
                                                      AND TRUNC(app1.gl_date)         <= :p_as_of_date
                                                      AND rct1.trx_number              = ra.trx_number
                                                      AND ps_cm1.org_id                = ra.org_id
                                       )
                                       , NULL) "CM Amount"
                                 , NVL(
                                        (
                                               SELECT
                                                      SUM(app2.amount_applied)
                                               FROM
                                                      ar_receivable_applications_all app2
                                                    , ar_cash_receipts_all           rcpt2
                                                    , ar_payment_schedules_all       ps_rcpt2
                                                    , ra_customer_trx_all            inv2
                                               WHERE
                                                      app2.application_type                = 'CASH'
                                                      AND app2.applied_customer_trx_id     = inv2.customer_trx_id
                                                      AND app2.cash_receipt_id             = rcpt2.cash_receipt_id
                                                      AND app2.payment_schedule_id         = ps_rcpt2.payment_schedule_id
                                                      AND app2.applied_payment_schedule_id = aps.payment_schedule_id
                                                      AND TRUNC(app2.gl_date)             <= :p_as_of_date
                                                      AND inv2.trx_number                  = aps.trx_number
                                                      AND ps_rcpt2.org_id                  = aps.org_id
                                       )
                                       , NULL) "CASH Amount"
                                 ,
                                   (
                                          CASE RT.NAME
                                                 WHEN 'MT Credit Memo'
                                                        THEN ( aps.amount_due_original + NVL(
                                                                                              (
                                                                                                     SELECT
                                                                                                            SUM(NVL(ara.amount_applied, 0))
                                                                                                     FROM
                                                                                                            ar_receivable_applications_all ara
                                                                                                     WHERE
                                                                                                            1                           = 1
                                                                                                            AND ara.customer_trx_id     = aps.customer_trx_id
                                                                                                            AND ara.payment_schedule_id = aps.payment_schedule_id
                                                                                                            AND (
                                                                                                                   (
                                                                                                                          ara.REVERSAL_GL_DATE IS NULL
                                                                                                                   )
                                                                                                                   OR TRUNC(ara.reversal_GL_DATE) > :p_as_of_date
                                                                                                            )
                                                                                                            AND TRUNC(ara.gl_date) <= :p_as_of_date
                                                                                             )
                                                                                             , 0) + NVL(
                                                                                                         (
                                                                                                                SELECT
                                                                                                                       SUM(NVL(aaa.amount, 0))
                                                                                                                FROM
                                                                                                                       ar_adjustments_all aaa
                                                                                                                WHERE
                                                                                                                       aaa.payment_schedule_id = aps.payment_schedule_id
                                                                                                                       AND aaa.postable        = 'Y'
                                                                                                                       AND aaa.gl_date        <= :p_as_of_date
                                                                                                        )
                                                                                                        , 0) )
                                                        ELSE ( aps.amount_due_original - NVL(
                                                                                              (
                                                                                                     SELECT
                                                                                                            SUM(NVL(ara.amount_applied, 0))
                                                                                                     FROM
                                                                                                            ar_receivable_applications_all ara
                                                                                                     WHERE
                                                                                                            1                                   = 1
                                                                                                            AND ara.applied_customer_trx_id     = aps.customer_trx_id
                                                                                                            AND ara.applied_payment_schedule_id = aps.payment_schedule_id
                                                                                                            --                               AND ara.customer_trx_id = aps.customer_trx_id
                                                                                                            --                               AND ara.payment_schedule_id = aps.payment_schedule_id
                                                                                                            AND (
                                                                                                                   (
                                                                                                                          ara.REVERSAL_GL_DATE IS NULL
                                                                                                                   )
                                                                                                                   OR TRUNC(ara.reversal_GL_DATE) > :p_as_of_date
                                                                                                            )
                                                                                                            AND TRUNC(ara.gl_date) <= :p_as_of_date
                                                                                             )
                                                                                             , 0) + NVL(
                                                                                                         (
                                                                                                                SELECT
                                                                                                                       SUM(NVL(aaa.amount, 0))
                                                                                                                FROM
                                                                                                                       ar_adjustments_all aaa
                                                                                                                WHERE
                                                                                                                       aaa.payment_schedule_id = aps.payment_schedule_id
                                                                                                                       AND aaa.postable        = 'Y'
                                                                                                                       AND aaa.gl_date        <= :p_as_of_date
                                                                                                        )
                                                                                                        , 0) )
                                          END
                                   )
                                   amt_due_remaining
                                 , NULL "Orig_Sys_Bill_To_Cust_Ref"
                                 , NULL "Orig_Sys_Bill_to_Cus_Add_Ref"
                                 , NULL "Orig_Sys_Ship_to_Cus_Acc_Ref"
                                 , NULL "Orig_Ship_Cus_Acc_Add_Ref"
                                 , bu.bu_name
                                 , ragcc.segment1
                                 , ragcc.segment2
                                 , ragcc.segment3
                                 , ragcc.segment4
                                 , ragcc.segment5
                                 , ragcc.segment6
                                 , ragcc.segment7
                                 , ragcc.Name
                                 ,'RA' col
                            FROM
                                   ra_customer_trx_all      ra
                                 , ar_payment_schedules_all aps
                                 , ra_cust_trx_types_all    rt
                                 , hz_cust_accounts         hc
                                 , hz_parties               hp
                                   -- , hz_cust_acct_sites_all   hcasa_bill
                                   -- , hz_cust_site_uses_all    hcsua_bill
                                   -- , hz_party_sites           hps_bill
                                 , ra_terms                 pt
                                 , fun_all_business_units_v bu --Jumpstart
                                 , ragcc                       --Jumpstart
                            WHERE
                                   1                           = 1
                                   AND ra.TERM_ID              = pt.TERM_ID(+)
                                   AND ra.customer_trx_id      = aps.customer_trx_id
                                   AND ra.org_id               = aps.org_id
                                   AND ra.complete_flag        = 'Y'
                                   AND ra.cust_trx_type_seq_id = rt.cust_trx_type_seq_id
                                   AND ra.bill_to_customer_id  = hc.cust_account_id
                                   AND hc.STATUS               = 'A'
                                   AND hp.party_id             = hc.party_id
                                   -- AND hcasa_bill.cust_account_id   = ra.bill_to_customer_id
                                   -- AND hcasa_bill.cust_acct_site_id = hcsua_bill.cust_acct_site_id
                                   -- AND hcsua_bill.site_use_code     = 'BILL_TO'
                                   -- AND hcsua_bill.site_use_id       = ra.bill_to_site_use_id
                                   -- AND hps_bill.party_site_id       = hcasa_bill.party_site_id
                                   -- AND hcasa_bill.status            = 'A'
                                   -- AND hcsua_bill.status            = 'A'
                                   --AND aps.amount_due_remaining <> 0
                                   AND aps.STATUS IN ( 'OP'
                                                    ,'CL' )
                                   AND aps.class         != 'PMT'
                                   AND aps.gl_date       <= :p_as_of_date
                                   AND aps.gl_date_closed > :p_as_of_date
                                   AND ra.SET_OF_BOOKS_ID IN
                                   (
                                          SELECT
                                                 ledger_id
                                          FROM
                                                 gl_ledgers
                                          WHERE
                                                 -- name IN (:P_LEDGER)
                                                 name IN ( 'METCO MX PL MXN'
                                                        ,'TTI MEX PL MXN' )
                                   )
                                   AND ra.org_id          = bu.bu_id(+)              --jumpstart
                                   AND ra.customer_trx_id = ragcc.source_id_int_1(+) --jumpstart
                            UNION ALL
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
                                                         --and acr1.CASH_RECEIPT_ID = '300000143749227'	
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
                                   -- and acr.set_of_books_id = SUBSTR(:P_LEDGER,1,15)
                                   AND acr.set_of_books_id IN
                                   (
                                          SELECT
                                                 ledger_id
                                          FROM
                                                 gl_ledgers
                                          WHERE
                                                 -- name IN (:P_LEDGER)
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
                                   AND bu.bu_id(+)           = acr.org_id               --Jumpstart
                                   AND acr.cash_receipt_id   = argcc.source_id_int_1(+) --Jumpstart
                            UNION ALL
                            SELECT
                                   NULL              Transaction_Type_Name
                                 , hp.party_name     party_name
                                 , hc.account_number Customer_Number
                                 , NULL              due_date
                                   -- , NULL                     PARTY_SITE_NUMBER
                                 , NULL                      SALESREP_ID
                                 , NULL                      Rep
                                 , NULL                      Sales
                                 , NULL                      Email_SM
                                 , NULL                      Milestone1
                                 , NULL                      Milestone2
                                 , NULL                      Milestone3
                                 , NULL                      Milestone4
                                 , NULL                      Milestone5
                                 , NULL                      Payment_Terms
                                 , NULL                      gl_date
                                 , NULL                      total_days
                                 , NULL                      Transaction_Date
                                 , acr.receipt_number        Transaction_Number
                                 , NULL                      purchase_order
                                 , acr.currency_code         invoice_currency_code
                                 , NVL(acr.exchange_rate, 1) exchange_rate
                                 , NULL                      amount_due_original
                                 , NULL                      amount_adjusted
                                 , NULL                      CM_Amount
                                 , NULL                      CASH_Amount
                                 , SUM(aps.amount_due_original)   amt_due_remaining
                                 , NULL                      Orig_Sys_Bill_To_Cust_Ref
                                 , NULL                      Orig_Sys_Bill_to_Cus_Add_Ref
                                 , NULL                      Orig_Sys_Ship_to_Cus_Acc_Ref
                                 , NULL                      Orig_Ship_Cus_Acc_Add_Ref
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
                                 , fun_all_business_units_v bu
                                 , ARCASH                   argcc
                            WHERE
                                   1 = 1
                                   AND acr.set_of_books_id IN
                                   (
                                          SELECT
                                                 ledger_id
                                          FROM
                                                 gl_ledgers
                                          WHERE
                                                 -- name IN (:P_LEDGER)
                                                 name IN ( 'METCO MX PL MXN'
                                                        ,'TTI MEX PL MXN' )
                                   )
                                   AND aps.CASH_RECEIPT_ID = acr.cash_receipt_id
                                   AND acr.STATUS IN ('UNAPP')
                                   AND aps.gl_date_closed    > :p_as_of_date
                                   AND aps.gl_date          <= :p_as_of_date
                                   AND acr.pay_from_customer = hc.cust_account_id
                                   AND hc.STATUS             = 'A'
                                   AND hp.party_id(+)        = hc.party_id
                                   AND bu.bu_id(+)           = acr.org_id
                                   AND acr.cash_receipt_id   = argcc.source_id_int_1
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
								  UNION ALL
                                
                                SELECT
                                        NULL Transaction_Type_Name
                                      ,null party_name
                                      ,null Customer_Number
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
                                      , NULL amount_due_original
                                      , NULL amount_adjusted
                                      , NULL CM_Amount
                                      , NULL CASH_Amount
                                      , aps.amount_due_original amt_due_remaining
                                      , aps.amount_applied amt_due_remaining
                                      , aps.amount_due_original amount_due_original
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
                                      ,'AR' col
                                FROM
                                        ar_cash_receipts_all acr
                                      , ar_payment_schedules_all aps
                                      -- , hz_cust_accounts hc
                                      -- , hz_parties hp
                                      , fun_all_business_units_v bu
                                      , ARUNID argcc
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
                                AND     acr.STATUS IN ('UNID')
                                AND     aps.gl_date_closed > :p_as_of_date
                                AND     aps.gl_date        <= :p_as_of_date
                                        -- AND acr.pay_from_customer = hc.cust_account_id
                                        -- AND hc.STATUS             = 'A'
                                        -- AND hp.party_id        = hc.party_id
                                AND     bu.bu_id(+)         = acr.org_id
                                AND     acr.cash_receipt_id = argcc.source_id_int_1
                                GROUP BY
                                        -- hp.party_name
                                        -- , hc.account_number
                                        acr.receipt_number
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
                     )
                     a1
       )
       --where Transaction_Number='1056000005949'
WHERE
       1 = 1
       --AND segment1 = '200'
       --AND segment2 IN ('120010'
       -- ,'120159'
       -- ,'239000')
        AND segment2 IN ('122817')
       ---AND segment3 = '0000'
       ---AND segment5 = '000'
       -- and Customer_Number = '7001693'
	   and Transaction_Number = '8335183'
       -- AND invoice_currency_code = 'MXN'
       AND segment1 IS NOT NULL
	   -- and party_name = 'ABRASIVOS Y DIAMANTES INDUSTRIALES'
/* HAVING
       SUM(amt_due_remaining) <> 0
GROUP BY
       segment1
     , segment2
     , segment3
     , segment5
     , invoice_currency_code_new */
       -- , Customer_Number
      -- ,  party_name
       -- ORDER BY
       -- party_name
	   -- order by party_name
	   -- , Transaction_Number