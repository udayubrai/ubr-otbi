-- ============================================================
-- REPORT  : Query (otbi-logical-sql)
-- MODULE  : 07_custom-and-unclassified / otbi-logical-sql
-- TABLES  : 
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 400.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : query
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
  "Procurement - Procure To Pay Real Time"."Time - Open Date"."Enterprise Period"
, "Procurement - Procure To Pay Real Time"."Time - Open Date"."Calendar Year"
, "Procurement - Procure To Pay Real Time"."Time - Open Date"."Enterprise Period Number"
FROM
  "Procurement - Procure To Pay Real Time"
WHERE
  "Procurement - Procure To Pay Real Time"."Time - Open Date"."Enterprise Period" IS NOT NULL
  and "Procurement - Procure To Pay Real Time"."Time - Open Date"."Calendar Year" = '2022'
ORDER BY
  2 ASC NULLS FIRST
, 3 ASC NULLS FIRST
, 1
SELECT
  "Procurement - Procure To Pay Real Time"."Procurement BU"."Procurement BU"
FROM
  "Procurement - Procure To Pay Real Time"
ORDER BY
  1