-- ============================================================
-- REPORT  : Balances Accounting (general-ledger)
-- MODULE  : 01_record-to-report / general-ledger
-- TABLES  : GL_BALANCES, GL_CODE_COMBINATIONS, GL_LEDGERS, GL_PERIODS
-- PARAMS  : :P_NAME, :P_PERIOD_NAME, :P_SEGMENT4
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 1new 987.sql (last saved 2026-11-13)
-- FAMILY  : none (single query)
-- TAGS    : balances, accounting
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
    SELECT
      gl.name        AS ledger_name
      , gcc.segment4 AS account
      , gcc.segment1 AS company
      , gb.ledger_id
      , gcc.code_combination_id
      , TRIM(gcc.concatenated_segments) AS concatenated_segments
      , gp.period_name
      , gp.end_date
      , nvl(dr.exchange_rate,1.346018) exchange_rate
      , gb.currency_code
      ,
      /*(
      CASE
      WHEN gl.currency_code = 'USD' THEN
      NULL
      ELSE
      round(gdr.conversion_rate, 6)
      END
      )                               AS exchange_rate,*/
      -- Period Activity - Functional (CAD)
      SUM(
        CASE
        WHEN
          gb.translated_flag IS NULL
        THEN
          (gb.period_net_dr - gb.period_net_cr)
        ELSE
          0
        END ) AS period_activity_functional
      ,
      -- Period Activity - USD
      SUM(
        CASE
        WHEN
          gb.translated_flag = 'Y'
        THEN
          (gb.period_net_dr - gb.period_net_cr)
        WHEN
          gb.translated_flag IS NULL
        THEN
          (gb.period_net_dr - gb.period_net_cr)
        ELSE
          0
        END ) AS period_activity_usd
      ,
      -- Functional (CAD) balances
      SUM(
        CASE
        WHEN
          gb.translated_flag IS NULL
        THEN
          (gb.begin_balance_dr - gb.begin_balance_cr)
        ELSE
          0
        END ) AS begin_balance_functional
      , SUM(
        CASE
        WHEN
          gb.translated_flag IS NULL
        THEN
          (gb.begin_balance_dr - gb.begin_balance_cr + gb.period_net_dr - gb.period_net_cr)
        ELSE
          0
        END ) AS closing_balance_functional
      ,
      -- Translated (USD) balances
      SUM(
        CASE
        WHEN
          gb.translated_flag = 'Y'
        THEN
          (gb.begin_balance_dr - gb.begin_balance_cr)
        WHEN
          gb.translated_flag IS NULL
        THEN
          (gb.begin_balance_dr - gb.begin_balance_cr)
        ELSE
          0
        END ) AS begin_balance_usd
      , SUM(
        CASE
        WHEN
          gb.translated_flag = 'Y'
        THEN
          (gb.begin_balance_dr - gb.begin_balance_cr + gb.period_net_dr - gb.period_net_cr)
        WHEN
          gb.translated_flag IS NULL
        THEN
          (gb.begin_balance_dr - gb.begin_balance_cr + gb.period_net_dr - gb.period_net_cr)
        ELSE
          0
        END ) AS closing_balance_usd
    FROM
      gl_balances            gb
      , gl_ledgers           gl
      , gl_code_combinations gcc
      , gl_periods           gp
      , Daily_rates          dr
      --gl_daily_rates       gdr
    WHERE
      1                        = 1
    AND gb.code_combination_id = gcc.code_combination_id
    AND gb.period_name (+)     = gp.period_name
    AND gb.ledger_id           = gl.ledger_id
    AND gb.actual_flag         = 'A'
    and dr.from_currency(  +)  = gb.currency_code
    AND dr.conversion_type(+)  = (
        CASE
        WHEN
          substr(gcc.segment4, 1, 1) IN ( '1'
                                          , '2'
                                          , '3'
                                          , '4' )
        THEN
          '300000004050478' --period_end_rate
        ELSE
          '300000004044556' --period_avg_rate
        END )
    AND gp.end_date = dr.conversion_date(+)
      /*AND gdr.from_currency (+) = gb.currency_code
      AND gdr.to_currency (+) = 'USD'
      AND gdr.conversion_type (+) = (
      CASE
      WHEN substr(gcc.segment4, 1, 1) IN ( '1', '2', '3', '4' ) THEN
      '300000004050478'  --period_end_rate
      ELSE
      '300000004044556' --period_avg_rate
      END
      )
      AND gp.end_date = gdr.conversion_date (+)*/
    AND (
        (
          coalesce(NULL, :p_name) IN nvl('VRRM All Ledgers', NULL) )
        OR (
          gl.name IN ( :p_name ) ) )
    AND (
        (
          coalesce(NULL, :p_period_name) IS NULL )
        OR (
          gp.period_name IN ( :p_period_name ) ) )
    AND (
        (
          coalesce(NULL, :p_segment4) IS NULL )
        OR (
          gcc.segment4 IN ( :p_segment4 ) ) )
    AND gl.name IN ( 'US USGAAP USD'
                     , 'CA USGAAP USD' )
    GROUP BY
      gl.name
      , gcc.segment4
      , gcc.segment1
      , gb.ledger_id
      , gcc.code_combination_id
      , TRIM(gcc.concatenated_segments)
      , gp.period_name
      , gp.end_date
      , nvl(dr.exchange_rate,1.346018)
      , gb.currency_code