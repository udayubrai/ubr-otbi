-- ============================================================
-- REPORT  : Query (fragments-and-notes)
-- MODULE  : 07_custom-and-unclassified / fragments-and-notes
-- TABLES  : 
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/new 48.sql (last saved 2026-11-13)
-- FAMILY  : none (single query)
-- TAGS    : query
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
CASE
  WHEN DAYOFMONTH(
         EVALUATE(
           'TO_DATE(' || {0} || '||''01'',''YYYYMMDD'')',
           "Accounting Period"
         )
       ) <= 15
  THEN
    EVALUATE(
      'TO_CHAR(TO_DATE(' || {0} || '||''01'',''YYYYMMDD''),''YYYY-MM'')',
      "Accounting Period"
    )
    || ' (1–15)'
  ELSE
    EVALUATE(
      'TO_CHAR(TO_DATE(' || {0} || '||''01'',''YYYYMMDD''),''YYYY-MM'')',
      "Accounting Period"
    )
    || ' (16–'
    || EVALUATE(
         'TO_CHAR(LAST_DAY(TO_DATE(' || {0} || '||''01'',''YYYYMMDD'')),''DD'')',
         "Accounting Period"
       )
    || ')'
END
