-- ============================================================
-- REPORT  : Payments Customers (receivables)
-- MODULE  : 02_order-to-cash / receivables
-- TABLES  : AR_ADJUSTMENTS_ALL, AR_BAL, AR_COLLECTORS, AR_LOOKUPS, AR_PAYMENT_SCHEDULES_ALL, AR_RECEIVABLE_APPLICATIONS_ALL, GL_CODE_COMBINATIONS, GL_PERIODS, HZ_CUST_ACCOUNTS, HZ_CUST_PROFILE_CLASSES, HZ_CUSTOMER_PROFILES_F, HZ_PARTIES, RA_BATCH_SOURCES_ALL, RA_CUST_TRX_LINE_GL_DIST_ALL, RA_CUST_TRX_TYPES_ALL, RA_CUSTOMER_TRX_ALL, RA_CUSTOMER_TRX_LINES_ALL, RA_TERMS_TL
-- PARAMS  : :P_RANGE
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 351.sql (last saved 2025-07-28)
-- FAMILY  : F206 (variant)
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
    AND rctg.code_combination_id = gcc.code_combination_id
    AND rctg.account_class       ='REC' )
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
      , to_number(CUSTOMERPROFILE.ATTRIBUTE3) ATTRIBUTE3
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
    AND CUSTOMERPROFILE.PROFILE_CLASS_ID = CUSTOMERPROFILECLASSES.PROFILE_CLASS_ID(+)
      -- AND    HPS.LOCATION_ID              = HL.LOCATION_ID
    AND HCA.CUST_ACCOUNT_ID          = CUSTOMERPROFILE.CUST_ACCOUNT_ID
    AND CUSTOMERPROFILE.collector_id = ar.collector_id(+)
    AND TRUNC(SYSDATE) BETWEEN TRUNC(CustomerProfile.EFFECTIVE_START_DATE)
    AND TRUNC(CustomerProfile.EFFECTIVE_END_DATE)
    AND CUSTOMERPROFILE.SITE_USE_ID IS NULL
    AND RTL.term_id(+) = CustomerProfile.STANDARD_TERMS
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
      (sysdate) - (LEVEL-1) THEDATE
    FROM
      DUAL
    CONNECT BY LEVEL < 400) --
  , PREVIOUS_PERIOD AS
  (
    SELECT
      /*+ materialize */
      PERIOD_NAME PREVIOUS_PERIOD_NAME
      , START_DATE PREVIOUS_START_DATE
      , END_DATE Range_start_date
      , trunc(sysdate) Range_END_date
    FROM
      GL_PERIODS
    WHERE
      UPPER(PERIOD_SET_NAME)='MD FISCAL'
    AND START_DATE          <= ADD_MONTHS(TRUNC(sysdate),-(:P_Range))
    AND END_DATE            >= ADD_MONTHS(TRUNC(sysdate),-(:P_Range)) )--
  , Adjustment AS
  (
    SELECT
      /*+ materialize */
      aaa.customer_trx_id
      , aaa.payment_schedule_id
      , drr.thedate
      , sum(nvl(aaa.amount,0)) amt_app
    FROM
      ar_adjustments_all aaa
      , Daterange drr
    WHERE
      1              =1
    AND aaa.gl_date  <= drr.thedate
    AND aaa.postable = 'Y'
    group by
      aaa.customer_trx_id
      , aaa.payment_schedule_id
      , drr.thedate ) --
  , APPLIED_AMOUNT AS
  (
    SELECT
      /*+ materialize */
      ara.APPLIED_CUSTOMER_TRX_ID customer_trx_id
      , ara.APPLIED_PAYMENT_SCHEDULE_ID payment_schedule_id
      , drr.thedate
      , SUM (NVL (ara.amount_applied, 0)) amt_app
    FROM
      ar_receivable_applications_all ara
      , Daterange drr
    WHERE
      1             =1
    AND ara.gl_date <= drr.thedate
    group by
      ara.APPLIED_CUSTOMER_TRX_ID
      , ara.APPLIED_PAYMENT_SCHEDULE_ID
      , drr.thedate ) --
  , CREDIT_SALES AS
  (
    select
      /*+ materialize */
      rct.customer_trx_id
      ,SUM(NVL(RCTLA.EXTENDED_AMOUNT,0)+nvl(TAX.extended_amount,0)) Credit_AMOUNT
      , rct.trx_date
    FROM
      RA_CUSTOMER_TRX_ALL RCT
      , RA_CUSTOMER_TRX_LINES_ALL RCTLA
      , RA_CUSTOMER_TRX_LINES_ALL TAX
      , RA_CUST_TRX_TYPES_ALL RTT
      , RA_TERMS_TL RT
    where
      1                    =1
    and rct.customer_trx_id= rctla.customer_trx_id
    and rct.term_id        =rt.term_id
    AND RCT.complete_flag  = 'Y'
    AND UPPER(RT.NAME) NOT IN('IMMEDIATE'
                              ,'PREPAYMENT')
    and rctla.line_type                                              ='LINE'
    and rctla.customer_trx_line_id                                   = Tax.link_to_cust_trx_line_id(+)
    and tax.line_type(                                            +) ='TAX'
    AND RCT.CUST_TRX_TYPE_SEQ_ID                                     = RTT.CUST_TRX_TYPE_SEQ_ID
    AND RTT.TYPE                                                      = 'INV'
    GROUP BY
      rct.customer_trx_id[
      , rct.trx_date ) --
  , AR_BAL AS
  (
    SELECT
      APS.CUSTOMER_TRX_ID
      , APS.TRX_NUMBER
      , APS.GL_DATE
      , (NVL(APS.AMOUNT_DUE_ORIGINAL,0) -NVL(AA.AMT_APP,0)+NVL(AD.AMT_APP,0)) AMOUNT_DUE_REM_CAl_start
      , (NVL(APS1.AMOUNT_DUE_ORIGINAL,0)-NVL(AA1.AMT_APP,0)+NVL(AD1.AMT_APP,0)) AMOUNT_DUE_REM_CAl_end
      , (NVL(APS.AMOUNT_DUE_ORIGINAL,0) -NVL(AA.AMT_APP,0)+NVL(AD.AMT_APP,0)) - (NVL(APS1.AMOUNT_DUE_ORIGINAL,0)-NVL(AA1.AMT_APP,0)+NVL(AD1.AMT_APP,0)) AMOUNT_Diff_amount
      , CS.Credit_AMOUNT CASH_DIFF_AMOUNT
      ,trunc(PP.Range_START_date) Range_START_date
      ,trunc(PP.Range_END_date) Range_END_date
      , aps.gl_date_closed gl_date_closed_Start
      , aps1.gl_date_closed gl_date_closed_END
    FROM
      AR_PAYMENT_SCHEDULES_ALL APS
      , AR_PAYMENT_SCHEDULES_ALL APS1
      , RA_CUST_TRX_TYPES_ALL RT
      , ADJUSTMENT AD
      , ADJUSTMENT AD1
      , APPLIED_AMOUNT AA
      , APPLIED_AMOUNT AA1
      , PREVIOUS_PERIOD PP
      , CREDIT_SALES CS
      , ra_customer_trx_all rct
      , ra_batch_sources_all rbs
    WHERE
      1                            = 1
    and aps.customer_trx_id        = rct.customer_trx_id
    and rbs.BATCH_SOURCE_SEQ_ID(+) = rct.BATCH_SOURCE_SEQ_ID
    AND APS.CUSTOMER_TRX_ID        = APS1.CUSTOMER_TRX_ID
    AND APS.CUST_TRX_TYPE_SEQ_ID   = RT.CUST_TRX_TYPE_SEQ_ID
    AND APS1.CUST_TRX_TYPE_SEQ_ID  = RT.CUST_TRX_TYPE_SEQ_ID
    AND RT.TYPE                    = 'INV'
    AND APS.CLASS                  != 'PMT'
    AND APS1.CLASS                 != 'PMT'
    AND APS.CUSTOMER_TRX_ID        = AD.CUSTOMER_TRX_ID(      +)
    AND APS.PAYMENT_SCHEDULE_ID    = AD.PAYMENT_SCHEDULE_ID ( +)
    AND APS1.CUSTOMER_TRX_ID       = AD1.CUSTOMER_TRX_ID(     +)
    AND APS1.PAYMENT_SCHEDULE_ID   = AD1.PAYMENT_SCHEDULE_ID (+)
    AND APS.CUSTOMER_TRX_ID        = AA.CUSTOMER_TRX_ID (     +)
    AND APS.PAYMENT_SCHEDULE_ID    = AA.PAYMENT_SCHEDULE_ID ( +)
    AND APS1.CUSTOMER_TRX_ID       = AA1.CUSTOMER_TRX_ID (    +)
    AND APS1.PAYMENT_SCHEDULE_ID   = AA1.PAYMENT_SCHEDULE_ID (+)
    AND APS.CUSTOMER_TRX_ID        = CS.CUSTOMER_TRX_ID(      +)
    AND CS.TRX_DATE                <= PP.RANGE_END_DATE
    AND PP.Range_START_date        = AD.thedate( +)
    AND PP.Range_END_date          = AD1.thedate(+)
    AND PP.Range_START_date        = AA.thedate( +)
    AND PP.Range_END_date          = AA1.thedate(+)
    and (
        case
          rbs.name
        when
          'MD Conversion Century Transaction'
        then
          APS.trx_date
        else
          APS.gl_date
        end )              <=PP.Range_START_date
    AND aps.gl_date_closed > PP.Range_START_date
    and (
        case
          rbs.name
        when
          'MD Conversion Century Transaction'
        then
          APS1.trx_date
        else
          APS1.gl_date
        end )               <= PP.Range_END_date
    AND aps1.gl_date_closed > PP.Range_END_date ) --
  , DSO_MAIN AS
  (
    SELECT
        DSO
      , CUSTOMER_TRX_ID
	  , Cash_Diff_amount
    FROM
      (
        select
          ROUND(decode(AMOUNT_Diff_amount
                ,0,1, AMOUNT_Diff_amount)/decode(Cash_Diff_amount
            ,0,1, Cash_Diff_amount),2) DSO
          , CUSTOMER_TRX_ID
          , TRX_NUMBER
          , AMOUNT_Diff_amount
          , Cash_Diff_amount
        from
          AR_BAL
        where
          1                          =1
        AND AMOUNT_DUE_REM_CAl_start <> AMOUNT_DUE_REM_CAl_end )
    where
      DSO <> 0 )
  select
    *
  from
    DSO_MAIN