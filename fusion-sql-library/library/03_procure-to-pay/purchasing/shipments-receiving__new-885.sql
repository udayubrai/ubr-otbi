-- ============================================================
-- REPORT  : Shipments Receiving (purchasing)
-- MODULE  : 03_procure-to-pay / purchasing
-- TABLES  : FUN_ALL_BUSINESS_UNITS_V, INV_ORG_PARAMETERS, INV_TRANSFER_ORDER_HEADERS, INV_TRANSFER_ORDER_LINES, RCV_SHIPMENT_HEADERS, RCV_SHIPMENT_LINES
-- PARAMS  : :P_FROM_DATE, :P_TO_DATE
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 885.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : shipments, receiving
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
  'P'                                                  as AsnOriginTypeId
, 'false'                                              as Canceled
, to_number(ITOL.DESTINATION_ORGANIZATION_ID)                     as DestinationFacilityId
, null                                                 as EstimatedDeliveryDate
, null                                                 as OriginFacilityId
, null                                                 as RrnId
-- , To_Char(SH.ACTUAL_SHIP_DATE,'yyyy-mm-dd hh24:mi:ss') as ShippedDate
-- , 'false'                                              as Canceled_ASN_LINE
-- , SH.COUNTRY_OF_ORIGIN_CODE                            as CountryOfOrigin
-- , (
    -- SELECT
      -- Item.ITEM_NUMBER
    -- FROM
      -- EGP_SYSTEM_ITEMS_B Item
    -- , inv_org_parameters inv_org
    -- WHERE
      -- 1 =1
      
      -- and ITOL.INVENTORY_ITEM_ID  = Item.INVENTORY_ITEM_ID
      -- and inv_org.organization_id = Item.organization_id
      -- and rownum                  =1
  -- )
                       -- AS ItemId
-- , ITOL.attribute_char1 AS PurchaseOrderId
-- , ITOL.attribute_char2 AS PurchaseOrderLineId
-- , ITOL.QTY_UOM_CODE    AS QuantityUomId
-- , SH.SHIPPED_QUANTITY  AS ShippedQuantity
-- , ITOL.attribute_char4 AS Vendor_Id
-- , ITOL.attribute_char5 AS Vendor_SITE_Id
-- , TO_CHAR(SH.DELIVERY_NAME)     AS MEDGSHIPMENTNUMBER
-- , NULL                 AS MEDGSHIPMENTLINENUMBER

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