-- ============================================================
-- REPORT  : Receipts Payments (receivables)
-- MODULE  : 02_order-to-cash / receivables
-- TABLES  : AR_CASH_RECEIPTS_ALL, AR_PAYMENT_SCHEDULES_ALL, AR_RECEIVABLE_APPLICATIONS_ALL, HZ_CUST_ACCOUNTS, HZ_PARTIES
-- PARAMS  : :P_AS_OF_DATE, :P_CURRENCY, :P_CUST_NUM, :P_INVOICE_CURRENCY_CODE, :P_LEDGER, :P_PARTY_NAME
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 248.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : receipts, payments
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
Select
        -- '' "Transaction Type Name"
        hc.ACCOUNT_NAME ACCOUNT_NAME
        , hc.account_number ACCOUNT_NUMBER
        , TRUNC(TO_DATE(aps.due_date,'YYYY-MM-DD')) due_date
        , TRUNC(TO_DATE(aps.gl_date,'YYYY-MM-DD')) gl_date
        , to_date(trunc(:p_as_of_date)) - aps.due_date total_days
        , nvl(TRUNC(acr.RECEIPT_DATE),null) "Transaction Date"
        , acr.receipt_number "Transaction Number"
        , '' purchase_order
        , aps.invoice_currency_code
        , nvl(aps.exchange_rate,1) exchange_rate
        , aps.amount_due_original
        , aps.amount_adjusted
        , 0 "CM Amount"
        , 0 "CASH Amount"
        , ( -nvl(
        (
                select
                        sum(ara.amount_applied)
                from
                        ar_cash_receipts_all acr1
                        , AR_RECEIVABLE_APPLICATIONS_ALL ara
                where
                        1                    =1
                AND     acr1.CASH_RECEIPT_ID = ara.CASH_RECEIPT_ID
                AND     acr1.CASH_RECEIPT_ID = acr.cash_receipt_id
                AND     ara.status IN ( 'ACC'
                                      , 'UNAPP' )
                AND     (
                                (
                                        ara.REVERSAL_GL_DATE is Null)
                        OR TRUNC(ara.reversal_GL_DATE) > :p_as_of_date)
                AND     ara.gl_date                    <= :p_as_of_date ),0) ) AMT_DUE_REMAINING
        -- , 'CR'            AS TYPE
        , (Bill_to_CUST.ADDRESS1 ||' '|| Bill_to_CUST.ADDRESS2 ||' '|| Bill_to_CUST.CITY ||' '|| Bill_to_CUST.STATE ||' '|| Bill_to_CUST.COUNTY ||' '|| Bill_to_CUST.POSTAL_CODE) AS Customer_Address
        -- , (hp.ADDRESS1 ||' '|| hp.ADDRESS2 ||' '|| hp.CITY ||' '|| hp.STATE ||' '|| hp.COUNTY ||' '|| hp.POSTAL_CODE) hp_Customer_Address
        ,Bill_to_CUST.CUST_CLASS    AS Customer_Profile_Class
        ,Bill_to_CUST.RISK_CODE     AS Customer_Risk
        ,Bill_to_CUST.Collector     AS Collector
        ,Bill_to_CUST.CREDIT_LIMIT  AS CREDIT_LIMIT
        ,Bill_to_CUST.ATTRIBUTE10   AS Credit_Insurance
        ,Bill_to_CUST.COUNTRY       AS COUNTRY
        ,Bill_to_CUST.Payment_Terms AS Payment_Terms
        ,null                       as PRIMARY_SALES_REP_NAME
        , HP.PARTY_NUMBER           AS CUSTOMER_NUMBER
        , HP.PARTY_NAME             AS CUSTOMER_NAME
        , NULL TRX_CLASS
        , NULL Trx_type_name
FROM
        ar_cash_receipts_all acr
        , ar_payment_schedules_all aps
        , hz_cust_accounts hc
        , hz_parties hp
        , Bill_to_CUST
        -- , TRX_CL
        -- , Trx_type
where
        1 =1
        -- AND    Trx_type.Trx_type_code   =TRX_CL.LOOKUP_CODE(+)
        -- AND    RCT.CUST_TRX_TYPE_SEQ_ID =Trx_type.CUST_TRX_TYPE_SEQ_ID
        -- AND    Trx_type.Trx_type_code   =TRX_CL.LOOKUP_CODE(+)
and     acr.set_of_books_id = (:P_LEDGER)
and     acr.cash_receipt_id = aps.cash_receipt_id
AND     acr.status IN ('UNAPP'
                      ,'APP')
AND     aps.gl_date           <= :p_as_of_date
AND     aps.gl_date_closed    > :p_as_of_date
AND     acr.pay_from_customer = hc.cust_account_id(          +)
AND     acr.pay_from_customer = Bill_to_CUST.CUST_ACCOUNT_ID(+)
AND     hc.status             = 'A'
AND     (
                hc.account_number IN (:P_CUST_NUM )
        OR COALESCE(:P_CUST_NUM, NULL) IS NULL )
AND     (
                hc.ACCOUNT_NAME IN (:P_Party_Name )
        OR COALESCE(:P_Party_Name, NULL) IS NULL )
        -- AND    (
        -- Trx_type.Trx_type_name IN (:P_TRANS_TYPE )
        -- OR COALESCE(:P_TRANS_TYPE, NULL) IS NULL )
        -- AND     (
        -- TRX_CL.TRX_CLASS IN (:P_TRX_CL )
        -- OR COALESCE(:P_TRX_CL, NULL) IS NULL )
AND     (
                (
                        :P_Currency = 'LC')
        or (
                        :P_Currency = 'EC'
                AND (
                                aps.invoice_currency_code IN (:P_invoice_currency_code )
                        OR COALESCE(:P_invoice_currency_code, NULL) IS NULL )))
AND     hp.party_id = hc.party_id
AND 