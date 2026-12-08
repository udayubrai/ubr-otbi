-- ============================================================
-- REPORT  : Balances Accounting (general-ledger)
-- MODULE  : 01_record-to-report / general-ledger
-- TABLES  : FND_VS_VALUE_SETS, FND_VS_VALUES_B, FND_VS_VALUES_TL, GL_BALANCES, GL_CODE_COMBINATIONS, GL_LEDGERS, GL_LOOKUPS
-- PARAMS  : :P_LEDGER, :P_NATURAL_ACCT, :P_PERIOD
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 1241.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : balances, accounting
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
/*
******************************************************************************************
ReportName/DataModelName:Chart of Accounts Report/Chart of Accounts DM
DataSetName: GL_Balances DS
Purpose: This report lists accounted balances of natural accounts from oracle general ledger.
******************************************************************************************
Change History:
******************************************************************************************
** Ver   Date            Author                Description
** --    --------        -------               -------------------------------------------
** 1     22/10/26        Murali                Initial Version 1.0
-- ***************************************************************************************
*/
WITH flex_values AS
(
    SELECT
        vt.description,
        vb.value,
        vb.summary_flag,
        vb.flex_value_attribute3
    FROM
        fnd_vs_value_sets vs,
        fnd_vs_values_b vb,
        fnd_vs_values_tl vt
    WHERE
            vs.value_set_id = vb.value_set_id
        AND vb.value_id = vt.value_id
        AND vt.language = USERENV('LANG')
        AND vs.value_set_code = 'GL_COA_ACCOUNT'
)
SELECT
    DECODE (flv.summary_flag,'Y','Yes','N','No',flv.summary_flag) AS summary_flag,
    gcc.segment4 AS seg4_number,
    gl_flexfields_pkg.get_description_sql(
        gcc.chart_of_accounts_id,
        4,
        gcc.segment4
    ) AS account,
    glkp.meaning AS acct_type,
    flv.description AS description,
    gb.currency_code AS currency,

    ( NVL(gb.period_net_dr, 0)
      - NVL(gb.period_net_cr, 0) )
    + ( NVL(gb.begin_balance_dr, 0)
      - NVL(gb.begin_balance_cr, 0) )
        AS foreign_currency_balance,

    ( NVL(gb.period_net_dr_beq, 0)
      - NVL(gb.period_net_cr_beq, 0) )
    + ( NVL(gb.begin_balance_dr_beq, 0)
      - NVL(gb.begin_balance_cr_beq, 0) )
        AS balance

FROM
    gl_balances gb,
    gl_code_combinations gcc,
    gl_ledgers gl,
    flex_values flv,
    gl_lookups glkp
WHERE
        gb.code_combination_id = gcc.code_combination_id
    AND gb.ledger_id = gl.ledger_id
    AND flv.value = gcc.segment4
    AND glkp.lookup_type = 'ACCOUNT TYPE'
    AND glkp.lookup_code = flv.flex_value_attribute3
    AND ( :P_LEDGER IS NULL OR gl.name = :P_LEDGER )
    AND ( :P_NATURAL_ACCT IS NULL OR gcc.segment4 = :P_NATURAL_ACCT )
    AND ( :P_PERIOD IS NULL OR gb.period_name = :P_PERIOD )