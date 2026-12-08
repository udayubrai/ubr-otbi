-- ============================================================
-- REPORT  : Assets (fragments-and-notes)
-- MODULE  : 07_custom-and-unclassified / fragments-and-notes
-- TABLES  : 
-- PARAMS  : :P_DATE
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 646.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : assets
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
( ( TRUNC(:P_date) ) BETWEEN TRUNC(GL_PERIODS.START_DATE)
AND
TRUNC(GL_PERIODS.END_DATE) ) 












( ( TRUNC(:P_date) ) BETWEEN TRUNC(fa_deprn_periods.CALENDAR_PERIOD_OPEN_DATE)
AND
TRUNC(fa_deprn_periods.CALENDAR_PERIOD_CLOSE_DATE) )