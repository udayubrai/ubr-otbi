-- ============================================================
-- REPORT  : Payments Customers (receivables)
-- MODULE  : 02_order-to-cash / receivables
-- TABLES  : AR_ADJUSTMENTS_ALL, AR_BAL, AR_COLLECTORS, AR_LOOKUPS, AR_PAYMENT_SCHEDULES_ALL, AR_RECEIVABLE_APPLICATIONS_ALL, GL_CODE_COMBINATIONS, GL_PERIODS, HZ_CUST_ACCOUNTS, HZ_CUST_PROFILE_CLASSES, HZ_CUSTOMER_PROFILES_F, HZ_PARTIES, PO_NUM, RA_CUST_TRX_LINE_GL_DIST_ALL, RA_CUST_TRX_TYPES_ALL, RA_CUSTOMER_TRX_ALL, RA_CUSTOMER_TRX_LINES_ALL, RA_TERMS_TL
-- PARAMS  : :P_AS_OF_DATE
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 296.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : payments, customers
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
WITH code_combination AS
     (
             SELECT
                    rctg.customer_trx_id
                    ,( gcc.segment1 || '.' || gcc.segment2 || '.' || gcc.segment3 || '.' || gcc.segment4 || '.' || gcc.segment5 || '.' || gcc.segment6 || '.' || gcc.segment7 || '.' || gcc.segment8)gl_code_combination
                    , rctg.gl_date rctg_gl_date
             FROM
                    -- ra_customer_trx_lines_all rctla
                    ra_cust_trx_line_gl_dist_all rctg
                    ,gl_code_combinations gcc
             WHERE
                    1=1
                    -- rctla.customer_trx_line_id = rctg.customer_trx_line_id
                    -- AND    rctla.customer_trx_id = rctg.customer_trx_id
             AND    rctg.code_combination_id = gcc.code_combination_id
             AND    rctg.account_class       ='REC' )
     ,Bill_to_CUST AS
     (
             SELECT
                    HCA.CUST_ACCOUNT_ID
                    , HCA.ACCOUNT_NUMBER CUST_ACCT_NUMBER
                    , CUSTOMERPROFILECLASSES.NAME CUST_CLASS
                    , HCA.CUSTOMER_TYPE CUST_TYPE
                    , HCA.ACCOUNT_NAME CUST_ACCOUNT
                    , HP.Party_ID
                    , HP.PARTY_NAME
                    , HP.PARTY_NUMBER
                    -- , HCSU.SITE_USE_ID
                    -- , HCSU.CUST_ACCT_SITE_ID
                    -- , HPS.PARTY_SITE_ID
                    -- , HPS.PARTY_SITE_NAME
                    -- , HPS.LOCATION_ID
                    , HP.CITY
                    -- , HPS.PARTY_SITE_NUMBER
                    , HP.STATE
                    , HP.ADDRESS1
                    , HP.ADDRESS2
                    , HP.PROVINCE
                    , HP.POSTAL_CODE
                    , HP.COUNTRY
                    , HP.COUNTY
                    , CustomerProfile.RISK_CODE
                    , CustomerProfile.CREDIT_LIMIT
                    , CUSTOMERPROFILE.ATTRIBUTE10
                    , ar.NAME  AS Collector
                    , rtl.name as Payment_Terms
             FROM
                    HZ_CUST_ACCOUNTS HCA
                    -- , HZ_CUST_SITE_USES_ALL HCSU
                    -- , HZ_CUST_ACCT_SITES_ALL HCAS
                    -- , HZ_PARTY_SITES HPS
                    -- , HZ_LOCATIONS HL
                    , HZ_PARTIES HP
                    , HZ_CUSTOMER_PROFILES_F CUSTOMERPROFILE
                    , HZ_CUST_PROFILE_CLASSES CUSTOMERPROFILECLASSES
                    , AR_COLLECTORS ar
                    , RA_TERMS_TL RTL
             WHERE
                    HCA.PARTY_ID = HP.PARTY_ID
                    --AND HCA.ACCOUNT_NUMBER ='<ACCOUNT_NUMBER>'
                    -- AND     HCA.CUST_ACCOUNT_ID    =HCAS.CUST_ACCOUNT_ID
                    -- and     HCSU.CUST_ACCT_SITE_ID = HCAS.CUST_ACCT_SITE_ID
                    -- AND     HCAS.PARTY_SITE_ID     = HPS.PARTY_SITE_ID
             AND    CUSTOMERPROFILE.PROFILE_CLASS_ID = CUSTOMERPROFILECLASSES.PROFILE_CLASS_ID(+)
                    -- AND    HPS.LOCATION_ID              = HL.LOCATION_ID
             AND    HCA.CUST_ACCOUNT_ID          = CUSTOMERPROFILE.CUST_ACCOUNT_ID
             AND    CUSTOMERPROFILE.collector_id = ar.collector_id(+)
             AND    TRUNC(SYSDATE) BETWEEN TRUNC(CustomerProfile.EFFECTIVE_START_DATE)
             AND    TRUNC(CustomerProfile.EFFECTIVE_END_DATE)
             AND    CUSTOMERPROFILE.SITE_USE_ID IS NULL
             AND    RTL.term_id(+) = CustomerProfile.STANDARD_TERMS
             -- and     HCSU.PRIMARY_FLAG='Y'
     )
     , TRX_CL AS
     (
             Select
                    LOOKUP_CODE
                    , MEANING TRX_CLASS
             from
                    AR_LOOKUPS
             Where
                    LOOKUP_TYPE = 'INV/CM' )
     , Trx_type as
     (
             Select
                    rctt.CUST_TRX_TYPE_ID
                    , rctt.NAME Trx_type_name
                    , rctt.DESCRIPTION Trx_type_desc
                    , rctt.TYPE Trx_type_code
                    , rctt.ACCOUNTING_AFFECT_FLAG
                    , rctt.CUST_TRX_TYPE_SEQ_ID
             from
                    RA_CUST_TRX_TYPES_ALL rctt)
     , Daterange as
     (
             SELECT
                    (:P_AS_OF_DATE) - (LEVEL-1) THEDATE
             FROM
                    DUAL
             CONNECT BY LEVEL < 400) , PREVIOUS_PERIOD AS
     (
             SELECT
                    PERIOD_NAME PREVIOUS_PERIOD_NAME
                    , START_DATE PREVIOUS_START_DATE
                    , END_DATE PREVIOUS_END_DATE
             FROM
                    GL_PERIODS
             WHERE
                    UPPER(PERIOD_SET_NAME)='MD FISCAL'
             AND    START_DATE            <= ADD_MONTHS(TRUNC(:P_AS_OF_DATE),-3)
             AND    END_DATE              >= ADD_MONTHS(TRUNC(:P_AS_OF_DATE),-3))--
     ,credit_memo as
     (
             SELECT
                    ara.APPLIED_CUSTOMER_TRX_ID customer_trx_id
                    , ara.APPLIED_PAYMENT_SCHEDULE_ID payment_schedule_id
                    , drr.thedate
                    , SUM (NVL (ara.amount_applied, 0)) amt_app
             FROM
                    ar_receivable_applications_all ara
                    , Daterange drr
             WHERE
                    1                    =1
             AND    TRUNC (ara.gl_date)  <= TRUNC(drr.thedate)
             AND    ara.application_type = 'CM'
             group by
                    ara.APPLIED_CUSTOMER_TRX_ID
                    , ara.APPLIED_PAYMENT_SCHEDULE_ID
                    , drr.thedate
             order by
                    2 desc
                    , 3 desc ) ,CASH_Details as
     (
             SELECT
                    ara.APPLIED_CUSTOMER_TRX_ID customer_trx_id
                    , ara.APPLIED_PAYMENT_SCHEDULE_ID payment_schedule_id
                    , drr.thedate
                    , SUM (NVL (ara.amount_applied, 0)) amt_app
             FROM
                    ar_receivable_applications_all ara
                    , Daterange drr
             WHERE
                    1                    =1
             AND    TRUNC (ara.gl_date)  <= TRUNC(drr.thedate)
             AND    ara.application_type = 'CASH'
             group by
                    ara.APPLIED_CUSTOMER_TRX_ID
                    , ara.APPLIED_PAYMENT_SCHEDULE_ID
                    , drr.thedate
             order by
                    2 desc
                    , 3 desc ) --
     , Adjustment AS
     (
             SELECT
                    aaa.customer_trx_id
                    , aaa.payment_schedule_id
                    , drr.thedate
                    , sum(nvl(aaa.amount,0)) amt_app
             FROM
                    ar_adjustments_all aaa
                    , Daterange drr
             WHERE
                    1                   =1
             AND    TRUNC (aaa.gl_date) <= TRUNC(drr.thedate)
             AND    aaa.postable        = 'Y'
             group by
                    aaa.customer_trx_id
                    , aaa.payment_schedule_id
                    , drr.thedate
             order by
                    2 desc
                    , 3 desc) ,APPLIED_AMOUNT as
     (
             SELECT
                    ara.APPLIED_CUSTOMER_TRX_ID customer_trx_id
                    , ara.APPLIED_PAYMENT_SCHEDULE_ID payment_schedule_id
                    , drr.thedate
                    , SUM (NVL (ara.amount_applied, 0)) amt_app
             FROM
                    ar_receivable_applications_all ara
                    , Daterange drr
             WHERE
                    1                   =1
             AND    TRUNC (ara.gl_date) <= TRUNC(drr.thedate)
             group by
                    ara.APPLIED_CUSTOMER_TRX_ID
                    , ara.APPLIED_PAYMENT_SCHEDULE_ID
                    , drr.thedate
             order by
                    2 desc
                    , 3 desc ) , PO_NUM as
     (
             Select
                    T3.CUSTOMER_TRX_ID
                    , ( LISTAGG(T3.PO, ';' ON OVERFLOW TRUNCATE) WITHIN GROUP (ORDER BY T3.CUSTOMER_TRX_ID,T3.PO)) PO_NUMBER
             FROM
                    (
                            Select DISTINCT
                                   RAL.CUSTOMER_TRX_ID
                                   , DECODE(RAL.INTERFACE_LINE_CONTEXT
                                           , 'Century' , RAL.INTERFACE_LINE_ATTRIBUTE3
                                                   , NULL) PO
                            FROM
                                   RA_CUSTOMER_TRX_LINES_ALL RAL
                            --WHERE
                            --RAL.CUSTOMER_TRX_ID = rct.customer_trx_id
                    )T3
             group by
                    T3.CUSTOMER_TRX_ID) , AR_BAL AS
     (
             SELECT
                    RA.CUSTOMER_TRX_ID
                    , HC.ACCOUNT_NAME PARTY_NAME
                    , HC.ACCOUNT_NUMBER CUSTOMER_NUMBER
                    , DR.THEDATE
                    , APS.AMOUNT_DUE_ORIGINAL
                    , APS1.AMOUNT_DUE_ORIGINAL AMOUNT_DUE_ORIGINAL_PR
                    -- , APS.AMOUNT_DUE_REMAINING
                    , RA.TRX_NUMBER
                    , RA.TRX_DATE
                    , APS.GL_DATE
                    , APS.DUE_DATE
                    , (NVL(APS.AMOUNT_DUE_ORIGINAL,0) -NVL(AA.AMT_APP,0)+NVL(AD.AMT_APP,0)) AMOUNT_DUE_REM_CAl
                    , (NVL(APS1.AMOUNT_DUE_ORIGINAL,0)-NVL(AA1.AMT_APP,0)+NVL(AD1.AMT_APP,0)) AMOUNT_DUE_REM_CAl_PREVIOUS
                    , NVL(CD.AMT_APP,0) CASH_AMOUNT
                    , NVL(CD1.AMT_APP,0) CASH_AMOUNT_PREVIOUS
                    , NVL(CM.AMT_APP,0) CREDIT_AMOUNT
                    , APS.INVOICE_CURRENCY_CODE
                    , NVL(CD.AMT_APP,0)+NVL(CM.AMT_APP,0) Payment_Amount
                    ,trunc(PP.PREVIOUS_START_DATE) PREVIOUS_START_DATE
                    ,trunc(PP.PREVIOUS_END_DATE) PREVIOUS_END_DATE
             FROM
                    RA_CUSTOMER_TRX_ALL RA
                    , AR_PAYMENT_SCHEDULES_ALL APS
                    , AR_PAYMENT_SCHEDULES_ALL APS1
                    , RA_CUST_TRX_TYPES_ALL RT
                    , HZ_CUST_ACCOUNTS HC
                    , ADJUSTMENT AD
                    , ADJUSTMENT AD1
                    , CASH_DETAILS CD
                    , CASH_DETAILS CD1
                    , CREDIT_MEMO CM
                    , APPLIED_AMOUNT AA
                    , APPLIED_AMOUNT AA1
                    , DATERANGE DR
                    , PO_NUM
                    , PREVIOUS_PERIOD PP
             WHERE
                    1                       =1
             AND    RA.CUSTOMER_TRX_ID      = APS.CUSTOMER_TRX_ID(+)
             AND    RA.CUSTOMER_TRX_ID      = APS1.CUSTOMER_TRX_ID(+)
             AND    RA.BILL_TO_CUSTOMER_ID  = HC.CUST_ACCOUNT_ID(+)
             AND    HC.STATUS               = 'A'
             AND    RA.ORG_ID               = APS.ORG_ID
             AND    RA.ORG_ID               = APS1.ORG_ID
             AND    RA.CUST_TRX_TYPE_SEQ_ID = RT.CUST_TRX_TYPE_SEQ_ID
             AND    RT.TYPE                 = 'INV'
             AND    aps.status IN ('OP'
                                  ,'CL')
             AND    APS.CLASS != 'PMT'
             AND    aps1.status IN ('OP'
                                   ,'CL')
             AND    APS1.CLASS                    != 'PMT'
             AND    RA.CUSTOMER_TRX_ID            = AD.CUSTOMER_TRX_ID(+)
             AND    APS.PAYMENT_SCHEDULE_ID       = AD.PAYMENT_SCHEDULE_ID (+)
             AND    RA.CUSTOMER_TRX_ID            = AD1.CUSTOMER_TRX_ID(+)
             AND    APS1.PAYMENT_SCHEDULE_ID      = AD1.PAYMENT_SCHEDULE_ID (+)
             AND    RA.CUSTOMER_TRX_ID            = CD.CUSTOMER_TRX_ID(+)
             AND    APS.PAYMENT_SCHEDULE_ID       = CD.PAYMENT_SCHEDULE_ID (+)
             AND    RA.CUSTOMER_TRX_ID            = CD1.CUSTOMER_TRX_ID(+)
             AND    APS.PAYMENT_SCHEDULE_ID       = CD1.PAYMENT_SCHEDULE_ID (+)
             AND    RA.CUSTOMER_TRX_ID            = CM.CUSTOMER_TRX_ID(+)
             AND    APS.PAYMENT_SCHEDULE_ID       = CM.PAYMENT_SCHEDULE_ID(+)
             AND    RA.CUSTOMER_TRX_ID            = AA.CUSTOMER_TRX_ID (+)
             AND    APS.PAYMENT_SCHEDULE_ID       = AA.PAYMENT_SCHEDULE_ID (+)
             AND    RA.CUSTOMER_TRX_ID            = AA1.CUSTOMER_TRX_ID (+)
             AND    APS1.PAYMENT_SCHEDULE_ID      = AA1.PAYMENT_SCHEDULE_ID (+)
             AND    RA.customer_trx_id            = PO_NUM.customer_trx_id(+)
             AND    trunc(PP.PREVIOUS_START_DATE) = trunc(CD1.thedate(+))
             AND    trunc(DR.thedate)             = trunc(CD.thedate(+))
             AND    trunc(DR.thedate)             = trunc(CM.thedate(+))
             AND    trunc(DR.thedate)             = trunc(AD.thedate(+))
             AND    trunc(PP.PREVIOUS_START_DATE) = trunc(AD1.thedate(+))
             AND    trunc(DR.thedate)             = trunc(AA.thedate(+))
             AND    trunc(PP.PREVIOUS_START_DATE) = trunc(AA1.thedate(+))
             AND    trunc(aps.gl_date)            <= trunc(DR.thedate)
             AND    trunc(aps.gl_date_closed)     > trunc(DR.thedate)
             AND    trunc(aps1.gl_date)           >= trunc(PP.PREVIOUS_START_DATE)
             AND    trunc(aps1.gl_date_closed)    > trunc(PP.PREVIOUS_START_DATE) ) --
     , DSO_Main AS
     (
             select
                    ROUND(decode(AMOUNT_Diff_amount
                            ,0,1, AMOUNT_Diff_amount)/decode(Cash_Diff_amount
                            ,0,1, Cash_Diff_amount),2) DSO
                    , TRX_NUMBER
                    , CUSTOMER_TRX_ID
             from
                    (
                            select
                                   AR_BAL.AMOUNT_DUE_REM_CAl_PREVIOUS - AR_BAL.AMOUNT_DUE_REM_CAl AMOUNT_Diff_amount
                                   , CASH_AMOUNT_PREVIOUS             - CASH_AMOUNT Cash_Diff_amount
                                   , AR_BAL.TRX_NUMBER
                                   , AR_BAL.CUSTOMER_TRX_ID
                            from
                                   AR_BAL
                            where
                                   1              =1
                            AND    AR_BAL.THEDATE = (:P_AS_OF_DATE)
                            -- and     AR_BAL.AMOUNT_DUE_REM_CAl_PREVIOUS <> AR_BAL.AMOUNT_DUE_REM_CAl
                    ) )
     select
            *
     from
            AR_BAL