-- ============================================================
-- REPORT  : Query (planning)
-- MODULE  : 04_plan-make-move / planning
-- TABLES  : FND_LOOKUP_VALUES_VL, MSC_SR_LOOKUP_VALUES_TL
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/new 208.sql (last saved 2026-11-13)
-- FAMILY  : none (single query)
-- TAGS    : query
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
-- XX_Return_to_Location
select
  LOOKUP_CODE AS Locatioin
  , MEANING   AS Address
from FND_LOOKUP_VALUES_VL
WHERE 1         =1
AND LOOKUP_TYPE ='DOO_RETURN_REASON'
AND ENABLED_FLAG='Y'
AND SYSDATE BETWEEN NVL(START_DATE_ACTIVE, SYSDATE) AND NVL(END_DATE_ACTIVE, SYSDATE)
-- manage order lookups--
-- type- doo_return_reason
SELECT
 MEANING
from MSC_SR_LOOKUP_VALUES_TL
WHERE 1             =1
AND MSc.LOOKUP_TYPE = 'RETURN_REASON'
AND MSC.LOOKUP_CODE = DFLA.RETURN_REASON_CODE