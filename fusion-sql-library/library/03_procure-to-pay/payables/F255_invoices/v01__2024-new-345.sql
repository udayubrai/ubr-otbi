-- ============================================================
-- REPORT  : Invoices Payments (payables)
-- MODULE  : 03_procure-to-pay / payables
-- TABLES  : AP_INVOICE_DISTRIBUTIONS_ALL, AP_INVOICE_LINES_ALL, AP_INVOICES_ALL
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 345.sql (last saved 2025-07-28)
-- FAMILY  : F255 (variant)
-- TAGS    : invoices, payments
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
With Invoice_Prepayment as
  (
    SELECT
      DST.invoice_distribution_id
      , DST.amount
    FROM
      apps.ap_invoice_distributions_all DST
      , apps.ap_invoices_all INV
    WHERE
      DST.invoice_id                 = INV.invoice_id
    AND INV.Invoice_Id               = invoiceid
    AND INV.invoice_type_lookup_code = 'PREPAYMENT'
    AND DST.line_type_lookup_code    = 'ITEM')
SELECT
  NVL(SUM(NVL(DST.amount, 0)) * -1, 0) v_net_prepay_appl_amt
FROM
  ap_invoice_distributions_all DST
  , ap_invoice_lines_all LINE
  , Invoice_Prepayment v_preppay_item_dists
WHERE
  LINE.invoice_id               = DST.invoice_id
AND LINE.line_number            = DST.invoice_line_number
AND DST.prepay_distribution_id  = v_preppay_item_dists.invoice_distribution_id
AND DST.line_type_lookup_code   = 'PREPAY'
AND TRUNC(LINE.accounting_date) <= trunc(SYSDATE)
and 