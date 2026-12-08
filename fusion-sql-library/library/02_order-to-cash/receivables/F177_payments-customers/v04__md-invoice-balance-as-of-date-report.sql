-- ============================================================
-- REPORT  : Payments Customers (receivables)
-- MODULE  : 02_order-to-cash / receivables
-- TABLES  : AR_ADJUSTMENTS_ALL, AR_BAL, AR_PAYMENT_SCHEDULES_ALL, AR_RECEIVABLE_APPLICATIONS_ALL, GL_PERIODS, HZ_CUST_ACCOUNTS, PO_NUM, RA_CUST_TRX_TYPES_ALL, RA_CUSTOMER_TRX_ALL, RA_CUSTOMER_TRX_LINES_ALL
-- PARAMS  : :P_AS_OF_DATE, :P_CUST_NUM, :P_FROM_DUE_DATE, :P_FROM_TRX_DATE, :P_INV_CURRENCY, :P_LEDGER, :P_PARTY_NAME, :P_TO_DUE_DATE, :P_TO_TRX_DATE, :P_TRX_NUMBER
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : MD Invoice Balance As Of Date Report.sql (last saved 2025-07-28)
-- FAMILY  : F177 (variant)
-- TAGS    : payments, customers
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
with Daterange as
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
                        , END_DATE PREVIOUS_END_DATE
                FROM
                        GL_PERIODS
                WHERE
                        PERIOD_SET_NAME='MD FISCAL'
                AND     START_DATE     <= ADD_MONTHS(TRUNC(:P_AS_OF_DATE),-11)
                AND     END_DATE       >= ADD_MONTHS(TRUNC(:P_AS_OF_DATE),-11)) --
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
                AND     TRUNC (ara.gl_date)  <= TRUNC(drr.thedate)
                AND     ara.application_type = 'CM'
                group by
                        ara.APPLIED_CUSTOMER_TRX_ID
                        , ara.APPLIED_PAYMENT_SCHEDULE_ID
                        , drr.thedate
                order by
                        2 desc
                        , 3 desc ) --
        ,CASH_Details as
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
                        , 3 desc )--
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
                AND     TRUNC (aaa.gl_date) <= TRUNC(drr.thedate)
                AND     aaa.postable        = 'Y'
                group by
                        aaa.customer_trx_id
                        , aaa.payment_schedule_id
                        , drr.thedate
                order by
                        2 desc
                        , 3 desc) --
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
                        1                   =1
                AND     TRUNC (ara.gl_date) <= TRUNC(drr.thedate)
                group by
                        ara.APPLIED_CUSTOMER_TRX_ID
                        , ara.APPLIED_PAYMENT_SCHEDULE_ID
                        , drr.thedate
                order by
                        2 desc
                        , 3 desc ) --
        , PO_NUM as
        (
                Select
                        T3.CUSTOMER_TRX_ID
                        , ( LISTAGG(T3.PO, ';' ON OVERFLOW TRUNCATE) WITHIN GROUP (ORDER BY T3.CUSTOMER_TRX_ID,T3.PO)) PO_NUMBER
                FROM
                        (
                                Select DISTINCT
                                        RAL.CUSTOMER_TRX_ID
                                                , DECODE(RAL.INTERFACE_LINE_CONTEXT
                                                , 'Century Line Information' , RAL.INTERFACE_LINE_ATTRIBUTE3
                                                        , NULL) PO
                                FROM
                                        RA_CUSTOMER_TRX_LINES_ALL RAL
                                --WHERE
                                --RAL.CUSTOMER_TRX_ID = rct.customer_trx_id
                        )T3
                group by
                        T3.CUSTOMER_TRX_ID) --
        , SO_NUM as
        (
                Select
                        T3.CUSTOMER_TRX_ID
                        , ( LISTAGG(T3.PO, ';' ON OVERFLOW TRUNCATE) WITHIN GROUP (ORDER BY T3.CUSTOMER_TRX_ID,T3.PO)) SO_NUMBER
                FROM
                        (
                                Select DISTINCT
                                        RAL.CUSTOMER_TRX_ID
                                                , DECODE(RAL.INTERFACE_LINE_CONTEXT
                                                , 'Century Line Information' , RAL.INTERFACE_LINE_ATTRIBUTE4
                                                        , NULL) PO
                                FROM
                                        RA_CUSTOMER_TRX_LINES_ALL RAL
                                --WHERE
                                --RAL.CUSTOMER_TRX_ID = rct.customer_trx_id
                        )T3
                group by
                        T3.CUSTOMER_TRX_ID) --
        , AR_BAL AS
        (
                SELECT
                        RA.CUSTOMER_TRX_ID
                        , HC.ACCOUNT_NAME PARTY_NAME
                        , HC.ACCOUNT_NUMBER CUSTOMER_NUMBER
                        , DR.THEDATE
                        , APS.AMOUNT_DUE_ORIGINAL
                        -- , APS.AMOUNT_DUE_REMAINING
                        , RA.TRX_NUMBER
                        , RA.TRX_DATE
                        , APS.GL_DATE
                        , APS.DUE_DATE
                        , (NVL(APS.AMOUNT_DUE_ORIGINAL,0)-NVL(AA.AMT_APP,0)+NVL(AD.AMT_APP,0)) AMOUNT_DUE_REMAINING_CAlCULATIVE
                        , NVL(CD.AMT_APP,0) CASH_AMOUNT
                        , NVL(CM.AMT_APP,0) CREDIT_AMOUNT
                        , APS.INVOICE_CURRENCY_CODE
                        , NVL(CD.AMT_APP,0)+NVL(CM.AMT_APP,0) Payment_Amount
                        , nvl(
                        (
                                Select
                                        LISTAGG(T2.SALES_ORDER, ';') WITHIN GROUP (ORDER BY T2.CUSTOMER_TRX_ID,T2.SALES_ORDER) Sales
                                FROM
                                        (
                                                Select DISTINCT
                                                        RAL.CUSTOMER_TRX_ID
                                                        , RAL.SALES_ORDER
                                                FROM
                                                        RA_CUSTOMER_TRX_LINES_ALL RAL
                                                WHERE
                                                        RAL.CUSTOMER_TRX_ID = RA.customer_trx_id)T2 ),SO_NUM.SO_NUMBER) sales_order
                        , NVL(RA.PURCHASE_ORDER ,PO_NUM.PO_NUMBER) PO_NUMBER
                FROM
                        RA_CUSTOMER_TRX_ALL RA
                        , AR_PAYMENT_SCHEDULES_ALL APS
                        , RA_CUST_TRX_TYPES_ALL RT
                        , HZ_CUST_ACCOUNTS HC
                        , ADJUSTMENT AD
                        , CASH_DETAILS CD
                        , CREDIT_MEMO CM
                        , APPLIED_AMOUNT AA
                        , DATERANGE DR
                        , PO_NUM
                        , SO_NUM
                WHERE
                        1                       =1
                AND     RA.CUSTOMER_TRX_ID      = APS.CUSTOMER_TRX_ID(+)
                AND     RA.BILL_TO_CUSTOMER_ID  = HC.CUST_ACCOUNT_ID( +)
                AND     HC.STATUS               = 'A'
                AND     RA.ORG_ID               = APS.ORG_ID
                AND     RA.CUST_TRX_TYPE_SEQ_ID = RT.CUST_TRX_TYPE_SEQ_ID
                AND     RT.TYPE                 = 'INV'
                AND     aps.status IN ('OP'
                                      ,'CL')
                AND     APS.CLASS                 != 'PMT'
                AND     RA.CUSTOMER_TRX_ID        = AD.CUSTOMER_TRX_ID(     +)
                AND     APS.PAYMENT_SCHEDULE_ID   = AD.PAYMENT_SCHEDULE_ID (+)
                AND     RA.CUSTOMER_TRX_ID        = CD.CUSTOMER_TRX_ID(     +)
                AND     APS.PAYMENT_SCHEDULE_ID   = CD.PAYMENT_SCHEDULE_ID (+)
                AND     RA.CUSTOMER_TRX_ID        = CM.CUSTOMER_TRX_ID(     +)
                AND     APS.PAYMENT_SCHEDULE_ID   = CM.PAYMENT_SCHEDULE_ID( +)
                AND     RA.CUSTOMER_TRX_ID        = AA.CUSTOMER_TRX_ID (    +)
                AND     APS.PAYMENT_SCHEDULE_ID   = AA.PAYMENT_SCHEDULE_ID (+)
                AND     RA.customer_trx_id        = PO_NUM.customer_trx_id( +)
                AND     RA.customer_trx_id        = SO_NUM.customer_trx_id( +)
                AND     trunc(DR.thedate)         = trunc(cd.thedate(       +))
                AND     trunc(DR.thedate)         = trunc(CM.thedate(       +))
                AND     trunc(DR.thedate)         = trunc(AD.thedate(       +))
                AND     trunc(DR.thedate)         = trunc(AA.thedate(       +))
                AND     trunc(aps.gl_date)        <= trunc(DR.thedate)
                AND     trunc(aps.gl_date_closed) > trunc(DR.thedate)
                AND     (
                                HC.ACCOUNT_NUMBER IN (:P_CUST_NUM )
                        OR COALESCE(:P_CUST_NUM, NULL) IS NULL )
                AND     (
                                APS.INVOICE_CURRENCY_CODE IN (:P_INV_CURRENCY)
                        OR COALESCE(:P_INV_CURRENCY, NULL) IS NULL )
                AND     RA.SET_OF_BOOKS_ID = (:P_LEDGER)
                AND     (
                                HC.ACCOUNT_NAME IN (:P_PARTY_NAME )
                        OR COALESCE(:P_PARTY_NAME, NULL) IS NULL )
                AND     (
                                :P_TRX_NUMBER IS NULL
                        OR (
                                        UPPER( RA.TRX_NUMBER) LIKE UPPER('%' || :P_TRX_NUMBER || '%') ) )
                AND     trunc(RA.TRX_DATE) between nvl(:p_from_trx_date,trunc(RA.TRX_DATE))
                and     nvl(:p_to_trx_date,trunc(RA.TRX_DATE))
                AND     trunc(APS.DUE_DATE) between nvl(:p_from_due_date,trunc(APS.DUE_DATE))
                and     nvl(:p_to_due_date,trunc(APS.DUE_DATE))
                -- AND     Ra.CUSTOMER_TRX_ID                    = 3017
        )
        SELECT
                ABEN.CUSTOMER_TRX_ID
                , ABEN.THEDATE
                , ABEN.AMOUNT_DUE_ORIGINAL
                , ABEN.AMOUNT_DUE_REMAINING_CALCULATIVE AR_BALANCE_END
                , ABEN.TRX_NUMBER
                , ABEN.TRX_DATE
                , ABEN.PARTY_NAME
                , ABEN.CUSTOMER_NUMBER
                , ABEN.INVOICE_CURRENCY_CODE
                , ABEN.CASH_AMOUNT
                , ABEN.CREDIT_AMOUNT
                , ABEN.DUE_DATE
                , ABEN.Payment_Amount
                , ABEN.sales_order
                , ABEN.PO_NUMBER
        FROM
                AR_BAL ABEN
        WHERE
                1            =1
        AND     ABEN.THEDATE = (:P_AS_OF_DATE)
        ORDER BY
                ABEN.TRX_DATE