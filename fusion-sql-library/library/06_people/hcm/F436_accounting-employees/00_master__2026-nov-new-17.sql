-- ============================================================
-- REPORT  : Accounting Employees (hcm)
-- MODULE  : 06_people / hcm
-- TABLES  : FUN_FIN_BUSINESS_UNITS_V, GL_CODE_COMBINATIONS, GL_PERIODS, HZ_PARTIES, PER_PERSON_NAMES_F, PER_USERS
-- PARAMS  : :P_ACCOUNT, :P_BU_NAME, :P_CUST_NAME, :P_CUST_NUMBER, :P_FIN_YEAR, :P_PERIOD, :XDO_USER_NAME
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 17.sql (last saved 2026-11-25)
-- FAMILY  : F436 (master)
-- TAGS    : accounting, employees
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
/*
******************************************************************************************
ReportName/DataModelName: Revenue Deferral Accrual Report/Revenue Deferral Accrual DM
DataSetName: Param
Purpose: To print parameter values in the report.
******************************************************************************************
Change History:
******************************************************************************************
** Ver   Date            Author                Description
** --    --------        -------               -------------------------------------------
** 1     20/11/26        Uday                Initial Version 1.0
******************************************************************************************
*/
SELECT
       --  :XDO_USER_NAME AS run_by,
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
                     LISTAGG(bu_name , ',') WITHIN GROUP (ORDER BY bu_name )
              FROM   FUN_FIN_BUSINESS_UNITS_V
              WHERE  bu_id in (:p_bu_name)),'All') AS par_bu_name
     , NVL(
       (
              SELECT
                     LISTAGG(period_name , ',') WITHIN GROUP (ORDER BY period_name )
              FROM   gl_Periods
              WHERE  period_name in (:p_period)
              AND    PERIOD_SET_NAME ='CORPORATE' ), 'All' ) AS par_period
     , NVL(
       (
              SELECT
                     LISTAGG(distinct fiscal_year , ',') WITHIN GROUP (ORDER BY fiscal_year )
              FROM   gl_Periods
              WHERE  fiscal_year in (:P_FIN_YEAR)
              AND    PERIOD_SET_NAME ='CORPORATE' ), 'All' ) AS par_fiscal_year
     , NVL(
       (
              SELECT
                     LISTAGG(PARTY_NAME , ',') WITHIN GROUP (ORDER BY PARTY_NAME )
              FROM   HZ_PARTIES
              WHERE  PARTY_NAME in (:p_cust_name)),'All') AS par_cust_name
     , NVL(
       (
              SELECT
                     LISTAGG(PARTY_NUMBER , ',') WITHIN GROUP (ORDER BY PARTY_NUMBER )
              FROM   HZ_PARTIES
              WHERE  PARTY_NUMBER in (:p_cust_number)),'All') AS par_cust_number
     , NVL(
       (
              SELECT
                     LISTAGG(segment4, ', ') WITHIN GROUP (ORDER BY segment4)
              FROM   (
                                     SELECT DISTINCT
                                                     gcc.segment4
                                                     ||' - '
                                                     ||gl_flexfields_pkg.get_description_sql( gcc.chart_of_accounts_id, 4, gcc.segment4 ) segment4
                                     FROM            gl_code_combinations                                                                 gcc
                                     WHERE           gcc.segment4 IN (:p_account) )), 'All' ) AS par_natural_account
     , (
              SELECT
                     UPPER(REGEXP_SUBSTR(INSTANCE_NAME, '[^-]+$'))
              FROM   (
                            SELECT
                                   SUBSTR( EXTERNAL_VIRTUAL_HOST, INSTR(EXTERNAL_VIRTUAL_HOST, '://') + 3, INSTR( SUBSTR( EXTERNAL_VIRTUAL_HOST, INSTR(EXTERNAL_VIRTUAL_HOST, '://') + 3 ), '.' ) - 1 ) AS INSTANCE_NAME
                            FROM   FUSION.ASK_DEPLOYED_DOMAINS
                            WHERE  DEPLOYED_DOMAIN_NAME = 'FADomain' ) ) AS INSTANCE_NAME
FROM dual