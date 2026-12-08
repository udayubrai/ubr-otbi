-- ============================================================
-- REPORT  : Shipments Receiving (purchasing)
-- MODULE  : 03_procure-to-pay / purchasing
-- TABLES  : EGP_SYSTEM_ITEMS_B, FND_TERRITORIES_VL, FUN_ALL_BUSINESS_UNITS_V, INV_ORG_PARAMETERS, INV_TRANSFER_ORDER_HEADERS, INV_TRANSFER_ORDER_LINES, PO_HEADERS_ALL, PO_LINE_LOCATIONS_ALL, PO_LINES_ALL, POZ_SUPPLIER_SITES_ALL_M, POZ_SUPPLIER_SITES_V, POZ_SUPPLIERS_V, RCV_SHIPMENT_HEADERS, RCV_SHIPMENT_LINES, RCV_TRANSACTIONS
-- PARAMS  : :P_BU_NAME
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 738.sql (last saved 2025-07-28)
-- FAMILY  : F319 (variant)
-- TAGS    : shipments, receiving
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
/*
*********************************************************************************************************************************************************************
Report Name: INV044 - Receiving Inspection Inventory Report
Changes:
____________________________________________________________________________________________________________________________________________________________________
Version  Date   DESCRIPTION             by    Ticket#   Remark
____________________________________________________________________________________________________________________________________________________________________
1.0   02-Feb-2022  Added Identifier to the data model and insert header  S.Kenova  SR649311        Report ID: INV044
_______________________________________________________________________________________________________________________________________________________________
********************************************************************************************************************************************************************
*/
--************************​
-- Author: Basavaraj Navalagi
-- Modification Date: 09/09/2020​
-- SR299652
-- Requester: Ehab Mohamed
-- Approver: Ehab Mohamed, Julian Drake
with vend_infor as
  (
    select distinct
      psv.SEGMENT1
    , psv.VENDOR_ID
    , vsite.VENDOR_SITE_ID
    , psv.VENDOR_NAME
    , vsite.vendor_site_code SUPPLIER_SITE
    , coun.TERRITORY_SHORT_NAME
    from
      POZ_SUPPLIERS_V          psv
    , POZ_SUPPLIER_SITES_ALL_M vsite
    , POZ_SUPPLIER_SITES_V     addr
    , fnd_territories_vl       coun
    where
      1                          =1
      AND vsite.VENDOR_ID        = PSV.VENDOR_ID
      AND vsite.vendor_site_code = addr.vendor_site_code
      AND addr.country           = coun.TERRITORY_CODE
  )
SELECT
  BUS.BU_NAME
, PO.SEGMENT1     PurchaseOr
, psv.SEGMENT1    Supplier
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
, vend_infor psv
  ---,HZ_PARTIES HZ
  ------Purchase order
, PO_HEADERS_ALL           PO
, PO_LINES_all             PL
, po_line_locations_all    PLL
, FUN_ALL_BUSINESS_UNITS_V BUS
WHERE
  1=1
  -AND PO.SEGMENT1 in  ('PUS15146')
  --AND PL.LINE_STATUS IN ('OPEN','ON HOLD')
  AND RSL.QUANTITY_REJECTED = 0
  AND
  (
    RSL.QUANTITY_ACCEPTED     = 0
    or RSL.QUANTITY_DELIVERED = 0
  )
  ---AND PL.ITEM_ID =  100000015913039
  ---AND PLL.QUANTITY_RECEIVED = RSL.QUANTITY_RECEIVED
  ---AND RSH.RECEIPT_NUM = 36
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
  AND PO.VENDOR_ID              = PSV.VENDOR_ID
  AND PO.VENDOR_SITE_ID         = PSV.VENDOR_SITE_ID
  AND PO.PO_HEADER_ID           = RSL.PO_HEADER_ID
  AND PL.PO_LINE_ID             = RSL.PO_LINE_ID
  AND PO.PO_HEADER_ID           = PL.PO_HEADER_ID
  AND PL.po_line_id             = PLL.po_line_id
  AND PL.po_header_id           = PLL.po_header_id
  AND RT.PO_LINE_LOCATION_ID    = PLL.LINE_LOCATION_ID
  AND RSH.RECEIPT_NUM IS NOT NULL
  AND BUS.BU_NAME               = :P_BU_NAME
union all
SELECT
  BUS.BU_NAME
, ITOH.HEADER_NUMBER PurchaseOr
, null               Supplier
, RSH.RECEIPT_NUM    Grn
, (
    SELECT
      Item.ITEM_NUMBER
    FROM
      EGP_SYSTEM_ITEMS_B Item
    , inv_org_parameters inv_org
    WHERE
      1                             =1
      and inv_org.organization_code = 'GIM'
      and ITOL.INVENTORY_ITEM_ID    = Item.INVENTORY_ITEM_ID
      and inv_org.organization_id   = Item.organization_id
  )
                        AS StockCode
, RSL.ITEM_DESCRIPTION  AS StockDescr
, RSL.TO_SUBINVENTORY      WH
, ITOL.REQUESTED_QTY       OrigPurchV
, RSL.QUANTITY_RECEIVED    QtyReceive
, RT.CREATION_DATE      AS OrigReceipD
,'Inspection required'     Status
, ITOL.QTY_UOM_CODE        UOM
, ITOL.UNIT_PRICE
,(ITOL.UNIT_PRICE * RSL.QUANTITY_RECEIVED) Committed
,'Transfer order'                          OrderType
FROM
  ------Reciepts
  RCV_SHIPMENT_HEADERS RSH
, RCV_SHIPMENT_LINES   RSL
  ---,INV_MATERIAL_TXNS x
, RCV_TRANSACTIONS RT
  ------Transfer order
, INV_TRANSFER_ORDER_HEADERS ITOH
, INV_TRANSFER_ORDER_LINES   ITOL
  ---,po_line_locations_all PLL
, FUN_ALL_BUSINESS_UNITS_V BUS
WHERE
  1                         =1
  AND RSL.QUANTITY_REJECTED = 0
  AND
  (
    RSL.QUANTITY_ACCEPTED     = 0
    or RSL.QUANTITY_DELIVERED = 0
  )
  ---AND RSH.RECEIPT_NUM in ('1394','1272')
  ---AND ITOH.HEADER_NUMBER = '222008'
  AND RSL.ROUTING_HEADER_ID       = 2 -- Inspection Required
  AND RT.TRANSACTION_TYPE         = 'RECEIVE'
  AND RSH.SHIPMENT_HEADER_ID      = RSL.SHIPMENT_HEADER_ID
  AND RT.shipment_header_id       = RSH.SHIPMENT_HEADER_ID
  AND RT.SHIPMENT_LINE_ID         = RSL.SHIPMENT_LINE_ID
  AND RT.TRANSFER_ORDER_HEADER_ID = ITOH.HEADER_ID
  and RT.TRANSFER_ORDER_HEADER_ID = ITOL.HEADER_ID
  and RT.TRANSFER_ORDER_LINE_ID   =ITOL.LINE_ID
  AND ITOH.REQ_BU_ID              = BUS.BU_ID
  AND ITOH.HEADER_ID              =RSL.TRANSFER_ORDER_HEADER_ID
  AND ITOL.LINE_ID                = RSL.TRANSFER_ORDER_LINE_ID
  AND ITOH.HEADER_ID              =ITOL.HEADER_ID
  AND RSH.RECEIPT_NUM   IS NOT NULL
  AND BUS.BU_NAME                 = :P_BU_NAME
ORDER BY
  1
, 2