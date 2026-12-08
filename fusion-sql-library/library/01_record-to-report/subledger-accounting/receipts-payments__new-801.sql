-- ============================================================
-- REPORT  : Receipts Payments (subledger-accounting)
-- MODULE  : 01_record-to-report / subledger-accounting
-- TABLES  : AR_CASH_RECEIPTS_ALL, AR_RECEIVABLE_APPLICATIONS_ALL, FUN_ALL_BUSINESS_UNITS_V, GL_CODE_COMBINATIONS, GL_LEDGERS, HZ_CUST_ACCOUNTS, HZ_PARTIES, XLA_AE_HEADERS, XLA_AE_LINES, XLA_EVENTS, XLA_TRANSACTION_ENTITIES
-- PARAMS  : :P_AS_OF_DATE, :P_LEDGER
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 801.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : receipts, payments
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
With argcc as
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
          1                        = 1
          AND xev.entity_id        = xte.entity_id
          AND xah.event_id         = xev.event_id
          AND xah.ae_header_id     = xal.ae_header_id
          AND xah.je_category_name = 'Receipts'
          AND xah.ledger_id        = xal.ledger_id
          AND xal.accounting_class_code IN ('UNAPP')
          AND xal.code_combination_id = gcc.code_combination_id
          and XTE.ENTITY_CODE         = 'RECEIPTS'
          and xah.ledger_id           = gl.ledger_id
          and GL.name      in (:p_ledger)
          and gcc.segment2 in ('120159')
          and gcc.segment1 in ('200')
      )
    where
      rownumber=1
  )
select
  name                   LEDGER_NAME
, segment1               ENTITY
, segment2               ACCOUNT
, segment3               COST_CENTER
, segment5               INTERCOMPANY
, Sum(amt_due_remaining) FUNCTIONAL_AMOUNT
, invoice_currency_code  FUNCTIONAL_CURRENCY
from
  (
    Select
      Null                     Transaction_Type_Name
    , hp.party_name            party_name
    , hc.account_number        Customer_Number
    , null                     due_date
    , NULL                     PARTY_SITE_NUMBER
    , null                     SALESREP_ID
    , null                     Rep
    , null                     Sales
    , null                     Email_SM
    , null                     Milestone1
    , null                     Milestone2
    , null                     Milestone3
    , null                     Milestone4
    , null                     Milestone5
    , null                     Payment_Terms
    , null                     gl_date
    , null                     total_days
    , Null                     Transaction_Date
    , acr.receipt_number       Transaction_Number
    , NULL                     purchase_order
    , acr.currency_code        invoice_currency_code
    , nvl(acr.exchange_rate,1) exchange_rate
    , NULL                     amount_due_original
    , NULL                     amount_adjusted
    , null CM_Amount
    , null CASH_Amount
    , sum(aps.amount_applied) amt_due_remaining
    , null Orig_Sys_Bill_To_Cust_Ref
    , null Orig_Sys_Bill_to_Cus_Add_Ref
    , null Orig_Sys_Ship_to_Cus_Acc_Ref
    , null Orig_Ship_Cus_Acc_Add_Ref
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
      ar_cash_receipts_all           acr
    , AR_RECEIVABLE_APPLICATIONS_ALL aps
    , hz_cust_accounts               hc
    , hz_parties                     hp
    , fun_all_business_units_v       bu
    , argcc
    where
      1=1
      AND acr.set_of_books_id in
      (
        select
          ledger_id
        from
          gl_ledgers
        where
          name in (:P_LEDGER)
      )
      AND aps.CASH_RECEIPT_ID = acr.cash_receipt_id
      AND aps.status IN ('UNAPP')
      AND
      (
        (
          aps.REVERSAL_GL_DATE is Null
        )
        OR TRUNC(aps.reversal_GL_DATE) > :p_as_of_date
      )
      AND aps.gl_date          <= :p_as_of_date
      AND acr.pay_from_customer = hc.cust_account_id
      AND hc.status             = 'A'
      AND hp.party_id(+)        = hc.party_id
      AND bu.bu_id(+)           = acr.org_id
      AND acr.cash_receipt_id   = argcc.source_id_int_1
    group by
      hp.party_name
    , hc.account_number
    , acr.receipt_number
    , acr.currency_code
    , nvl(acr.exchange_rate,1)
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
group by
  segment1
, segment2
, segment3
, segment5
, name
, invoice_currency_code 	