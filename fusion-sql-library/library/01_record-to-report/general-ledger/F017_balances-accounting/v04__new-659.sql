-- ============================================================
-- REPORT  : Balances Accounting (general-ledger)
-- MODULE  : 01_record-to-report / general-ledger
-- TABLES  : GL_BALANCES, GL_CODE_COMBINATIONS, GL_LEDGERS
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 659.sql (last saved 2025-07-28)
-- FAMILY  : F017 (variant)
-- TAGS    : balances, accounting
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
  cc.segment1 company
, cc.segment2
, cc.segment3
, cc.segment4
, cc.segment5 intercompany
, cc.segment6
, cc.segment7
, gb.period_name
, gl.name
, SUM ( gb.begin_balance_dr_beq - gb.begin_balance_cr_beq)                                                  Beg_bal
, SUM ( gb.period_net_dr_beq    - gb.period_net_cr_beq)                                                     Act_bal
, SUM ( ( gb.begin_balance_dr_beq - gb.begin_balance_cr_beq + gb.period_net_dr_beq - gb.period_net_cr_beq)) ytd_balance
FROM
  gl_balances          gb
, gl_code_combinations cc
, gl_ledgers           gl
WHERE
  cc.code_combination_id = gb.code_combination_id
  AND gl.ledger_id       = gb.ledger_id
  AND cc.segment1        ='1020'
  AND cc.segment4        ='530003'
  AND cc.segment5        ='0000'
  AND gb.period_name     ='PD07-2022'
GROUP BY
  cc.segment1
, cc.segment2
, cc.segment3
, cc.segment4
, cc.segment5
, cc.segment6
, cc.segment7
, gb.period_name
, gl.nameF