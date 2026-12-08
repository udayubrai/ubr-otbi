-- ============================================================
-- REPORT  : Customers Invoices (receivables)
-- MODULE  : 02_order-to-cash / receivables
-- TABLES  : HZ_CUST_ACCOUNTS, RA_CUSTOMER_TRX_ALL
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 702.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : customers, invoices
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT DISTINCT
                hca.account_number
FROM            ra_customer_trx_all trx
              , hz_cust_accounts    hca
WHERE           1                       =1
AND             trx.bill_to_customer_id = hca.cust_account_id