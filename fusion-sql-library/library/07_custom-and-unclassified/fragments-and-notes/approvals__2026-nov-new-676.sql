-- ============================================================
-- REPORT  : Approvals (fragments-and-notes)
-- MODULE  : 07_custom-and-unclassified / fragments-and-notes
-- TABLES  : FND_LOOKUP_VALUES_TL
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 676.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : approvals
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
       FLVT.MEANING             
     , FLVT.LOOKUP_CODE         
     , FLVT.LANGUAGE            
     , FLVT.LOOKUP_TYPE         
     , FLVT.VIEW_APPLICATION_ID 
     , FLVT.SET_ID              
FROM   FND_LOOKUP_VALUES_TL     FLVT
WHERE  FLVT.LOOKUP_TYPE         = 'AP_WFAPPROVAL_STATUS'
AND    FLVT.VIEW_APPLICATION_ID = 200
AND    FLVT.SET_ID              = 0
AND    FLVT.LANGUAGE            = 'US'