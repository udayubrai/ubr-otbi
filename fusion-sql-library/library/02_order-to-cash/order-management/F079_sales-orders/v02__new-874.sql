-- ============================================================
-- REPORT  : Sales Orders (order-management)
-- MODULE  : 02_order-to-cash / order-management
-- TABLES  : DOO_FULFILL_LINES_ALL, DOO_HEADERS_ALL, DOO_LINES_ALL
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 874.sql (last saved 2025-07-28)
-- FAMILY  : F079 (variant)
-- TAGS    : sales-orders
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
/*  WITH ship_car_tab AS
      (
        SELECT
          party.party_name
        , wnd.service_level
        , wnd.mode_of_transport
        , wnd.delivery_id
        FROM
          wsh_new_deliveries wnd
        , hz_parties         party
        WHERE
          1                  = 1
          AND wnd.carrier_id = party.party_id
      ) */
SELECT DHA.ORDER_NUMBER AS Packing_List_Number
, DLA.LINE_NUMBER AS Packing_List_Line_Number
, DLA.SOURCE_LINE_ID AS OrderItemID
, DLA.ORDERED_QTY AS Qty
, DLA.SHIPPED_QTY AS Shipped_Qty
, DLA.STATUS_CODE AS Line_Status
, NULL AS Shipping_Method
, DLA.ACTUAL_SHIP_DATE AS Ship_Date
, NULL AS Cancellation_Date
, DFLA.STATUS_CODE
FROM DOO_HEADERS_ALL DHA 
, DOO_LINES_ALL DLA
, DOO_FULFILL_LINES_ALL DFLA
WHERE 
DHA.HEADER_ID=DLA.HEADER_ID
AND DHA.HEADER_ID=DFLA.HEADER_ID
AND DLA.LINE_ID=DFLA.LINE_ID
AND DHA.SUBMITTED_FLAG='Y'
AND STATUS_CODE<> 'OPEN'
ORDER BY ORDER_NUMBER
-- shipped AND awaiting billing
-- I90_CHILD
-- I84_CHILD
-- OBJECT_TYPE