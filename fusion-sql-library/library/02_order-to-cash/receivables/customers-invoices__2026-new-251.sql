-- ============================================================
-- REPORT  : Customers Invoices (receivables)
-- MODULE  : 02_order-to-cash / receivables
-- TABLES  : RA_CUSTOMER_TRX_ALL, RA_CUSTOMER_TRX_LINES_ALL
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/new 251.sql (last saved 2026-11-13)
-- FAMILY  : none (single query)
-- TAGS    : customers, invoices
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================

SELECT
  sum(lines.extended_amount)
  , trx.trx_number
FROM ra_customer_trx_lines_all lines
  , ra_customer_trx_all        trx
WHERE lines.customer_trx_id = trx.customer_trx_id
AND lines.line_type         = 'FREIGHT'
group by trx.trx_number
having sum(lines.extended_amount)>0