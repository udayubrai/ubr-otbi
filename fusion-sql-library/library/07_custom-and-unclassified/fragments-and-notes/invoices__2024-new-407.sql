-- ============================================================
-- REPORT  : Invoices (fragments-and-notes)
-- MODULE  : 07_custom-and-unclassified / fragments-and-notes
-- TABLES  : 
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 407.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : invoices
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================


conversion_table(Select 
rate
rate_DATE
currency_from
currency_to
FROM
conversion_table
where currency_to= 'SAR'
)


Select 
case when currency = currency_from then invoice_amt*rate 
from main, conversion_table
where main.invoice_date= ct.rate_DATE