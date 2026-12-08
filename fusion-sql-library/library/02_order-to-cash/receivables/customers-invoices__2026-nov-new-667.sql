-- ============================================================
-- REPORT  : Customers Invoices (receivables)
-- MODULE  : 02_order-to-cash / receivables
-- TABLES  : RA_CUSTOMER_TRX_ALL, RA_CUSTOMER_TRX_LINES_ALL
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 667.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : customers, invoices
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
Select distinct rcta.trx_number, ra.*
                              from ra_customer_trx_all rcta,
                                             ra_customer_trx_lines_all ra
                              --            
                              where 1=1
                              and rcta.customer_trx_id = ra.customer_trx_id
							  and rcta.trx_number='1000195'
							  and ra.LINE_TYPE='LINE'