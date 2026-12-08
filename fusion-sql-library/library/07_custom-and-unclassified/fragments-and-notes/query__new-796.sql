-- ============================================================
-- REPORT  : Query (fragments-and-notes)
-- MODULE  : 07_custom-and-unclassified / fragments-and-notes
-- TABLES  : 
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 796.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : query
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
-- SELECT TO_CHAR(last_day,'dd-MM-YYYY') last_day
-- FROM ( 

SELECT to_char(TRUNC(SYSDATE,'YEAR'),'DD MONTH, YYYY','nls_date_language=english') AS first_day
  , to_char(ADD_MONTHS(TRUNC(SYSDATE,'YEAR'),12) - 1,'DD MONTH, YYYY','nls_date_language=english') AS last_day
  FROM dual
  
  -- )