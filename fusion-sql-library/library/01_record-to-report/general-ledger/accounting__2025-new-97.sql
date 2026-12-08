-- ============================================================
-- REPORT  : Accounting (general-ledger)
-- MODULE  : 01_record-to-report / general-ledger
-- TABLES  : GL_CODE_COMBINATIONS
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2025/new 97@2024-09-24_102259 (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : accounting
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
/* SELECT
CHART_OF_ACCOUNTS_ID
,
FROM
gl_ledgers
-- , */
SELECT
  *
FROM
  gl_code_combinations
where
  SEGMENT1  ='1115'
AND SEGMENT2='115511'
AND SEGMENT3='00000'
AND SEGMENT4='91115'