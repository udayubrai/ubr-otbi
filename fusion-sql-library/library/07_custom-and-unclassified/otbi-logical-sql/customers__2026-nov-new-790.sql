-- ============================================================
-- REPORT  : Customers (otbi-logical-sql)
-- MODULE  : 07_custom-and-unclassified / otbi-logical-sql
-- TABLES  : 
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 790.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : customers
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SET VARIABLE PREFERRED_CURRENCY='User Preferred Currency 1';SELECT
   0 s_0,
   "Receivables - Customer Real Time"."Organization"."Comments" s_1,
   "Receivables - Transactions Real Time"."- Freight Amounts"."Document Currency" s_2,
   "Receivables - Transactions Real Time"."Fiscal Calendar"."Fiscal Date" s_3
FROM "Receivables - Transactions Real Time"
ORDER BY 4 ASC NULLS LAST, 3 ASC NULLS LAST, 2 ASC NULLS LAST
FETCH FIRST 75001 ROWS ONLY
