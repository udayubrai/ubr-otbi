-- ============================================================
-- REPORT  : Query (general-ledger)
-- MODULE  : 01_record-to-report / general-ledger
-- TABLES  : GL_PERIODS
-- PARAMS  : :P_DATE
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 262.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : query
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
                  *
                FROM
                  gl_periods
                WHERE
                  1=1
                  -- period_year = :p_year
                  -- AND period_num = :p_period
                  AND
                  (
                    (
                      TRUNC(:P_date)
                    )
                    BETWEEN TRUNC(GL_PERIODS.START_DATE) AND TRUNC(GL_PERIODS.END_DATE)
                  )
                  AND period_set_name = 'COHU GLOBAL CAL'
   
group by
  end_date
  having Count(end_date)>1