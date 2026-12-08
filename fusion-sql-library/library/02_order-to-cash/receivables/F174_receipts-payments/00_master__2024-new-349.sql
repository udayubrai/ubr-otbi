-- ============================================================
-- REPORT  : Receipts Payments (receivables)
-- MODULE  : 02_order-to-cash / receivables
-- TABLES  : AR_CASH_RECEIPTS_ALL, AR_COLLECTORS, AR_RECEIPT_METHODS, AR_RECEIVABLE_APPLICATIONS_ALL, FUN_ALL_BUSINESS_UNITS_V, HZ_CUST_ACCOUNTS, HZ_CUSTOMER_PROFILES_F
-- PARAMS  : :P_ACCOUNT_NAME, :P_ACCOUNT_NUMBER, :P_BU_NAME, :P_COLLECTOR, :P_END_DATE, :P_RECEIPT_METHODS, :P_RECEIPT_NUMBER, :P_ST_DATE
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 349.sql (last saved 2025-07-28)
-- FAMILY  : F174 (master)
-- TAGS    : receipts, payments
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
        ,AMOUNT_APPLIED_NATIVE   * EXCHANGE_RATE AMOUNT_APPLIED
        ,AMOUNT_UNAPPLIED_NATIVE * EXCHANGE_RATE AMOUNT_UNAPPLIED
FROM
        (
                SELECT
                        ACRA.RECEIPT_NUMBER Payment_ID
                        , ACRA.RECEIPT_DATE Transaction_Date
                        , NULL               AS Batch_ID
                        , ACRA.TYPE          AS Payment_Type
                        , NULL               AS Credit_Type
                        , NULL               AS Credit_Group
                        , NULL               AS Type_Description
                        , HCA.ACCOUNT_NUMBER AS Store_ID
                        , HCA.ACCOUNT_NAME   AS Store_name
                        , AR.NAME            AS Collector
                        , ACRA.CURRENCY_CODE AS Currency1
                        , NULL               AS Reference
                        , ACRA.CREATED_BY    AS Transaction_User
                        , ACRA.AMOUNT amount_native
                        , ACRA.AMOUNT * NVL(ACRA.EXCHANGE_RATE,1) amount
                        , NVL(ACRA.EXCHANGE_RATE,1) EXCHANGE_RATE
                        , BU.BU_NAME
                        , ARM.NAME AS RECEIPT_METHOD_NAME
                        , (
                                SELECT
                                        SUM (AMOUNT_APPLIED)
                                FROM
                                        Ar_receivable_applications_all AAA
                                WHERE
                                        AAA.STATUS          ='APP'
                                AND     AAA.CASH_RECEIPT_ID = ACRA.CASH_RECEIPT_ID ) AMOUNT_APPLIED_NATIVE
                        , (
                                SELECT
                                        SUM (AMOUNT_APPLIED)
                                FROM
                                        Ar_receivable_applications_all AAA
                                WHERE
                                        AAA.STATUS          ='UNAPP'
                                AND     AAA.CASH_RECEIPT_ID = ACRA.CASH_RECEIPT_ID ) AMOUNT_UNAPPLIED_NATIVE
                        , ACRA.Comments
                        ,
                        Case
                        when
                                ACRA.ATTRIBUTE1 is not null
                        then
                                'EFT'
                        when
                                ACRA.ATTRIBUTE2 is not null
                        then
                                'Cheque'
                        END Mode_of_Payment
                        ,
                        Case
                        when
                                ACRA.ATTRIBUTE1 is not null
                        then
                                ACRA.ATTRIBUTE1
                        when
                                ACRA.ATTRIBUTE2 is not null
                        then
                                ACRA.ATTRIBUTE2
                        END Doc_Number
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
                AND     ACRA.PAY_FROM_CUSTOMER       = HCA.CUST_ACCOUNT_ID(  +)
                AND     ACRA.RECEIPT_METHOD_ID       = ARM.RECEIPT_METHOD_ID(+)
                AND     HCA.CUST_ACCOUNT_ID          = CUSTOMERPROFILE.CUST_ACCOUNT_ID
                AND     CUSTOMERPROFILE.COLLECTOR_ID = AR.COLLECTOR_ID(+)
                AND     TRUNC(SYSDATE) BETWEEN TRUNC(CUSTOMERPROFILE.EFFECTIVE_START_DATE)
                AND     TRUNC(CUSTOMERPROFILE.EFFECTIVE_END_DATE)
                AND     CUSTOMERPROFILE.SITE_USE_ID IS NULL
                AND     ACRA.ORG_ID = BU.BU_ID(+)
                AND     TRUNC(ACRA.RECEIPT_DATE) BETWEEN TRUNC(:P_ST_DATE)
                AND     TRUNC(:P_END_DATE)
                AND     (
                                HCA.ACCOUNT_NUMBER IN (:P_ACCOUNT_NUMBER )
                        OR COALESCE(:P_ACCOUNT_NUMBER, NULL) IS NULL )
                AND     (
                                BU.BU_NAME IN (:P_BU_NAME )
                        OR COALESCE(:P_BU_NAME, NULL) IS NULL )
                AND     (
                                HCA.ACCOUNT_NAME IN (:P_ACCOUNT_NAME )
                        OR COALESCE(:P_ACCOUNT_NAME, NULL) IS NULL )
                AND     (
                                ARM.NAME IN (:P_RECEIPT_METHODS )
                        OR COALESCE(:P_RECEIPT_METHODS, NULL) IS NULL )
                AND     (
                                AR.NAME IN (:P_Collector )
                        OR COALESCE(:P_Collector, NULL) IS NULL )
                AND     (
                                :P_RECEIPT_NUMBER IS NULL
                        OR (
                                        UPPER(ACRA.RECEIPT_NUMBER) LIKE UPPER('%' || :P_RECEIPT_NUMBER || '%') ) )
                ORDER BY
                        HCA.ACCOUNT_NAME
                        , ACRA.RECEIPT_DATE )A