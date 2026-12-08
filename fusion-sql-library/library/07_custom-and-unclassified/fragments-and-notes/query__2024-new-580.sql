-- ============================================================
-- REPORT  : Query (fragments-and-notes)
-- MODULE  : 07_custom-and-unclassified / fragments-and-notes
-- TABLES  : 
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 580.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : query
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
  ROWNUM AS LOV_ID
  , INITCAP(VAL) VAL
FROM
  (
    SELECT
      INITCAP('Summary') VAL
    FROM
      DUAL
    
    UNION ALL
    
    SELECT
      INITCAP('Detail') VAL
    FROM
      DUAL)