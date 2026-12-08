-- ============================================================
-- REPORT  : Shipments Receiving (purchasing)
-- MODULE  : 03_procure-to-pay / purchasing
-- TABLES  : EGP_SYSTEM_ITEMS_B, HZ_PARTIES, INV_MATERIAL_TXNS, INV_ORG_PARAMETERS, INV_TRANSFER_ORDER_DISTRIBS, INV_TRANSFER_ORDER_HEADERS, INV_TRANSFER_ORDER_LINES, INV_TXN_REQUEST_LINES, INV_UNITS_OF_MEASURE, PO_HEADERS_ALL, PO_LINES_ALL, RCV_SHIPMENT_HEADERS, RCV_SHIPMENT_LINES, WSH_DELIVERY_ASSIGNMENTS, WSH_DELIVERY_DETAILS, WSH_NEW_DELIVERIES
-- PARAMS  : :P_FROM_DATE, :P_TO_DATE
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 811.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : shipments, receiving
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
--I47
WITH Shipment AS
  (
    SELECT
      WND.DELIVERY_NAME
    , WDD.SOURCE_LINE_NUMBER
    , wdd.SOURCE_LINE_ID
    , wdd.SOURCE_HEADER_ID
    , (
        SELECT
          ITRL.line_number
        FROM
          INV_TXN_REQUEST_LINES ITRL
        WHERE
          ITRL.line_id = wdd.move_order_line_id
      )
      SHIPMENT_LINE_NUMBER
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
    , wnd.volume          Volume
    , wnd.delivery_id
    FROM
      wsh_new_deliveries       wnd
    , wsh_delivery_assignments wda
    , wsh_delivery_details     wdd
    WHERE
      1                          =1
      AND wnd.delivery_id        = wda.delivery_id
      AND wda.delivery_detail_id = wdd.delivery_detail_id
      AND wdd.source_line_type   = 'TRANSFER_ORDER'
      AND wnd.STATUS_CODE        = 'CL' -- Shipment status As Closed
      -- and wnd.delivery_name ='2'
  )
, method_tab as
  (
    SELECT
      upper(party.party_name  ||
      '-'                     ||
        wnd.mode_of_transport ||
      '-'                     ||
        wnd.service_level) AS shipping_method
    , wnd.delivery_id
    , party.party_name
    , wnd.service_level
    , wnd.mode_of_transport
    FROM
      wsh_new_deliveries wnd
    , hz_parties         party
    WHERE
      1                  = 1
      AND wnd.carrier_id = party.party_id
  )
-- select * from method_tab
SELECT
  itoh.HEADER_NUMBER                                                      TRANSFER_ORDER_NUMBER
, UPPER(inv_transaction_inquiry_pub.get_to_header_status(itoh.Header_id)) TRANSFER_ORDER_STATUS
, itol.line_number                                                        TRANSFER_ORDER_LINE
, itol.status_lookup                                                      TRANSFER_ORDER_LINE_STATUS
, (
    SELECT
      item_number
    FROM
      egp_system_items_b esib
    WHERE
      esib.inventory_item_id   = itol.inventory_item_id
      AND esib.ORGANIZATION_ID = itol.destination_organization_id
    FETCH FIRST 1 rows only
  )
  ITEM_NAME
, (
    SELECT
      organization_code
    FROM
      inv_org_parameters iop
    WHERE
      iop.organization_id = itol.destination_organization_id
      -- AND ROWNUM          =1
  )
  INVENTORY_DESTINATION_ORGANIZATION_CODE
, (
    SELECT
      organization_code
    FROM
      inv_org_parameters iop
    WHERE
      iop.organization_id = itol.source_organization_id
      -- AND ROWNUM          =1
  )
                                                 SOURCE_INVENTORY_ORGANIZATION_CODE
, TO_CHAR(itol.need_by_date,'YYYY/MM/DD')        TRANSFER_ORDER_REQUESTED_DELIVERY_DATE
, TO_CHAR(itol.scheduled_ship_date,'YYYY/MM/DD') TRANSFER_ORDER_SCHEDULED_SHIP_DATE
, (
    SELECT
      iuom.unit_of_measure
    FROM
      inv_units_of_measure iuom
    WHERE
      iuom.uom_code = itol.qty_uom_code
      -- AND ROWNUM    =1
  )
                     UOM_NAME
, itol.qty_uom_code  UOM_CODE
, itol.requested_qty TRANSFER_ORDER_REQUESTED_QUANTITY
, itol.shipped_qty   TRANSFER_ORDER_SHIPPED_QUANTITY
, itol.received_qty  TRANSFER_ORDER_RECEIVED_QUANTITY
, itol.delivered_qty TRANSFER_ORDER_DELIVERED_QUANTITY
, SH.DELIVERY_NAME   SHIPMENT_NUMBER
  --, SH.SHIPMENT_LINE_NUMBER  SHIPMENT_LINE_NUMBER
