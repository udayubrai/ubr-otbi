-- ============================================================
-- REPORT  : Applications Customers (receivables)
-- MODULE  : 02_order-to-cash / receivables
-- TABLES  : AR_RECEIVABLE_APPLICATIONS_ALL
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2025/new 160@2024-10-08_200822 (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : applications, customers
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
select * from 
ar_receivable_applications_all where 
applied_customer_trx_id=280426