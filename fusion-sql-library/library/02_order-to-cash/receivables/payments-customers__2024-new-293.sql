-- ============================================================
-- REPORT  : Payments Customers (receivables)
-- MODULE  : 02_order-to-cash / receivables
-- TABLES  : AR_ADJUSTMENTS_ALL, AR_CASH_RECEIPTS_ALL, AR_COLLECTORS, AR_LOOKUPS, AR_PAYMENT_SCHEDULES_ALL, AR_RECEIVABLE_APPLICATIONS_ALL, GL_CODE_COMBINATIONS, GL_DATE, GL_PERIODS, HZ_CUST_ACCOUNTS, HZ_CUST_ACCT_SITES_ALL, HZ_CUST_PROFILE_CLASSES, HZ_CUST_SITE_USES_ALL, HZ_CUSTOMER_PROFILES_F, HZ_PARTIES, HZ_PARTY_SITES, PO_NUM, RA_CUST_TRX_LINE_GL_DIST_ALL, RA_CUST_TRX_TYPES_ALL, RA_CUSTOMER_TRX_ALL, RA_CUSTOMER_TRX_LINES_ALL, RA_SALESREPS, RA_TERMS, RA_TERMS_TL
-- PARAMS  : :P_AS_OF_DATE, :P_CURRENCY, :P_CUST_NUM, :P_INVOICE_CURRENCY_CODE, :P_LEDGER, :P_PARTY_NAME, :P_TRANS_TYPE, :P_TRX_CL
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 293.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : payments, customers
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
-- (Hp.Party_Name||'-'||'('||hc.account_number||')')
--*----------------------------------------------------------------------------------------------*
--* $*$ M O D I F I C A T I O N   L O G
--*----------------------------------------------------------------------------------------------*
--* Date             Programmer           Change Req#  Description
--* -------------   -------------------  ----------   -------------------------------------------------------*
--* 20 July 2023   Uday Bhaskar Intial Development of the report
--* 28 July 2023   Uday Bhaskar Added GL code combination
--* -------------   -------------------  ------------ -------------------------------------------------------*
-- select * from(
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
             AND    END_DATE              >= ADD_MONTHS(TRUNC(:P_AS_OF_DATE),-3)) ,credit_memo as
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
                    , drr.thedate ) ,CASH_Details as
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
                    , drr.thedate ) ,CASH_Details_PP as
     (
             SELECT
                    ara.APPLIED_CUSTOMER_TRX_ID customer_trx_id
                    , ara.APPLIED_PAYMENT_SCHEDULE_ID payment_schedule_id
                    , PP.PREVIOUS_END_DATE
                    , SUM (NVL (ara.amount_applied, 0)) amt_app
             FROM
                    ar_receivable_applications_all ara
                    , PREVIOUS_PERIOD pp
             WHERE
                    1                    =1
             AND    TRUNC (ara.gl_date)  <= TRUNC(PP.PREVIOUS_END_DATE)
             AND    ara.application_type = 'CASH'
             group by
                    ara.APPLIED_CUSTOMER_TRX_ID
                    , ara.APPLIED_PAYMENT_SCHEDULE_ID
                    ,PP.PREVIOUS_END_DATE ) , Adjustment AS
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
                    , drr.thedate ) , Adjustment_PP AS
     (
             SELECT
                    aaa.customer_trx_id
                    , aaa.payment_schedule_id
                    , PP.PREVIOUS_END_DATE
                    , sum(nvl(aaa.amount,0)) amt_app
             FROM
                    ar_adjustments_all aaa
                    , PREVIOUS_PERIOD pp
             WHERE
                    1                   =1
             AND    TRUNC (aaa.gl_date) <= TRUNC(PP.PREVIOUS_END_DATE)
             AND    aaa.postable        = 'Y'
             group by
                    aaa.customer_trx_id
                    , aaa.payment_schedule_id
                    , PP.PREVIOUS_END_DATE ) ,APPLIED_AMOUNT as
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
                    , drr.thedate ) ,APPLIED_AMOUNT_PP as
     (
             SELECT
                    ara.APPLIED_CUSTOMER_TRX_ID customer_trx_id
                    , ara.APPLIED_PAYMENT_SCHEDULE_ID payment_schedule_id
                    , PP.PREVIOUS_END_DATE
                    , SUM (NVL (ara.amount_applied, 0)) amt_app
             FROM
                    ar_receivable_applications_all ara
                    , PREVIOUS_PERIOD pp
             WHERE
                    1                   =1
             AND    TRUNC (ara.gl_date) <= TRUNC(PP.PREVIOUS_END_DATE)
             group by
                    ara.APPLIED_CUSTOMER_TRX_ID
                    , ara.APPLIED_PAYMENT_SCHEDULE_ID
                    , PP.PREVIOUS_END_DATE ) , PO_NUM as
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
                    T3.CUSTOMER_TRX_ID) , CREDIT_AMOUNT_Current AS
     (
             SELECT
                    SUM(TOTAL_SALE_AMOUNT) amount
                    ,customer_trx_id
                    , thedate
             FROM
                    (
                            select
                                   rct.trx_number trx_number
                                   ,rct.customer_trx_id
                                   ,NVL(RCTLA.EXTENDED_AMOUNT,0)+nvl(TAX.extended_amount,0)TOTAL_SALE_AMOUNT
								   , drr.thedate
                            from
                                   ra_customer_trx_all rct
                                   ,ra_customer_trx_lines_all rctla
                                   ,ra_customer_trx_lines_all TAX
                                   ,ra_terms rt
                                   , Daterange drr
                            where
                                   1                  =1
                            and    rct.customer_trx_id= rctla.customer_trx_id
                            and    rct.term_id        =rt.term_id
                            AND    RCT.complete_flag  = 'Y'
                            and    rt.name not in('IMMEDIATE'
                                                  ,'Prepayment')
                            and    rctla.line_type            ='LINE'
                            and    rctla.customer_trx_line_id = Tax.link_to_cust_trx_line_id(+)
                            and    tax.line_type(+)           ='TAX'
                            AND    TRUNC (rct.trx_date)       <= TRUNC(drr.thedate) )
             GROUP BY
                    customer_trx_id
                    , thedate ) , CREDIT_AMOUNT_PREVIOUS AS
     (
             SELECT
                    SUM(TOTAL_SALE_AMOUNT) amount
                    ,customer_trx_id
                    , PREVIOUS_END_DATE
             FROM
                    (
                            select
                                   rct.trx_number trx_number
                                   ,rct.customer_trx_id
                                   ,(NVL((RCTLA.EXTENDED_AMOUNT),0)+nvl(to_char(((TAX.extended_amount)),fnd_currency.get_format_mask(RCT.invoice_currency_code,40)),0))TOTAL_SALE_AMOUNT
                                   , PP.PREVIOUS_END_DATE
                            from
                                   ra_customer_trx_all rct
                                   ,ra_customer_trx_lines_all rctla
                                   ,ra_customer_trx_lines_all TAX
                                   ,ra_terms rt
                                   , PREVIOUS_PERIOD pp
                            where
                                   1                  =1
                            and    rct.customer_trx_id= rctla.customer_trx_id
                            and    rct.term_id        =rt.term_id
                            AND    RCT.complete_flag  = 'Y'
                            and    rt.name not in('IMMEDIATE'
                                                  ,'Prepayment')
                            and    rctla.line_type            ='LINE'
                            and    rctla.customer_trx_line_id = Tax.link_to_cust_trx_line_id(+)
                            and    tax.line_type(+)           ='TAX'
                            AND    TRUNC (rct.trx_date)       <= TRUNC(PP.PREVIOUS_END_DATE) )
             GROUP BY
                    customer_trx_id
                    , PREVIOUS_END_DATE ) , AR_BAL AS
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
                    -- , CAC.amount INVOICE_Credit_AMOUNT_AOD
                    -- , CAP.amount INVOICE_Credit_AMOUNT_POD
             FROM
                    RA_CUSTOMER_TRX_ALL RA
                    , AR_PAYMENT_SCHEDULES_ALL APS
                    , AR_PAYMENT_SCHEDULES_ALL APS1
                    , RA_CUST_TRX_TYPES_ALL RT
                    , HZ_CUST_ACCOUNTS HC
                    , ADJUSTMENT AD
                    , Adjustment_PP AD1
                    , CASH_DETAILS CD
                    , CASH_Details_PP CD1
                    , CREDIT_MEMO CM
                    , APPLIED_AMOUNT AA
                    , APPLIED_AMOUNT_PP AA1
                    , DATERANGE DR
                    , PO_NUM
                    , PREVIOUS_PERIOD PP
                    -- , CREDIT_AMOUNT_Current CAC
                    -- , CREDIT_AMOUNT_PREVIOUS CAP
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
             AND    APS1.CLASS               != 'PMT'
             AND    RA.CUSTOMER_TRX_ID       = AD.CUSTOMER_TRX_ID(+)
             AND    APS.PAYMENT_SCHEDULE_ID  = AD.PAYMENT_SCHEDULE_ID (+)
             AND    RA.CUSTOMER_TRX_ID       = AD1.CUSTOMER_TRX_ID(+)
             AND    APS1.PAYMENT_SCHEDULE_ID = AD1.PAYMENT_SCHEDULE_ID (+)
             AND    RA.CUSTOMER_TRX_ID       = CD.CUSTOMER_TRX_ID(+)
             AND    APS.PAYMENT_SCHEDULE_ID  = CD.PAYMENT_SCHEDULE_ID (+)
             AND    RA.CUSTOMER_TRX_ID       = CD1.CUSTOMER_TRX_ID(+)
             AND    APS.PAYMENT_SCHEDULE_ID  = CD1.PAYMENT_SCHEDULE_ID (+)
             AND    RA.CUSTOMER_TRX_ID       = CM.CUSTOMER_TRX_ID(+)
             AND    APS.PAYMENT_SCHEDULE_ID  = CM.PAYMENT_SCHEDULE_ID(+)
             AND    RA.CUSTOMER_TRX_ID       = AA.CUSTOMER_TRX_ID (+)
             AND    APS.PAYMENT_SCHEDULE_ID  = AA.PAYMENT_SCHEDULE_ID (+)
             AND    RA.CUSTOMER_TRX_ID       = AA1.CUSTOMER_TRX_ID (+)
             AND    APS1.PAYMENT_SCHEDULE_ID = AA1.PAYMENT_SCHEDULE_ID (+)
             AND    RA.customer_trx_id       = PO_NUM.customer_trx_id(+)
             -- AND    RA.customer_trx_id       = CAC.customer_trx_id(+)
                    -- AND     RA.customer_trx_id          = CAP.customer_trx_id(         +)
                    -- AND     trunc(PP.PREVIOUS_END_DATE) = trunc(CAP.PREVIOUS_END_DATE( +))
             AND    trunc(PP.PREVIOUS_END_DATE) = trunc(CD1.PREVIOUS_END_DATE(+))
             AND    trunc(DR.thedate)           = trunc(CD.thedate(+))
             AND    trunc(DR.thedate)           = trunc(CM.thedate(+))
             AND    trunc(DR.thedate)           = trunc(AD.thedate(+))
             AND    trunc(PP.PREVIOUS_END_DATE) = trunc(AD1.PREVIOUS_END_DATE(+))
             AND    trunc(DR.thedate)           = trunc(AA.thedate(+))
             AND    trunc(PP.PREVIOUS_END_DATE) = trunc(AA1.PREVIOUS_END_DATE(+))
             -- AND    trunc(DR.thedate)           = trunc(CAC.thedate(+))
             AND    trunc(aps.gl_date)          <= trunc(DR.thedate)
             AND    trunc(aps.gl_date_closed)   > trunc(DR.thedate)
             AND    trunc(aps1.gl_date)         >= trunc(PP.PREVIOUS_END_DATE)
             AND    trunc(aps1.gl_date_closed)  > trunc(PP.PREVIOUS_END_DATE)
             -- AND ra.TRX_NUMBER='24295968'
     ) , DSO_Main AS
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
                                   , CASH_AMOUNT_PREVIOUS             -CASH_AMOUNT Cash_Diff_amount
                                   , AR_BAL.TRX_NUMBER
                                   , AR_BAL.CUSTOMER_TRX_ID
                            from
                                   AR_BAL
                            where
                                   1              =1
                            AND    AR_BAL.THEDATE = (:P_AS_OF_DATE) ) )
     select
            ACCOUNT_NAME
            , ACCOUNT_NUMBER
            , Customer_Profile_Class
            , Customer_Risk
            , Customer_Address
            -- , hp_Customer_Address
            , Country_code
            , Collector
            , Payment_Terms
            , DSO
            , Credit_Limit
            , Credit_Insurance
            , cm_amount
            , cash_amount
            , invoice_currency_code
            , (
                    Case
                    when
                            :P_Currency = 'Ledger Currency'
                    then
                            "1 to 30"
                    else
                            "1 to 30 Native"
                    END ) "1 to 30"
            , (
                    Case
                    when
                            :P_Currency = 'Ledger Currency'
                    then
                            not_due_amount
                    else
                            not_due_amount_Native
                    END ) not_due_amount
            , (
                    Case
                    when
                            :P_Currency = 'Ledger Currency'
                    then
                            "31 to 60"
                    else
                            "31 to 60 Native"
                    END ) "31 to 60"
            , (
                    Case
                    when
                            :P_Currency = 'Ledger Currency'
                    then
                            "61 to 90"
                    else
                            "61 to 90 Native"
                    END ) "61 to 90"
            , (
                    Case
                    when
                            :P_Currency = 'Ledger Currency'
                    then
                            "91 to 180"
                    else
                            "91 to 180 Native"
                    END ) "91 to 180"
            , (
                    Case
                    when
                            :P_Currency = 'Ledger Currency'
                    then
                            "181 to 360"
                    else
                            "181 to 360 Native"
                    END ) "181 to 360 Native"
            , (
                    Case
                    when
                            :P_Currency = 'Ledger Currency'
                    then
                            "More than 360"
                    else
                            "More than 360 Native"
                    END ) "More than 360 Native"
            , (
                    Case
                    when
                            :P_Currency = 'Ledger Currency'
                    then
                            amt_due_remaining
                    else
                            amt_due_remaining_Native
                    END ) amt_due_remaining
            , PRIMARY_SALES_REP_NAME
            , CUSTOMER_NUMBER
            , CUSTOMER_NAME
     from
            (
                    SELECT
                           ACCOUNT_NAME
                           , ACCOUNT_NUMBER
                           , Customer_Profile_Class
                           , Customer_Risk
                           , Customer_Address
                           -- , hp_Customer_Address
                           , Country_code
                           , Collector
                           , Payment_Terms
                           , DSO
                           , Credit_Limit
                           , Credit_Insurance
                           , invoice_currency_code
                           , PRIMARY_SALES_REP_NAME
                           , SUM(amt_due_remaining)       AS amt_due_remaining_Native
                           , SUM(amt_due_remaining_USD)   AS amt_due_remaining
                           , SUM("Not Due Amount")        AS not_due_amount
                           , SUM("Not Due Amount Native") AS not_due_amount_Native
                           , -SUM("CM Amount")            AS cm_amount
                           , -SUM("CASH Amount")          AS cash_amount
                           , SUM("1 to 30")               AS "1 to 30"
                           , SUM("1 to 30 Native")        AS "1 to 30 Native"
                           , SUM("31 to 60")              AS "31 to 60"
                           , SUM("31 to 60 Native")       AS "31 to 60 Native"
                           , SUM("61 to 90")              AS "61 to 90"
                           , SUM("61 to 90 Native")       AS "61 to 90 Native"
                           , SUM("91 to 180")             AS "91 to 180"
                           , SUM("91 to 180 Native")      AS "91 to 180 Native"
                           , SUM("181 to 360")            AS "181 to 360"
                           , SUM("181 to 360 Native")     AS "181 to 360 Native"
                           , SUM("More than 360")         AS "More than 360"
                           , SUM("More than 360 Native")  AS "More than 360 Native"
                           , CUSTOMER_NUMBER
                           , CUSTOMER_NAME
                    FROM
                           (
                                   select
                                          ACCOUNT_NAME
                                          , ACCOUNT_Number
                                          , Payment_Terms
                                          , purchase_order
                                          , gl_date
                                          , due_date
                                          , total_days
                                          ,
                                          case
                                          when
                                                  total_days < 1
                                          then
                                                  amt_due_remaining*exchange_rate
                                          end "Not Due Amount"
                                          ,
                                          case
                                          when
                                                  total_days < 1
                                          then
                                                  amt_due_remaining
                                          end "Not Due Amount Native"
                                          , -1*"CM Amount"*exchange_rate "CM Amount"
                                          , -1*"CASH Amount"*exchange_rate "CASH Amount"
                                          ,
                                          case
                                          when
                                                  total_days between 1
                                                  and 30
                                          then
                                                  amt_due_remaining*exchange_rate
                                          end "1 to 30"
                                          ,
                                          case
                                          when
                                                  total_days between 1
                                                  and 30
                                          then
                                                  amt_due_remaining
                                          end "1 to 30 Native"
                                          ,
                                          case
                                          when
                                                  total_days between 31
                                                  and 60
                                          then
                                                  amt_due_remaining*exchange_rate
                                          end "31 to 60"
                                          ,
                                          case
                                          when
                                                  total_days between 31
                                                  and 60
                                          then
                                                  amt_due_remaining
                                          end "31 to 60 Native"
                                          ,
                                          case
                                          when
                                                  total_days between 61
                                                  and 90
                                          then
                                                  amt_due_remaining*exchange_rate
                                          end "61 to 90"
                                          ,
                                          case
                                          when
                                                  total_days between 61
                                                  and 90
                                          then
                                                  amt_due_remaining
                                          end "61 to 90 Native"
                                          ,
                                          case
                                          when
                                                  total_days between 91
                                                  and 180
                                          then
                                                  amt_due_remaining*exchange_rate
                                          end "91 to 180"
                                          ,
                                          case
                                          when
                                                  total_days between 91
                                                  and 180
                                          then
                                                  amt_due_remaining
                                          end "91 to 180 Native"
                                          ,
                                          case
                                          when
                                                  total_days between 181
                                                  and 360
                                          then
                                                  amt_due_remaining*exchange_rate
                                          end "181 to 360"
                                          ,
                                          case
                                          when
                                                  total_days between 181
                                                  and 360
                                          then
                                                  amt_due_remaining
                                          end "181 to 360 Native"
                                          ,
                                          case
                                          when
                                                  total_days > to_number('360')
                                          then
                                                  amt_due_remaining*exchange_rate
                                          end "More than 360"
                                          ,
                                          case
                                          when
                                                  total_days > to_number('360')
                                          then
                                                  amt_due_remaining
                                          end "More than 360 Native"
                                          , "Transaction Date"
                                          , "Transaction Number"
                                          , (
                                                  Case
                                                  when
                                                          :P_Currency = 'Ledger Currency'
                                                  then
                                                          'USD'
                                                  else
                                                          invoice_currency_code
                                                  END ) invoice_currency_code
                                          , exchange_rate
                                          , amount_due_original
                                          , nvl(amount_due_original,'0')*nvl(exchange_rate,1) amount_due_original_USD
                                          , amount_adjusted
                                          , (nvl(amount_due_original,'0')+nvl(amount_adjusted,'0')) "Open_amount_adjusted"
                                          , (nvl(amount_due_original,'0')+nvl(amount_adjusted,'0'))*exchange_rate "amount_due_adjusted"
                                          , nvl(amt_due_remaining,'0') amt_due_remaining
                                          , nvl(amt_due_remaining,0)*nvl(exchange_rate,1) amt_due_remaining_USD
                                          , Customer_Profile_Class
                                          , Customer_Risk
                                          , Customer_Address
                                          -- , hp_Customer_Address
                                          , COUNTRY AS Country_code
                                          , Collector
                                          , DSO
                                          , Credit_Limit
                                          , Credit_Insurance
                                          , PRIMARY_SALES_REP_NAME
                                          , CUSTOMER_NUMBER
                                          , CUSTOMER_NAME
                                          , TRX_CLASS
                                   from
                                          (
                                                  Select
                                                         hc.ACCOUNT_NAME Account_name
                                                         , hc.account_number Account_Number
                                                         , TRUNC(TO_DATE(aps.due_date,'YYYY-MM-DD')) due_date
                                                         , TRUNC(TO_DATE(aps.gl_date,'YYYY-MM-DD')) gl_date
                                                         , to_date(trunc(:p_as_of_date)) - aps.due_date total_days
                                                         , nvl(TRUNC(ra.trx_date),null) "Transaction Date"
                                                         , ra.trx_number "Transaction Number"
                                                         , nvl(ra.purchase_order,null) purchase_order
                                                         , aps.invoice_currency_code
                                                         , nvl(aps.exchange_rate,1) exchange_rate
                                                         , aps.amount_due_original
                                                         , aps.amount_adjusted
                                                         , nvl(
                                                         (
                                                                 SELECT
                                                                        SUM(app1.amount_applied)
                                                                 FROM
                                                                        ar_receivable_applications_all app1
                                                                        , ra_customer_trx_all rct1
                                                                        , ar_payment_schedules_all ps_cm1
                                                                 where
                                                                        app1.application_type        = 'CM'
                                                                 and    app1.applied_customer_trx_id = rct1.customer_trx_id
                                                                 and    app1.payment_schedule_id     = ps_cm1.payment_schedule_id
                                                                 and    TRUNC (app1.gl_date)         <= :p_as_of_date
                                                                 and    rct1.trx_number              = ra.trx_number
                                                                 and    ps_cm1.org_id                = ra.org_id ),null) "CM Amount"
                                                         , nvl(
                                                         (
                                                                 SELECT
                                                                        SUM(app2.amount_applied)
                                                                 FROM
                                                                        ar_receivable_applications_all app2
                                                                        , ar_cash_receipts_all rcpt2
                                                                        , ar_payment_schedules_all ps_rcpt2
                                                                        , ra_customer_trx_all inv2
                                                                 where
                                                                        app2.application_type            = 'CASH'
                                                                 and    app2.applied_customer_trx_id     = inv2.customer_trx_id
                                                                 and    app2.cash_receipt_id             = rcpt2.cash_receipt_id
                                                                 and    app2.payment_schedule_id         = ps_rcpt2.payment_schedule_id
                                                                 and    app2.applied_payment_schedule_id = aps.payment_schedule_id
                                                                 and    TRUNC (app2.gl_date)             <= :p_as_of_date
                                                                 and    inv2.trx_number                  = aps.trx_number
                                                                 and    ps_rcpt2.org_id                  = aps.org_id ),null) "CASH Amount"
                                                         , (
                                                                 Case
                                                                         TRX_CL.TRX_CLASS
                                                                 When
                                                                         'Credit Memo'
                                                                 Then
                                                                         (aps.amount_due_original + nvl(
                                                                         (
                                                                                 SELECT
                                                                                        SUM (NVL (ara.amount_applied, 0))
                                                                                 FROM
                                                                                        ar_receivable_applications_all ara
                                                                                 WHERE
                                                                                        1=1
                                                                                        --                               AND ara.applied_customer_trx_id = aps.customer_trx_id
                                                                                        --                               AND ara.applied_payment_schedule_id = aps.payment_schedule_id
                                                                                 AND    ara.customer_trx_id     = aps.customer_trx_id
                                                                                 AND    ara.payment_schedule_id = aps.payment_schedule_id
                                                                                 AND    (
                                                                                                (
                                                                                                        ara.REVERSAL_GL_DATE is Null)
                                                                                        OR TRUNC(ara.reversal_GL_DATE) > :p_as_of_date)
                                                                                 AND    TRUNC (ara.gl_date)            <= :p_as_of_date ),0) + NVL(
                                                                         (
                                                                                 SELECT
                                                                                        sum(nvl(aaa.amount,0))
                                                                                 FROM
                                                                                        ar_adjustments_all aaa
                                                                                 WHERE
                                                                                        aaa.payment_schedule_id = aps.payment_schedule_id
                                                                                 AND    aaa.postable            = 'Y'
                                                                                 AND    aaa.gl_date             <= :p_as_of_date ),0) )
                                                                 else
                                                                         (aps.amount_due_original - nvl(
                                                                         (
                                                                                 SELECT
                                                                                        SUM (NVL (ara.amount_applied, 0))
                                                                                 FROM
                                                                                        ar_receivable_applications_all ara
                                                                                 WHERE
                                                                                        1                               =1
                                                                                 AND    ara.applied_customer_trx_id     = aps.customer_trx_id
                                                                                 AND    ara.applied_payment_schedule_id = aps.payment_schedule_id
                                                                                        --                               AND ara.customer_trx_id = aps.customer_trx_id
                                                                                        --                               AND ara.payment_schedule_id = aps.payment_schedule_id
                                                                                 AND    (
                                                                                                (
                                                                                                        ara.REVERSAL_GL_DATE is Null)
                                                                                        OR TRUNC(ara.reversal_GL_DATE) > :p_as_of_date)
                                                                                 AND    TRUNC (ara.gl_date)            <= :p_as_of_date ),0) + NVL(
                                                                         (
                                                                                 SELECT
                                                                                        sum(nvl(aaa.amount,0))
                                                                                 FROM
                                                                                        ar_adjustments_all aaa
                                                                                 WHERE
                                                                                        aaa.payment_schedule_id = aps.payment_schedule_id
                                                                                 AND    aaa.postable            = 'Y'
                                                                                 AND    aaa.gl_date             <= :p_as_of_date ),0) )
                                                                 end ) amt_due_remaining
                                                         , (Bill_to_CUST.ADDRESS1 ||' '|| Bill_to_CUST.ADDRESS2 ||' '|| Bill_to_CUST.CITY ||' '|| Bill_to_CUST.STATE ||' '|| Bill_to_CUST.COUNTY ||' '|| Bill_to_CUST.POSTAL_CODE) Customer_Address
                                                         -- , (hp.ADDRESS1 ||' '|| hp.ADDRESS2 ||' '|| hp.CITY ||' '|| hp.STATE ||' '|| hp.COUNTY ||' '|| hp.POSTAL_CODE) hp_Customer_Address
                                                         ,Bill_to_CUST.CUST_CLASS Customer_Profile_Class
                                                         ,Bill_to_CUST.RISK_CODE Customer_Risk
                                                         ,Bill_to_CUST.Collector
														 ,DSO_Main.dso
                                                         ,Bill_to_CUST.CREDIT_LIMIT
                                                         ,Bill_to_CUST.ATTRIBUTE10 Credit_Insurance
                                                         ,Bill_to_CUST.COUNTRY
                                                         ,Bill_to_CUST.Payment_Terms
                                                         ,RAS.NAME         AS PRIMARY_SALES_REP_NAME
                                                         , HP.PARTY_NUMBER AS CUSTOMER_NUMBER
                                                         , HP.PARTY_NAME   AS CUSTOMER_NAME
                                                         , TRX_CL.TRX_CLASS
                                                         , Trx_type.Trx_type_name
                                                  FROM
                                                         ra_customer_trx_all ra
                                                         , ar_payment_schedules_all aps
                                                         , hz_cust_accounts hc
                                                         , hz_parties hp
                                                         , hz_cust_acct_sites_all hcasa_bill
                                                         , hz_cust_site_uses_all hcsua_bill
                                                         , hz_party_sites hps_bill
                                                         -- , ra_terms pt
                                                         ,code_combination CC
                                                         ,Bill_to_CUST
                                                         ,RA_SALESREPS RAS
                                                         , TRX_CL
                                                         , Trx_type
														 , DSO_Main
                                                  WHERE
                                                         1                            = 1
                                                  AND    Trx_type.Trx_type_code       =TRX_CL.LOOKUP_CODE(+)
                                                  AND    RA.CUST_TRX_TYPE_SEQ_ID      =Trx_type.CUST_TRX_TYPE_SEQ_ID
                                                  AND    Trx_type.Trx_type_code       =TRX_CL.LOOKUP_CODE(+)
                                                  AND    ra.customer_trx_id           = aps.customer_trx_id
                                                  AND    ra.customer_trx_id           = DSO_Main.customer_trx_id(+)
                                                  AND    ra.org_id                    = aps.org_id
                                                  AND    ra.complete_flag             = 'Y'
                                                  AND    ra.bill_to_customer_id       = hc.cust_account_id
                                                  AND    hc.status                    = 'A'
                                                  AND    hp.party_id                  = hc.party_id
                                                  AND    hcasa_bill.cust_account_id   = ra.bill_to_customer_id
                                                  AND    hcasa_bill.cust_acct_site_id = hcsua_bill.cust_acct_site_id
                                                  AND    hcsua_bill.site_use_code     = 'BILL_TO'
                                                  AND    hcsua_bill.site_use_id       = ra.bill_to_site_use_id
                                                  AND    hps_bill.party_site_id       = hcasa_bill.party_site_id
                                                  AND    hcasa_bill.status            = 'A'
                                                  AND    hcsua_bill.status            = 'A'
                                                  AND    ra.customer_trx_id           = cc.customer_trx_id(+)
                                                  AND    ra.BILL_TO_CUSTOMER_ID       = Bill_to_CUST.CUST_ACCOUNT_ID(+)
                                                         -- AND    ra.BILL_TO_SITE_USE_ID       = Bill_to_CUST.SITE_USE_ID(+)
                                                         --AND aps.amount_due_remaining <> 0
                                                  AND    aps.status IN ('OP'
                                                                       ,'CL')
                                                  AND    aps.class                      != 'PMT'
                                                  AND    aps.gl_date                    <= :p_as_of_date
                                                  AND    aps.gl_date_closed             > :p_as_of_date
                                                  AND    RA.PRIMARY_RESOURCE_SALESREP_ID= RAS.RESOURCE_SALESREP_ID(+)
                                                  AND    (
                                                                 Trx_type.Trx_type_name IN (:P_TRANS_TYPE )
                                                         OR COALESCE(:P_TRANS_TYPE, NULL) IS NULL )
                                                         -- AND     (
                                                         -- TRX_CL.TRX_CLASS IN (:P_TRX_CL )
                                                         -- OR COALESCE(:P_TRX_CL, NULL) IS NULL )
                                                  AND    (
                                                                 hc.account_number IN (:P_CUST_NUM )
                                                         OR COALESCE(:P_CUST_NUM, NULL) IS NULL )
                                                  AND    ra.SET_OF_BOOKS_ID = (:P_LEDGER)
                                                  AND    (
                                                                 hc.ACCOUNT_NAME IN (:P_Party_Name )
                                                         OR COALESCE(:P_Party_Name, NULL) IS NULL )
                                                  AND    (
                                                                 (
                                                                         :P_Currency = 'Ledger Currency')
                                                         or (
                                                                         :P_Currency = 'Entered Currency'
                                                                 AND (
                                                                                 aps.invoice_currency_code IN (:P_invoice_currency_code )
                                                                         OR COALESCE(:P_invoice_currency_code, NULL) IS NULL )))
                                                  
                                                  UNION ALL
                                                  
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
                                                                 AND    acr1.CASH_RECEIPT_ID = ara.CASH_RECEIPT_ID
                                                                 AND    acr1.CASH_RECEIPT_ID = acr.cash_receipt_id
                                                                 AND    ara.status IN ( 'ACC'
                                                                                      , 'UNAPP' )
                                                                 AND    (
                                                                                (
                                                                                        ara.REVERSAL_GL_DATE is Null)
                                                                        OR TRUNC(ara.reversal_GL_DATE) > :p_as_of_date)
                                                                 AND    ara.gl_date                    <= :p_as_of_date ),0) ) AMT_DUE_REMAINING
                                                         -- , 'CR'            AS TYPE
                                                         , (Bill_to_CUST.ADDRESS1 ||' '|| Bill_to_CUST.ADDRESS2 ||' '|| Bill_to_CUST.CITY ||' '|| Bill_to_CUST.STATE ||' '|| Bill_to_CUST.COUNTY ||' '|| Bill_to_CUST.POSTAL_CODE) AS Customer_Address
                                                         -- , (hp.ADDRESS1 ||' '|| hp.ADDRESS2 ||' '|| hp.CITY ||' '|| hp.STATE ||' '|| hp.COUNTY ||' '|| hp.POSTAL_CODE) hp_Customer_Address
                                                         ,Bill_to_CUST.CUST_CLASS    AS Customer_Profile_Class
                                                         ,Bill_to_CUST.RISK_CODE     AS Customer_Risk
                                                         ,Bill_to_CUST.Collector     AS Collector
														 , NULL AS DSO
                                                         ,Bill_to_CUST.CREDIT_LIMIT  AS CREDIT_LIMIT
                                                         ,Bill_to_CUST.ATTRIBUTE10   AS Credit_Insurance
                                                         ,Bill_to_CUST.COUNTRY       AS COUNTRY
                                                         ,Bill_to_CUST.Payment_Terms AS Payment_Terms
                                                         ,null                       as PRIMARY_SALES_REP_NAME
                                                         , HP.PARTY_NUMBER           AS CUSTOMER_NUMBER
                                                         , HP.PARTY_NAME             AS CUSTOMER_NAME
                                                         , 'Payment' TRX_CLASS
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
                                                  and    acr.set_of_books_id = (:P_LEDGER)
                                                  and    acr.cash_receipt_id = aps.cash_receipt_id
                                                  AND    acr.status IN ('UNAPP'
                                                                       ,'APP')
                                                  AND    aps.gl_date           <= :p_as_of_date
                                                  AND    aps.gl_date_closed    > :p_as_of_date
                                                  AND    acr.pay_from_customer = hc.cust_account_id(+)
                                                  AND    acr.pay_from_customer = Bill_to_CUST.CUST_ACCOUNT_ID(+)
                                                  AND    hc.status             = 'A'
                                                  AND    (
                                                                 hc.account_number IN (:P_CUST_NUM )
                                                         OR COALESCE(:P_CUST_NUM, NULL) IS NULL )
                                                  AND    (
                                                                 hc.ACCOUNT_NAME IN (:P_Party_Name )
                                                         OR COALESCE(:P_Party_Name, NULL) IS NULL )
                                                         -- AND    (
                                                         -- Trx_type.Trx_type_name IN (:P_TRANS_TYPE )
                                                         -- OR COALESCE(:P_TRANS_TYPE, NULL) IS NULL )
                                                         -- AND     (
                                                         -- TRX_CL.TRX_CLASS IN (:P_TRX_CL )
                                                         -- OR COALESCE(:P_TRX_CL, NULL) IS NULL )
                                                  AND    (
                                                                 (
                                                                         :P_Currency = 'Ledger Currency')
                                                         or (
                                                                         :P_Currency = 'Entered Currency'
                                                                 AND (
                                                                                 aps.invoice_currency_code IN (:P_invoice_currency_code )
                                                                         OR COALESCE(:P_invoice_currency_code, NULL) IS NULL )))
                                                  AND    hp.party_id = hc.party_id) a1
                                   where
                                          1=1 )
                    WHERE
                           1=1
                    AND    (
                                   TRX_CLASS IN (:P_TRX_CL )
                           OR COALESCE(:P_TRX_CL, NULL) IS NULL )
                           --  and  ACCOUNT_NUMBER = '<ACCOUNT_NUMBER>'
                           --and "Transaction Number" ='12021'
                    GROUP by
                           ACCOUNT_NAME
                           , ACCOUNT_NUMBER
                           , Customer_Profile_Class
                           , Customer_Risk
                           , Customer_Address
                           -- , HP_CUSTOMER_ADDRESS
                           , Country_code
                           , Collector
                           , Payment_Terms
                           , DSO
                           , Credit_Limit
                           , Credit_Insurance
                           , invoice_currency_code
                           , PRIMARY_SALES_REP_NAME
                           , CUSTOMER_NUMBER
                           , CUSTOMER_NAME
                    ORDER by
                           ACCOUNT_NAME
                    -- )
            )A