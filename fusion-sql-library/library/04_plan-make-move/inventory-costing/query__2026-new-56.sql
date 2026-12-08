-- ============================================================
-- REPORT  : Query (inventory-costing)
-- MODULE  : 04_plan-make-move / inventory-costing
-- TABLES  : INV_ORG_PARAMETERS
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/new 56.sql (last saved 2026-11-13)
-- FAMILY  : none (single query)
-- TAGS    : query
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
-- select FROM_TZ (sysdate, DBTIMEZONE) AT TIME ZONE 'Asia/Jakarta' AS ORG_LOCAL_DATE , sysdate from dual
SELECT distinct
  FROM_TZ(CAST(LAST_UPDATE_DATE AS TIMESTAMP)) AT TIME ZONE IOP.timezone_code AS ORG_LOCAL_DATE
  , LAST_UPDATE_DATE
  , SYSDATE
  , IOP.ORGANIZATION_CODE
  , IOP.timezone_code
FROM inv_org_parameters IOP
order by iop.ORGANIZATION_CODE
-------------------
SELECT DISTINCT
  IOP.ORGANIZATION_CODE
  , IOP.TIMEZONE_CODE
  ,
  -- Treat LAST_UPDATE_DATE as UTC then convert to org time zone:
  FROM_TZ( CAST(IOP.LAST_UPDATE_DATE AS TIMESTAMP), IOP.TIMEZONE_CODE ) AT TIME ZONE IOP.TIMEZONE_CODE AS ORG_LOCAL_DATE
  ,
  -- For comparison:
  IOP.LAST_UPDATE_DATE              AS UTC_LAST_UPDATE
  , SYSTIMESTAMP AT TIME ZONE 'UTC' AS UTC_NOW
  ,
  -- Also show what DBTIMEZONE and SESSIONTIMEZONE are:
  DBTIMEZONE            AS DB_TZ
  , SESSIONTIMEZONE     AS SESSION_TZ
FROM INV_ORG_PARAMETERS IOP
ORDER BY IOP.ORGANIZATION_CODE