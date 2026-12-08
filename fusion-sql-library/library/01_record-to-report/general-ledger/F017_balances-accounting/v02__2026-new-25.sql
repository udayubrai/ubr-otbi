-- ============================================================
-- REPORT  : Balances Accounting (general-ledger)
-- MODULE  : 01_record-to-report / general-ledger
-- TABLES  : GL_BALANCES, GL_CODE_COMBINATIONS, GL_LEDGERS
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/new 25.sql (last saved 2026-11-13)
-- FAMILY  : F017 (variant)
-- TAGS    : balances, accounting
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
  gl.name            AS Ledger
  , gb.period_name   AS Accounting_Period
  , gcc.segment1     AS Legal_Entity
  , gcc.segment2     AS LMF
  , gcc.segment3     AS Natural_Account
  , gb.currency_code AS Currency
  , SUM(NVL(
    CASE
    WHEN
      gb.period_name = '04/25'
    THEN
      gb.begin_balance_dr - gb.begin_balance_cr
    ELSE
      0
    END, 0))                                         AS Beginning_Balance
, SUM(NVL(gb.period_net_dr - gb.period_net_cr, 0)) AS Period_Activity
, (SUM(NVL(
    CASE
    WHEN
      gb.period_name = '04/25'
    THEN
      gb.begin_balance_dr - gb.begin_balance_cr
    ELSE
      0
    END, 0)) + SUM(NVL(gb.period_net_dr - gb.period_net_cr, 0))) AS Ending_Balance
FROM
  gl_balances gb
  , gl_ledgers gl
  , gl_code_combinations gcc
WHERE
  gl.ledger_id             = gb.ledger_id
AND gb.code_combination_id = gcc.code_combination_id(+)
AND gl.name                = 'Greystar AUS AUD Global'
AND gb.period_name         = '04/25'
AND gb.currency_code       = 'AUD'
AND gb.actual_flag         = 'A'
AND gcc.segment1           = '37101'
AND gcc.segment2           = '44001'
AND gcc.segment3           = '21010000'
AND gcc.segment4           = '00000'
AND gcc.segment5           = '00000'
AND gcc.segment6           = '00000'
GROUP BY
  gl.name
  , gb.period_name
  , gcc.segment1
  , gcc.segment2
  , gcc.segment3
  , gb.currency_code