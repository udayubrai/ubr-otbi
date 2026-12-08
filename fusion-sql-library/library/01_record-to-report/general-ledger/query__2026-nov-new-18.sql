-- ============================================================
-- REPORT  : Query (general-ledger)
-- MODULE  : 01_record-to-report / general-ledger
-- TABLES  : GL_PERIODS
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 18.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : query
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
/*
**************************************************************************
LOV Name:Year
Purpose: To retrieve active Business Units
************************************************************************
Change History:
************************************************************************
** Ver   Date           Author           Description
** --   --------       -------           -------------------------------
** 1    17/11/26        Uday           Initial Version 1.0
-- **************************************************************************
*/ 
SELECT distinct fiscal_year
   FROM gl_periods
 WHERE period_set_name = 'CORPORATE'
 ORDER BY fiscal_year DESC