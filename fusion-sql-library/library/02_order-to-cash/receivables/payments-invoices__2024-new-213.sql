-- ============================================================
-- REPORT  : Payments Invoices (receivables)
-- MODULE  : 02_order-to-cash / receivables
-- TABLES  : AR_ADJUSTMENTS_ALL, AR_BAL, AR_PAYMENT_SCHEDULES_ALL, AR_RECEIVABLE_APPLICATIONS_ALL, GL_PERIODS, RA_CUSTOMER_TRX_ALL
-- PARAMS  : :P_AS_OF_DATE
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 213.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : payments, invoices
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
with Daterange as
        (
                select
                        (:p_as_of_date) - (level-1) thedate
                from
                        dual
                connect by level < 400) , previous_period as
        (
                select
                        Period_name previous_Period_name
                        , START_DATE previous_START_DATE
                        , END_DATE previous_END_DATE
                from
                        gl_periods
                where
                        PERIOD_SET_NAME='MD Fiscal'
                and     START_DATE     <= ADD_MONTHS(trunc(:p_as_of_date),-11)
                and     END_DATE       >= ADD_MONTHS(trunc(:p_as_of_date),-11)) ,credit_memo as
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
                        -- AND     ara.application_type = 'CASH'
                group by
                        ara.APPLIED_CUSTOMER_TRX_ID
                        , ara.APPLIED_PAYMENT_SCHEDULE_ID
                        , drr.thedate
                order by
                        2 desc
                        , 3 desc ) , AR_BAL AS
        (
                -- SELECT * FROM (
                SELECT
                        -- NVL(AD.AMT_APP,0) ADJUSTMENT_AMOUNT
                        -- ,NVL(CD.AMT_APP,0) CASH_AMOUNT
                        -- ,NVL(CM.AMT_APP,0) CREDIT_AMOUNT
                        -- ,NVL(AA.AMT_APP,0) APPLIED_AMOUNT
                        RA.CUSTOMER_TRX_ID
                        , DR.THEDATE
                        , APS.AMOUNT_DUE_ORIGINAL
                        -- , APS.AMOUNT_DUE_REMAINING
                        -- , APS.DUE_DATE
                        , RA.TRX_NUMBER
                        , RA.TRX_DATE
                        , APS.GL_DATE
                        -- , (:p_as_of_date) INPUT_DATE
                        , (NVL(APS.AMOUNT_DUE_ORIGINAL,0)-NVL(AA.AMT_APP,0)+NVL(AD.AMT_APP,0)) AMOUNT_DUE_REMAINING_CAlCULATIVE
                FROM
                        ra_customer_trx_all ra
                        , ar_payment_schedules_all aps
                        , Adjustment AD
                        , CASH_Details CD
                        , credit_memo CM
                        , APPLIED_AMOUNT AA
                        , Daterange DR
						, previous_period PP
						
                where
                        1                  =1
                AND     ra.customer_trx_id = aps.customer_trx_id(+)
                AND     ra.org_id          = aps.org_id
                AND     aps.status IN ('OP'
                                      ,'CL')
                AND     APS.CLASS               != 'PMT'
                AND     RA.CUSTOMER_TRX_ID      = AD.CUSTOMER_TRX_ID(     +)
                AND     APS.PAYMENT_SCHEDULE_ID = AD.PAYMENT_SCHEDULE_ID (+)
                AND     RA.CUSTOMER_TRX_ID      = CD.CUSTOMER_TRX_ID(     +)
                AND     APS.PAYMENT_SCHEDULE_ID = CD.PAYMENT_SCHEDULE_ID (+)
                AND     RA.CUSTOMER_TRX_ID      = CM.CUSTOMER_TRX_ID(     +)
                AND     APS.PAYMENT_SCHEDULE_ID = CM.PAYMENT_SCHEDULE_ID( +)
                AND     RA.CUSTOMER_TRX_ID      = AA.CUSTOMER_TRX_ID (    +)
                AND     APS.PAYMENT_SCHEDULE_ID = AA.PAYMENT_SCHEDULE_ID (+)
                AND     trunc(DR.thedate)       = trunc(cd.thedate(       +))
                AND     trunc(DR.thedate)       = trunc(CM.thedate(       +))
                AND     trunc(DR.thedate)       = trunc(AD.thedate(       +))
                AND     trunc(DR.thedate)       = trunc(AA.thedate(       +))
                and     trunc(aps.gl_date)      <= trunc(DR.thedate)
                AND     Ra.customer_trx_id      = 3017
                -- and CD.amt_app> 0
                -- order by THEDATE
                -- )
                -- WHERE 1=1
                -- AND trunc(THEDATE) = trunc(:p_as_of_date)
        )
        select
                ABEN.CUSTOMER_TRX_ID
                , ABEN.THEDATE
                , ABEN.AMOUNT_DUE_ORIGINAL
                , ABEN.AMOUNT_DUE_REMAINING_CAlCULATIVE AR_BALANCE_END
                , ABST.AMOUNT_DUE_REMAINING_CAlCULATIVE AR_BALANCE_START
				,ABEN.TRX_NUMBER
				,ABEN.TRX_DATE
				, ABST.AMOUNT_DUE_REMAINING_CAlCULATIVE-ABEN.AMOUNT_DUE_REMAINING_CAlCULATIVE delta_bal
				
				-- , previous_START_DATE
        from
                AR_BAL ABST
                , AR_BAL ABEN
				-- , previous_period PP
        where 1=1
                -- ABST.THEDATE        = (previous_START_DATE)
        AND     ABEN.THEDATE         = (:p_as_of_date)
        AND     
		(ABST.THEDATE is null or (
		
		ABST.THEDATE         = (:p_as_of_date-300)) )
        AND     ABST.CUSTOMER_TRX_ID= ABEN.CUSTOMER_TRX_ID(+)