, (
    SELECT
      rsl.line_num
    FROM
      rcv_shipment_lines rsl
    , inv_material_txns  imt
    WHERE
      1                             =1
      AND rsh.shipment_header_id    = rsl.shipment_header_id
      AND imt.transaction_id        = rsl.mmt_transaction_id
      AND imt.transaction_source_id = sh.source_header_id
      AND imt.trx_source_line_id    = sh.source_line_id
      AND imt.shipment_number       = sh.delivery_name
      AND ROWNUM                    =1
  )
                       SHIPMENT_LINE_NUMBER
, itol.attribute_char1 PO_NUMBER
, itol.attribute_char2 PO_LINE_NUMBER
, itol.attribute_char3 PO_SCHEDULE_NUMBER
, itol.attribute_char4 SUPPLIER_NAME
, itol.attribute_char5 SUPPLIER_SITE
  --, itol.attribute_char6  PDC
, REGEXP_REPLACE
  (itol.attribute_char6
  , '[^0-9A-Za-z]'
  , '')                PDC
, itoh.attribute_char1 CONTAINER_NUMBER
, itoh.attribute_char3 PORT_OF_ARRIVAL
, itoh.attribute_char4 FREIGHT_FORWARDER
, itoh.attribute_char2 PORT_OF_SHIPMENT
, SH.last_update_date
  ----------
, UPPER(inv_transaction_inquiry_pub.get_to_fulfillment_status(itol.Line_id)) fulfillment_status
  -- , sh.Vessel_name
, itoh.attribute_char8                      Voyage_information
, TO_CHAR(SH.ACTUAL_SHIP_DATE,'YYYY/MM/DD') ACTUAL_SHIP_DATE
, itoh.attribute_char7                      Container_Size
, itoh.attribute_char6                      Rate_shipment_type
  --, NULL MASTER_BILL_OF_LADING
, itoh.attribute_char5 Booking_number
  --, NULL REFERENCE_NUMBER
, method_tab.mode_of_transport Transportation_type
, method_tab.party_name        Transportation_name
, (
    SELECT
      pla.UNIT_PRICE
    FROM
      PO_HEADERS_ALL     PHA
    , PO_LINES_ALL       PLA
    , EGP_SYSTEM_ITEMS_B ESIB
    WHERE
      itol.attribute_char1       = PHA.SEGMENT1
      AND itol.attribute_char2   = PLA.LINE_NUM
      AND PHA.PO_HEADER_ID       = PLA.PO_HEADER_ID
      AND ESIB.INVENTORY_ITEM_ID = PLA.item_id
      --AND esib.organization_id = pla.ship_to_organization_id	
      AND ROWNUM=1
  )
  Cost
, sh.Volume
, sh.Volume_UOM
, null                                                                   Case_pack_qty
, TO_CHAR(NVL(rsh.expected_receipt_date,itol.need_by_date),'YYYY/MM/DD') expected_receipt_date
, RSH.comments                                                           capture_additional_dates
, RSH.special_handling_code                                              sto_status
FROM
  INV_TRANSFER_ORDER_HEADERS  itoh
, INV_TRANSFER_ORDER_LINES    itol
, INV_TRANSFER_ORDER_DISTRIBS itod
, Shipment                    sh
, method_tab
, RCV_SHIPMENT_HEADERS RSH
, inv_org_parameters   iopa
WHERE
  itoh.header_id             = itol.header_id
  AND itod.line_id(+)        = itol.line_id
  AND iopa.organization_id   = itol.source_organization_id
  AND iopa.attribute1        = 'VIRTUAL'
  AND itol.line_number       = sh.source_line_number(+)
  AND itoh.header_number     = sh.source_header_number(+)
  AND itol.inventory_item_id = sh.inventory_item_id(+)
  and sh.delivery_id         =method_tab.delivery_id(+)
  -- AND itoh.header_number                                                         = '12002'
  AND UPPER(inv_transaction_inquiry_pub.get_to_header_status(itoh.Header_id))    = 'OPEN'    --Transfer Header status as OPEN
  AND UPPER(inv_transaction_inquiry_pub.get_to_fulfillment_status(itol.Line_id)) = 'SHIPPED' -- fulfillment_status as Shipped
  AND UPPER(itol.status_lookup)                                                  = 'OPEN'    --Transfer Line status as OPEN
  AND RSH.SHIPMENT_NUM(+)                                                        = SH.DELIVERY_NAME
  AND
  (
    (
      TRUNC(SH.LAST_UPDATE_DATE) BETWEEN :P_FROM_DATE AND :P_TO_DATE
    )
    OR
    (
      RSH.LAST_UPDATE_DATE BETWEEN :P_FROM_DATE AND :P_TO_DATE
    )
  )
ORDER BY
  itoh.HEADER_NUMBER
, itol.attribute_char1
, itol.attribute_char2