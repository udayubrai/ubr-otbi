-- ============================================================
-- REPORT  : Banks (cash-management)
-- MODULE  : 01_record-to-report / cash-management
-- TABLES  : CE_BANK_ACCOUNTS, CE_BANK_BRANCHES_V
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/new 176.sql (last saved 2026-11-13)
-- FAMILY  : none (single query)
-- TAGS    : banks
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
  CBBV.BANK_NAME
  , CBBV.BANK_BRANCH_NAME
  , CBBV.BRANCH_NUMBER
  , CBBV.EFT_SWIFT_CODE
  , CBA.BANK_ACCOUNT_NAME
  , CBA.BANK_ACCOUNT_NUM
  , CBA.BANK_ID
FROM 
ce_bank_branches_v CBBV
  , CE_BANK_ACCOUNTS    CBA
WHERE 1=1
AND CBBV.BANK_PARTY_ID=CBA.BANK_ID
AND CBA.BANK_BRANCH_ID= CBBV.BRANCH_PARTY_ID
AND CBA.BANK_ACCOUNT_NUM='<ACCOUNT_NUMBER>'