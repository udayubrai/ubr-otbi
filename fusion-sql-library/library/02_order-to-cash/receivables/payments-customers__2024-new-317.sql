-- ============================================================
-- REPORT  : Payments Customers (receivables)
-- MODULE  : 02_order-to-cash / receivables
-- TABLES  : AR_ADJUSTMENTS_ALL, AR_BAL, AR_PAYMENT_SCHEDULES_ALL, AR_RECEIVABLE_APPLICATIONS_ALL, GL_PERIODS, RA_CUST_TRX_TYPES_ALL, RA_CUSTOMER_TRX_ALL, RA_CUSTOMER_TRX_LINES_ALL, RA_TERMS_TL
-- PARAMS  : :P_AS_OF_DATE
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 317.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : payments, customers
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
WITH Daterange as
  (
    SELECT
      (:P_AS_OF_DATE) - (LEVEL-1) THEDATE
    FROM
      DUAL
    CONNECT BY LEVEL < 400) --
  , PREVIOUS_PERIOD AS
  (
    SELECT
      PERIOD_NAME PREVIOUS_PERIOD_NAME
      , START_DATE PREVIOUS_START_DATE
      , END_DATE Range_start_date
      , trunc(:P_AS_OF_DATE) Range_END_date
    FROM
      GL_PERIODS
    WHERE
      UPPER(PERIOD_SET_NAME)='MD FISCAL'
    AND START_DATE          <= ADD_MONTHS(TRUNC(:P_AS_OF_DATE),-1)
    AND END_DATE            >= ADD_MONTHS(TRUNC(:P_AS_OF_DATE),-1)
    /* select
    trunc(:P_AS_OF_DATE) Range_END_date
    ,trunc( :P_AS_OF_DATE-:P_days) Range_start_date
    from
    dual */
  )--
  --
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
      -- rct.trx_number trx_number
      rct.customer_trx_id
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
      rct.customer_trx_id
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
      -- RA_CUSTOMER_TRX_ALL RA
      AR_PAYMENT_SCHEDULES_ALL APS
      , AR_PAYMENT_SCHEDULES_ALL APS1
      , RA_CUST_TRX_TYPES_ALL RT
      , ADJUSTMENT AD
      , ADJUSTMENT AD1
      , APPLIED_AMOUNT AA
      , APPLIED_AMOUNT AA1
      , PREVIOUS_PERIOD PP
      , CREDIT_SALES CS
    WHERE
      1 =1
      -- AND RA.CUSTOMER_TRX_ID       = APS.CUSTOMER_TRX_ID
      -- AND RA.CUSTOMER_TRX_ID       = APS1.CUSTOMER_TRX_ID
    AND APS.CUSTOMER_TRX_ID      = APS1.CUSTOMER_TRX_ID
    AND APS.CUST_TRX_TYPE_SEQ_ID = RT.CUST_TRX_TYPE_SEQ_ID
    AND RT.TYPE                  = 'INV'
    AND APS.CLASS                != 'PMT'
    AND APS1.CLASS               != 'PMT'
    AND APS.CUSTOMER_TRX_ID      = AD.CUSTOMER_TRX_ID(       +)
    AND APS.PAYMENT_SCHEDULE_ID  = AD.PAYMENT_SCHEDULE_ID (  +)
    AND APS1.CUSTOMER_TRX_ID     = AD1.CUSTOMER_TRX_ID(      +)
    AND APS1.PAYMENT_SCHEDULE_ID = AD1.PAYMENT_SCHEDULE_ID ( +)
    AND APS.CUSTOMER_TRX_ID      = AA.CUSTOMER_TRX_ID (      +)
    AND APS.PAYMENT_SCHEDULE_ID  = AA.PAYMENT_SCHEDULE_ID (  +)
    AND APS1.CUSTOMER_TRX_ID     = AA1.CUSTOMER_TRX_ID (     +)
    AND APS1.PAYMENT_SCHEDULE_ID = AA1.PAYMENT_SCHEDULE_ID ( +)
    AND APS.CUSTOMER_TRX_ID      = CS.CUSTOMER_TRX_ID(       +)
    AND CS.trx_date              <= PP.Range_END_date
    AND PP.Range_START_date      = AD.thedate(  +)
    AND PP.Range_END_date        = AD1.thedate( +)
    AND PP.Range_START_date      = AA.thedate(  +)
    AND PP.Range_END_date        = AA1.thedate( +)
    AND aps.gl_date              <= PP.Range_START_date
    AND aps.gl_date_closed       > PP.Range_START_date
    AND aps1.gl_date             <= PP.Range_END_date
    AND aps1.gl_date_closed      > PP.Range_END_date
    -- and APS.TRX_NUMBER IN ('24411801')
  ) --
  -- SELECT * FROM AR_BAL
  , DSO_MAIN AS
  (
    SELECT
      DSO
      , CUSTOMER_TRX_ID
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
/*   select
    *
  from
    DSO_MAIN */