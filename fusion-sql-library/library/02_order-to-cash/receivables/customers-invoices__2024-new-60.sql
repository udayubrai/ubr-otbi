-- ============================================================
-- REPORT  : Customers Invoices (receivables)
-- MODULE  : 02_order-to-cash / receivables
-- TABLES  : AR_RECEIVABLE_APPLICATIONS_ALL, RA_CUSTOMER_TRX_ALL
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 60.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : customers, invoices
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
        SUM (NVL (ara.amount_applied, 0)), applied_customer_trx_id
FROM
        ar_receivable_applications_all ara
WHERE
        1                               =1
		and applied_customer_trx_id=300000057027910
-- AND     ara.applied_customer_trx_id     = aps.customer_trx_id
-- AND     ara.applied_payment_schedule_id = aps.payment_schedule_id
group by applied_customer_trx_id


select customer_trx_id from ra_customer_trx_all where trx_number='11000'
