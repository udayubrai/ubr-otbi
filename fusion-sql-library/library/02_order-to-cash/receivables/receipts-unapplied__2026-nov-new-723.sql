-- ============================================================
-- REPORT  : Receipts Unapplied (receivables)
-- MODULE  : 02_order-to-cash / receivables
-- TABLES  : AR_CASH_RECEIPTS_ALL, AR_PAYMENT_SCHEDULES_ALL, AR_RECEIVABLE_APPLICATIONS_ALL, HZ_CUST_ACCOUNTS, RA_CUSTOMER_ALL
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 723.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : receipts, unapplied
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
       *
from   (
              SELECT
                     ACR.CASH_RECEIPT_ID
                   , ACR.AMOUNT*-1 AS AMOUNT
                   , ACR.CURRENCY_CODE
                   , ACR.RECEIPT_NUMBER
                   , ACR.RECEIPT_DATE
                   , HC.ACCOUNT_NUMBER
                   , (
                            select
                                   sum (AMOUNT_APPLIED)*-1
                            from   ar_receivable_applications_all aaa
                            where  aaa.STATUS          ='UNAPP'
                            AND    aaa.cash_receipt_id = acr.cash_receipt_id) UNAPPLIED_AMOUNT
              FROM   AR_CASH_RECEIPTS_ALL                                     ACR
                   , HZ_CUST_ACCOUNTS                                         HC
              WHERE  1                     =1
              AND    ACR.PAY_FROM_CUSTOMER = HC.CUST_ACCOUNT_ID
              AND    HC.STATUS             = 'A'
              
              UNION ALL
              
              SELECT
                     NULL AS CASH_RECEIPT_ID
                   ,      AS AMOUNT
                   , RCTA.CURRENCY_CODE
                   , RCTA.TRX_NUMBER
                   , RCTA.TRX_DATE
                   , HC.ACCOUNT_NUMBER
                   , null             AS UNAPPLIED_AMOUNT
              FROM   ra_customer_all  RCTA
			  , ar_payment_schedules_all ar
                   , HZ_CUST_ACCOUNTS HC )
Where  UNAPPLIED_AMOUNT<>0