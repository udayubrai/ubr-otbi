-- ============================================================
-- REPORT  : Accounting Banks (cash-management)
-- MODULE  : 01_record-to-report / cash-management
-- TABLES  : CE_BANK_ACCOUNTS, CE_CASH_SEGMENTS, FND_KF_SEGMENTS_VL, FND_KF_STR_INSTANCES_B, GL_CODE_COMBINATIONS
-- PARAMS  : :P_BANK_ACCOUNT_ID
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 499.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : accounting, banks
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
with ce_cash_segments as
  (
    select
      bank_account_id
    , regexp_substr(CASH_CCID_FIXED_SEGMENTS,'[^,]+', 1, level) cash_segment
    from
      (
        select
          bank_account_id
        , CASH_CCID_FIXED_SEGMENTS
        from
          ce_bank_accounts
        where
          bank_account_id                   = :P_BANK_ACCOUNT_ID
          and multi_cash_recon_enabled_flag = 'Y'
      )
      connect by regexp_substr(CASH_CCID_FIXED_SEGMENTS,'[^,]+', 1, level) is not null
  )
SELECT
  KFS.PROMPT AS SEGMENT_CODE
, case
    when ccs.CASH_SEGMENT = 'SEGMENT1'
      then glcc.SEGMENT1
    when ccs.CASH_SEGMENT = 'SEGMENT2'
      then glcc.SEGMENT2
    when ccs.CASH_SEGMENT = 'SEGMENT3'
      then glcc.SEGMENT3
    when ccs.CASH_SEGMENT = 'SEGMENT4'
      then glcc.SEGMENT4
    when ccs.CASH_SEGMENT = 'SEGMENT5'
      then glcc.SEGMENT5
    when ccs.CASH_SEGMENT = 'SEGMENT6'
      then glcc.SEGMENT6
    when ccs.CASH_SEGMENT = 'SEGMENT7'
      then glcc.SEGMENT7
    when ccs.CASH_SEGMENT = 'SEGMENT8'
      then glcc.SEGMENT8
    when ccs.CASH_SEGMENT = 'SEGMENT9'
      then glcc.SEGMENT9
    when ccs.CASH_SEGMENT = 'SEGMENT10'
      then glcc.SEGMENT10
    when ccs.CASH_SEGMENT = 'SEGMENT11'
      then glcc.SEGMENT11
    when ccs.CASH_SEGMENT = 'SEGMENT12'
      then glcc.SEGMENT12
    when ccs.CASH_SEGMENT = 'SEGMENT13'
      then glcc.SEGMENT13
    when ccs.CASH_SEGMENT = 'SEGMENT14'
      then glcc.SEGMENT14
    when ccs.CASH_SEGMENT = 'SEGMENT15'
      then glcc.SEGMENT15
    when ccs.CASH_SEGMENT = 'SEGMENT16'
      then glcc.SEGMENT16
    when ccs.CASH_SEGMENT = 'SEGMENT17'
      then glcc.SEGMENT17
    when ccs.CASH_SEGMENT = 'SEGMENT18'
      then glcc.SEGMENT18
    when ccs.CASH_SEGMENT = 'SEGMENT19'
      then glcc.SEGMENT19
    when ccs.CASH_SEGMENT = 'SEGMENT20'
      then glcc.SEGMENT20
    when ccs.CASH_SEGMENT = 'SEGMENT21'
      then glcc.SEGMENT21
    when ccs.CASH_SEGMENT = 'SEGMENT22'
      then glcc.SEGMENT22
    when ccs.CASH_SEGMENT = 'SEGMENT23'
      then glcc.SEGMENT23
    when ccs.CASH_SEGMENT = 'SEGMENT24'
      then glcc.SEGMENT24
    when ccs.CASH_SEGMENT = 'SEGMENT25'
      then glcc.SEGMENT25
    when ccs.CASH_SEGMENT = 'SEGMENT26'
      then glcc.SEGMENT26
    when ccs.CASH_SEGMENT = 'SEGMENT27'
      then glcc.SEGMENT27
    when ccs.CASH_SEGMENT = 'SEGMENT28'
      then glcc.SEGMENT28
    when ccs.CASH_SEGMENT = 'SEGMENT29'
      then glcc.SEGMENT29
    when ccs.CASH_SEGMENT = 'SEGMENT30'
      then glcc.SEGMENT30
  END                 as segment_value
, KFS.SEQUENCE_NUMBER as seq
FROM
  FND_KF_STR_INSTANCES_B KFSTRI
, FND_KF_SEGMENTS_VL     KFS
, ce_bank_accounts       cba
, gl_code_combinations   glcc
, ce_cash_segments       ccs
WHERE
  glcc.code_combination_id             = cba.asset_code_combination_id
  AND KFSTRI.APPLICATION_ID            = 101
  AND KFSTRI.STRUCTURE_INSTANCE_NUMBER = glcc.CHART_OF_ACCOUNTS_ID
  AND KFSTRI.STRUCTURE_ID              = KFS.STRUCTURE_ID
  and KFS.COLUMN_NAME                  = ccs.CASH_SEGMENT
  AND ccs.bank_account_id              = CBA.BANK_ACCOUNT_ID
  AND cba.bank_account_id              = :P_BANK_ACCOUNT_ID
union all
select
  'CASH_ACCOUNT'                                                                          segment_code
, fnd_flex_ext.get_segs('GL','GL#',glcc.chart_of_accounts_id,glcc.code_combination_id)    segment_value
, 1                                                                                    as seq
from
  ce_bank_accounts     cba
, gl_code_combinations glcc
where
  cba.multi_cash_recon_enabled_flag = 'N'
  and cba.asset_code_combination_id = glcc.code_combination_id
  and cba.bank_account_id           = :P_BANK_ACCOUNT_ID
order by
  seq