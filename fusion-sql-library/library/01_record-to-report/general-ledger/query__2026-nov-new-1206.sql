-- ============================================================
-- REPORT  : Query (general-ledger)
-- MODULE  : 01_record-to-report / general-ledger
-- TABLES  : GL_FISCAL_DAY_V
-- PARAMS  : :P_FISCAL_YEAR
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 1206.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : query
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT distinct
                fiscal_period_name
              , fiscal_year_number
              , fiscal_period_number
FROM            (
                                SELECT DISTINCT
                                                TO_CHAR( TO_DATE(fiscal_period_name, 'Mon-RR', 'NLS_DATE_LANGUAGE=ENGLISH'), 'Mon', 'NLS_DATE_LANGUAGE=ENGLISH' ) AS fiscal_period_name
                                              , fiscal_year_number
                                              , fiscal_period_number
                                FROM            gl_fiscal_day_v
                                WHERE           TRUNC(report_date)            <= TRUNC(SYSDATE)
                                AND             UPPER(fiscal_period_name) NOT LIKE 'ADJ%'
                                AND             (
                                                  :p_fiscal_year IS NULL
                                                  OR fiscal_year_number IN (:p_fiscal_year)) )
ORDER BY        fiscal_year_number
              , fiscal_period_number
------------------------
SELECT DISTINCT
                fiscal_period_name
              , fiscal_period_start_date
FROM            gl_fiscal_day_v
WHERE           TRUNC(report_date)            <= TRUNC(SYSDATE)
AND             UPPER(fiscal_period_name) NOT LIKE 'ADJ%'
AND             (
                  :p_fiscal_year IS NULL
                  OR fiscal_year_number IN (:p_fiscal_year))
ORDER BY        fiscal_period_start_date DESC
FETCH FIRST 4 ROWS ONLY