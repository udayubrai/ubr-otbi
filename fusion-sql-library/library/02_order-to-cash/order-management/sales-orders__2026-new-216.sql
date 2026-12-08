-- ============================================================
-- REPORT  : Sales Orders (order-management)
-- MODULE  : 02_order-to-cash / order-management
-- TABLES  : DOO_FULFILL_LINES_ALL, DOO_HEADERS_ALL
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/new 216.sql (last saved 2026-11-13)
-- FAMILY  : none (single query)
-- TAGS    : sales-orders
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
   DHA.*
FROM DOO_HEADERS_ALL DHA,   DOO_FULFILL_LINES_ALL DFLA
WHERE SUBMITTED_FLAG='Y' 
AND DHA.HEADER_ID =DFLA.HEADER_ID 
--AND UPPER(DHA.ORDER_TYPE_CODE) LIKE '%RETURN%'
