-- ============================================================
-- REPORT  : Invoices (payables)
-- MODULE  : 03_procure-to-pay / payables
-- TABLES  : AP_INVOICE_DISTRIBUTIONS_ALL, AP_INVOICE_LINES_ALL, AP_INVOICES_ALL
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2025/new 345.sql@2025-02-10_185137 (last saved 2025-07-28)
-- FAMILY  : F255 (master)
-- TAGS    : invoices
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
  ail.*
FROM
  ap_invoices_all ai
  , ap_invoice_lines_all ail
  , ap_invoice_distributions_all aid
WHERE
  ai.invoice_id             = ail.invoice_id
AND aid.invoice_id          = ail.invoice_id
AND aid.invoice_line_number = ail.line_number
AND aid.po_distribution_id     =300000006513003