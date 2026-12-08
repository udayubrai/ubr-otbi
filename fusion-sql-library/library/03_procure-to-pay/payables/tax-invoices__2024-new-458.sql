-- ============================================================
-- REPORT  : Tax Invoices (payables)
-- MODULE  : 03_procure-to-pay / payables
-- TABLES  : AP_INVOICE_LINES_ALL, AP_INVOICES_ALL
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 458.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : tax, invoices
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
  Sum (InvoiceHeader.TOTAL_TAX_AMOUNT) Total_Tax_Amount
  , InvoiceLine.TAX_RATE_CODE
  , InvoiceHeader.invoice_num
FROM
  AP_INVOICES_ALL InvoiceHeader
  ,AP_INVOICE_LINES_ALL InvoiceLine
WHERE
  InvoiceLine.TAX_RATE_CODE is not null
AND InvoiceLine.INVOICE_ID          = InvoiceHeader.INVOICE_ID

AND TAX_RATE_CODE NOT LIKE '%WHT%'
GROUP BY
  InvoiceLine.TAX_RATE_CODE
    , InvoiceHeader.invoice_num