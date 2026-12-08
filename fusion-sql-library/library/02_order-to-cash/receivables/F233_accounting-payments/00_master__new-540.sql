-- ============================================================
-- REPORT  : Accounting Payments (receivables)
-- MODULE  : 02_order-to-cash / receivables
-- TABLES  : AR_ADJUSTMENTS_ALL, AR_CASH_RECEIPTS_ALL, AR_PAYMENT_SCHEDULES_ALL, AR_RECEIVABLE_APPLICATIONS_ALL, GL_CODE_COMBINATIONS, GL_DATE, GL_LEDGERS, HZ_CUST_ACCOUNTS, HZ_CUST_ACCT_SITES_ALL, HZ_CUST_SITE_USES_ALL, HZ_PARTIES, HZ_PARTY_SITES, RA_CUST_TRX_TYPES_ALL, RA_CUSTOMER_TRX_ALL, RA_TERMS, XLA_AE_HEADERS, XLA_AE_LINES, XLA_EVENTS, XLA_TRANSACTION_ENTITIES
-- PARAMS  : :P_AS_OF_DATE, :P_LEDGER
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 540.sql (last saved 2025-07-28)
-- FAMILY  : F233 (master)
-- TAGS    : accounting, payments
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
WITH ragcc AS
  (
    SELECT
      NVL( (gcc.segment1 ||
      '.'                ||
        gcc.segment2     ||
      '.'                ||
        gcc.segment3     ||
      '.'                ||
        gcc.segment4     ||
      '.'                ||
        gcc.segment5     ||
      '.'                ||
        gcc.segment6     ||
      '.'                ||
        gcc.segment7),'NA') gl_account
    , xte.source_id_int_1
    , gcc.segment1
    , gcc.segment2
    , gcc.segment3
    , gcc.segment4
    , gcc.segment5
    , gcc.segment6
    , gcc.segment7
    FROM
      xla_transaction_entities xte
    , xla_events               xev
    , xla_ae_headers           xah
    , xla_ae_lines             xal
    , gl_code_combinations     gcc
    WHERE
      1 = 1
      -- AND ROWNUM = '1'
      -- AND GCC.segment2 IN('120010','195000','195100','120159')
      -- AND ra.customer_trx_id = xte.source_id_int_1
      AND xev.entity_id    = xte.entity_id
      AND xah.event_id     = xev.event_id
      AND xah.ae_header_id = xal.ae_header_id
      AND xah.je_category_name IN ('Sales Invoices'
                                 ,'Receipts'
                                 ,'Credit Memos'
                                 ,'Debit Memos')
      AND xah.gl_transfer_status_code = 'Y'
      AND xah.ledger_id               = (:p_ledger)
      -- AND xah.ledger_id = substr(:p_ledger, 1, 15)
      AND xah.ledger_id             = xal.ledger_id
      AND xal.accounting_class_code = 'RECEIVABLE'
      AND xal.code_combination_id   = gcc.code_combination_id
  ) ----Jumpstart
, argcc AS
  (
    SELECT
      NVL( (gcc.segment1 ||
      '.'                ||
        gcc.segment2     ||
      '.'                ||
        gcc.segment3     ||
      '.'                ||
        gcc.segment4     ||
      '.'                ||
        gcc.segment5     ||
      '.'                ||
        gcc.segment6     ||
      '.'                ||
        gcc.segment7),'NA') gl_account
    , xte.source_id_int_1
    , gcc.segment1
    , gcc.segment2
    , gcc.segment3
    , gcc.segment4
    , gcc.segment5
    , gcc.segment6
    , gcc.segment7
    , NVL(ACCOUNTED_DR,0) ACCOUNTED_DR
    , NVL(ACCOUNTED_CR,0) ACCOUNTED_CR
    , xah.ledger_id
    FROM
      xla_transaction_entities xte
    , xla_events               xev
    , xla_ae_headers           xah
    , xla_ae_lines             xal
    , gl_code_combinations     gcc
    WHERE
      1 = 1
      -- AND ROWNUM = '1'
      --AND GCC.segment2 IN('120159')
      -- AND acr.cash_receipt_id = xte.source_id_int_1
      AND xev.entity_id               = xte.entity_id
      AND xah.event_id                = xev.event_id
      AND xah.ae_header_id            = xal.ae_header_id
      AND xah.je_category_name        = 'Receipts'
      AND xah.gl_transfer_status_code = 'Y'
      -- AND xah.ledger_id = substr(:p_ledger, 1, 15)
      AND xah.ledger_id             = (:p_ledger)
      AND xah.ledger_id             = xal.ledger_id
      AND xal.accounting_class_code = 'UNAPP'
      AND xal.code_combination_id   = gcc.code_combination_id
      AND xal.ACCOUNTING_DATE      <=:p_as_of_date
  ) ----Jumpstart
