-- ============================================================
-- REPORT  : Query (hcm)
-- MODULE  : 06_people / hcm
-- TABLES  : HR_LOOKUPS
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 904.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : query
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
       DES.DESCRIPTION_TYPE_CODE                                                        AS CATAGORY
     , DES.NAME                                                                         AS NAME
     , DES.DESCRIPTION_CODE                                                             AS CODE
     , HRL.MEANING                                                                      AS VISIBILITY
     , HRLS.MEANING                                                                     AS STATUS
     , TO_CHAR(DESCV.VERSION_START_DATE ,'DD-MON-YYYY', 'nls_date_language=''american') AS START_DATE
     , DESCV.SHORT_DESCRIPTION                                                          AS SUBJECT
     , DESCV.DESCRIPTION                                                                AS CONTENT
       -----
	   -- DES.*
FROM   IRC_DESCRIPTIONS_VL       DES
     , IRC_DESC_VERSION_LATEST_V DESCV
     , HR_LOOKUPS                HRL
     , HR_LOOKUPS                HRLS
WHERE  DES.DESCRIPTION_ID   = DESCV.DESCRIPTION_ID
AND    DES.STATUS_CODE      ='ORA_ACTIVE'
AND    HRL.LOOKUP_TYPE      = 'ORA_IRC_DESC_VISIBILITY'
AND    HRL.LOOKUP_CODE      = DES.VISIBILITY_CODE
AND    HRLS.LOOKUP_TYPE     = 'ORA_IRC_DESC_VERSION_STATUS'
AND    HRLS.LOOKUP_CODE     = DES.STATUS_CODE
-- and    DES.DESCRIPTION_CODE Like 'ARE_EMP%'
       and    DES.DESCRIPTION_CODE = 'ARE_EMP_DSCP_BHG_RE'