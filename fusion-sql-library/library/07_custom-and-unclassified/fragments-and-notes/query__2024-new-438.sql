-- ============================================================
-- REPORT  : Query (fragments-and-notes)
-- MODULE  : 07_custom-and-unclassified / fragments-and-notes
-- TABLES  : 
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 438.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : query
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
  TO_CHAR  (f_mon, 'Mon-yy', 'nls_date_language = American' ) AS f_month FROM
  (
    SELECT
      Sysdate + rownum-365 AS f_mon
    FROM
      dual)
  -- CONNECT BY LEVEL <= 12 ORDER BY -LEVEL