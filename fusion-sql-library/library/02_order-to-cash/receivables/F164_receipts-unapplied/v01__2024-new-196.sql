-- ============================================================
-- REPORT  : Receipts Unapplied (receivables)
-- MODULE  : 02_order-to-cash / receivables
-- TABLES  : AR_CASH_RECEIPTS_ALL, AR_COLLECTORS, AR_RECEIVABLE_APPLICATIONS_ALL, FUN_ALL_BUSINESS_UNITS_V, HZ_CUST_ACCOUNTS, HZ_CUSTOMER_PROFILES_F
-- PARAMS  : :P_ACCOUNT_NAME, :P_ACCOUNT_NUMBER, :P_BU_NAME, :P_CURRENCY_TYPE, :P_END_DATE, :P_INVOICE_CURRENCY_CODE, :P_ST_DATE
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 196.sql (last saved 2025-07-28)
-- FAMILY  : F164 (variant)
-- TAGS    : receipts, unapplied
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
select
       A.*
	   , (
                Case
                when
                        :P_CURRENCY_TYPE = 'LC'
                then
                       AMOUNT_APPLIED_NATIVE  *EXCHANGE_RATE
                else
                        AMOUNT_APPLIED_NATIVE
                END ) AMOUNT_APPLIED
				, (
                Case
                when
                        :P_CURRENCY_TYPE = 'LC'
                then
                       AMOUNT_UNAPPLIED_NATIVE*EXCHANGE_RATE
                else
                        AMOUNT_UNAPPLIED_NATIVE
                END ) AMOUNT_UNAPPLIED
								
								, (
                Case
                when
                        :P_CURRENCY_TYPE = 'LC'
                then
                       amount
                else
                        amount_native1
                END ) amount_native
	   ,(
                Case
                when
                        :P_CURRENCY_TYPE = 'LC'
                then
                        'USD'
                else
                        Currency1
                END ) Currency
FROM
       (
               SELECT
                      acra.RECEIPT_NUMBER Payment_ID
                      , acra.RECEIPT_DATE Transaction_Date
                      , NULL               AS Batch_ID
                      , acra.TYPE          AS Payment_Type
                      , NULL               AS Credit_Type
                      , NULL               AS Credit_Group
                      , NULL               AS Type_Description
                      , hca.account_number AS Store_ID
                      , HCA.ACCOUNT_NAME   AS Store_name
                      , ar.NAME            AS Collector
                      , acra.CURRENCY_CODE AS Currency1
                      , NULL               AS Reference
                      , ACRA.created_by    AS Transaction_User
                      , acra.amount amount_native1
                      , acra.amount * nvl(ACRA.EXCHANGE_RATE,1) amount
                      , nvl(ACRA.EXCHANGE_RATE,1) EXCHANGE_RATE
                      , bu.bu_name
                      , (
                              select
                                     sum (AMOUNT_APPLIED)
                              from
                                     ar_receivable_applications_all aaa
                              where
                                     aaa.STATUS          ='APP'
                              AND    aaa.cash_receipt_id = acra.cash_receipt_id ) AMOUNT_APPLIED_NATIVE
                      , (
                              select
                                     sum (AMOUNT_APPLIED)
                              from
                                     ar_receivable_applications_all aaa
                              where
                                     aaa.STATUS          ='UNAPP'
                              AND    aaa.cash_receipt_id = acra.cash_receipt_id ) AMOUNT_UNAPPLIED_NATIVE
               FROM
                      ar_cash_receipts_all acra
                      , hz_cust_accounts hca
                      , HZ_CUSTOMER_PROFILES_F CUSTOMERPROFILE
                      , ar_collectors ar
                      , fun_all_business_units_v bu
               WHERE
                      1 =1
                      -- AND acra.TYPE              ='CASH'
              -- and    acra.RECEIPT_NUMBER          = 'TEST_2001'
               and    acra.pay_from_customer       = hca.cust_account_id(+)
               AND    HCA.CUST_ACCOUNT_ID          = CUSTOMERPROFILE.CUST_ACCOUNT_ID
               AND    CUSTOMERPROFILE.collector_id = ar.collector_id(+)
               AND    TRUNC(SYSDATE) BETWEEN TRUNC(CustomerProfile.EFFECTIVE_START_DATE)
               AND    TRUNC(CustomerProfile.EFFECTIVE_END_DATE)
               AND    CUSTOMERPROFILE.SITE_USE_ID IS NULL
               AND    acra.org_id = bu.bu_id(+)
			   AND     TRUNC(acra.RECEIPT_DATE) BETWEEN TRUNC(:P_ST_DATE) AND TRUNC(:P_END_DATE)
               AND    (
                              hca.account_number IN (:P_ACCOUNT_NUMBER )
                      OR COALESCE(:P_ACCOUNT_NUMBER, NULL) IS NULL )               
					  AND    (
                              bu.bu_name IN (:P_BU_NAME )
                      OR COALESCE(:P_BU_NAME, NULL) IS NULL )
               AND    (
                              hca.ACCOUNT_NAME IN (:P_ACCOUNT_NAME )
                      OR COALESCE(:P_ACCOUNT_NAME, NULL) IS NULL )
               AND    (
                              (
                                      :P_CURRENCY_TYPE = 'LC')
                      or (
                                      :P_CURRENCY_TYPE = 'EC'
                              AND (
                                              acra.CURRENCY_CODE IN (:P_INVOICE_CURRENCY_CODE )
                                      OR COALESCE(:P_INVOICE_CURRENCY_CODE, NULL) IS NULL ))))A