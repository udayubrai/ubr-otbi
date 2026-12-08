-- ============================================================
-- REPORT  : Adjustments (general-ledger)
-- MODULE  : 01_record-to-report / general-ledger
-- TABLES  : GL_PERIODS
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 1091.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : adjustments
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
         /*+ MATERIALIZE */
         gp.period_name
       , gp.period_set_name
FROM     gl_periods gp
WHERE    gp.period_name NOT    LIKE 'Adj%'
AND      PERIOD_SET_NAME       ='CORPORATE'
AND      ADJUSTMENT_PERIOD_FLAG='N'
AND      PERIOD_YEAR IN ('2026'
                       , '2027')
ORDER by PERIOD_YEAR
       , PERIOD_NUM