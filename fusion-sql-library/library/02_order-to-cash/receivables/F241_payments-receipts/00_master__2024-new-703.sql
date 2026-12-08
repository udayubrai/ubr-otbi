-- ============================================================
-- REPORT  : Payments Receipts (receivables)
-- MODULE  : 02_order-to-cash / receivables
-- TABLES  : AR_PAYMENT_SCHEDULES_ALL, AR_RECEIVABLE_APPLICATIONS_ALL, FUN_ALL_BUSINESS_UNITS_V, HZ_CUST_ACCOUNTS
-- PARAMS  : :P_AS_OF_DATE
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 703.sql (last saved 2025-07-28)
-- FAMILY  : F241 (master)
-- TAGS    : payments, receipts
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
                        ,  ( -NVL(
                                             (
                                                    SELECT
                                                           SUM(ara.amount_applied)
                                                    FROM
                                                           -- ar_cash_receipts_all           acr1
                                                         AR_RECEIVABLE_APPLICATIONS_ALL ara
                                                    WHERE
                                                           1                        =1
                                                           -- AND acr1.CASH_RECEIPT_ID = ara.CASH_RECEIPT_ID
                                                           AND ps.CASH_RECEIPT_ID = ara.cash_receipt_id
                                                           AND ara.status IN ( 'ACC'
                                                                            , 'UNAPP' )
                                                           AND
                                                           (
                                                                  (
                                                                         ara.REVERSAL_GL_DATE IS NULL
                                                                  )
                                                                  OR TRUNC(ara.reversal_GL_DATE) > :p_as_of_date
                                                           )
                                                           AND ara.gl_date <= :p_as_of_date
                                            )
                                            ,0) ) AMOUNT_DUE_REMAINING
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
                      , 'Risk' AS INVOICE_TYPE
                      , 'UNION 4'LOWER_UNION
                      -- , PT.NAME
					  -- , PT.Credit_days 
                      , NULL                   AS primary_salesrep_name
                      -- , VN.REGISTRATION_NUMBER AS VAT_Number
                    FROM
                      AR_PAYMENT_SCHEDULES_ALL PS
                      -- , ACC_DET pt
                      , FUN_ALL_BUSINESS_UNITS_V FUB
                      -- , VAT_Number VN
                      , HZ_CUST_ACCOUNTS CUST_ACCT
                    WHERE
                      1                =1
                    -- AND PS.CUSTOMER_ID = PT.CUST_ACCOUNT_ID(+)
                    AND FUB.BU_ID      =PS.ORG_ID
                    -- AND CUST_ACCT.PARTY_ID = VN.PARTY_ID(+)
                    AND PS.CUSTOMER_ID     = CUST_ACCT.CUST_ACCOUNT_ID
                    AND PS.CLASS           = 'PMT'
					AND PS.GL_DATE <= (:P_AS_OF_DATE)
					AND PS.TRX_NUMBER= '7804'