-- ============================================================
-- REPORT  : Shipments Employees (order-management)
-- MODULE  : 02_order-to-cash / order-management
-- TABLES  : INV_MATERIAL_TXNS, WSH_DELIVERY_ASSIGNMENTS, WSH_DELIVERY_DETAILS, WSH_NEW_DELIVERIES
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 45.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : shipments, employees
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
 SELECT DISTINCT
        -- WDD.SOURCE_SHIPMENT_ID
      -- , WDD.SALES_ORDER_NUMBER
      -- , WDD.SALES_ORDER_LINE_NUMBER
      -- , MMT.PICK_SLIP_NUMBER
      -- , MMT.PICK_SLIP_LINE_NUMBER
      -- , WDD.SOURCE_LINE_TYPE
       WDD.RELEASED_STATUS
 FROM
        WSH_DELIVERY_DETAILS     WDD
      , WSH_DELIVERY_ASSIGNMENTS WDA
      , WSH_NEW_DELIVERIES       WND
      , INV_MATERIAL_TXNS        MMT
 WHERE
        1                          =1
        AND WDD.DELIVERY_DETAIL_ID = WDA.DELIVERY_DETAIL_ID
        AND WDA.DELIVERY_ID        = WND.DELIVERY_ID
        -- AND WDD.RELEASED_STATUS IN ('S')
        AND WDD.MOVE_ORDER_LINE_ID = MMT.MOVE_ORDER_LINE_ID
        AND WDD.SOURCE_LINE_TYPE  ='TRANSFER_ORDER'