-- ============================================================
-- REPORT  : Customers Tax (receivables)
-- MODULE  : 02_order-to-cash / receivables
-- TABLES  : AR_ADJUSTMENTS_ALL, AR_BAL_END, AR_COLLECTORS, AR_LOOKUPS, AR_PAYMENT_SCHEDULES_ALL, AR_RECEIVABLE_APPLICATIONS_ALL, GL_CODE_COMBINATIONS, GL_PERIODS, HZ_CUST_ACCOUNTS, HZ_CUST_PROFILE_CLASSES, HZ_CUSTOMER_PROFILES_F, HZ_PARTIES, RA_BATCH_SOURCES_ALL, RA_CUST_TRX_LINE_GL_DIST_ALL, RA_CUST_TRX_TYPES_ALL, RA_CUSTOMER_TRX_ALL, RA_CUSTOMER_TRX_LINES_ALL, RA_TERMS_TL
-- PARAMS  : :P_AS_OF_DATE, :P_RANGE
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 363.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : customers, tax
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
WITH code_combination AS
  (
    SELECT
      rctg.customer_trx_id
      ,( gcc.segment1 || '.' || gcc.segment2 || '.' || gcc.segment3 || '.' || gcc.segment4 || '.' || gcc.segment5 || '.' || gcc.segment6 || '.' || gcc.segment7 || '.' || gcc.segment8)gl_code_combination
      , rctg.gl_date rctg_gl_date
    FROM
      ra_cust_trx_line_gl_dist_all rctg
      ,gl_code_combinations gcc
    WHERE
      1                          =1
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
      , HP.CITY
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
      , HZ_PARTIES HP
      , HZ_CUSTOMER_PROFILES_F CUSTOMERPROFILE
      , HZ_CUST_PROFILE_CLASSES CUSTOMERPROFILECLASSES
      , AR_COLLECTORS ar
      , RA_TERMS_TL RTL
    WHERE
      HCA.PARTY_ID                       = HP.PARTY_ID
    AND CUSTOMERPROFILE.PROFILE_CLASS_ID = CUSTOMERPROFILECLASSES.PROFILE_CLASS_ID(+)
    AND HCA.CUST_ACCOUNT_ID              = CUSTOMERPROFILE.CUST_ACCOUNT_ID
    AND CUSTOMERPROFILE.collector_id     = ar.collector_id(+)
    AND TRUNC(SYSDATE) BETWEEN TRUNC(CustomerProfile.EFFECTIVE_START_DATE)
    AND TRUNC(CustomerProfile.EFFECTIVE_END_DATE)
    AND CUSTOMERPROFILE.SITE_USE_ID IS NULL
    AND RTL.term_id(+) = CustomerProfile.STANDARD_TERMS )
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
    CONNECT BY LEVEL < 400) --
  , PREVIOUS_PERIOD AS
  (
    SELECT
      /*+ materialize */
      PERIOD_NAME PREVIOUS_PERIOD_NAME
      , START_DATE PREVIOUS_START_DATE
      , END_DATE Range_start_date
      , trunc(:P_AS_OF_DATE) Range_END_date
    FROM
      GL_PERIODS
    WHERE
      UPPER(PERIOD_SET_NAME)='MD FISCAL'
    AND START_DATE          <= ADD_MONTHS(TRUNC(:P_AS_OF_DATE),-(:P_Range))
    AND END_DATE            >= ADD_MONTHS(TRUNC(:P_AS_OF_DATE),-(:P_Range)) )--
  , Adjustment AS
  (
    SELECT
      /*+ materialize */
      drr.thedate
      , sum(nvl(aaa.amount,0)) amt_app
      , rct.bill_to_customer_id
    FROM
      ar_adjustments_all aaa
      , ra_customer_trx_all rct
      , Daterange drr
    WHERE
      1                     =1
    AND aaa.gl_date         <= drr.thedate
    AND aaa.postable        = 'Y'
    and aaa.customer_trx_id = rct.customer_trx_id
    group by
      rct.bill_to_customer_id
      , drr.thedate ) --
  , APPLIED_AMOUNT AS
  (
    SELECT
      /*+ materialize */
      rct.bill_to_customer_id
      , drr.thedate
      , SUM (NVL (ara.amount_applied, 0)) amt_app
    FROM
      ar_receivable_applications_all ara
      , ra_customer_trx_all rct
      , Daterange drr
    WHERE
      1                             =1
    AND ara.gl_date                 <= drr.thedate
    and ara.APPLIED_CUSTOMER_TRX_ID = rct.customer_trx_id
    group by
      rct.bill_to_customer_id
      , drr.thedate ) --
  , CREDIT_SALES AS
  (
    select
      /*+ materialize */
      rct.bill_to_customer_id
      ,SUM(NVL(RCTLA.EXTENDED_AMOUNT,0)+nvl(TAX.extended_amount,0)) Credit_AMOUNT
      , rct.trx_date
    FROM
      RA_CUSTOMER_TRX_ALL RCT
      , RA_CUSTOMER_TRX_LINES_ALL RCTLA
      , RA_CUSTOMER_TRX_LINES_ALL TAX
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
    GROUP BY
      rct.bill_to_customer_id
      , rct.trx_date )--
  , AR_Bal_Start AS
  (
    SELECT
      rct.bill_to_customer_id
      , sum(NVL(APS.AMOUNT_DUE_ORIGINAL,0)) AMOUNT_DUE_ORIGINAL
      , (SUM(NVL(APS.AMOUNT_DUE_ORIGINAL,0))-NVL(AA.AMT_APP,0)+NVL(AD.AMT_APP,0)) AMOUNT_DUE_REM_CAl_START
      -- , sum(CS.Credit_AMOUNT) CASH_DIFF_AMOUNT
	  , Range_START_date
    FROM
      AR_PAYMENT_SCHEDULES_ALL APS
      -- , AR_PAYMENT_SCHEDULES_ALL APS1
      , RA_CUST_TRX_TYPES_ALL RT
      , ADJUSTMENT AD
      -- , ADJUSTMENT AD1
      , APPLIED_AMOUNT AA
      -- , APPLIED_AMOUNT AA1
      , PREVIOUS_PERIOD PP
      -- , CREDIT_SALES CS
      , ra_customer_trx_all rct
      , ra_batch_sources_all rbs
    WHERE
      1                            = 1
    -- AND rct.bill_to_customer_id    =100000032515333
    and aps.customer_trx_id        = rct.customer_trx_id
    and rbs.BATCH_SOURCE_SEQ_ID(+) = rct.BATCH_SOURCE_SEQ_ID
      -- AND APS.CUSTOMER_TRX_ID        = APS1.CUSTOMER_TRX_ID
    AND APS.CUST_TRX_TYPE_SEQ_ID = RT.CUST_TRX_TYPE_SEQ_ID
      -- AND APS1.CUST_TRX_TYPE_SEQ_ID  = RT.CUST_TRX_TYPE_SEQ_ID
    AND RT.TYPE   = 'INV'
    AND APS.CLASS != 'PMT'
      -- AND APS1.CLASS                 != 'PMT'
    AND rct.bill_to_customer_id = AD.bill_to_customer_id( +)
      -- AND rct.bill_to_customer_id        = AD1.bill_to_customer_id(      +)
    AND rct.bill_to_customer_id = AA.bill_to_customer_id( +)
      -- AND rct.bill_to_customer_id        = AA1.bill_to_customer_id(      +)
    -- AND rct.bill_to_customer_id = CS.bill_to_customer_id( +)
    -- AND CS.TRX_DATE             <= PP.RANGE_END_DATE
    AND PP.Range_START_date     = AD.thedate( +)
      -- AND PP.Range_END_date          = AD1.thedate(+)
    AND PP.Range_START_date = AA.thedate( +)
      -- AND PP.Range_END_date          = AA1.thedate(+)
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
      /* and (
      case
      rbs.name
      when
      'MD Conversion Century Transaction'
      then
      APS1.trx_date
      else
      APS1.gl_date
      end )               <= PP.Range_END_date */
      -- AND aps1.gl_date_closed > PP.Range_END_date
    group by
      rct.bill_to_customer_id, AA.AMT_APP,AD.AMT_APP, PP.Range_START_date )  --
  , AR_Bal_END AS
  (
    SELECT
      rct.bill_to_customer_id
      , sum(NVL(APS1.AMOUNT_DUE_ORIGINAL,0))- (NVL(AA1.AMT_APP,0))+ (NVL(AD1.AMT_APP,0)) AMOUNT_DUE_REM_CAl_END
      -- , (NVL(APS1.AMOUNT_DUE_ORIGINAL,0)-NVL(AA1.AMT_APP,0)+NVL(AD1.AMT_APP,0)) AMOUNT_DUE_REM_CAl_end
      -- , (NVL(APS.AMOUNT_DUE_ORIGINAL,0) -NVL(AA.AMT_APP,0)+NVL(AD.AMT_APP,0)) - (NVL(APS1.AMOUNT_DUE_ORIGINAL,0)-NVL(AA1.AMT_APP,0)+NVL(AD1.AMT_APP,0)) AMOUNT_Diff_amount
	  , SUM(NVL(APS1.AMOUNT_DUE_ORIGINAL,0)) AMOUNT_DUE_ORIGINAL
      -- , sum(CS.Credit_AMOUNT) CASH_DIFF_AMOUNT
	  ,  (NVL(AA1.AMT_APP,0)) AMT_APP
	  ,  (NVL(AD1.AMT_APP,0)) AMT_APP_AD
	  , PP.Range_END_date
    FROM
      -- AR_PAYMENT_SCHEDULES_ALL APS
      AR_PAYMENT_SCHEDULES_ALL APS1
      , RA_CUST_TRX_TYPES_ALL RT
      -- , ADJUSTMENT AD
      , ADJUSTMENT AD1
      -- , APPLIED_AMOUNT AA
      , APPLIED_AMOUNT AA1
      , PREVIOUS_PERIOD PP
      -- , CREDIT_SALES CS
      , ra_customer_trx_all rct
      , ra_batch_sources_all rbs
    WHERE
      1                            = 1
    -- AND rct.bill_to_customer_id    =100000032515333
    and aps1.customer_trx_id       = rct.customer_trx_id
    and   rct.BATCH_SOURCE_SEQ_ID = rbs.BATCH_SOURCE_SEQ_ID(+)
      -- AND APS.CUST_TRX_TYPE_SEQ_ID   = RT.CUST_TRX_TYPE_SEQ_ID
    AND APS1.CUST_TRX_TYPE_SEQ_ID = RT.CUST_TRX_TYPE_SEQ_ID
    AND RT.TYPE                   = 'INV'
    AND APS1.CLASS != 'PMT'
    AND rct.bill_to_customer_id = AD1.bill_to_customer_id( +)
    AND rct.bill_to_customer_id = AA1.bill_to_customer_id( +)
    -- AND rct.bill_to_customer_id = CS.bill_to_customer_id(  +)
    -- AND CS.TRX_DATE             <= PP.RANGE_END_DATE
    AND PP.Range_END_date = AD1.thedate(+)
    AND PP.Range_END_date = AA1.thedate(+)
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
    AND aps1.gl_date_closed > PP.Range_END_date
    group by
      rct.bill_to_customer_id, AA1.AMT_APP,AD1.AMT_APP, PP.Range_END_date )
  /* , AR_BAL AS
  (
  select
  ((SUM(AMOUNT_DUE_REM_CAL_START)+Sum(AMOUNT_DUE_REM_CAL_END))/2) AMOUNT_DIFF_AMOUNT
  -- , CUSTOMER_TRX_ID
  -- , SUM(CASH_DIFF_AMOUNT) CASH_DIFF_AMOUNT
  , sum(AMOUNT_DUE_REM_CAL_START) AMOUNT_DUE_REM_CAL_START
  , SUM(AMOUNT_DUE_REM_CAL_END) AMOUNT_DUE_REM_CAL_END
  -- , TRX_NUMBER
  , bill_to_customer_id
  FROM
  (
  SELECT
  -- APS.CUSTOMER_TRX_ID
  -- , APS.TRX_NUMBER
  -- , APS.GL_DATE
  rct.bill_to_customer_id
  , (NVL(APS.AMOUNT_DUE_ORIGINAL,0) -NVL(AA.AMT_APP,0)+NVL(AD.AMT_APP,0)) AMOUNT_DUE_REM_CAl_start
  , (NVL(APS1.AMOUNT_DUE_ORIGINAL,0)-NVL(AA1.AMT_APP,0)+NVL(AD1.AMT_APP,0)) AMOUNT_DUE_REM_CAl_end
  , (NVL(APS.AMOUNT_DUE_ORIGINAL,0) -NVL(AA.AMT_APP,0)+NVL(AD.AMT_APP,0)) - (NVL(APS1.AMOUNT_DUE_ORIGINAL,0)-NVL(AA1.AMT_APP,0)+NVL(AD1.AMT_APP,0)) AMOUNT_Diff_amount
  -- , CS.Credit_AMOUNT CASH_DIFF_AMOUNT
  -- ,trunc(PP.Range_START_date) RANGE_START_DATE
  -- ,trunc(PP.Range_END_date) RANGE_END_DATE
  -- , aps.gl_date_closed GL_DATE_CLOSED_START
  -- , aps1.gl_date_closed GL_DATE_CLOSED_END
  FROM
  AR_PAYMENT_SCHEDULES_ALL APS
  , AR_PAYMENT_SCHEDULES_ALL APS1
  , RA_CUST_TRX_TYPES_ALL RT
  , ADJUSTMENT AD
  , ADJUSTMENT AD1
  , APPLIED_AMOUNT AA
  , APPLIED_AMOUNT AA1
  , PREVIOUS_PERIOD PP
  -- , CREDIT_SALES CS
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
  AND rct.bill_to_customer_id    = AD.bill_to_customer_id(  +)
  AND rct.bill_to_customer_id    = AD1.bill_to_customer_id( +)
  AND rct.bill_to_customer_id    = AA.bill_to_customer_id(  +)
  AND rct.bill_to_customer_id    = AA1.bill_to_customer_id( +)
  -- AND rct.bill_to_customer_id        = CS.bill_to_customer_id(      +)
  -- AND CS.TRX_DATE                <= PP.RANGE_END_DATE
  AND PP.Range_START_date = AD.thedate( +)
  AND PP.Range_END_date   = AD1.thedate(+)
  AND PP.Range_START_date = AA.thedate( +)
  AND PP.Range_END_date   = AA1.thedate(+)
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
  AND aps1.gl_date_closed > PP.Range_END_date )
  where
  bill_to_customer_id=100000032515333
  group by
  bill_to_customer_id ) */
  --
  /*  , DSO_MAIN AS
  (
  SELECT
  -- case
  -- when
  -- AMOUNT_Diff_amount = 0
  -- then
  -- 0
  -- when
  -- Cash_Diff_amount = 0
  -- then
  -- null
  -- else
  -- DSO
  -- END DSO
  -- DSO
  -- , CUSTOMER_TRX_ID
  , bill_to_customer_id
  , AMOUNT_DUE_REM_CAL_START
  , AMOUNT_DUE_REM_CAL_END
  FROM
  (
  select
  -- ROUND(decode(AMOUNT_Diff_amount
  -- ,0,1, AMOUNT_Diff_amount)/decode(Cash_Diff_amount
  -- ,0,1, Cash_Diff_amount),2) DSO
  NULL AS DSO
  -- , CUSTOMER_TRX_ID
  -- , TRX_NUMBER
  , AMOUNT_Diff_amount
  -- , Cash_Diff_amount
  , bill_to_customer_id
  , AMOUNT_DUE_REM_CAL_START
  , AMOUNT_DUE_REM_CAL_END
  from
  AR_BAL
  where
  1                          =1
  AND AMOUNT_DUE_REM_CAL_START <> AMOUNT_DUE_REM_CAL_END )
  where
  DSO <> 0 ) */
  SELECT
    *
  FROM
    AR_Bal_END 
	where AMT_APP <> 0
/* 	SELECT
    *
  FROM
    AR_Bal_Start */