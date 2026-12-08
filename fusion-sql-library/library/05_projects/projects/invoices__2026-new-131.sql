-- ============================================================
-- REPORT  : Invoices (projects)
-- MODULE  : 05_projects / projects
-- TABLES  : PJB_INV_LINE_DISTS, PJB_INVOICE_HEADERS
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/new 131.sql (last saved 2026-11-13)
-- FAMILY  : none (single query)
-- TAGS    : invoices
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
select * from pjb_inv_line_dists where TRANSACTION_ID=179434
select * from pjb_invoice_headers where invoice_num='3'



