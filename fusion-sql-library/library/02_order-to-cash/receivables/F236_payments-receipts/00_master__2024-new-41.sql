-- ============================================================
-- REPORT  : Payments Receipts (receivables)
-- MODULE  : 02_order-to-cash / receivables
-- TABLES  : AR_CASH_RECEIPTS_ALL, AR_PAYMENT_SCHEDULES_ALL, AR_RECEIVABLE_APPLICATIONS_ALL, GL_PERIODS, RA_CUSTOMER_TRX_ALL
-- PARAMS  : :P_AS_OF_DATE
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 41.sql (last saved 2025-07-28)
-- FAMILY  : F236 (master)
-- TAGS    : payments, receipts
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
with period as
        (
                select
                        Current_month
                        , last_year_month
                from
                        (
                                select
                                        (
                                                select
                                                        Period_name
														, START_DATE
														, END_DATE
                                                from
                                                        gl_periods
                                                where
                                                        PERIOD_SET_NAME='MD Fiscal'
                                                and     START_DATE     <= trunc(:p_as_of_date)
                                                and     END_DATE       >= trunc(:p_as_of_date)) Current_month
                                        ,(
                                                select
        Period_name
from
        gl_periods
where
        PERIOD_SET_NAME='MD Fiscal'
and     START_DATE     <= ADD_MONTHS(trunc(:p_as_of_date),-11)
and     END_DATE       >= ADD_MONTHS(trunc(:p_as_of_date),-11)) last_year_month
                                from
                                        dual ) )
select
        nvl(
        (
                SELECT
                        SUM(app1.amount_applied)
                FROM
                        ar_receivable_applications_all app1
                        , ra_customer_trx_all rct1
                        , ar_payment_schedules_all ps_cm1
                where
                        app1.application_type        = 'CM'
                and     app1.applied_customer_trx_id = rct1.customer_trx_id
                and     app1.payment_schedule_id     = ps_cm1.payment_schedule_id
                and     TRUNC (app1.gl_date)         <= :p_as_of_date
                and     rct1.trx_number              = ra.trx_number
                and     ps_cm1.org_id                = ra.org_id ),null) "CM Amount"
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
                and     app2.applied_customer_trx_id     = inv2.customer_trx_id
                and     app2.cash_receipt_id             = rcpt2.cash_receipt_id
                and     app2.payment_schedule_id         = ps_rcpt2.payment_schedule_id
                and     app2.applied_payment_schedule_id = aps.payment_schedule_id
                and     TRUNC (app2.gl_date)             <= :p_as_of_date
                and     inv2.trx_number                  = aps.trx_number
                and     ps_rcpt2.org_id                  = aps.org_id ),null) "CASH Amount"
				from ra_customer_trx_all ra
				, ar_payment_schedules_all aps
				
				AND     ra.customer_trx_id           = aps.customer_trx_id