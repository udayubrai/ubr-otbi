-- ============================================================
-- REPORT  : Suppliers Purchase Orders (purchasing)
-- MODULE  : 03_procure-to-pay / purchasing
-- TABLES  : EGP_SYSTEM_ITEMS_VL, INV_ORG_PARAMETERS, PO_HEADER_ID, PO_HEADERS_ALL, PO_LINE_ID, PO_LINES_ALL, PO_SYSTEM_PARAMETERS_ALL, PO_VENDOR_ID, POZ_SUPPLIERS_V
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 613.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : suppliers, purchase-orders
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
With PO AS
  (
    select
     POHeader.SEGMENT1
      -- , NULL PO_NUM
    , POPSV.VENDOR_NAME
    , POPSV.VENDOR_ID PO_VENDOR_ID
      -- , NULL AS PO_VENDOR_NAME
    -- , OrganizationParameterPEO.organization_code
    , POHeader.TYPE_LOOKUP_CODE
    , itembasepeo.inventory_item_id
    FROM
      PO_LINES_ALL             POLine
    , PO_HEADERS_ALL           POHeader
    , PO_SYSTEM_PARAMETERS_ALL POSystemParameters
    , POZ_SUPPLIERS_V          POPSV
    , egp_system_items_vl      itembasepeo
    where
      1                                 =1
      AND POLine.PO_HEADER_ID           = POHeader.PO_HEADER_ID
      AND POHeader.PRC_BU_ID            = POSystemParameters.PRC_BU_ID
      AND itembasepeo.inventory_item_id = POLine.item_id
      AND itembasepeo.organization_id   = POSystemParameters.INVENTORY_ORGANIZATION_ID
      AND POHeader.vendor_id            = POpsv.vendor_id
      AND POHeader.TYPE_LOOKUP_CODE     = 'STANDARD'
  )
SELECT DISTINCT
                                                                                                                               ITEM_ID
, NVL(BPA_VENDOR_NAME,PO_VENDOR_NAME)                                                                                          Vendor_name
, NVL(Listagg(DISTINCT BPA ,',')over(PARTITION BY BPA_VENDOR_ID),Listagg(DISTINCT PO_NUM ,',')over(PARTITION BY PO_VENDOR_ID)) ALL_BPA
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
    , PO.PO_VENDOR_ID
    , BPASystemParameters.INVENTORY_ORGANIZATION_ID
    , itembasepeo.inventory_item_id item_id
    , itembasepeo.item_number
    , PO.SEGMENT1 PO_NUM
      -- , NULL PO_NUM
    , PSV.VENDOR_NAME BPA_VENDOR_NAME
    , PO.VENDOR_NAME  PO_VENDOR_NAME
      -- , NULL AS PO_VENDOR_NAME
    -- , OrganizationParameterPEO.organization_code
    FROM
      PO_LINES_ALL             PurchasingDocumentLine
    , PO_HEADERS_ALL           PurchasingDocumentHeader
    , PO_SYSTEM_PARAMETERS_ALL BPASystemParameters
    , egp_system_items_vl      itembasepeo
    , POZ_SUPPLIERS_V          PSV
    , INV_ORG_PARAMETERS       OrganizationParameterPEO
    , PO
    WHERE
      1                                       =1
      AND itembasepeo.ORGANIZATION_ID         = OrganizationParameterPEO.ORGANIZATION_ID
      AND PurchasingDocumentLine.PO_HEADER_ID = PurchasingDocumentHeader.PO_HEADER_ID
      AND PurchasingDocumentHeader.PRC_BU_ID  = BPASystemParameters.PRC_BU_ID
      AND itembasepeo.inventory_item_id       = PurchasingDocumentLine.item_id(+)
      AND itembasepeo.organization_id         = BPASystemParameters.INVENTORY_ORGANIZATION_ID(+)
      AND PurchasingDocumentHeader.vendor_id  = psv.vendor_id
      AND PurchasingDocumentHeader.TYPE_LOOKUP_CODE IN ('BLANKET'
                                                      ,'CONTRACT')
      -- AND POLine.PO_HEADER_ID           = POHeader.PO_HEADER_ID(+)
      -- AND POHeader.PRC_BU_ID(+)            = POSystemParameters.PRC_BU_ID
      AND itembasepeo.inventory_item_id = PO.inventory_item_id(+)
      -- AND itembasepeo.organization_id   = POSystemParameters.INVENTORY_ORGANIZATION_ID(+)
      -- AND POHeader.vendor_id            = POpsv.vendor_id
      -- AND POHeader.TYPE_LOOKUP_CODE(+) = 'STANDARD'
  )
where
  1           =1
  and ITEM_ID = 100000000738319
  -- organization_code != 'UTACGLOBALITEM'
  	