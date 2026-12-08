-- ============================================================
-- REPORT  : Onhand Shipments (purchasing)
-- MODULE  : 03_procure-to-pay / purchasing
-- TABLES  : EGP_SYSTEM_ITEMS_VL, HZ_PARTIES, INV_ONHAND_QUANTITIES_DETAIL, INV_ORG_PARAMETERS, PO_HEADERS_ALL, PO_LINE_LOCATIONS_ALL, PO_LINES_ALL, PO_SYSTEM_PARAMETERS_ALL, POZ_SUPPLIERS
-- PARAMS  : :P_INV_BU
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 18.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : onhand, shipments
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
     with Supplier AS
       (
         SELECT
           Supplier.SEGMENT1
         , Supplier.VENDOR_ID
         , Party.PARTY_ID
         , Party.PARTY_NAME
         FROM
           POZ_SUPPLIERS Supplier
         , HZ_PARTIES    Party
         WHERE
           Supplier.PARTY_ID = Party.PARTY_ID
       )
     , Purchase_order as
       (
         SELECT
           PurchasingDocumentShipment.LINE_LOCATION_ID
         , PurchasingDocumentShipment.SHIP_TO_ORGANIZATION_ID
         , PurchasingDocumentLine.ITEM_ID
         , PurchasingDocumentHeader.PO_HEADER_ID
         , PurchasingDocumentHeader.SEGMENT1
         , POSystemParameters.INVENTORY_ORGANIZATION_ID
         , PurchasingDocumentHeader.vendor_id
         FROM
           PO_LINE_LOCATIONS_ALL    PurchasingDocumentShipment
         , PO_LINES_ALL             PurchasingDocumentLine
         , PO_HEADERS_ALL           PurchasingDocumentHeader
         , PO_SYSTEM_PARAMETERS_ALL POSystemParameters
         WHERE
           PurchasingDocumentShipment.PO_LINE_ID         = PurchasingDocumentLine.PO_LINE_ID
           AND PurchasingDocumentLine.PO_HEADER_ID       = PurchasingDocumentHeader.PO_HEADER_ID
           AND PurchasingDocumentHeader.PRC_BU_ID        = POSystemParameters.PRC_BU_ID
           AND PurchasingDocumentHeader.TYPE_LOOKUP_CODE = 'STANDARD'
       )
     SELECT
       itembasepeo.inventory_item_id
     , itembasepeo.item_number
     , itembasepeo.organization_id AS organization_id1596
     , itembasepeo.description     AS description2511
     , itembasepeo.max_minmax_quantity
     , itembasepeo.min_minmax_quantity
     , InventoryOnhandPEO.transaction_quantity                                                    AS Stock_QTY
     , Listagg(distinct Supplier.PARTY_NAME ,',')over(partition by itembasepeo.inventory_item_id) AS supplier_name
     , Listagg(distinct pha.segment1 ,',')over(partition by itembasepeo.inventory_item_id)        AS po_num
       -- , itembasepeo.inventory_item_id
       -- , itembasepeo.ORGANIZATION_ID
     -- , OrganizationParameterPEO.organization_id
     FROM
       egp_system_items_vl          itembasepeo
     , INV_ONHAND_QUANTITIES_DETAIL InventoryOnhandPEO
       -- , POZ_SUPPLIER_SITES_ALL_M     SupplierSiteDPEO
     , INV_ORG_PARAMETERS OrganizationParameterPEO
     , Supplier
     , Purchase_order PHA
     WHERE
       1                                 =1
       AND itembasepeo.organization_id   = InventoryOnhandPEO.organization_id
       AND itembasepeo.inventory_item_id = InventoryOnhandPEO.inventory_item_id
       AND itembasepeo.inventory_item_id = PHA.ITEM_ID(+)
       -- and itembasepeo.organization_id   = PHA.INVENTORY_ORGANIZATION_ID(+)
       and OrganizationParameterPEO.organization_id = PHA.SHIP_TO_ORGANIZATION_ID(+)
       AND itembasepeo.template_item_flag           = 'N'
       AND itembasepeo.ORGANIZATION_ID              = OrganizationParameterPEO.ORGANIZATION_ID
       and PHA.vendor_id                            = supplier.vendor_id
       and itembasepeo.item_number                  = '3U1800'
	   
       AND
       (
         OrganizationParameterPEO.organization_code IN (:P_INV_BU)
         OR coalesce(:P_INV_BU,null)is null
       )