-- ============================================================
-- REPORT  : Balances Accounting (general-ledger)
-- MODULE  : 01_record-to-report / general-ledger
-- TABLES  : GL_BALANCES, GL_CODE_COMBINATIONS, GL_DAILY_RATES, GL_LEDGERS, GL_PERIODS
-- PARAMS  : :P_PERIOD
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/new 26.sql (last saved 2026-11-13)
-- FAMILY  : F016 (variant)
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
,
  SUM(NVL(
    CASE
    WHEN
      gb.period_name = :P_PERIOD
    THEN
 gb.begin_balance_dr - gb.begin_balance_cr
    ELSE
      0
    END, 0))                                         AS Beginning_Balance_AUD
, SUM(NVL(gb.period_net_dr - gb.period_net_cr, 0)) AS Period_Activity_AUD
 , (SUM(NVL(
    CASE
    WHEN
      gb.period_name = :P_PERIOD
    THEN
      gb.begin_balance_dr - gb.begin_balance_cr
 ELSE
      0
    END, 0)) + SUM(NVL(gb.period_net_dr - gb.period_net_cr, 0))) AS Ending_Balance_AUD
 ,
 SUM(NVL(
    CASE
    WHEN
      gb.period_name = :P_PERIOD
    THEN
      gb.begin_balance_dr - gb.begin_balance_cr
ELSE
      0
    END, 0))                 * NVL(gdr.conversion_rate, 1)                         AS Beginning_Balance_USD
 , SUM(NVL(gb.period_net_dr - gb.period_net_cr, 0)) * NVL(gdr.conversion_rate, 1) AS Period_Activity_USD
, (SUM(NVL(
    CASE
    WHEN
      gb.period_name = :P_PERIOD
    THEN
      gb.begin_balance_dr - gb.begin_balance_cr
    ELSE
      0
 END, 0)) + SUM(NVL(gb.period_net_dr - gb.period_net_cr, 0))) * NVL(gdr.conversion_rate, 1) AS Ending_Balance_USD
, gdr.conversion_rate                                                                        AS FX_Rate
  , gp.end_date                                                                                AS Conversion_Date
FROM
  gl_balances gb
  , gl_ledgers gl
  , gl_code_combinations gcc
  , gl_periods gp
  , gl_daily_rates gdr
WHERE
  gl.ledger_id             = gb.ledger_id
AND gb.code_combination_id = gcc.code_combination_id(+)
AND gp.period_name         = gb.period_name
AND gp.period_set_name     = gl.period_set_name
--AND gdr.from_currency      = 'AUD'
AND gdr.from_currency   = gb.currency_code
AND gdr.to_currency        = 'USD'
AND gdr.conversion_type    = 'Corporate'
AND gdr.conversion_date    = gp.end_date
AND gl.name                = 'Greystar AUS AUD Global'
AND gb.period_name         = :P_PERIOD
--AND gb.currency_code       = 'AUD'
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
  , gdr.conversion_rate
  , gp.end_date
ORDER BY
  gb.period_name