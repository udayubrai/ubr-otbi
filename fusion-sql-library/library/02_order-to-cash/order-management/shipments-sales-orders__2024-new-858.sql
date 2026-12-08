-- ============================================================
-- REPORT  : Shipments Sales Orders (order-management)
-- MODULE  : 02_order-to-cash / order-management
-- TABLES  : DOO_FULFILL_LINES_ALL, DOO_HEADERS_ALL, DOO_LINES_ALL, DOO_ORDER_ADDRESSES, EGP_SYSTEM_ITEMS_V, HR_LOCATIONS, HZ_LOCATIONS, INV_ORG_PARAMETERS, WSH_DELIVERY_ASSIGNMENTS, WSH_DELIVERY_DETAILS, WSH_NEW_DELIVERIES
-- PARAMS  : :P_PICK_TICKET, :P_WAREHOUSE
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 858.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : shipments, sales-orders
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
With Bill_To_CUST AS
  (
    SELECT
      OrderAddressBillTo.ADDRESS_ID
      , OrderAddressBillTo.	
      , OrderAddressBillTo.HEADER_ID
    FROM
      DOO_ORDER_ADDRESSES OrderAddressBillTo
    WHERE
      (
        (
          OrderAddressBillTo.ADDRESS_USE_TYPE = 'BILL_TO' ) ) )
select
  wdd.Attribute1          AS PICK_TICKET
  ,wdd.Attribute5         AS BILL_OF_LADING
  ,NULL                   AS CUSTOMER_NUMBER
  ,dha.order_number       AS ORDER_NUMBER
  ,wdd.Attribute2         AS SHIP_DATE
  ,wdd.Attribute4         AS SHIP_VIA
  ,wdd.Attribute6         AS PPD_COL
  ,dha.CUSTOMER_PO_NUMBER AS CUSTOMER_ORDER_NUMBER
  ,NULL                   AS DEPARTMENT
  ,NULL                   AS STORE_name
  ,item.item_number       AS STYLE
  ,item.description       AS Description
  ,NULL                   AS Units_on_order
  ,NULL                   AS Quantity_per_carton
  ,NULL                   AS Total_cartons
  ,NULL                   AS total_weight_mctns
  ,NULL                   AS total_Pallets
  ,NULL                   AS Pallet_weight
  ,NULL                   AS total_weight
  ,NULL                   AS total_cubic_feet
  , iop.organization_code
  , (ship_from_loc.ADDRESS_LINE_1||CHR(9)||ship_from_loc.ADDRESS_LINE_2||CHR(9)||ship_from_loc.TOWN_OR_CITY||CHR(9)||ship_from_loc.POSTAL_CODE) AS SHIP_FROM_address
  , (ship_loc.ADDRESS1||CHR(9)||ship_loc.ADDRESS2||CHR(9)||ship_loc.CITY||CHR(9)||ship_loc.POSTAL_CODE)                                         AS SHIP_TO_Address
  ---Table--
FROM
  wsh_new_deliveries wnd
  ,wsh_delivery_details wdd
  ,wsh_delivery_assignments wda
  ,hr_locations ship_from_loc
  ,hz_locations ship_loc
  ,egp_system_items_v item
  ,inv_org_parameters iop
  ,doo_headers_all dha
  ,doo_lines_all dla
  ,doo_fulfill_lines_all dfla
WHERE
  1                           = 1
AND wnd.delivery_id           = wda.delivery_id
AND wdd.delivery_detail_id    = wda.delivery_detail_id
AND wdd.SHIP_FROM_LOCATION_ID = ship_from_loc.location_id
AND wdd.ship_to_location_id   = ship_loc.location_id
AND item.inventory_item_id    = wdd.Inventory_item_id
AND item.organization_id      = wdd.organization_id
AND iop.organization_id       = WND.organization_id
AND dfla.LINE_ID              = dla.LINE_ID
AND dla.HEADER_ID             = dha.HEADER_ID
AND wdd.source_shipment_id    = dfla.fulfill_line_id
and dha.status_code           <> 'DOO_REFERENCE'
AND wdd.Attribute1 is not null
AND (
    wdd.Attribute1 IN (:P_PICK_TICKET )
  OR COALESCE(:P_PICK_TICKET, NULL) IS NULL )
AND (
    iop.organization_code IN (:P_WAREHOUSE )
  OR COALESCE(:P_WAREHOUSE, NULL) IS NULL )