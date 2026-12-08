-- ============================================================
-- REPORT  : Receipts Payments (receivables)
-- MODULE  : 02_order-to-cash / receivables
-- TABLES  : AR_CASH_RECEIPT_HISTORY_ALL, AR_CASH_RECEIPTS_ALL, AR_PAYMENT_SCHEDULES_ALL, AR_RECEIVABLE_APPLICATIONS_ALL
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : Cash Receipt starting.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : receipts, payments
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
        listagg(CR.RECEIPT_NUMBER,', ') within GROUP ( ORDER BY CR.RECEIPT_NUMBER) AS RECEIPT_NUMBERS
      , COUNT(CR.RECEIPT_NUMBER) RECEIPT_COUNT
      , SUM(APP.AMOUNT_APPLIED) SUM_OF_RECEIPTS
      , APP.APPLIED_CUSTOMER_TRX_ID
FROM
        AR_CASH_RECEIPTS_ALL CR
      , AR_PAYMENT_SCHEDULES_ALL PS
      , AR_RECEIVABLE_APPLICATIONS_ALL APP
      , AR_CASH_RECEIPT_HISTORY_ALL CRH
WHERE
        APP.STATUS                      = 'APP'
AND     APP.APPLICATION_TYPE            ='CASH'
AND     APP.CASH_RECEIPT_ID             = CR.CASH_RECEIPT_ID
AND     APP.APPLIED_PAYMENT_SCHEDULE_ID = PS.PAYMENT_SCHEDULE_ID
AND     CR.CASH_RECEIPT_ID              = CRH.CASH_RECEIPT_ID
AND     CRH.CURRENT_RECORD_FLAG         = 'Y'
GROUP BY
        APP.APPLIED_CUSTOMER_TRX_ID