-- ============================================================
-- REPORT  : Query (fragments-and-notes)
-- MODULE  : 07_custom-and-unclassified / fragments-and-notes
-- TABLES  : 
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 393.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : query
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
  rownum id
  -- , to_char(d, 'dd-Mon-YYYY', 'nls_date_language = American') wk_strt_date
  -- , to_char(, 'dd-Mon-YYYY', 'nls_date_language = American') wk_End_date
  -- , to_char((mcw.WEEK_START_DATE+6), 'dd-Mon-YYYY', 'nls_date_language = American') wk_End_date
, d                       wk_strt_date
, (mcw.WEEK_START_DATE+6) wk_End_date
FROM
  (
    SELECT
      TRUNC(sysdate) + rownum -365 AS d
    FROM
      dual
      CONNECT BY level <= 365
  )
, ZMM_SR_WEEK_START_DATES mcw
WHERE
  1=1
  -- TO_CHAR(d,'DY') NOT IN ('6'
  -- ,'7')
  AND TRUNC(d) = TRUNC(mcw.WEEK_START_DATE)
  AND TRUNC(d) < TRUNC(SYSDATE)