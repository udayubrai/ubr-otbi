-- ============================================================
-- REPORT  : Shipments Purchase Orders (purchasing)
-- MODULE  : 03_procure-to-pay / purchasing
-- TABLES  : EGP_SYSTEM_ITEMS_VL, PO_HEADERS_ALL, PO_LINE_LOCATIONS_ALL, PO_LINES_ALL, PO_SYSTEM_PARAMETERS_ALL
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 21.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : shipments, purchase-orders
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
          PurchasingDocumentShipment.LINE_LOCATION_ID
        , PurchasingDocumentShipment.SHIP_TO_ORGANIZATION_ID
        , PurchasingDocumentLine.ITEM_ID
        , PurchasingDocumentHeader.PO_HEADER_ID
        , PurchasingDocumentHeader.SEGMENT1
        , POSystemParameters.INVENTORY_ORGANIZATION_ID
        , PurchasingDocumentHeader.vendor_id
		, egp.item_number
		
        FROM
          PO_LINE_LOCATIONS_ALL    PurchasingDocumentShipment
        , PO_LINES_ALL             PurchasingDocumentLine
        , PO_HEADERS_ALL           PurchasingDocumentHeader
        , PO_SYSTEM_PARAMETERS_ALL POSystemParameters
		, egp_system_items_vl EGP
        WHERE
          PurchasingDocumentShipment.PO_LINE_ID         = PurchasingDocumentLine.PO_LINE_ID
          AND PurchasingDocumentLine.PO_HEADER_ID       = PurchasingDocumentHeader.PO_HEADER_ID
          AND PurchasingDocumentHeader.PRC_BU_ID        = POSystemParameters.PRC_BU_ID
          AND PurchasingDocumentHeader.TYPE_LOOKUP_CODE = 'STANDARD'
		  and PurchasingDocumentLine.ITEM_ID = EGP.inventory_item_id
		  and POSystemParameters.INVENTORY_ORGANIZATION_ID = EGP.organization_id
  -- and PurchasingDocumentHeader.SEGMENT1 = 'SVPO000045'
  and egp.item_number = '6120500058'