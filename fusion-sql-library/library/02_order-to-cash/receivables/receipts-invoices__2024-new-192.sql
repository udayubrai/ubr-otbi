-- ============================================================
-- REPORT  : Receipts Invoices (receivables)
-- MODULE  : 02_order-to-cash / receivables
-- TABLES  : AR_CASH_RECEIPT_ALL, RA_CUSTOMER_TRX_ALL
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 192.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : receipts, invoices
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
select 

trx_number  invoice_number

from ra_customer_trx_all

union ALL

select 

receipt_number invoice_number

from ar_cash_receipt_all

