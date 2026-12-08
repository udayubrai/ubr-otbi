-- ============================================================
-- REPORT  : Payments Customers (receivables)
-- MODULE  : 02_order-to-cash / receivables
-- TABLES  : AR_PAYMENT_SCHEDULES_ALL, RA_CUSTOMER_TRX_ALL
-- PARAMS  : :P_AS_OF_DATE
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 299.sql (last saved 2025-07-28)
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
             select
                    trunc(SYSDATE) Range_END_date
                    ,trunc( sysdate-30) Range_start_date
             from
                    dual )--
     , Amount_due_original AS
     (
             select
                    /*+ INDEX(APS1 AR_PAYMENT_SCHEDULES_N18)*/
                    NVL(APS1.AMOUNT_DUE_ORIGINAL,0) AMOUNT_DUE_ORIGINAL1
                    -- , DR.thedate
                    , RCT.CUSTOMER_TRX_ID
                    , APS1.PAYMENT_SCHEDULE_ID
             from
                    AR_PAYMENT_SCHEDULES_ALL APS1
                    , RA_CUSTOMER_TRX_ALL RCT
                    -- , DATERANGE DR
             where
                    1                   =1
             AND    RCT.CUSTOMER_TRX_ID = APS1.CUSTOMER_TRX_ID
             AND    aps1.status IN ( 'OP'
                                   ,'CL')
             AND    APS1.CLASS != 'PMT'
                    -- AND    aps1.TRX_DATE <= DR.thedate
                    -- AND    aps1.gl_date <= date '2023-09-25'
             AND    aps1.gl_date        <= (select Range_start_date FROM PREVIOUS_PERIOD)
             AND    aps1.gl_date_closed > (select Range_start_date FROM PREVIOUS_PERIOD)
             -- GROUP BY
             -- RCT.CUSTOMER_TRX_ID
             -- , APS1.PAYMENT_SCHEDULE_ID
     )
     select
            *
     from
            Amount_due_original