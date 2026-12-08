-- ============================================================
-- REPORT  : Payments Customers (receivables)
-- MODULE  : 02_order-to-cash / receivables
-- TABLES  : AR_PAYMENT_SCHEDULES_ALL, AR_RECEIVABLE_APPLICATIONS_ALL, HZ_CUST_ACCOUNTS
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 522.sql (last saved 2025-07-28)
-- FAMILY  : F224 (master)
-- TAGS    : payments, customers
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
  /*+ INDEX(ps AR_PAYMENT_SCHEDULES_U1) */
  PS.CUSTOMER_ID
                  , PS.CUSTOMER_SITE_USE_ID
                  , PS.CUSTOMER_TRX_ID
                  , PS.PAYMENT_SCHEDULE_ID
                  , PS.CLASS
                  , 0 PRIMARY_SALESREP_ID
                  , PS.DUE_DATE
                  , NVL (SUM ( DECODE (NULL
                  , 'Y', ( DECODE (PS.CLASS
        , 'CM'    , DECODE (APP.APPLICATION_TYPE
            , 'CM', APP.ACCTD_AMOUNT_APPLIED_FROM
              , APP.ACCTD_AMOUNT_APPLIED_TO )
              , APP.ACCTD_AMOUNT_APPLIED_TO ) + NVL (APP.ACCTD_EARNED_DISCOUNT_TAKEN, 0 ) + NVL (APP.ACCTD_UNEARNED_DISCOUNT_TAKEN, 0 ) )
              , ( APP.AMOUNT_APPLIED          + NVL (APP.EARNED_DISCOUNT_TAKEN, 0 ) + NVL (APP.UNEARNED_DISCOUNT_TAKEN, 0 ) ) ) * DECODE (PS.CLASS
              , 'CM', DECODE (APP.APPLICATION_TYPE
        , 'CM', -1
          , 1 )
      , 1 ) ), 0 ) AMOUNT_DUE_REMAINING_INV
      ,
  /* Bug Fix 3846352 */
  PS.TRX_NUMBER
  , PS.AMOUNT_ADJUSTED
  , PS.AMOUNT_APPLIED
  , PS.AMOUNT_CREDITED
  , PS.AMOUNT_ADJUSTED_PENDING
  , PS.GL_DATE GL_DATE_INV
  -- , PS.CUST_TRX_TYPE_ID
  , PS.ORG_ID
  , PS.INVOICE_CURRENCY_CODE
  , NVL (PS.EXCHANGE_RATE, 1) EXCHANGE_RATE
FROM
  AR_PAYMENT_SCHEDULES_ALL PS
  , AR_RECEIVABLE_APPLICATIONS_ALL APP
  , HZ_CUST_ACCOUNTS CUST_ACCT
WHERE 1=1
  -- PS.GL_DATE          <= TO_DATE(:P_AS_OF_DATE,'dd-Mon-yyyy')
-- AND PS.CUSTOMER_ID    > 0
-- AND PS.GL_DATE_CLOSED > TO_DATE(:P_AS_OF_DATE,'dd-Mon-yyyy')
-- AND PS.ORG_ID         = 7302
AND (
    APP.APPLIED_PAYMENT_SCHEDULE_ID = PS.PAYMENT_SCHEDULE_ID
  OR APP.PAYMENT_SCHEDULE_ID        = PS.PAYMENT_SCHEDULE_ID )
-- AND APP.STATUS IN ('APP'
                  -- , 'ACTIVITY')
-- AND NVL (APP.CONFIRMED_FLAG, 'Y') = 'Y'
-- AND APP.GL_DATE                   > TO_DATE(:P_AS_OF_DATE,'dd-Mon-yyyy')
AND CUST_ACCT.ACCOUNT_NUMBER      ='<ACCOUNT_NUMBER>'--:P_CUSTOMER_NUMBER
AND PS.CUSTOMER_ID                = CUST_ACCT.CUST_ACCOUNT_ID
GROUP BY
  PS.CUSTOMER_ID
  , PS.CUSTOMER_SITE_USE_ID
  , PS.CUSTOMER_TRX_ID
  , PS.CLASS
  , PS.DUE_DATE
  , PS.TRX_NUMBER
  , PS.AMOUNT_ADJUSTED
  , PS.AMOUNT_APPLIED
  , PS.AMOUNT_CREDITED
  , PS.AMOUNT_ADJUSTED_PENDING
  , PS.GL_DATE
  -- , PS.CUST_TRX_TYPE_ID
  , PS.ORG_ID
  , PS.INVOICE_CURRENCY_CODE
  , NVL (PS.EXCHANGE_RATE, 1)
  , PS.PAYMENT_SCHEDULE_ID