-- ============================================================
-- REPORT  : Payments Credit Memos (receivables)
-- MODULE  : 02_order-to-cash / receivables
-- TABLES  : AR_RECEIVABLE_APPLICATIONS_ALL
-- PARAMS  : :P_AS_OF_DATE
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 215.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : payments, credit-memos
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
with Daterange as
        (
                select
                        (:p_as_of_date) - level thedate
                from
                        dual
                connect by level < 365)--
        --
        --,
        ,credit_memo as
        (
                SELECT
                        ara.customer_trx_id
                        , ara.payment_schedule_id
                        , drr.thedate
                        , SUM (NVL (ara.amount_applied, 0)) amt_app
                FROM
                        ar_receivable_applications_all ara
                        , Daterange drr
                WHERE
                        1                    =1
                AND     TRUNC (ara.gl_date)  <= drr.thedate
                -- AND     ara.application_type = 'CM'
                group by
                        ara.customer_trx_id
                        , ara.payment_schedule_id
                        , drr.thedate
                -- order by
                        -- 2 desc
                        -- , 3 desc 
						)
        select CM.*
        from
                credit_memo CM
                -- , Daterange DR
				-- , ar_receivable_applications_all aps
        where
                1          =1
				        -- AND     APS.PAYMENT_SCHEDULE_ID = CM.PAYMENT_SCHEDULE_ID (+)
        -- AND     DR.thedate = CM.thedate( +)
		AND  CM.payment_schedule_id = 