-- ============================================================
-- REPORT  : Shipments Receiving (order-management)
-- MODULE  : 02_order-to-cash / order-management
-- TABLES  : EGP_SYSTEM_ITEMS_B, FUN_ALL_BUSINESS_UNITS_V, INV_ORG_PARAMETERS, INV_TRANSFER_ORDER_HEADERS, INV_TRANSFER_ORDER_LINES, INV_TXN_REQUEST_LINES, RCV_SHIPMENT_HEADERS, RCV_SHIPMENT_LINES, WSH_DELIVERY_ASSIGNMENTS, WSH_DELIVERY_DETAILS, WSH_NEW_DELIVERIES
-- PARAMS  : :P_FROM_DATE, :P_TO_DATE
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 835.sql (last saved 2025-07-28)
-- FAMILY  : F136 (variant)
-- TAGS    : shipments, receiving
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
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
    , WDD.COUNTRY_OF_ORIGIN_CODE
    , WDD.SHIPPED_QUANTITY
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
SELECT
  IOP.organization_code                                as Organization
, null                                                 as Location
, BUS.BU_NAME                                          as SelectedBusinessUnit
, SH.DELIVERY_NAME                                     as AsnId
, itol.line_number                                     as AsnLine
, 'P'                                                  as AsnOriginTypeId
, null                                                 as BusinessUnitId
, 'false'                                              as Canceled
, null                                                 as CarrierId
, ITOL.DESTINATION_ORGANIZATION_ID                     as DestinationFacilityId
, null                                                 as DestinationFacilityAliasId
, null                                                 as EstimatedDeliveryDate
, null                                                 as OriginFacilityId
, null                                                 as OriginFacilityAliasId
, null                                                 as RrnId
, To_Char(SH.ACTUAL_SHIP_DATE,'yyyy-mm-dd hh24:mi:ss') as ShippedDate
, null                                                 as TrailerId
, ITOL.attribute_char4||'-'||ITOL.attribute_char5                                as VendorId
, null                                                 as BusinessUnitId_Requested
, null                                                 as ProvidedServiceId
, null                                                 as Sequence
, ITOL.QTY_UOM_CODE                                    as ServiceUomId --AsnRequestedService (Asn:AsnRequestedService) - min 0 , max N
, SH.DELIVERY_NAME                                     as Actions
, SH.DELIVERY_NAME                                     as AsnId_ASN_LINE
, itol.line_number                                     as AsnLineId
, null                                                 as AsnLineAttribute
, ITOL.attribute_char6                                 as BatchNumber
, null                                                 as BusinessUnitId_ASN_LINE
, 'false'                                              as Canceled_ASN_LINE
, SH.COUNTRY_OF_ORIGIN_CODE                            as CountryOfOrigin
, null                                                 as ExpiryDate
, null                                                 as InventoryAttribute1
, null                                                 as InventoryAttribute2
, null                                                 as InventoryAttribute3
, null                                                 as InventoryAttribute4
, null                                                 as InventoryAttribute5
, null                                                 as InventoryTypeId
, (
    SELECT
      Item.ITEM_NUMBER
    FROM
      EGP_SYSTEM_ITEMS_B Item
    , inv_org_parameters inv_org
    WHERE
      1 =1
      -- and inv_org.organization_code = 'GIM'
      and ITOL.INVENTORY_ITEM_ID  = Item.INVENTORY_ITEM_ID
      and inv_org.organization_id = Item.organization_id
      and rownum                  =1
  )
                       as ItemId
, null                 as ManufacturingDate
, null                 as ManufacturingFacilityId
, null                 as ProductStatusId
, ITOL.attribute_char1 as PurchaseOrderId
, ITOL.attribute_char2 as PurchaseOrderLineId
, ITOL.QTY_UOM_CODE    as QuantityUomId
, null                 as RetailPrice
, null                 as Sequence_ASN_LINE
, SH.SHIPPED_QUANTITY  as ShippedQuantity
, null                 as StandardLpnQuantity
, null                 as StandardPackQuantity
, ITOL.attribute_char4||'-'||ITOL.attribute_char5 as VendorId_ASN_LINE
, null                 as asnLineAttributeList
, null                 as AsnId_ASN_LINE_Attribute
, null                 as AttributeId_Attribute
, null                 as AttributeName_Attribute
, null                 as AttributeValue_Attribute
, null                 as BusinessUnitId_ASN_LINE_Attribute
, null                 as AttributeUom_ASN_LINE_Attribute
, null                 as UnitAttributeId_ASN_LINE_Attribute
, null                 as BusinessUnitId_ASN_LINE_Service--AsnLineRequestedService (AsnLine:AsnLineRequestedService) min 0 , max N
, null                 as ProvidedServiceId_ASN_LINE_Service
, null                 as Sequence_ASN_LINE_Service
, ITOL.QTY_UOM_CODE    as ServiceUomId_ASN_LINE_Service --AsnLineRequestedService (AsnLine:AsnLineRequestedService) min 0 , max N
  --------------------
  -- , RSL.ROUTING_HEADER_ID
FROM
  INV_TRANSFER_ORDER_HEADERS ITOH
, INV_TRANSFER_ORDER_LINES   ITOL
, FUN_ALL_BUSINESS_UNITS_V   BUS
, inv_org_parameters         iop
, Shipment                   sh
, RCV_SHIPMENT_HEADERS       RSH
, RCV_SHIPMENT_LINES         RSL
where
  1                          =1
  and iop.organization_id    = itol.destination_organization_id
  AND ITOH.REQ_BU_ID         = BUS.BU_ID
  AND ITOH.HEADER_ID         =ITOL.HEADER_ID
  AND itol.line_number       = sh.source_line_number
  AND itoh.header_number     = sh.source_header_number
  AND itol.inventory_item_id = sh.inventory_item_id
  AND RSH.RECEIPT_NUM  IS NULL
  AND RSH.SHIPMENT_HEADER_ID = RSL.SHIPMENT_HEADER_ID
  AND ITOH.HEADER_ID         =RSL.TRANSFER_ORDER_HEADER_ID
  AND ITOL.LINE_ID           = RSL.TRANSFER_ORDER_LINE_ID
  AND RSH.shipment_num       = SH.DELIVERY_NAME
  --  and rownum <10
  AND UPPER(inv_transaction_inquiry_pub.get_to_header_status(itoh.Header_id)) = 'OPEN' --Transfer Header status as OPEN
  AND UPPER(inv_transaction_inquiry_pub.get_to_fulfillment_status(itol.Line_id)) IN ('SHIPPED'
                                                                                   ,'PARTIALLY SHIPPED'
                                                                                   ,'SHIPPED AND PARTIALLY RECEIVED') --Partial shiped to be added
  AND UPPER(itol.status_lookup) = 'OPEN'
  AND
  (
    (
      ITOH.last_update_date BETWEEN :P_FROM_DATE AND :P_TO_DATE
    )
    OR
    (
      sh.last_update_date BETWEEN :P_FROM_DATE AND :P_TO_DATE
    )
    OR
    (
      :P_FROM_DATE   IS NULL
      AND :P_TO_DATE IS NULL
    )
  )