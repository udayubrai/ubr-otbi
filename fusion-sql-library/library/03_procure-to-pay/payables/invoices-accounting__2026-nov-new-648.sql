-- ============================================================
-- REPORT  : Invoices Accounting (payables)
-- MODULE  : 03_procure-to-pay / payables
-- TABLES  : AP_INVOICE_DISTRIBUTIONS_ALL, AP_INVOICE_LINES_ALL, AP_INVOICES_ALL, GL_CODE_COMBINATIONS, XLE_FIRSTPARTY_INFORMATION_V
-- PARAMS  : :P_ACC_DATE, :P_LE
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 648.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : invoices, accounting
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
       *
FROM   (
                       SELECT distinct
                                       aia.invoice_num
                                     , aia.invoice_date
                                     , aia.description
                                     , AIA.LEGAL_ENTITY_ID
                                     , xle.name LE_NAME
                                     , AIDA.POSTED_FLAG
                                     , gcc.segment1
                                     , gl_flexfields_pkg.get_description_sql(gcc.chart_of_accounts_id, 1, gcc.segment1) GCC_LE_NAME
                                       -----
                                     , AIDA.ACCOUNTING_DATE
                       FROM            ap_invoices_all              aia
                                     , ap_invoice_lines_all         aila
                                     , xle_firstparty_information_v xle
                                     , gl_code_combinations         gcc
                                     , ap_invoice_distributions_all aida
                       WHERE           1                             = 1
                       AND             aia.invoice_id                = aila.invoice_id
                       AND             aia.legal_entity_id           = xle.legal_entity_id
                       AND             aida.dist_code_combination_id = gcc.code_combination_id(+)
                       AND             aia.invoice_id                = aida.invoice_id
                       AND             aila.invoice_id               = aida.invoice_id
                       AND             aila.line_number              = aida.invoice_line_number
                       AND             AIDA.LINE_TYPE_LOOKUP_CODE    = 'ITEM'
                       AND             TRunc(AIDA.ACCOUNTING_DATE)   >=(:p_acc_date)
                       AND             (
                                         (
                                           xle.name ) IN (:P_LE)
                                         OR COALESCE (:P_LE,NULL) IS NULL )
                       -- AND             aia.invoice_num               ='MULTI_LE_TEST_01'
       )
WHERE  1          =1
AND    GCC_LE_NAME!=LE_NAME