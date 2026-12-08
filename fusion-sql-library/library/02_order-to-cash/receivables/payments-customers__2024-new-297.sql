-- ============================================================
-- REPORT  : Payments Customers (receivables)
-- MODULE  : 02_order-to-cash / receivables
-- TABLES  : AR_ADJUSTMENTS_ALL, AR_PAYMENT_SCHEDULES_ALL, AR_RECEIVABLE_APPLICATIONS_ALL
-- PARAMS  : :P_AS_OF_DATE
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 297.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : payments, customers
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
WITH Daterange as
     (
             SELECT
                    (:P_AS_OF_DATE) - (LEVEL-1) THEDATE
                    -- (:P_AS_OF_DATE-33)
             FROM
                    DUAL
             CONNECT BY LEVEL < 400)--
     , PREVIOUS_PERIOD AS
     (
             /* SELECT
             PERIOD_NAME PREVIOUS_PERIOD_NAME
             , START_DATE PREVIOUS_START_DATE
             , START_DATE Range_START_DATE
             , END_DATE PREVIOUS_END_DATE
             , (:P_AS_OF_DATE) Range_end_date
             FROM
             GL_PERIODS
             WHERE
             UPPER(PERIOD_SET_NAME)='MD FISCAL'
             AND    START_DATE            <= ADD_MONTHS(TRUNC(:P_AS_OF_DATE),-0.5)
             AND    END_DATE              >= ADD_MONTHS(TRUNC(:P_AS_OF_DATE),-0.5) */
             select
                    trunc(SYSDATE) Range_END_date
                    ,trunc( sysdate-5) Range_start_date
             from
                    dual )
     -- select * from PREVIOUS_PERIOD
     ,APPLIED_AMOUNT as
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
                    1           =1
             AND    ara.gl_date <= drr.thedate
             group by
                    ara.APPLIED_CUSTOMER_TRX_ID
                    , ara.APPLIED_PAYMENT_SCHEDULE_ID
                    , drr.thedate ) --
     , Amount_applied AS
     (
             select
                    R1.amt_app R1_Amt_App
                    ,R2.amt_app R2_Amt_App
                    ,R1.customer_trx_id
                    ,R1.payment_schedule_id
                    ,R1.thedate
                    , R2.thedate R2_Date
                    , pp.Range_START_DATE
                    , PP.Range_end_date
             from
                    APPLIED_AMOUNT R1
                    , APPLIED_AMOUNT R2
                    , PREVIOUS_PERIOD PP
             where
                    NVL(R1.customer_trx_id,-9876) = nvl(R2.customer_trx_id(+),-9876)
             AND    R1.payment_schedule_id        = R2.payment_schedule_id(+)
                    -- AND    R1.thedate                    = R2.thedate
             AND    trunc(R1.thedate) = trunc(PP.Range_end_date)
             AND    R2.thedate(+)     = pp.Range_START_DATE
                    -- and    R1.payment_schedule_id =-8
             order by
                    R2.thedate)--
     , Adjustment AS
     (
             SELECT
                    aaa.customer_trx_id
                    , aaa.payment_schedule_id
                    , drr.thedate
                    , sum(nvl(aaa.amount,0)) amt_adj
             FROM
                    ar_adjustments_all aaa
                    , Daterange drr
             WHERE
                    1            =1
             AND    aaa.gl_date  <= drr.thedate
             AND    aaa.postable = 'Y'
             group by
                    aaa.customer_trx_id
                    , aaa.payment_schedule_id
                    , drr.thedate ) --
     /*      , ADJUSTMENT_AMOUNT AS
     (
     SELECT
     AD1.amt_adj AD_AMOUNT1
     , AD2.amt_adj AD_AMOUNT2
     FROM
     Adjustment AD1
     , Adjustment AD2
     , PREVIOUS_PERIOD PP
     where
     NVL(AD1.customer_trx_id,-9876) = nvl(AD2.customer_trx_id(+),-9876)
     AND    AD1.payment_schedule_id        = AD2.payment_schedule_id(+)
     AND    trunc(AD1.thedate)             = trunc(PP.Range_end_date) ) */
     --
     , Amount_due_original AS
     (
             select
                    /*+ INDEX(APS1 AR_PAYMENT_SCHEDULES_N18)*/
                    NVL(APS1.AMOUNT_DUE_ORIGINAL,0) AMOUNT_DUE_ORIGINAL1
                    , NVL(APS1.AMOUNT_DUE_ORIGINAL,0) + ADJ.amt_adj Step2
                    , (NVL(APS1.AMOUNT_DUE_ORIGINAL,0)- NVL(AA.amt_app,0)) + NVL(ADJ.amt_adj,0) Step3
                    , ADJ.amt_adj
                    -- , RCT.CUSTOMER_TRX_ID
                    , APS1.PAYMENT_SCHEDULE_ID
					, AA.amt_app
             from
                    AR_PAYMENT_SCHEDULES_ALL APS1
                    -- , RA_CUSTOMER_TRX_ALL RCT
                    , Adjustment Adj
                    , PREVIOUS_PERIOD PP
                    , APPLIED_AMOUNT AA
             where
                    1                        =1
             -- AND    RCT.CUSTOMER_TRX_ID      = APS1.CUSTOMER_TRX_ID
             AND    APS1.CUSTOMER_TRX_ID     = ADJ.CUSTOMER_TRX_ID(+)
             AND    APS1.PAYMENT_SCHEDULE_ID = ADJ.PAYMENT_SCHEDULE_ID(+)
             AND    PP.Range_end_date        = ADJ.thedate(+)
             AND    APS1.CUSTOMER_TRX_ID     = AA.CUSTOMER_TRX_ID(+)
             AND    APS1.PAYMENT_SCHEDULE_ID = AA.PAYMENT_SCHEDULE_ID(+)
             AND    PP.Range_end_date        = AA.thedate(+)
             AND    aps1.status IN ( 'OP'
                                   ,'CL')
             AND    APS1.CLASS   != 'PMT'
             AND    aps1.gl_date <=
                    (
                            select
                                   Range_end_date
                            FROM
                                   PREVIOUS_PERIOD)
             AND    aps1.gl_date_closed >
                    (
                            select
                                   Range_end_date
                            FROM
                                   PREVIOUS_PERIOD) )
     select
            *
     from
            Amount_due_original
     where 1=1
           AND  PAYMENT_SCHEDULE_ID=1476