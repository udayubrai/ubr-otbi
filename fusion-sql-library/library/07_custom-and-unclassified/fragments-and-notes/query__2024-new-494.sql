-- ============================================================
-- REPORT  : Query (fragments-and-notes)
-- MODULE  : 07_custom-and-unclassified / fragments-and-notes
-- TABLES  : ESS_REQUEST_HISTORY
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 494.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : query
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
-- HOW TO SETUP VOID BY OVERFLOW FOR CHECK PRINTING (DOC ID 2098039.1)
SELECT
  PROCESSEND, DEFINITION
FROM
  (
    SELECT
      PROCESSEND
      ,ROW_NUMBER() OVER
                         (
                           PARTITION BY DEFINITION
                           ORDER BY PROCESSEND DESC
                         )
      AS ROW_NUM
      ,DEFINITION
    FROM
      ESS_REQUEST_HISTORY
    WHERE
      1                   =1
    AND UPPER(DEFINITION) LIKE '%CUSTOM/CUSTOM/XXSN_INTEGRATION_REPORTS/XXSNORACLETOMBICOAREPORT%'
    AND EXECUTABLE_STATUS = 'SUCCEEDED' )
WHERE
  ROW_NUM=1
  
  
  JobDefinition://oracle/apps/ess/custom/shared/Custom/XXSN_INTEGRATION_REPORTS/XXSNOracletoMBICOAReport
  JobDefinition://oracle/apps/ess/custom/Custom/XXSN_INTEGRATION_REPORTS/XXSNOracletoMBICOAReport