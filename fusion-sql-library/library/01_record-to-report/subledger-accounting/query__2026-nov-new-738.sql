-- ============================================================
-- REPORT  : Query (subledger-accounting)
-- MODULE  : 01_record-to-report / subledger-accounting
-- TABLES  : GL_PERIODS, XLA_AE_LINES
-- PARAMS  : :P_FROM_PERIOD
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 738.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : query
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
       SUM( nvl(xal_IN.accounted_dr, 0) - nvl(xal_IN.accounted_cr, 0) ) IN_net_amount
	   
FROM   xla_ae_lines                                                     xal_IN
     , GL_PERIODS                                                       GP
where  1             =1
AND    gp.start_date <
       (
              SELECT
                     START_DATE
              FROM   GL_PERIODS GP_IN
              where  GP_IN.PERIOD_NAME = ( :p_from_period))
AND    xal_IN.PERIOD_NAME =GP.PERIOD_NAME
AND    xal_IN.code_combination_id=300000060338810