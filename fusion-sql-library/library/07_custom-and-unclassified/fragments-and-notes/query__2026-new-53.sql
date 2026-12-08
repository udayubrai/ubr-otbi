-- ============================================================
-- REPORT  : Query (fragments-and-notes)
-- MODULE  : 07_custom-and-unclassified / fragments-and-notes
-- TABLES  : 
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/new 53.sql (last saved 2026-11-13)
-- FAMILY  : none (single query)
-- TAGS    : query
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
CASE      WHEN DAYOFMONTH("Fiscal Calendar"."Fiscal Date") <= 15 THEN          "Fiscal Calendar"."Fiscal Period"||'-1st Half'    ELSE     "Fiscal Calendar"."Fiscal Period"||'-2nd Half' END


"Fiscal Calendar"."Fiscal Period"