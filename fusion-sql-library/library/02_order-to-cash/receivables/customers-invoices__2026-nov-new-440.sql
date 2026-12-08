-- ============================================================
-- REPORT  : Customers Invoices (receivables)
-- MODULE  : 02_order-to-cash / receivables
-- TABLES  : RA_CUSTOMER_TRX_ALL, RA_CUSTOMER_TRX_LINES_ALL
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 440.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : customers, invoices
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT * FROM(
select
       UPPER(ar_bpa_utils_pkg.fn_get_line_description(c.customer_trx_line_id)) DESCR
	   , trx.trx_number
FROM   ra_customer_trx_lines_all c
     , ra_customer_trx_all       trx
WHERE  1                   =1
AND    trx.customer_trx_id = c.customer_trx_id
)where DESCR like '%DISC%'
