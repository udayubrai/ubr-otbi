-- ============================================================
-- REPORT  : Payments Applications (receivables)
-- MODULE  : 02_order-to-cash / receivables
-- TABLES  : AR_ADJUSTMENTS_ALL, AR_CASH_RECEIPTS_ALL, AR_PAYMENT_SCHEDULES_ALL, AR_RECEIVABLE_APPLICATIONS_ALL, HZ_CUST_ACCOUNTS, HZ_PARTIES, RA_CUST_TRX_TYPES_ALL, RA_CUSTOMER_TRX_ALL, RA_SALESREPS
-- PARAMS  : :P_AS_OF_DATE
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 221.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : payments, applications
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
Select
                                                        RT.NAME "Transaction Type Name"
                                                        -- , hp.party_name
                                                        ,hc.ACCOUNT_NAME party_name
                                                        , hc.account_number Customer_Number
                                                  
                                                        , ra.trx_number "Transaction Number"
                                                        , nvl(ra.purchase_order,null) purchase_order
                                                        , aps.invoice_currency_code
                                                        , nvl(aps.exchange_rate,1) exchange_rate
                                                        , aps.amount_due_original
                                                        , aps.amount_adjusted
                                                        , nvl(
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
                                                        , (
                                                                Case
                                                                        RT.NAME
                                                                When
                                                                        'Credit Memo'
                                                                Then
                                                                        (aps.amount_due_original + nvl(
                                                                        (
                                                                                SELECT
                                                                                        SUM (NVL (ara.amount_applied, 0))
                                                                                FROM
                                                                                        ar_receivable_applications_all ara
                                                                                WHERE
                                                                                        1=1
                                                                                        --                               AND ara.applied_customer_trx_id = aps.customer_trx_id
                                                                                        --                               AND ara.applied_payment_schedule_id = aps.payment_schedule_id
                                                                                AND     ara.customer_trx_id     = aps.customer_trx_id
                                                                                AND     ara.payment_schedule_id = aps.payment_schedule_id
                                                                                AND     (
                                                                                                (
                                                                                                        ara.REVERSAL_GL_DATE is Null)
                                                                                        OR TRUNC(ara.reversal_GL_DATE) > :p_as_of_date)
                                                                                AND     TRUNC (ara.gl_date)            <= :p_as_of_date ),0) + NVL(
                                                                        (
                                                                                SELECT
                                                                                        sum(nvl(aaa.amount,0))
                                                                                FROM
                                                                                        ar_adjustments_all aaa
                                                                                WHERE
                                                                                        aaa.payment_schedule_id = aps.payment_schedule_id
                                                                                AND     aaa.postable            = 'Y'
                                                                                AND     aaa.gl_date             <= :p_as_of_date ),0) )
                                                                else
                                                                        (aps.amount_due_original - nvl(
                                                                        (
                                                                                SELECT
                                                                                        SUM (NVL (ara.amount_applied, 0))
                                                                                FROM
                                                                                        ar_receivable_applications_all ara
                                                                                WHERE
                                                                                        1                               =1
                                                                                AND     ara.applied_customer_trx_id     = aps.customer_trx_id
                                                                                AND     ara.applied_payment_schedule_id = aps.payment_schedule_id
                                                                                        --                               AND ara.customer_trx_id = aps.customer_trx_id
                                                                                        --                               AND ara.payment_schedule_id = aps.payment_schedule_id
                                                                                AND     (
                                                                                                (
                                                                                                        ara.REVERSAL_GL_DATE is Null)
                                                                                        OR TRUNC(ara.reversal_GL_DATE) > :p_as_of_date)
                                                                                AND     TRUNC (ara.gl_date)            <= :p_as_of_date ),0) + NVL(
                                                                        (
                                                                                SELECT
                                                                                        sum(nvl(aaa.amount,0))
                                                                                FROM
                                                                                        ar_adjustments_all aaa
                                                                                WHERE
                                                                                        aaa.payment_schedule_id = aps.payment_schedule_id
                                                                                AND     aaa.postable            = 'Y'
                                                                                AND     aaa.gl_date             <= :p_as_of_date ),0) )
                                                                end ) amt_due_remaining
                                                     
                                                FROM
                                                        ra_customer_trx_all ra
                                                        , ar_payment_schedules_all aps
                                                        , ra_cust_trx_types_all rt
                                                        , hz_cust_accounts hc
                                                        , hz_parties hp
                                                        ,RA_SALESREPS RAS
                                                WHERE
                                                        1 = 1
                                                        -- AND     ra.TERM_ID                   = pt.TERM_ID(+)
                                                AND     ra.customer_trx_id           = aps.customer_trx_id
                                                AND     ra.org_id                    = aps.org_id
                                                AND     ra.complete_flag             = 'Y'
                                                AND     ra.cust_trx_type_seq_id      = rt.cust_trx_type_seq_id
                                                AND     ra.bill_to_customer_id       = hc.cust_account_id
                                                AND     hc.status                    = 'A'
                                                AND     hp.party_id                  = hc.party_id
                                                AND     aps.status IN ('OP'
                                                                      ,'CL')
                                                AND     aps.class                      != 'PMT'
                                                AND     aps.gl_date                    <= :p_as_of_date
                                                -- AND     aps.gl_date_closed             >= :p_as_of_date
                                                AND     RA.PRIMARY_RESOURCE_SALESREP_ID= RAS.RESOURCE_SALESREP_ID(+)
												and hc.account_number='<ACCOUNT_NUMBER>'
												-- AND 