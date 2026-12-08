-- ============================================================
-- REPORT  : Purchase Orders (purchasing)
-- MODULE  : 03_procure-to-pay / purchasing
-- TABLES  : PO_HEADERS_ALL
-- PARAMS  : :P_BU_ID
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 879.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : purchase-orders
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT *
FROM
  PO_HEADERS_ALL 
  WHERE 
  (BILLTO_BU_ID IN (:P_BU_ID) 
  OR coalesce(:P_BU_ID, NULL) IS NULL
			)
  