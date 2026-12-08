-- ============================================================
-- REPORT  : Payments Customers (receivables)
-- MODULE  : 02_order-to-cash / receivables
-- TABLES  : AR_PAYMENT_SCHEDULES_ALL, HZ_CUST_ACCOUNTS, HZ_PARTIES, RA_CUST_TRX_TYPES_ALL, RA_CUSTOMER_TRX_ALL, RA_TERMS
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 520.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : payments, customers
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
  PS.CUSTOMER_ID
  , PS.CUSTOMER_SITE_USE_ID
  , PS.CUSTOMER_TRX_ID
  , PS.PAYMENT_SCHEDULE_ID
  , PS.CLASS CLASS_INV
  , NVL (CT.PRIMARY_RESOURCE_SALESREP_ID, -3 ) PRIMARY_SALESREP_ID
  , PS.DUE_DATE DUE_DATE_INV
  , PS.AMOUNT_DUE_REMAINING AMT_DUE_REMAINING_INV
  , PS.TRX_NUMBER
  , PS.TRX_DATE
  ,PS.INVOICE_CURRENCY_CODE
  , PS.AMOUNT_ADJUSTED
  , PS.AMOUNT_APPLIED
  , PS.AMOUNT_CREDITED
  , PS.AMOUNT_ADJUSTED_PENDING
  , PS.GL_DATE
  , PS.ORG_ID
  , NVL (PS.EXCHANGE_RATE, 1) EXCHANGE_RATE
  , RCT.NAME INVOICE_TYPE
  , 'UNION 3'LOWER_UNION
  ,PT.NAME PAYMENT_TERM
  ,(
    SELECT
      party.party_name
    FROM
      JTF_RS_SALESREPS sales
      , Hz_parties party
    WHERE
      sales.RESOURCE_SALESREP_ID = CT.PRIMARY_RESOURCE_SALESREP_ID
    AND sales.RESOURCE_ID        = party.party_id) primary_salesrep_name
FROM
  AR_PAYMENT_SCHEDULES_ALL PS
  , RA_CUSTOMER_TRX_ALL CT
  , HZ_CUST_ACCOUNTS CUST_ACCT
  , RA_CUST_TRX_TYPES_ALL RCT
  ,ra_terms pt
WHERE
  1                          =1
AND PS.CUSTOMER_TRX_ID       = CT.CUSTOMER_TRX_ID
-- AND CUST_ACCT.ACCOUNT_NUMBER = CUST_ACCT.ACCOUNT_NUMBER
AND PS.CUSTOMER_ID           = CUST_ACCT.CUST_ACCOUNT_ID
AND PS.CUST_TRX_TYPE_SEQ_ID  =rct.CUST_TRX_TYPE_SEQ_ID
-- AND PS.CLASS IN('INV'
                -- ,'DM')
AND PS.TERM_ID=PT.TERM_ID(+)
AND CUST_ACCT.ACCOUNT_NUMBER='<ACCOUNT_NUMBER>'
