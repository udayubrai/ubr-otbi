-- ============================================================
-- REPORT  : Suppliers Purchase Orders (purchasing)
-- MODULE  : 03_procure-to-pay / purchasing
-- TABLES  : EGP_SYSTEM_ITEMS_VL, INV_ORG_PARAMETERS, PO_HEADERS_ALL, PO_LINES_ALL, PO_SYSTEM_PARAMETERS_ALL, POZ_SUPPLIERS_V
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 611.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : suppliers, purchase-orders
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
  PurchasingDocumentLine.ITEM_DESCRIPTION
, PurchasingDocumentLine.ITEM_ID
, PurchasingDocumentLine.LINE_NUM
, PurchasingDocumentLine.PO_LINE_ID
, PurchasingDocumentLine.VENDOR_PRODUCT_NUM
, PurchasingDocumentHeader.PO_HEADER_ID     AS PO_HEADER_ID1
, PurchasingDocumentHeader.SEGMENT1         AS BPA
, PurchasingDocumentHeader.TYPE_LOOKUP_CODE AS TYPE_LOOKUP_CODE263
, PurchasingDocumentHeader.VENDOR_ID
, POSystemParameters.INVENTORY_ORGANIZATION_ID
, itembasepeo.item_number
, PSV.VENDOR_NAME
, OrganizationParameterPEO.organization_code
FROM
  PO_LINES_ALL             PurchasingDocumentLine
, PO_HEADERS_ALL           PurchasingDocumentHeader
, PO_SYSTEM_PARAMETERS_ALL POSystemParameters
, egp_system_items_vl      itembasepeo
, POZ_SUPPLIERS_V          PSV
, INV_ORG_PARAMETERS       OrganizationParameterPEO
WHERE
  1                                       =1
  AND itembasepeo.ORGANIZATION_ID         = OrganizationParameterPEO.ORGANIZATION_ID
  AND PurchasingDocumentLine.PO_HEADER_ID = PurchasingDocumentHeader.PO_HEADER_ID
  AND PurchasingDocumentHeader.PRC_BU_ID  = POSystemParameters.PRC_BU_ID
  AND itembasepeo.inventory_item_id       = PurchasingDocumentLine.item_id
  AND itembasepeo.organization_id         = POSystemParameters.INVENTORY_ORGANIZATION_ID
  AND PurchasingDocumentHeader.vendor_id  = psv.vendor_id
  AND PurchasingDocumentHeader.TYPE_LOOKUP_CODE IN ('BLANKET'
                                                  ,'CONTRACT' )
  and itembasepeo.item_number='93191024'