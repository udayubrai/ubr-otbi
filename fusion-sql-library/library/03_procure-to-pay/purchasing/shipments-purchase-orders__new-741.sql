-- ============================================================
-- REPORT  : Shipments Purchase Orders (purchasing)
-- MODULE  : 03_procure-to-pay / purchasing
-- TABLES  : EGP_SYSTEM_ITEMS_B, FUN_ALL_BUSINESS_UNITS_V, INV_ORG_PARAMETERS, PO_HEADERS_ALL, PO_LINE_LOCATIONS_ALL, PO_LINES_ALL, RCV_SHIPMENT_HEADERS, RCV_SHIPMENT_LINES, RCV_TRANSACTIONS
-- PARAMS  : :P_BU_NAME
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 741.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : shipments, purchase-orders
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
  BUS.BU_NAME
, PO.SEGMENT1     PurchaseOr
-- , psv.SEGMENT1    Supplier
, RSH.RECEIPT_NUM Grn
, (
    SELECT
      Item.ITEM_NUMBER
    FROM
      EGP_SYSTEM_ITEMS_B Item
    , inv_org_parameters inv_org
    WHERE
      1                             =1
      and inv_org.organization_code = 'GIM'
      and PL.ITEM_ID                = Item.INVENTORY_ITEM_ID
      and inv_org.organization_id   = Item.organization_id
  )
                       AS StockCode
, RSL.ITEM_DESCRIPTION AS StockDescr
, (
    SELECT
      subinventory_code
    FROM
      (
        SELECT
          subinventory_code
        FROM
          inv_item_loc_defaults ild
        WHERE
          ild.inventory_item_id        = pl.item_id
          AND ild.organization_id      = PLL.ship_to_organization_id
          AND ild.locator_id IS NOT NULL
        ORDER BY
          creation_date DESC
      )
    WHERE
      ROWNUM = 1
  )
                           WH
, PL.QUANTITY              OrigPurchV
, RSL.QUANTITY_RECEIVED    QtyReceive
, RT.CREATION_DATE      AS OrigReceipD
,'Inspection required'     Status
, PL.UOM_CODE              UOM
, PL.UNIT_PRICE
,(PL.UNIT_PRICE * RSL.QUANTITY_RECEIVED) Committed
,'Purchase Order'                        OrderType
FROM
  ------Reciepts
  RCV_SHIPMENT_HEADERS RSH
, RCV_SHIPMENT_LINES   RSL
  ---,INV_MATERIAL_TXNS x
, RCV_TRANSACTIONS RT
  ----------Supplier
-- , vend_infor psv
  ---,HZ_PARTIES HZ
  ------Purchase order
, PO_HEADERS_ALL           PO
, PO_LINES_all             PL
, po_line_locations_all    PLL
, FUN_ALL_BUSINESS_UNITS_V BUS
WHERE
  1=1              
  AND PO.SEGMENT1 in ('PUS15146')
  AND RSL.QUANTITY_REJECTED = 0
  AND
  (
    RSL.QUANTITY_ACCEPTED     = 0
    or RSL.QUANTITY_DELIVERED = 0
  )
  AND RSL.ROUTING_HEADER_ID = 2 -- Inspection Required
  AND RT.TRANSACTION_TYPE   = 'RECEIVE'
  AND RSH.SHIPMENT_HEADER_ID= RSL.SHIPMENT_HEADER_ID
  AND RT.shipment_header_id = RSH.SHIPMENT_HEADER_ID
  AND RT.SHIPMENT_LINE_ID   = RSL.SHIPMENT_LINE_ID
  AND RT.PO_HEADER_ID       = PO.po_header_id
  and RT.PO_HEADER_ID       = PL.po_header_id
  and RT.PO_LINE_ID         = PL.po_line_id
  AND PO.PRC_BU_ID          = BUS.BU_ID
  ---AND rsh.vendor_id = supplier.vendor_id
  -- AND PO.VENDOR_ID              = PSV.VENDOR_ID
  -- AND PO.VENDOR_SITE_ID         = PSV.VENDOR_SITE_ID
  AND PO.PO_HEADER_ID           = RSL.PO_HEADER_ID
  AND PL.PO_LINE_ID             = RSL.PO_LINE_ID
  AND PO.PO_HEADER_ID           = PL.PO_HEADER_ID
  AND PL.po_line_id             = PLL.po_line_id
  AND PL.po_header_id           = PLL.po_header_id
  AND RT.PO_LINE_LOCATION_ID    = PLL.LINE_LOCATION_ID
  AND RSH.RECEIPT_NUM IS NOT NULL
  AND BUS.BU_NAME               = :P_BU_NAME