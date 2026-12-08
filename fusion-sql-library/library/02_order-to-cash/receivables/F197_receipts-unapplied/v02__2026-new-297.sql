-- ============================================================
-- REPORT  : Receipts Applications (receivables)
-- MODULE  : 02_order-to-cash / receivables
-- TABLES  : AR_CASH_RECEIPTS_ALL, AR_RECEIVABLE_APPLICATIONS_ALL, HZ_CUST_ACCOUNTS
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/new 297.sql (last saved 2026-11-13)
-- FAMILY  : F197 (variant)
-- TAGS    : receipts, applications
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
-- select * from ar_cash_receipts_all where receipt_number ='112425 ACH1'
SELECT
       ACR.CASH_RECEIPT_ID
     , ACR.AMOUNT
     , ACR.CURRENCY_CODE
     , ACR.RECEIPT_NUMBER
     , ACR.RECEIPT_DATE
     , HC.ACCOUNT_NUMBER
     , (
              select
                     sum (AMOUNT_APPLIED)
              from   ar_receivable_applications_all aaa
              where  aaa.STATUS          ='UNAPP'
              AND    aaa.cash_receipt_id = acr.cash_receipt_id) UNAPPLIED_AMOUNT
FROM   AR_CASH_RECEIPTS_ALL                                     ACR
     , HZ_CUST_ACCOUNTS                                         HC
WHERE  1                     =1

AND    ACR.PAY_FROM_CUSTOMER = HC.CUST_ACCOUNT_ID
AND    HC.STATUS             = 'A'