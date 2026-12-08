-- ============================================================
-- REPORT  : Shipments Employees (order-management)
-- MODULE  : 02_order-to-cash / order-management
-- TABLES  : INV_ORG_PARAMETERS, WSH_DELIVERY_ASSIGNMENTS, WSH_DELIVERY_DETAILS, WSH_NEW_DELIVERIES
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 979.sql (last saved 2025-07-28)
-- FAMILY  : F138 (variant)
-- TAGS    : shipments, employees
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
select DISTINCT
  wdd.*
FROM
  WSH_NEW_DELIVERIES WND
  , WSH_DELIVERY_DETAILS WDD
  , WSH_DELIVERY_ASSIGNMENTS WDA
  , INV_ORG_PARAMETERS IOP
WHERE
  1                        =1
AND WND.DELIVERY_ID        = WDA.DELIVERY_ID
AND WDD.DELIVERY_DETAIL_ID = WDA.DELIVERY_DETAIL_ID
AND WND.ORGANIZATION_ID    = IOP.ORGANIZATION_ID
-- and IOP.ORGANIZATION_CODE  = (:P_SHIP_FROM_ORG)
AND WDD.RELEASED_STATUS IN ('Y'
                           ,'I'
                           ,'S')
						   and WND.DELIVERY_ID= 20001
order by
  1