SELECT
  LED_CURRCODE
, ledger
, segment1
, segment2
, segment3
, segment5
, SUM(amt_due_remaining_USD) AS TOTAL_BALANCE
FROM
  (
    SELECT
      "Transaction Type Name"
    , party_name
    , "Customer_Number"
    , PARTY_SITE_NUMBER
    , "Payment Terms"
    , purchase_order
    , gl_date
    , due_date
    , total_days
    , "Transaction Date"
    , "Transaction Number"
    , invoice_currency_code
    , exchange_rate
    , amount_due_original
    , amount_adjusted
    , (NVL(amount_due_original,'0')+NVL(amount_adjusted,'0')) "Open_amount_adjusted"
    , (NVL(amount_due_original,'0')+NVL(amount_adjusted,'0'))*exchange_rate "amount_due_adjusted"
    , NVL(amt_due_remaining,'0')                      amt_due_remaining
    , NVL(amt_due_remaining,'0')*NVL(exchange_rate,1) amt_due_remaining_USD
    , ledger
    , LED_CURRCODE
    , segment1
    , segment2
    , segment3
    , segment5
    FROM
      (
        SELECT
          RT.NAME "Transaction Type Name"
        , hp.party_name
        , hc.account_number "Customer_Number"
        , TRUNC(TO_DATE(aps.due_date,'YYYY-MM-DD')) due_date
        , hps_bill.PARTY_SITE_NUMBER
        , NVL(pt.name,NULL) "Payment Terms"
        , TRUNC(TO_DATE(aps.gl_date,'YYYY-MM-DD'))     gl_date
        , to_date(TRUNC(:p_as_of_date)) - aps.due_date total_days
        , NVL(TRUNC(ra.trx_date),NULL) "Transaction Date"
        , ra.trx_number "Transaction Number"
        , NVL(ra.purchase_order,NULL) purchase_order
        , aps.invoice_currency_code
        , NVL(aps.exchange_rate,1) exchange_rate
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
                   AND TRUNC (app1.gl_date)        <= :p_as_of_date
                   AND rct1.trx_number              = ra.trx_number
                   AND ps_cm1.org_id                = ra.org_id
              )
              ,NULL) "CM Amount"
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
                   AND TRUNC (app2.gl_date)            <= :p_as_of_date
                   AND inv2.trx_number                  = aps.trx_number
                   AND ps_rcpt2.org_id                  = aps.org_id
              )
              ,NULL) "CASH Amount"
        ,
          (
            CASE RT.NAME
              WHEN 'Credit Memo'
                THEN (aps.amount_due_original + NVL(
                                                     (
                                                       SELECT
                                                         SUM (NVL (ara.amount_applied, 0))
                                                       FROM
                                                         ar_receivable_applications_all ara
                                                       WHERE
                                                         1=1
                                                         --                               AND ara.applied_customer_trx_id = aps.customer_trx_id
                                                         --                               AND ara.applied_payment_schedule_id = aps.payment_schedule_id
                                                         AND ara.customer_trx_id     = aps.customer_trx_id
                                                         AND ara.payment_schedule_id = aps.payment_schedule_id
                                                         AND (
                                                           (
                                                             ara.REVERSAL_GL_DATE IS NULL
                                                           )
                                                           OR TRUNC(ara.reversal_GL_DATE) > :p_as_of_date
                                                         )
                                                         AND TRUNC (ara.gl_date) <= :p_as_of_date
                                                    )
                                                    ,0) + NVL(
                                                               (
                                                                 SELECT
                                                                   SUM(NVL(aaa.amount,0))
                                                                 FROM
                                                                   ar_adjustments_all aaa
                                                                 WHERE
                                                                   aaa.payment_schedule_id = aps.payment_schedule_id
                                                                   AND aaa.postable        = 'Y'
                                                                   AND aaa.gl_date        <= :p_as_of_date
                                                              )
                                                              ,0) )
                ELSE (aps.amount_due_original - NVL(
                                                     (
                                                       SELECT
                                                         SUM (NVL (ara.amount_applied, 0))
                                                       FROM
                                                         ar_receivable_applications_all ara
                                                       WHERE
                                                         1                                   =1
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
                                                         AND TRUNC (ara.gl_date) <= :p_as_of_date
                                                    )
                                                    ,0) + NVL(
                                                               (
                                                                 SELECT
                                                                   SUM(NVL(aaa.amount,0))
                                                                 FROM
                                                                   ar_adjustments_all aaa
                                                                 WHERE
                                                                   aaa.payment_schedule_id = aps.payment_schedule_id
                                                                   AND aaa.postable        = 'Y'
                                                                   AND aaa.gl_date        <= :p_as_of_date
                                                              )
                                                              ,0) )
            END
          )
                                    amt_due_remaining
        , NVL(ragcc.segment1,'NA')  segment1 --Jumpstart
        , NVL(ragcc.segment2 ,'NA') segment2 --Jumpstart
        , NVL(ragcc.segment3 ,'NA') segment3 --Jumpstart
        , NVL(ragcc.segment4 ,'NA') segment4 --Jumpstart
        , NVL(ragcc.segment5 ,'NA') segment5 --Jumpstart
        , NVL(ragcc.segment6 ,'NA') segment6 --Jumpstart
        , NVL(ragcc.segment7 ,'NA') segment7 --Jumpstart
        , gl.name                   ledger
        , gl.CURRENCY_CODE          led_currcode
        FROM
          ra_customer_trx_all      ra
        , ar_payment_schedules_all aps
        , ra_cust_trx_types_all    rt
        , hz_cust_accounts         hc
        , hz_parties               hp
        , hz_cust_acct_sites_all   hcasa_bill
        , hz_cust_site_uses_all    hcsua_bill
        , hz_party_sites           hps_bill
        , ra_terms                 pt
        , gl_ledgers               gl
        , ragcc
        WHERE
          1                                = 1
          AND ra.TERM_ID                   = pt.TERM_ID(+)
          AND ra.set_of_books_id           = gl.ledger_id
          AND ra.customer_trx_id           = aps.customer_trx_id
          AND ra.org_id                    = aps.org_id
          AND ra.complete_flag             = 'Y'
          AND ra.cust_trx_type_seq_id      = rt.cust_trx_type_seq_id
          AND ra.bill_to_customer_id       = hc.cust_account_id
          AND hc.status                    = 'A'
          AND hp.party_id                  = hc.party_id
          AND hcasa_bill.cust_account_id   = ra.bill_to_customer_id
          AND hcasa_bill.cust_acct_site_id = hcsua_bill.cust_acct_site_id
          AND hcsua_bill.site_use_code     = 'BILL_TO'
          AND hcsua_bill.site_use_id       = ra.bill_to_site_use_id
          AND hps_bill.party_site_id       = hcasa_bill.party_site_id
          AND hcasa_bill.status            = 'A'
          AND hcsua_bill.status            = 'A'
          --AND aps.amount_due_remaining <> 0
          AND aps.status IN ('OP'
                           ,'CL')
          AND aps.class         != 'PMT'
          AND aps.gl_date       <= :p_as_of_date
          AND aps.gl_date_closed > :p_as_of_date
          AND ra.SET_OF_BOOKS_ID = (:P_LEDGER)
          AND ra.customer_trx_id = ragcc.source_id_int_1(+) --jumpstart
        UNION ALL
        SELECT DISTINCT
          '' "Transaction Type Name"
        , NULL party_name
        , NULL "Customer_Number"
        , SYSDATE due_date
        , ''      PARTY_SITE_NUMBER
        , NULL "Payment Terms"
        , SYSDATE gl_date
        , 1       total_days
        , SYSDATE "Transaction Date"
        , NULL "Transaction Number"
        , ''    purchase_order
        , 'USD' invoice_currency_code
        , 1     exchange_rate
        , 0     amount_due_original
        , 0     amount_adjusted
        , NULL "CM Amount"
        , NULL "CASH Amount"
        , SUM(ACCOUNTED_DR) - SUM(ACCOUNTED_DR) amt_due_remaining
        , NVL(argcc.segment1,'NA')              segment1 --Jumpstart
        , NVL(argcc.segment2 ,'NA')             segment2 --Jumpstart
        , NVL(argcc.segment3 ,'NA')             segment3 --Jumpstart
        , NVL(argcc.segment4 ,'NA')             segment4 --Jumpstart
        , NVL(argcc.segment5 ,'NA')             segment5 --Jumpstart
        , NVL(argcc.segment6 ,'NA')             segment6 --Jumpstart
        , NVL(argcc.segment7 ,'NA')             segment7 --Jumpstart
        , gl.name                               ledger
        , gl.CURRENCY_CODE                      led_currcode
        FROM
          gl_ledgers gl
        , argcc --Jumpstart
        WHERE
          1                   =1
          AND argcc.ledger_id = gl.ledger_id
        GROUP BY
          argcc.segment1
        , argcc.segment2
        , argcc.segment3
        , argcc.segment4
        , argcc.segment5
        , argcc.segment6
        , argcc.segment7
        , gl.name
        , gl.CURRENCY_CODE
      )
      a1
  )
  --where upper(party_name)=upper('Cohu Malaysia Sdn. Bhd.')
GROUP BY
  LED_CURRCODE
, ledger
, segment1
, segment2
, segment3
, segment5
  --ORDER by to_number ( "Customer_Number" )
  -- )
ORDER BY
  segment1
, segment2
, segment3
, segment5