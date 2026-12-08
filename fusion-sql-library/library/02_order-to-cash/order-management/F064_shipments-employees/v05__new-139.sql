-- ============================================================
-- REPORT  : Shipments Employees (order-management)
-- MODULE  : 02_order-to-cash / order-management
-- TABLES  : WSH_DELIVERY_ASSIGNMENTS, WSH_DELIVERY_DETAILS, WSH_NEW_DELIVERIES
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 139.sql (last saved 2025-07-28)
-- FAMILY  : F064 (variant)
-- TAGS    : shipments, employees
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
       wdd.*
FROM
       WSH_NEW_DELIVERIES       WND
     , WSH_DELIVERY_ASSIGNMENTS WDA
     , WSH_DELIVERY_DETAILS     WDD
WHERE
       1                           =1
       AND WND.DELIVERY_ID         = WDA.DELIVERY_ID
       AND WDA.DELIVERY_DETAIL_ID  = WDD.DELIVERY_DETAIL_ID
       AND WDD.SOURCE_LINE_TYPE    = 'TRANSFER_ORDER' 
	   -- AND WDD.ATTRIBUTE_CATEGORY = 'SHIPMENT_LINE_INFORMATION'
       and WDD.SOURCE_HEADER_NUMBER= '111064'