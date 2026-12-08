-- ============================================================
-- REPORT  : Shipments Employees (order-management)
-- MODULE  : 02_order-to-cash / order-management
-- TABLES  : WSH_DELIVERY_ASSIGNMENTS, WSH_DELIVERY_DETAILS, WSH_NEW_DELIVERIES
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : Nov 24/new 31.sql (last saved 2025-07-28)
-- FAMILY  : F064 (variant)
-- TAGS    : shipments, employees
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
select
  DelDet.SHIPPED_QUANTITY
  , DelDet.REQUESTED_QUANTITY
  , DelDet.DELIVERED_QUANTITY
  , DelDet.CONVERTED_QUANTITY2
  , DelDet.CONVERTED_REQUESTED_QUANTITY
  , DelDet.ORIGINAL_ITEM_CONVERTED_QTY
  , DelDet.CONVERTED_QUANTITY
FROM
  wsh_delivery_details DelDet
  , wsh_delivery_assignments DelAssgn
  , wsh_new_deliveries
del WHERE 1                   =1
AND DelDet.delivery_detail_id = delassgn.delivery_detail_id
AND DelAssgn.delivery_id      = Del.delivery_id
AND Del.delivery_id           ='169001'