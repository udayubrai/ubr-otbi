-- ============================================================
-- REPORT  : Adjustments (general-ledger)
-- MODULE  : 01_record-to-report / general-ledger
-- TABLES  : GL_PERIODS
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/new 128.sql (last saved 2026-11-13)
-- FAMILY  : none (single query)
-- TAGS    : adjustments
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
    *
FROM
    gl_periods
WHERE
        period_set_name = 'US Fiscal'
    AND adjustment_period_flag = 'N'
	AND Period_name='Sep-25'
    --AND period_year <= EXTRACT(YEAR FROM sysdate)  -- avoid future years
  --  AND start_date < trunc(sysdate)          -- avoid future periods
ORDER BY
    start_date DESC