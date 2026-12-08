-- ============================================================
-- REPORT  : Shipments Suppliers (purchasing)
-- MODULE  : 03_procure-to-pay / purchasing
-- TABLES  : EGP_SYSTEM_ITEMS_VL, INV_ORG_PARAMETERS, PO_HEADER_ID, PO_HEADERS_ALL, PO_LINE_ID, PO_LINE_LOCATIONS_ALL, PO_SYSTEM_PARAMETERS_ALL, POZ_SUPPLIERS_V
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 658.sql (last saved 2025-07-28)
-- FAMILY  : F305 (variant)
-- TAGS    : shipments, suppliers
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT distinct
                                                             ITEM_ID
, BPA_VENDOR_NAME                                            Vendor_name
, Listagg(DISTINCT BPA ,',')over(PARTITION BY BPA_VENDOR_ID) ALL_BPA
  -- , Item_number
, INVENTORY_ORGANIZATION_ID
FROM
  (
    SELECT
      PurchasingDocumentLine.ITEM_DESCRIPTION
    , PurchasingDocumentLine.LINE_NUM
    , PurchasingDocumentLine.PO_LINE_ID
    , PurchasingDocumentLine.VENDOR_PRODUCT_NUM
    , PurchasingDocumentHeader.PO_HEADER_ID     AS PO_HEADER_ID1
    , PurchasingDocumentHeader.SEGMENT1         AS BPA
    , PurchasingDocumentHeader.TYPE_LOOKUP_CODE AS TYPE_LOOKUP_CODE263
    , PurchasingDocumentHeader.VENDOR_ID           BPA_VENDOR_ID
      -- , PO.PO_VENDOR_ID
    , BPASystemParameters.INVENTORY_ORGANIZATION_ID
    , itembasepeo.inventory_item_id item_id
    , itembasepeo.item_number
      -- , PO.SEGMENT1 PO_NUM
      -- , NULL PO_NUM
    , PSV.VENDOR_NAME BPA_VENDOR_NAME
	, PurchasingDocumentShipment.SHIP_TO_ORGANIZATION_ID
      -- , PO.VENDOR_NAME  PO_VENDOR_NAME
      -- , NULL AS PO_VENDOR_NAME
      -- , OrganizationParameterPEO.organization_code
    FROM
      PO_LINES_ALL             PurchasingDocumentLine
    , PO_HEADERS_ALL           PurchasingDocumentHeader
	, PO_LINE_LOCATIONS_ALL  PurchasingDocumentShipment
    , PO_SYSTEM_PARAMETERS_ALL BPASystemParameters
    , egp_system_items_vl      itembasepeo
    , POZ_SUPPLIERS_V          PSV
    , INV_ORG_PARAMETERS       OrganizationParameterPEO
      -- , PO
    WHERE
      1                                       =1
      AND itembasepeo.ORGANIZATION_ID         = OrganizationParameterPEO.ORGANIZATION_ID
      AND PurchasingDocumentLine.PO_HEADER_ID = PurchasingDocumentHeader.PO_HEADER_ID
      AND PurchasingDocumentHeader.PRC_BU_ID  = BPASystemParameters.PRC_BU_ID
      AND itembasepeo.inventory_item_id       = PurchasingDocumentLine.item_id(+)
      AND itembasepeo.organization_id         = BPASystemParameters.INVENTORY_ORGANIZATION_ID(+)
      AND PurchasingDocumentHeader.vendor_id  = psv.vendor_id
	  and PurchasingDocumentLine.PO_LINE_ID= PurchasingDocumentShipment.PO_LINE_ID
      AND PurchasingDocumentHeader.TYPE_LOOKUP_CODE IN ('BLANKET'
                                                      ,'CONTRACT')
  )
WHERE
  1 =1