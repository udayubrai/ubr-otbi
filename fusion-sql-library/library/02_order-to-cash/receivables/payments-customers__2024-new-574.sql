-- ============================================================
-- REPORT  : Payments Customers (receivables)
-- MODULE  : 02_order-to-cash / receivables
-- TABLES  : AR_PAYMENT_SCHEDULES_ALL, FUN_ALL_BUSINESS_UNITS_V, RA_TERMS
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 574.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : payments, customers
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
  PS.CUSTOMER_ID
  , PS.CUSTOMER_SITE_USE_ID
  , PS.CUSTOMER_TRX_ID
  , PS.PAYMENT_SCHEDULE_ID
  , PS.CLASS
  , 0 PRIMARY_SALESREP_ID
  , PS.DUE_DATE
  -- , sum(PS.amount_due_remaining) AMOUNT_DUE_REMAINING_INV
  , PS.amount_due_remaining
  , PS.amount_due_remaining*NVL (PS.EXCHANGE_RATE, 1) new_amt
  , PS.TRX_NUMBER
  , PS.TRX_DATE
  , PS.INVOICE_CURRENCY_CODE
  , PS.AMOUNT_ADJUSTED
  -- , APP.AMOUNT_APPLIED  APP_AMOUNT_APPLIED
  , PS.AMOUNT_APPLIED
  , PS.AMOUNT_CREDITED
  , PS.AMOUNT_ADJUSTED_PENDING
  , PS.GL_DATE GL_DATE_INV
  , PS.ORG_ID
  , NVL (PS.EXCHANGE_RATE, 1) EXCHANGE_RATE
  , NULL AS INVOICE_TYPE
  , 'UNION 4'LOWER_UNION
  , PT.NAME
  , NULL AS primary_salesrep_name
  -- , APP.STATUS
FROM
  AR_PAYMENT_SCHEDULES_ALL PS
  -- , AR_RECEIVABLE_APPLICATIONS_ALL APP
  , ra_terms pt
  , FUN_ALL_BUSINESS_UNITS_V FUB
WHERE
  1 =1
-- AND APP.STATUS             IN ('APP')
AND PS.TERM_ID =PT.TERM_ID(+)
AND FUB.BU_ID  =PS.ORG_ID
-- AND (
    -- APP.APPLIED_PAYMENT_SCHEDULE_ID = PS.PAYMENT_SCHEDULE_ID
  -- OR APP.PAYMENT_SCHEDULE_ID        = PS.PAYMENT_SCHEDULE_ID )
AND PS.TRX_NUMBER                   IN ('2148','7336-D', 'RCPT-000234', '7714', 'Rcpt_USD_05')
/* GROUP BY
  PS.CUSTOMER_ID
  , PS.CUSTOMER_SITE_USE_ID
  , PS.CUSTOMER_TRX_ID
  , PS.PAYMENT_SCHEDULE_ID
  , PS.CLASS
  , PS.DUE_DATE
  , PS.TRX_NUMBER
  , PS.TRX_DATE
  , PS.INVOICE_CURRENCY_CODE
  , PS.AMOUNT_ADJUSTED
  -- , PS.AMOUNT_APPLIED
  , PS.AMOUNT_CREDITED
  , PS.AMOUNT_ADJUSTED_PENDING
  , PS.GL_DATE
  , PS.ORG_ID
  , NVL (PS.EXCHANGE_RATE, 1)
  , 'UNION 4'
  , PT.NAME */