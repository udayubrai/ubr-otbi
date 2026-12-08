-- ============================================================
-- REPORT  : Query (fragments-and-notes)
-- MODULE  : 07_custom-and-unclassified / fragments-and-notes
-- TABLES  : 
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 437.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : query
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
Select
  *
from
  (
    select
      rownum ID
      , f_month
    FROM
      (
        SELECT
          TO_CHAR ( ADD_MONTHS (SYSDATE, -LEVEL) , 'Mon-yy', 'nls_date_language = American' ) AS f_month
        FROM
          dual
        CONNECT BY LEVEL <= 12 ORDER BY -LEVEL ) where 1=1 ) pivot (max(f_month)
  FOR id                                IN (1 AS MON1 , 2 AS MON2 , 3 AS MON3 , 4 AS MON4 , 5 AS MON5 , 6 AS MON6 , 7 AS MON7 , 8 AS MON8 , 9 AS MON9 , 10 AS MON10 , 11 AS MON11 , 12 AS MON12))