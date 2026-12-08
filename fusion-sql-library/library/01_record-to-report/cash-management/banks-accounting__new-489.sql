-- ============================================================
-- REPORT  : Banks Accounting (cash-management)
-- MODULE  : 01_record-to-report / cash-management
-- TABLES  : CE_BANK_ACCOUNTS, GL_CODE_COMBINATIONS
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 489.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : banks, accounting
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
  select
    CE_BANK_ACCOUNTS.*
  from
    GL_CODE_COMBINATIONS     GL_CODE_COMBINATIONS
, CE_BANK_ACCOUNTS         CE_BANK_ACCOUNTS
  where
    1                                            =1
    and GL_CODE_COMBINATIONS.code_combination_id = CE_BANK_ACCOUNTS.asset_code_combination_id
    -- and csb1.BANK_ACCOUNT_ID                     = CE_BANK_ACCOUNTS.BANK_ACCOUNT_ID
    and segment1                                 = '404'