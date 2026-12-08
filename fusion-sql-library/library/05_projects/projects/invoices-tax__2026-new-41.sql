-- ============================================================
-- REPORT  : Invoices Tax (projects)
-- MODULE  : 05_projects / projects
-- TABLES  : PJB_INVOICE_HEADERS, PJB_INVOICE_LINES
-- PARAMS  : :G_INVOICE_ID
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/new 41.sql (last saved 2026-11-13)
-- FAMILY  : none (single query)
-- TAGS    : invoices, tax
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
  invoicelineeo.invoice_id
  , invoicelineeo.invoice_line_id
  , invoicelineeo.invoice_line_num
  , invoicelineeo.invoice_line_type
  , invoicelineeo.invoice_line_desc
  , invoicelineeo.inv_curr_line_amt
  , invoicelinefields.invoice_amt            AS invoice_amt
  , invoicelinefields.tax_amt                AS tax_amt
  , invoicelinefields.total_amt              AS INV_total_amt
  , NVL(invoicelineeo.INV_BILLED_QUANTITY,1) AS INV_LINE_QTY
  , (
    Select
      INVOICE_DATE
    FROM PJB_INVOICE_HEADERS
    WHERE invoice_id = :g_invoice_id
    AND rownum       =1) Inv_Date
FROM pjb_invoice_lines   invoicelineeo
  , (
    select
      SUM(inv_curr_line_amt)                            AS invoice_amt
      , nvl(SUM(output_tax_amt), 0)                     AS tax_amt
      , SUM(inv_curr_line_amt + nvl(output_tax_amt, 0)) AS total_amt
      , max(payment_term_id)                            AS payment_term_id
    FROM pjb_invoice_lines
    WHERE invoice_id = :g_invoice_id) invoicelinefields
WHERE 1                      =1
AND invoicelineeo.invoice_id = :g_invoice_id