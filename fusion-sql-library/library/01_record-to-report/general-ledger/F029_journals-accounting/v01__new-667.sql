-- ============================================================
-- REPORT  : Journals Accounting (general-ledger)
-- MODULE  : 01_record-to-report / general-ledger
-- TABLES  : GL_CODE_COMBINATIONS, GL_JE_BATCHES, GL_JE_CATEGORIES_VL, GL_JE_HEADERS, GL_JE_LINES, GL_JE_SOURCES_VL, GL_LEDGERS, GL_PERIODS
-- PARAMS  : :P_JOURNAL_BATCH, :P_JOURNAL_NAME, :P_JOURNAL_SOURCE, :P_LEDGER, :P_PERIOD
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 667.sql (last saved 2025-07-28)
-- FAMILY  : F029 (variant)
-- TAGS    : journals, accounting
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
  gjl.period_name
, gl.name                    ledger_name
, gjb.name                   journal_batch
, gjh.name                   journal_name
, gjsv.user_je_source_name   je_source
, gjcv.user_je_category_name je_category
, gjh.status                 journal_status
, gjh.external_reference
, gjl.description journal_description
, gjl.je_line_num line_number
, gcc.segment1    company_code
, gcc.segment2    location_code
, gcc.segment3    account_code
, gcc.segment4    spare1
, gcc.segment5    spare2
, gcc.segment6    spare3
, gcc.segment7    intercompany
, gjl.entered_dr
, gjl.entered_cr
, gjl.currency_code
, gjl.accounted_dr
, gjl.accounted_cr
FROM
  gl_ledgers           gl
, gl_je_batches        gjb
, gl_je_headers        gjh
, gl_je_lines          gjl
, gl_code_combinations gcc
, gl_periods           gp
, gl_je_sources_vl     gjsv
, gl_je_categories_vl  gjcv
WHERE
  gjb.je_batch_id              = gjh.je_batch_id
  AND gjh.je_header_id         = gjl.je_header_id
  AND gjl.code_combination_id  = gcc.code_combination_id
  AND gjb.chart_of_accounts_id = gcc.chart_of_accounts_id
  AND gl.ledger_id             = gjl.ledger_id
  AND gp.period_name           = gjl.period_name
  AND gp.period_set_name       = gl.period_set_name
  AND gjsv.je_source_name      = gjh.je_source
  AND gjcv.je_category_name    = gjh.je_category
  -------------------------------------
  -- Restrict to Ledger, Period, etc --
  -------------------------------------
  AND gl.name                  = NVL(:P_LEDGER, gl.name)
  AND gjh.period_name          = NVL(:P_PERIOD, gjh.period_name)
  AND gjsv.user_je_source_name = NVL(:P_JOURNAL_SOURCE, gjsv.user_je_source_name)
  --AND gjcv.user_je_category_name = NVL(:P_JOURNAL_CATEGORY, gjcv.user_je_category_name)
  AND RTRIM(gjb.name) = NVL(:P_JOURNAL_BATCH, RTRIM(gjb.name))
  AND RTRIM(gjh.name) = NVL(:P_JOURNAL_NAME, RTRIM(gjh.name))
  AND
  (
    :P_PERIOD           IS NOT NULL
    OR :P_JOURNAL_BATCH IS NOT NULL
    OR :P_JOURNAL_NAME  IS NOT NULL
  ) -- insist at least a period or journal batch/name is provided
ORDER BY
  1
, 2
, 3
, 4
, 10