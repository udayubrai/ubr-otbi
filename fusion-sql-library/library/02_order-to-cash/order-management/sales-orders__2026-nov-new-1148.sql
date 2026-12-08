-- ============================================================
-- REPORT  : Sales Orders (order-management)
-- MODULE  : 02_order-to-cash / order-management
-- TABLES  : DOO_FULFILL_LINES_ALL, DOO_HEADERS_ALL
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 1148.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : sales-orders
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
       dfla.*
     , dha.order_number
	 , DHA.SOURCE_DOCUMENT_TYPE_CODE
FROM   DOO_FULFILL_LINES_ALL dfla
     , Doo_headers_all       dha
WHERE  INVENTORY_ITEM_ID=100000030257526
and    dfla.HEADER_ID   = DHA.HEADER_ID
and    submitted_flag   ='Y'
AND dfla.ACTUAL_SHIP_DATE IS NOT NULL
AND  NVL(DHA.SOURCE_DOCUMENT_TYPE_CODE, 'SO') = 'SO'