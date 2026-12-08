-- ============================================================
-- REPORT  : Shipments Employees (order-management)
-- MODULE  : 02_order-to-cash / order-management
-- TABLES  : INV_TXN_REQUEST_LINES, WSH_DELIVERY_ASSIGNMENTS, WSH_DELIVERY_DETAILS, WSH_NEW_DELIVERIES
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 287.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : shipments, employees
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT WND.DELIVERY_NAME
, WDD.SOURCE_LINE_NUMBER
, (SELECT ITRL.line_number
  FROM INV_TXN_REQUEST_LINES ITRL
  WHERE ITRL.line_id = wdd.move_order_line_id ) SHIPMENT_LINE_NUMBER
, WND.STATUS_CODE
, WND.ACTUAL_SHIP_DATE
, WDD.INVENTORY_ITEM_ID
, WDD.SOURCE_HEADER_NUMBER
, wdd.LAST_UPDATE_DATE
  /*, wnd.attribute1 Reference_number
  , wnd.attribute2 Booking_number
  , wnd.attribute3 Master_bill_of_lading
  , wnd.attribute4 Rate_shipment_type
  , wnd.attribute5 Container_Size
   -- , wnd.attribute6      PDC
   -- , wnd.attribute7      Vessel_name
  , wnd.attribute6      Voyage_information*/
, wnd.volume_uom_code Volume_UOM
, wnd.volume Volume
, wnd.delivery_id
FROM wsh_new_deliveries wnd
, wsh_delivery_assignments wda
, wsh_delivery_details wdd
WHERE 1 =1 AND wnd.delivery_id = wda.delivery_id AND wda.delivery_detail_id = wdd.delivery_detail_id AND wdd.source_line_type = 'TRANSFER_ORDER' AND wnd.STATUS_CODE = 'CL' -- Shipment status As Closed
  -- and wnd.delivery_name ='2'