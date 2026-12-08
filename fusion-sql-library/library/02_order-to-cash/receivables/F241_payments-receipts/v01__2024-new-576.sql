-- ============================================================
-- REPORT  : Payments Customers (receivables)
-- MODULE  : 02_order-to-cash / receivables
-- TABLES  : AR_PAYMENT_SCHEDULES_ALL, AR_RECEIVABLE_APPLICATIONS_ALL, FUN_ALL_BUSINESS_UNITS_V, HZ_CUST_ACCOUNTS
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 576.sql (last saved 2025-07-28)
-- FAMILY  : F241 (variant)
-- TAGS    : payments, customers
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT PS.CUSTOMER_ID
                      , PS.CUSTOMER_SITE_USE_ID
                      , PS.CUSTOMER_TRX_ID
                      , PS.PAYMENT_SCHEDULE_ID
                      , PS.CLASS
                      , 0 PRIMARY_SALESREP_ID
                      , PS.DUE_DATE
                      , sum(APP.AMOUNT_APPLIED) AMOUNT_DUE_REMAINING_INV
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
                      , 'UNION 4'LOWER_UNION
                      -- , PT.NAME
                      , NULL                   AS primary_salesrep_name
                      -- , VN.REGISTRATION_NUMBER AS VAT_Number
                    FROM
                      AR_PAYMENT_SCHEDULES_ALL PS
                      , AR_RECEIVABLE_APPLICATIONS_ALL APP
                      -- , ACC_DET pt
                      , FUN_ALL_BUSINESS_UNITS_V FUB
                      -- , VAT_Number VN
                      , HZ_CUST_ACCOUNTS CUST_ACCT
                    WHERE
                      1 =1
                    -- AND PS.CUSTOMER_ID = PT.CUST_ACCOUNT_ID(+)
                    AND FUB.BU_ID      =PS.ORG_ID
                    AND (
                        APP.APPLIED_PAYMENT_SCHEDULE_ID = PS.PAYMENT_SCHEDULE_ID
                      OR APP.PAYMENT_SCHEDULE_ID        = PS.PAYMENT_SCHEDULE_ID )
                    -- AND CUST_ACCT.PARTY_ID              = VN.PARTY_ID(+)
                    AND PS.CUSTOMER_ID                  = CUST_ACCT.CUST_ACCOUNT_ID
                      AND PS.TRX_NUMBER                   IN ('DR_RUN_001','2148','7336-D', 'RCPT-000234', '7647','4123')

                    GROUP BY
                      PS.CUSTOMER_ID
                      , PS.CUSTOMER_SITE_USE_ID
                      , PS.CUSTOMER_TRX_ID
                      , PS.CLASS
                      , PS.DUE_DATE
                      , PS.TRX_NUMBER
                      , PS.TRX_DATE
                      , PS.INVOICE_CURRENCY_CODE
                      , PS.AMOUNT_ADJUSTED
                      , PS.AMOUNT_APPLIED
                      , PS.AMOUNT_CREDITED
                      , PS.AMOUNT_ADJUSTED_PENDING
                      , PS.GL_DATE
                      , PS.ORG_ID
                      , NVL (PS.EXCHANGE_RATE, 1)
                      , PS.PAYMENT_SCHEDULE_ID
                      ,'UNION 4'
                      -- , PT.NAME
                      -- , VN.REGISTRATION_NUMBER