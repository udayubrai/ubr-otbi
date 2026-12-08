-- ============================================================
-- REPORT  : Accounting Invoices (payables)
-- MODULE  : 03_procure-to-pay / payables
-- TABLES  : AP_INVOICE_DISTRIBUTIONS_ALL, GL_CODE_COMBINATIONS
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 394.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : accounting, invoices
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
select
  GCC.segment1 || '.' || GCC.segment2 || '.' || GCC.segment3 || '.' || GCC.segment4 || '.' || GCC.segment5 || '.' || GCC.segment6 || '.' || GCC.segment7 || '.' || GCC.segment8 || '.' || GCC.segment9 || '.' || GCC.segment10 || '.' || GCC.segment11 || '.' || GCC.segment12 Distribution_Combination
FROM
  GL_CODE_COMBINATIONS GCC
  , AP_INVOICE_DISTRIBUTIONS_ALL AIDA
WHERE
  1=1
AND AIDA.DIST_CODE_COMBINATION_ID = GCC.CODE_COMBINATION_ID
AND AIDA.LINE_TYPE_LOOKUP_CODE    = 'ITEM'