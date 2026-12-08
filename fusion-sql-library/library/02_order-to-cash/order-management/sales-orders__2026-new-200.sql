-- ============================================================
-- REPORT  : Sales Orders (order-management)
-- MODULE  : 02_order-to-cash / order-management
-- TABLES  : DOO_HEADERS_ALL
-- PARAMS  : :P_BUSINESS_UNIT
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/new 200.sql (last saved 2026-11-13)
-- FAMILY  : none (single query)
-- TAGS    : sales-orders
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
  ORDER_NUMBER
FROM DOO_HEADERS_ALL
WHERE SUBMITTED_FLAG='Y' AND UPPER(ORDER_TYPE_CODE) LIKE '%RETURN%'
AND ORG_ID in (:P_BUSINESS_UNIT)
ORDER BY 1

SELECT
  distinct ORDER_TYPE_CODE
FROM DOO_HEADERS_ALL
WHERE SUBMITTED_FLAG='Y' AND 
UPPER(ORDER_TYPE_CODE) LIKE '%RETURN%'
ORDER BY 1