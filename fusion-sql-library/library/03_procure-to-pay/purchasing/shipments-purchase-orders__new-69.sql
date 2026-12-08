-- ============================================================
-- REPORT  : Shipments Purchase Orders (purchasing)
-- MODULE  : 03_procure-to-pay / purchasing
-- TABLES  : EGP_SYSTEM_ITEMS_VL, PO_HEADER_ID, PO_HEADERS_ALL, PO_LINE_ID, PO_LINES_ALL, PO_SYSTEM_PARAMETERS_ALL
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 69.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : shipments, purchase-orders
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
(select distinct Item_number from (
SELECT 
  PurchasingDocumentShipment.LINE_LOCATION_ID
, PurchasingDocumentLine.ITEM_DESCRIPTION AS ITEM_DESCRIPTION224
, PurchasingDocumentLine.ITEM_ID          AS ITEM_ID225
  -- , PurchasingDocumentLine.LINE_NUM           AS LINE_NUM232
, PurchasingDocumentLine.PO_LINE_ID AS PO_LINE_ID250
  -- , PurchasingDocumentLine.VENDOR_PRODUCT_NUM AS VENDOR_PRODUCT_NUM283
, PurchasingDocumentHeader.PO_HEADER_ID AS PO_HEADER_ID350
  -- , PurchasingDocumentHeader.SEGMENT1         AS SEGMENT1365
  -- , PurchasingDocumentHeader.VENDOR_ID        AS VENDOR_ID383
, POSystemParameters.INVENTORY_ORGANIZATION_ID
  -- , Category.CATEGORY_ID   AS C_CATEGORY_ID
  -- , Category.CATEGORY_NAME AS C_CATEGORY_NAME
  , ItemBasePEO.ITEM_NUMBER
  
FROM
  PO_LINE_LOCATIONS_ALL    PurchasingDocumentShipment
, PO_LINES_ALL             PurchasingDocumentLine
, PO_HEADERS_ALL           PurchasingDocumentHeader
, PO_SYSTEM_PARAMETERS_ALL POSystemParameters
, EGP_SYSTEM_ITEMS_VL     ItemBasePEO
WHERE
  (
    PurchasingDocumentShipment.PO_LINE_ID   = PurchasingDocumentLine.PO_LINE_ID
    AND PurchasingDocumentLine.PO_HEADER_ID = PurchasingDocumentHeader.PO_HEADER_ID
    AND PurchasingDocumentHeader.PRC_BU_ID  = POSystemParameters.PRC_BU_ID
  )
  AND PurchasingDocumentHeader.TYPE_LOOKUP_CODE   = 'STANDARD'
  AND PurchasingDocumentLine.ITEM_ID              = ItemBasePEO.INVENTORY_ITEM_ID
  AND POSystemParameters.INVENTORY_ORGANIZATION_ID= ItemBasePEO.ORGANIZATION_ID1596
  AND PurchasingDocumentShipment.PO_LINE_LOCATION_ID  = CRP.PO_LINE_LOCATION_ID
  )
  )