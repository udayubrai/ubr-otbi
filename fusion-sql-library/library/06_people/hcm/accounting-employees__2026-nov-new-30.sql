-- ============================================================
-- REPORT  : Accounting Employees (hcm)
-- MODULE  : 06_people / hcm
-- TABLES  : GL_CODE_COMBINATIONS, GL_LEDGERS, GL_PERIODS, PER_PERSON_NAMES_F, PER_USERS
-- PARAMS  : :P_ACCOUNTING_PERIOD, :P_LEDGER, :P_NATURAL_ACCOUNT, :XDO_USER_NAME
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 30.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : accounting, employees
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
       NVL(
       (
              SELECT
                     ppn.display_name
              FROM   per_users          pu
                   , per_person_names_f ppn
              WHERE  pu.person_id  = ppn.person_id
              AND    ppn.name_type = 'GLOBAL'
              AND    TRUNC(SYSDATE) BETWEEN ppn.effective_start_date AND ppn.effective_end_date
              AND    UPPER(pu.username) = UPPER(:XDO_USER_NAME) ),:XDO_USER_NAME) run_by
     , TO_CHAR(SYSDATE, 'MM-DD-YYYY HH24:MI:SS')                                  AS run_date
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
     , (
              SELECT
                     UPPER(REGEXP_SUBSTR(INSTANCE_NAME, '[^-]+$'))
              FROM   (
                            SELECT
                                   SUBSTR( EXTERNAL_VIRTUAL_HOST, INSTR(EXTERNAL_VIRTUAL_HOST, '://') + 3, INSTR( SUBSTR( EXTERNAL_VIRTUAL_HOST, INSTR(EXTERNAL_VIRTUAL_HOST, '://') + 3 ), '.' ) - 1 ) AS INSTANCE_NAME
                            FROM   FUSION.ASK_DEPLOYED_DOMAINS
                            WHERE  DEPLOYED_DOMAIN_NAME = 'FADomain' ) ) AS INSTANCE_NAME_P
FROM dual