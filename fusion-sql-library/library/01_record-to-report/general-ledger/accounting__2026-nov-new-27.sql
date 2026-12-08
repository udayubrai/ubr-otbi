-- ============================================================
-- REPORT  : Accounting (general-ledger)
-- MODULE  : 01_record-to-report / general-ledger
-- TABLES  : GL_CODE_COMBINATIONS, GL_LEDGERS, GL_PERIODS
-- PARAMS  : :P_ACCOUNTING_PERIOD, :P_LEDGER, :P_NATURAL_ACCOUNT, :XDO_USER_NAME
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 27.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : accounting
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
/*
******************************************************************************************
ReportName/DataModelName: Escrow Payments Results Report FAIS/Escrow Payments Results DM FAIS
DataSetName: Param
Purpose: To print parameter values in the report.
******************************************************************************************
Change History:
******************************************************************************************
** Ver   Date            Author                Description
** --    --------        -------               -------------------------------------------
** 1     6/11/26        Anil                Initial Version 1.0
******************************************************************************************
*/
SELECT
       :XDO_USER_NAME                            AS run_by
     , TO_CHAR(SYSDATE, 'MM-DD-YYYY HH24:MI:SS') AS run_date
     , NVL(
       (
              SELECT
                     LISTAGG(distinct gcc.segment4 , ',') WITHIN GROUP (ORDER BY gcc.segment4 )
              FROM   gl_code_combinations gcc
              WHERE  gcc.segment4 in (:P_NATURAL_ACCOUNT)),'All') AS P_AC_NUM
     , NVL(
       (
              SELECT
                     LISTAGG(period_name , ',') WITHIN GROUP (ORDER BY period_name )
              FROM   gl_Periods
              WHERE  period_name in (:P_ACCOUNTING_PERIOD)
              AND    PERIOD_SET_NAME ='CORPORATE' ), 'All' ) AS P_PERIOD
     , nvl(
       (
              SELECT
                     LISTAGG(distinct NAME , ',') WITHIN GROUP (ORDER BY NAME )
              FROM   gl_ledgers
              where  ledger_id in (:P_LEDGER)),'All') AS Ledger_P
FROM dual