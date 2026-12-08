-- ============================================================
-- REPORT  : Balances Accounting (general-ledger)
-- MODULE  : 01_record-to-report / general-ledger
-- TABLES  : FND_LOOKUP_VALUES, GL_BALANCES, GL_CODE_COMBINATIONS, GL_LEDGER_NORM_SEG_VALS, GL_LEDGERS, GL_PERIODS, XLE_ENTITY_PROFILES
-- PARAMS  : :P_BU_ID
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 922.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : balances, accounting
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
       SUM((gl.BEGIN_BALANCE_DR - BEGIN_BALANCE_CR) + (PERIOD_NET_DR_BEQ -PERIOD_NET_CR_BEQ)) GL_BAL
FROM
       gl_balances          gl
     , gl_code_combinations gcc
     , gl_periods           gp
WHERE
       gcc.code_combination_id = gl.code_combination_id
       AND gcc.segment3 IN
       (
              SELECT
                     lookup_code
              FROM
                     fnd_lookup_values
              WHERE
                     enabled_flag                       = 'Y'
                     AND NVL(end_date_active,SYSDATE+1) > SYSDATE
                     AND lookup_type                    = 'VLS_CASH_FORECAST_ACCOUNTS'
                     AND tag IN ( :p_bu_id)
       )
       AND gl.period_name =gp.period_name
       AND SYSDATE BETWEEN gp.start_date AND gp.end_date
       AND gl.ledger_id IN
       (
              SELECT DISTINCT
                     gll.ledger_id
              FROM
                     xle_entity_profiles     xep
                   , gl_ledger_norm_seg_vals glnsv
                   , gl_ledgers              gll
              WHERE
                     1                         =1
                     AND glnsv.legal_entity_id = xep.legal_entity_id
                     AND gll.ledger_id         = glnsv.ledger_id
                     AND xep.name IN( :p_bu_id)
                     AND gll.ledger_Category_code = 'PRIMARY'
       )