-- ============================================================
-- REPORT  : Accounting (fixed-assets)
-- MODULE  : 01_record-to-report / fixed-assets
-- TABLES  : FA_ADDITIONS_VL, FA_ASSET_HISTORY, FA_BOOKS, FA_CATEGORY_BOOKS, GL_CODE_COMBINATIONS
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 662.sql (last saved 2025-07-28)
-- FAMILY  : F012 (master)
-- TAGS    : accounting
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
  /* CC.segment1||'.' ||CC.segment2 || '.' || CC.segment3 || '.' || CC.segment4 || '.' || CC.segment5 || '.' || CC.segment6 || '.' || CC.segment7 || '.' || CC.segment8 || '.' || CC.segment9 || '.' || CC.segment10 || '.' || CC.segment11 || '.' || CC.segment12 code_combination_id */
  asset_number
  -- , fah.category_id
  -- , fcb.deprn_expense_account_ccid
  , CC.segment1
  , fcb.*
FROM
  fa_asset_history fah
  , fa_category_books fcb
  , gl_code_combinations CC
  , fa_additions_vl FA
  , fa_books fb
WHERE
  1              =1
AND fah.asset_id = FA.asset_id
  -- AND fah.book_type_code = :p_book
  -- AND fah.date_ineffective IS NULL
-- AND fcb.category_id    = fah.category_id
AND fcb.book_type_code = fb.book_type_code
  AND fcb.deprn_expense_account_ccid = cc.code_combination_id-- 300000470264195
  -- AND fcb.deprn_expense_account_ccid = 300000470264195-- 300000470264195
AND fb.asset_id = fa.asset_id
AND asset_number='129413'
  AND CC.segment1= '023'