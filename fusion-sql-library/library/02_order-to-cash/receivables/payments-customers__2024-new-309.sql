-- ============================================================
-- REPORT  : Payments Customers (receivables)
-- MODULE  : 02_order-to-cash / receivables
-- TABLES  : AR_ADJUSTMENTS_ALL, AR_PAYMENT_SCHEDULES_ALL, AR_RECEIVABLE_APPLICATIONS_ALL, GL_PERIODS, HZ_CUST_ACCOUNTS, PO_NUM, RA_CUST_TRX_TYPES_ALL, RA_CUSTOMER_TRX_ALL, RA_CUSTOMER_TRX_LINES_ALL
-- PARAMS  : :P_AS_OF_DATE
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 309.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : payments, customers
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
with Daterange as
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
                AND     START_DATE            <= ADD_MONTHS(TRUNC(:P_AS_OF_DATE),-11)
                AND     END_DATE              >= ADD_MONTHS(TRUNC(:P_AS_OF_DATE),-11)) ,credit_memo as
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
                AND     TRUNC (ara.gl_date)  <= TRUNC(drr.thedate)
                AND     ara.application_type = 'CM'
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
                AND     TRUNC (ara.gl_date)  <= TRUNC(drr.thedate)
                AND     ara.application_type = 'CASH'
                group by
                        ara.APPLIED_CUSTOMER_TRX_ID
                        , ara.APPLIED_PAYMENT_SCHEDULE_ID
                        , drr.thedate
                order by
                        2 desc
                        , 3 desc ) , Adjustment AS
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
                AND     TRUNC (aaa.gl_date) <= TRUNC(drr.thedate)
                AND     aaa.postable        = 'Y'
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
                AND     TRUNC (ara.gl_date) <= TRUNC(drr.thedate)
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
                AND     RA.CUSTOMER_TRX_ID      = APS.CUSTOMER_TRX_ID( +)
                AND     RA.CUSTOMER_TRX_ID      = APS1.CUSTOMER_TRX_ID(+)
                AND     RA.BILL_TO_CUSTOMER_ID  = HC.CUST_ACCOUNT_ID(  +)
                AND     HC.STATUS               = 'A'
                AND     RA.ORG_ID               = APS.ORG_ID
                AND     RA.ORG_ID               = APS1.ORG_ID
                AND     RA.CUST_TRX_TYPE_SEQ_ID = RT.CUST_TRX_TYPE_SEQ_ID
                AND     RT.TYPE                 = 'INV'
                AND     aps.status IN ('OP'
                                      ,'CL')
                AND     APS.CLASS != 'PMT'
                AND     aps1.status IN ('OP'
                                       ,'CL')
                AND     APS1.CLASS                    != 'PMT'
                AND     RA.CUSTOMER_TRX_ID            = AD.CUSTOMER_TRX_ID(       +)
                AND     APS.PAYMENT_SCHEDULE_ID       = AD.PAYMENT_SCHEDULE_ID (  +)
                AND     RA.CUSTOMER_TRX_ID            = AD1.CUSTOMER_TRX_ID(      +)
                AND     APS1.PAYMENT_SCHEDULE_ID      = AD1.PAYMENT_SCHEDULE_ID ( +)
                AND     RA.CUSTOMER_TRX_ID            = CD.CUSTOMER_TRX_ID(       +)
                AND     APS.PAYMENT_SCHEDULE_ID       = CD.PAYMENT_SCHEDULE_ID (  +)
                AND     RA.CUSTOMER_TRX_ID            = CD1.CUSTOMER_TRX_ID(      +)
                AND     APS.PAYMENT_SCHEDULE_ID       = CD1.PAYMENT_SCHEDULE_ID ( +)
                AND     RA.CUSTOMER_TRX_ID            = CM.CUSTOMER_TRX_ID(       +)
                AND     APS.PAYMENT_SCHEDULE_ID       = CM.PAYMENT_SCHEDULE_ID(   +)
                AND     RA.CUSTOMER_TRX_ID            = AA.CUSTOMER_TRX_ID (      +)
                AND     APS.PAYMENT_SCHEDULE_ID       = AA.PAYMENT_SCHEDULE_ID (  +)
                AND     RA.CUSTOMER_TRX_ID            = AA1.CUSTOMER_TRX_ID (     +)
                AND     APS1.PAYMENT_SCHEDULE_ID      = AA1.PAYMENT_SCHEDULE_ID ( +)
                AND     RA.customer_trx_id            = PO_NUM.customer_trx_id(   +)
                AND     trunc(PP.PREVIOUS_START_DATE) = trunc(CD1.thedate(        +))
                AND     trunc(DR.thedate)             = trunc(CD.thedate(         +))
                AND     trunc(DR.thedate)             = trunc(CM.thedate(         +))
                AND     trunc(DR.thedate)             = trunc(AD.thedate(         +))
                AND     trunc(PP.PREVIOUS_START_DATE) = trunc(AD1.thedate(        +))
                AND     trunc(DR.thedate)             = trunc(AA.thedate(         +))
                AND     trunc(PP.PREVIOUS_START_DATE) = trunc(AA1.thedate(        +))
                AND     trunc(aps.gl_date)            <= trunc(DR.thedate)
                AND     trunc(aps.gl_date_closed)     > trunc(DR.thedate)
                AND     trunc(aps1.gl_date)           >= trunc(PP.PREVIOUS_START_DATE)
                AND     trunc(aps1.gl_date_closed)    > trunc(PP.PREVIOUS_START_DATE) ) , DSO_Main AS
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
                                AND     AR_BAL.THEDATE = (:P_AS_OF_DATE)
                                -- and     AR_BAL.AMOUNT_DUE_REM_CAl_PREVIOUS <> AR_BAL.AMOUNT_DUE_REM_CAl
                        ) )
        select
                *
        from
                DSO_Main