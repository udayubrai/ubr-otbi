-- ============================================================
-- REPORT  : Shipments Employees (order-management)
-- MODULE  : 02_order-to-cash / order-management
-- TABLES  : INV_ORG_PARAMETERS, WSH_DELIVERY_ASSIGNMENTS, WSH_DELIVERY_DETAILS, WSH_NEW_DELIVERIES
-- PARAMS  : :P_SHIP_FROM_ORG, :P_SHIPMENT_NUM_FROM
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2025/new 230@2024-11-05_102752 (last saved 2025-07-28)
-- FAMILY  : F138 (master)
-- TAGS    : shipments, employees
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
select DISTINCT
  WND.DELIVERY_ID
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
and IOP.ORGANIZATION_CODE  = (:P_SHIP_FROM_ORG)
AND WND.DELIVERY_ID >= (:P_SHIPMENT_NUM_FROM)
AND WDD.RELEASED_STATUS IN ('Y'
                           ,'I'
                           ,'S'
,'C')
order by
  1