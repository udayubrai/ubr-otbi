-- ============================================================
-- REPORT  : Accounting (fixed-assets)
-- MODULE  : 01_record-to-report / fixed-assets
-- TABLES  : FA_ADDITIONS_VL, FA_ASSET_HISTORY, FA_BOOKS, FA_CATEGORY_BOOKS, GL_CODE_COMBINATIONS
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 660.sql (last saved 2025-07-28)
-- FAMILY  : F012 (variant)
-- TAGS    : accounting
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
  CC.segment1||'.' ||CC.segment2 || '.' || CC.segment3 || '.' || CC.segment4 || '.' || CC.segment5 GL_Code
  , fah.asset_id
  , fa.asset_number
  , count(fah.asset_id)
  , fb.book_type_code
FROM
  fa_asset_history fah
  , fa_category_books fcb
  , gl_code_combinations CC
  , fa_additions_vl fa
   , fa_books fb
  
WHERE
  1 =1
  AND fah.asset_id = FA.asset_id
  -- AND fah.book_type_code = :p_book
AND fah.date_ineffective IS NULL
AND fcb.category_id = fah.category_id
  -- AND fcb.book_type_code = :p_book
AND fcb.asset_cost_account_ccid = cc.code_combination_id
and fb.book_type_code LIKE 'SN US%'
AND fb.asset_id        = fa.asset_id
Having count(fah.asset_id)>1
group by   CC.segment1||'.' ||CC.segment2 || '.' || CC.segment3 || '.' || CC.segment4 || '.' || CC.segment5
  , fah.asset_id
  , fa.asset_number
  , fb.book_type_code
  order by asset_number