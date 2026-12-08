-- ============================================================
-- REPORT  : Receipts Unapplied (receivables)
-- MODULE  : 02_order-to-cash / receivables
-- TABLES  : AR_CASH_RECEIPTS_ALL, AR_COLLECTORS, AR_RECEIPT_METHODS, AR_RECEIVABLE_APPLICATIONS_ALL, FUN_ALL_BUSINESS_UNITS_V, HZ_CUST_ACCOUNTS, HZ_CUSTOMER_PROFILES_F
-- PARAMS  : :P_ACCOUNT_NAME, :P_ACCOUNT_NUMBER, :P_AS_OF_DATE, :P_BU_NAME, :P_RECEIPT_METHODS, :P_RECEIPT_NUMBER
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 190.sql (last saved 2025-07-28)
-- FAMILY  : F174 (variant)
-- TAGS    : receipts, unapplied
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
--*----------------------------------------------------------------------------------------------*
--* $*$ M O D I F I C A T I O N   L O G
--*----------------------------------------------------------------------------------------------*
--* Date             Programmer           Change Req#  Description
--* -------------   -------------------  ----------   -------------------------------------------------------*
--* 18 Aug 2023   Uday Bhaskar Intial Development of the report
--* -------------   -------------------  ------------ -------------------------------------------------------*

SELECT 
A.*
,AMOUNT_APPLIED_NATIVE * EXCHANGE_RATE  AMOUNT_APPLIED
,AMOUNT_UNAPPLIED_NATIVE * EXCHANGE_RATE AMOUNT_UNAPPLIED
FROM 
(
SELECT
        ACRA.receipt_number Payment_ID
        , ACRA.receipt_date Transaction_Date
        , NULL               AS Batch_ID
        , ACRA.TYPE          AS Payment_Type
        , NULL               AS Credit_Type
        , NULL               AS Credit_Group
        , NULL               AS Type_Description
        , HCA.account_number AS Store_ID
        , HCA.account_name   AS Store_name
        , AR.name            AS Collector
        , ACRA.currency_code AS Currency
        , NULL               AS Reference
        , ACRA.created_by    AS Transaction_User
        , ACRA.amount amount_native
        , ACRA.amount * NVL(ACRA.exchange_rate,1) amount
        , NVL(ACRA.exchange_rate,1) EXCHANGE_RATE
        , BU.bu_name
        , (
                SELECT
                        SUM (amount_applied)
                FROM
                        Ar_receivable_applications_all AAA
                WHERE
                        AAA.status          ='APP'
                AND     AAA.cash_receipt_id = ACRA.cash_receipt_id ) AMOUNT_APPLIED_NATIVE
        , (
                SELECT
                        SUM (amount_applied)
                FROM
                        Ar_receivable_applications_all AAA
                WHERE
                        AAA.status          ='UNAPP'
                AND     AAA.cash_receipt_id = ACRA.cash_receipt_id ) AMOUNT_UNAPPLIED_NATIVE
        , ARM.name AS RECEIPT_METHOD_NAME
FROM
        Ar_cash_receipts_all ACRA
        , Hz_cust_accounts HCA
        , Hz_customer_profiles_f CUSTOMERPROFILE
        , Ar_collectors AR
        , Fun_all_business_units_v BU
        , Ar_receipt_methods ARM
WHERE
        1 =1
        -- AND acra.TYPE              ='CASH'
        -- and    acra.RECEIPT_NUMBER          = 'TEST_2001'
AND     ACRA.pay_from_customer       = HCA.cust_account_id( +)
AND     ACRA.receipt_method_id       = ARM.receipt_method_id(+)
AND     HCA.cust_account_id          = CUSTOMERPROFILE.cust_account_id
AND     CUSTOMERPROFILE.collector_id = AR.collector_id(+)
AND     TRUNC(SYSDATE) BETWEEN TRUNC(CUSTOMERPROFILE.effective_start_date)
AND     TRUNC(CUSTOMERPROFILE.effective_end_date)
AND     CUSTOMERPROFILE.site_use_id IS NULL
AND     ACRA.org_id              = BU.bu_id(+)
AND     TRUNC(ACRA.receipt_date) <= TRUNC(:p_as_of_date)
AND     (
                HCA.account_number IN (:P_ACCOUNT_NUMBER )
        OR COALESCE(:P_ACCOUNT_NUMBER, NULL) IS NULL )
AND     (
                BU.bu_name IN (:P_BU_NAME )
        OR COALESCE(:P_BU_NAME, NULL) IS NULL )
AND     (
                HCA.account_name IN (:P_ACCOUNT_NAME )
        OR COALESCE(:P_ACCOUNT_NAME, NULL) IS NULL )
AND     (
                ARM.name IN (:P_RECEIPT_METHODS )
        OR COALESCE(:P_RECEIPT_METHODS, NULL) IS NULL )
AND     (
                :P_RECEIPT_NUMBER IS NULL
        OR (
                        UPPER(ACRA.receipt_number) LIKE UPPER('%' || :P_RECEIPT_NUMBER || '%') ) )
ORDER BY
        HCA.account_name, ACRA.receipt_date
		)A