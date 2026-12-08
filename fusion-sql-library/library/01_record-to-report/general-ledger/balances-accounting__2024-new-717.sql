-- ============================================================
-- REPORT  : Balances Accounting (general-ledger)
-- MODULE  : 01_record-to-report / general-ledger
-- TABLES  : FND_FLEX_VALUES, FND_FLEX_VALUES_VL, GL_BALANCES, GL_CODE_COMBINATIONS, GL_DAILY_RATES, GL_LEDGER_SET_NORM_ASSIGN, GL_LEDGERS
-- PARAMS  : :P_COMPANY, :P_LEDGER_NUM, :P_PERIOD_NUM, :P_STATUS
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 717.sql (last saved 2026-11-13)
-- FAMILY  : none (single query)
-- TAGS    : balances, accounting
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
WITH daily_rates AS
     (
       SELECT
         ROUND(NVL(gdr.conversion_rate, 1.346018), 6) AS exchange_rate
         , gdr.from_currency
         , gdr.conversion_type
         , gdr.conversion_date
       FROM
         gl_daily_rates gdr
       WHERE
         gdr.to_currency(+) = 'USD' )
SELECT
  -- parent.parent_account
  gb.period_name
  -- , parent.parent_account_description parent_account_desc
  , gcc.segment3 account
  , (
    SELECT
      child_ffvv.description parent_account_description
    FROM
      FND_FLEX_VALUES      child_ffv
      , FND_FLEX_VALUES_VL child_ffvv
    WHERE
      1                         = 1
    AND gcc.segment3            = child_ffv.flex_value
    AND child_ffv.flex_value_id = child_ffvv.flex_value_id
    AND child_ffv.enabled_flag  = 'Y' )description
  , gb.currency_code
  ,
  ---------------Begin Balance---------------------
  NVL(SUM(NVL(gb.begin_balance_dr,0) - NVL(gb.begin_balance_cr,0)),0) egp_beg_balance
  , --Local Currency
  SUM(
    CASE
    WHEN
      gl.currency_code <> 'SAR'
    THEN
      (NVL(gb.begin_balance_dr,0) - NVL(gb.begin_balance_cr,0))
    ELSE
      NULL
    END )sar_beg_balance
  , --Corporate Currency (SAR)
  ---------------Period DR--------------------- 	
  NVL(SUM(period_net_dr),0) egp_dbt_amount
  , --Local Currency
  SUM(
    CASE
    WHEN
      gl.currency_code <> 'SAR'
    THEN
      NVL(period_net_dr,0)
    ELSE
      NULL
    END )sar_dbt_amount
  , --Corporate Currency (SAR)
  ---------------Period CR--------------------- 	
  NVL(SUM(period_net_cr),0)cr_egp_amount
  , --Local Currency
  SUM(
    CASE
    WHEN
      gl.currency_code <> 'SAR'
    THEN
      NVL(period_net_cr,0)
    ELSE
      NULL
    END )cr_sar_amount
  , --Corporate Currency (SAR)
  ---------------Ending Balance------------------- 	
  NVL(SUM(NVL(gb.begin_balance_dr,0) - (NVL(gb.begin_balance_cr,0)) + (NVL(period_net_dr,0) - NVL(period_net_cr,0))),0) egp_end_bal
  , --Local Currency
  SUM(
    CASE
    WHEN
      gl.currency_code <> 'SAR'
    THEN
      (NVL(gb.begin_balance_dr,0) - NVL(gb.begin_balance_cr,0)) + (NVL(period_net_dr,0) - NVL(period_net_cr,0))
    ELSE
      NULL
    END ) sar_end_bal
  , --Corporate Currency (SAR)
  -------------calculated_rate_adjustment----------------
  NVL(SUM(
    CASE
    WHEN
      gl.currency_code = 'SAR'
    THEN
      ((NVL(gb.begin_balance_dr,0) - NVL(gb.begin_balance_cr,0)) + (NVL(period_net_dr,0) - NVL(period_net_cr,0)) - ((NVL(gb.begin_balance_dr,0) - NVL(gb.begin_balance_cr,0))+(NVL(period_net_dr,0)-NVL(period_net_cr,0))))
    ELSE
      0
    END),0) calculated_rate_adjustment --Corporate Currency (SAR)
  -------------------------------------------------------
FROM
  GL_BALANCES            gb
  , GL_CODE_COMBINATIONS gcc
  , GL_LEDGERS           gl
  -- , PARENT
WHERE
  1                        = 1
AND gb.code_combination_id = gcc.code_combination_id
AND gb.ledger_id           = gl.ledger_id
  -- AND gcc.segment3           = parent.child_account(+)
AND gb.actual_flag = 'A'
AND :P_status      = 'Summary'
AND (
    gb.translated_flag NOT IN('R'
                              , 'N')
    OR gb.TRANSLATED_FLAG IS NULL)
  --AND (gl.name IN (:P_Ledger_num)OR COALESCE(:P_Ledger_num, NULL) IS NULL)
AND (
    gb.period_name IN (:P_period_num)
    OR COALESCE(:P_period_num, NULL) IS NULL)
AND (
    gcc.segment1 IN (:P_Company)
    OR COALESCE(:P_Company, NULL) IS NULL)
AND EXISTS
  (
    SELECT
      1
    FROM
      GL_LEDGER_SET_NORM_ASSIGN gls
      , gl_ledgers              gl1
      , gl_ledgers              gl2
    WHERE
      gls.ledger_set_id = gl1.ledger_id
    AND gls.ledger_id   = gl2.ledger_id
    AND (
        gl1.name    = :P_Ledger_num
        OR gl2.name = :P_Ledger_num)
    AND gls.ledger_id = gl.ledger_id )
GROUP BY
  -- parent.parent_account
  -- , parent.parent_account_description
  gcc.segment3
  , gb.currency_code
  , gb.period_name