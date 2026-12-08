-- ============================================================
-- REPORT  : Receipts Payments (receivables)
-- MODULE  : 02_order-to-cash / receivables
-- TABLES  : AR_CASH_RECEIPTS_ALL, AR_PAYMENT_SCHEDULES_ALL, AR_RECEIVABLE_APPLICATIONS_ALL, FUN_ALL_BUSINESS_UNITS_V, HZ_CUST_ACCOUNTS, RA_TERMS
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 572.sql (last saved 2025-07-28)
-- FAMILY  : F213 (variant)
-- TAGS    : receipts, payments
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
              , SUM(APP.AMOUNT_APPLIED) AMOUNT_DUE_REMAINING_INV
              , PS.TRX_NUMBER
              , PS.TRX_DATE
              , PS.INVOICE_CURRENCY_CODE
              , PS.AMOUNT_ADJUSTED
              , PS.AMOUNT_APPLIED
              , PS.AMOUNT_CREDITED
              , PS.AMOUNT_ADJUSTED_PENDING
              , PS.GL_DATE GL_DATE_INV
              , PS.ORG_ID
              , NVL (PS.EXCHANGE_RATE, 1) EXCHANGE_RATE
              , NULL AS INVOICE_TYPE
              , 'UNION 2'LOWER_UNION
              , PT.NAME
              , NULL AS primary_salesrep_name
              -- ,PS.GL_DATE_CLOSED
            FROM
              AR_PAYMENT_SCHEDULES_ALL PS
              , AR_RECEIVABLE_APPLICATIONS_ALL APP
              , HZ_CUST_ACCOUNTS CUST_ACCT
              , ra_terms pt
              , FUN_ALL_BUSINESS_UNITS_V FUB
              ,AR_CASH_RECEIPTS_ALL RCPT
            WHERE
              1            =1
            -- AND PS.GL_DATE <= (:P_AS_OF_DATE)
            AND RCPT.PAY_FROM_CUSTOMER = CUST_ACCT.CUST_ACCOUNT_ID
            AND CUST_ACCT.STATUS       = 'A'
            AND PS.TERM_ID             =PT.TERM_ID(+)
            AND FUB.BU_ID              =PS.ORG_ID
            AND APP.CASH_RECEIPT_ID    =RCPT.CASH_RECEIPT_ID
            and RCPT.CASH_RECEIPT_ID   = PS.CASH_RECEIPT_ID
              AND RCPT.RECEIPT_NUMBER  in ('Rcpt_USD_05','RCPT-000234', '')
            -- AND (
                -- (
                  -- FUB.bu_name ) IN (:P_bu_name)
              -- OR COALESCE (:P_bu_name,NULL) IS NULL )
            -- AND CUST_ACCT.ACCOUNT_NUMBER='<ACCOUNT_NUMBER>'
            GROUP BY
            PS.CUSTOMER_ID
            , PS.CUSTOMER_SITE_USE_ID
            , PS.CUSTOMER_TRX_ID
            , PS.CLASS
            , PS.DUE_DATE
            , PS.TRX_NUMBER
            , PS.TRX_DATE
            , PS.AMOUNT_ADJUSTED
            , PS.AMOUNT_APPLIED
            , PS.AMOUNT_CREDITED
            , PS.AMOUNT_ADJUSTED_PENDING
            , PS.GL_DATE
            , PS.ORG_ID
            , PS.INVOICE_CURRENCY_CODE
            , NVL (PS.EXCHANGE_RATE, 1)
            , PS.PAYMENT_SCHEDULE_ID
            ,PT.NAME
            ,'UNION 2'