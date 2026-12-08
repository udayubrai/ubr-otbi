-- ============================================================
-- REPORT  : Invoices Tax (projects)
-- MODULE  : 05_projects / projects
-- TABLES  : PER_PERSON_NAMES_F, PJB_INV_LINE_DISTS, PJB_INVOICE_HEADERS, PJB_INVOICE_LINES, PJC_EXP_ITEMS_ALL
-- PARAMS  : :G_INVOICE_ID
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/new 137.sql (last saved 2026-11-13)
-- FAMILY  : F422 (master)
-- TAGS    : invoices, tax
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
WITH Consultant_in_Line AS
     (
       SELECT Distinct
         ppf.display_name
         , invoicedistributioneo.invoice_id
         , invoicedistributioneo.INVOICE_LINE_ID
       FROM per_person_names_f ppf
         , pjc_exp_items_all   expenditureitempeo
         , pjb_inv_line_dists  invoicedistributioneo
       WHERE 1                                      =1
       AND ppf.name_type                            = 'GLOBAL'
       AND expenditureitempeo.INCURRED_BY_PERSON_ID = ppf.person_id
       AND invoicedistributioneo.transaction_id     = expenditureitempeo.expenditure_item_id
	   and ppf.EFFECTIVE_END_DATE >=sysdate
       AND invoicedistributioneo.invoice_id         = :g_invoice_id
       AND ROWNUM                                   = 1 )
SELECT
  invoicelineeo.invoice_id
  , invoicelineeo.invoice_line_id
  , invoicelineeo.invoice_line_num
  , invoicelineeo.invoice_line_type
  , invoicelineeo.invoice_line_desc inv_line_desc
  , invoicelineeo.inv_curr_line_amt
  , invoicelinefields.invoice_amt            AS invoice_amt
  , invoicelinefields.tax_amt                AS tax_amt
  , invoicelinefields.total_amt              AS INV_total_amt
  , NVL(invoicelineeo.INV_BILLED_QUANTITY,1) AS INV_LINE_QTY
  , CIL.DISPLAY_NAME
  , (
    Select
      INVOICE_DATE
    FROM PJB_INVOICE_HEADERS
    WHERE invoice_id = :g_invoice_id
    AND rownum       =1) Inv_Date
FROM pjb_invoice_lines   invoicelineeo
  , Consultant_in_Line   CIL
  , (
    select
      SUM(inv_curr_line_amt)                            AS invoice_amt
      , nvl(SUM(output_tax_amt), 0)                     AS tax_amt
      , SUM(inv_curr_line_amt + nvl(output_tax_amt, 0)) AS total_amt
      , max(payment_term_id)                            AS payment_term_id
    FROM pjb_invoice_lines
    WHERE invoice_id = :g_invoice_id) invoicelinefields
WHERE 1                           =1
AND invoicelineeo.invoice_id      = CIL.invoice_id(     +)
AND invoicelineeo.INVOICE_LINE_ID = CIL.INVOICE_LINE_ID(+)
AND invoicelineeo.invoice_id      = :g_invoice_id