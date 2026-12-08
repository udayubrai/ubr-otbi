-- ============================================================
-- REPORT  : Receipts Payments (subledger-accounting)
-- MODULE  : 01_record-to-report / subledger-accounting
-- TABLES  : AR_CASH_RECEIPTS_ALL, AR_PAYMENT_SCHEDULES_ALL, AR_RECEIVABLE_APPLICATIONS_ALL, FUN_ALL_BUSINESS_UNITS_V, GL_CODE_COMBINATIONS, GL_LEDGERS, HZ_CUST_ACCOUNTS, HZ_PARTIES, XLA_AE_HEADERS, XLA_AE_LINES, XLA_EVENTS, XLA_TRANSACTION_ENTITIES
-- PARAMS  : :P_AS_OF_DATE, :P_LEDGER
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 656.sql (last saved 2025-07-28)
-- FAMILY  : F033 (variant)
-- TAGS    : receipts, payments
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
-- select  count (*) from (
with ragcc as
  (
    select *
    from
      (
        SELECT
          xte.source_id_int_1
        , ROW_NUMBER() OVER( PARTITION BY source_id_int_1 ORDER BY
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
          1 = 1
          -- AND ROWNUM = 1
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
          AND xah.ledger_id               = xal.ledger_id
          AND xal.accounting_class_code   = 'RECEIVABLE'
          -- and XAl.BUSINESS_CLASS_CODE(+)= 'RECEIVABLE'
          AND xal.code_combination_id = gcc.code_combination_id
          and xev.EVENT_NUMBER        ='1'
          and xah.ledger_id           = gl.ledger_id
          and GL.name in (:p_ledger)
      )
    where
      rownumber=1
  ) ----Jumpstart
, argcc as
  (
    SELECT
      xte.source_id_int_1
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
      -- AND xah.ledger_id = (:p_ledger)
      AND xah.ledger_id = xal.ledger_id
      AND xal.accounting_class_code IN ('UNAPP'
                                      ,'APP','ACC')
      AND xal.code_combination_id = gcc.code_combination_id
      and XTE.ENTITY_CODE         = 'RECEIPTS'
      and XEV.EVENT_TYPE_CODE     ='RECP_CREATE'
      and xah.ledger_id           = gl.ledger_id
      and GL.name in (:p_ledger)
  )


Select
  '' "Transaction Type Name"
, hp.party_name
, hc.account_number                         Customer_Number
, TRUNC(TO_DATE(aps.due_date,'YYYY-MM-DD')) due_date
, ''                                        PARTY_SITE_NUMBER
, null                                      SALESREP_ID
, null                                      Rep
, null                                      Sales
, null                                      Email_SM
, null                                      Milestone1
, null                                      Milestone2
, null                                      Milestone3
, null                                      Milestone4
, null                                      Milestone5
, null "Payment Terms"
, TRUNC(TO_DATE(aps.gl_date,'YYYY-MM-DD'))     gl_date
, to_date(trunc(:p_as_of_date)) - aps.due_date total_days
, Null "Transaction Date"
, acr.receipt_number Transaction_Number
, ''                 purchase_order
, aps.invoice_currency_code
, nvl(aps.exchange_rate,1) exchange_rate
, aps.amount_due_original
, aps.amount_adjusted
, null "CM Amount"
, null "CASH Amount"
, ( -nvl(
          (
            select
              sum(ara.amount_applied)
            from
              ar_cash_receipts_all           acr1
            , AR_RECEIVABLE_APPLICATIONS_ALL ara
            where
              1                        =1
              AND acr1.CASH_RECEIPT_ID = ara.CASH_RECEIPT_ID
              AND acr1.CASH_RECEIPT_ID = acr.cash_receipt_id
              AND ara.status IN ( 'ACC'
                               , 'UNAPP' )
              AND
              (
                (
                  ara.REVERSAL_GL_DATE is Null
                )
                OR TRUNC(ara.reversal_GL_DATE) > :p_as_of_date
              )
              AND ara.gl_date <= :p_as_of_date
         )
         ,0) )amt_due_remaining
, hc.ORIG_SYSTEM_REFERENCE "Orig_Sys_Bill_To_Cust_Ref"
, null "Orig_Sys_Bill_to_Cus_Add_Ref"
, hc.ORIG_SYSTEM_REFERENCE "Orig_Sys_Ship_to_Cus_Acc_Ref"
, null "Orig_Ship_Cus_Acc_Add_Ref"
, bu.bu_name --Jumpstart
  -- , argcc.gl_account --Jumpstart
, argcc.segment1 --Jumpstart
, argcc.segment2 --Jumpstart
, argcc.segment3 --Jumpstart
, argcc.segment4 --Jumpstart
, argcc.segment5 --Jumpstart
, argcc.segment6 --Jumpstart
, argcc.segment7 --Jumpstart
, argcc.Name     --Jumpstart
,'AR' col
, acr.status
, acr.cash_receipt_id
FROM
  ar_cash_receipts_all     acr
, ar_payment_schedules_all aps
, hz_cust_accounts         hc
, hz_parties               hp
, fun_all_business_units_v bu --Jumpstart
, argcc                       --Jumpstart
where
  1=1
  -- and acr.set_of_books_id = SUBSTR(:P_LEDGER,1,15)
  AND acr.set_of_books_id in
  (
    select
      ledger_id
    from
      gl_ledgers
    where
      name in (:P_LEDGER)
  )
  and acr.cash_receipt_id = aps.cash_receipt_id
  -- AND acr.status IN ('UNAPP'
                   -- ,'APP')
  AND aps.gl_date          <= :p_as_of_date
  AND aps.gl_date_closed    > :p_as_of_date
  AND acr.pay_from_customer = hc.cust_account_id
  AND hc.status             = 'A'
  -- AND
  -- (
  -- (
  -- :P_CUST_NUM              = 'All'
  -- AND hc.account_number LIKE '%'
  -- )
  -- OR
  -- (
  -- :P_CUST_NUM          <> 'All'
  -- AND hc.account_number = :P_CUST_NUM
  -- )
  -- )
  AND hp.party_id         = hc.party_id
  AND bu.bu_id(+)         = acr.org_id               --Jumpstart
  AND acr.cash_receipt_id = argcc.source_id_int_1(+) --Jumpstart
  and acr.receipt_number in ('217','507')