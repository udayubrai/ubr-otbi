-- ============================================================
-- REPORT  : Suppliers Purchase Orders (purchasing)
-- MODULE  : 03_procure-to-pay / purchasing
-- TABLES  : EGP_SYSTEM_ITEMS_VL, FUN_FIN_BUSINESS_UNITS_V, PO_DISTRIBUTIONS_ALL, PO_HEADERS_ALL, PO_LINE_LOCATIONS_ALL, PO_LINES_ALL, POZ_SUPPLIERS_V
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2025/new 311@2025-02-10_184220 (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : suppliers, purchase-orders
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
      PLA.PO_LINE_ID
      , PHA.CREATION_DATE PO_CREATION_DATE
      , PHA.SEGMENT1 PO_NUMBER
      , PLA.UNIT_PRICE PO_PRICE
      , PLA.QUANTITY PO_QUANTITY
      , PLA.UOM_CODE UOM_FOR_PO
      , PHA.CURRENCY_CODE
      , (PLA.UNIT_PRICE * PLA.QUANTITY) PO_AMOUNT
      , POZV.VENDOR_NAME
      , POZV.SEGMENT1 VENDOR_NUMBER
      , itm.item_number
      , itm.DESCRIPTION
      , bu_Prc.bu_name Procurement_BU
      -- , IC.description Item_class
      , PDA.po_distribution_id
      , LOC.line_location_id
      ,PLA.ITEM_ID
    FROM
      PO_HEADERS_ALL PHA
      , PO_LINES_ALL PLA
      , PO_LINE_LOCATIONS_ALL LOC
      , PO_DISTRIBUTIONS_ALL PDA
      , POZ_SUPPLIERS_V POZV
      , egp_system_items_vl itm
      , fun_fin_business_units_v bu_Prc
      -- , Item_Class IC
    WHERE
      PHA.PO_HEADER_ID              = PLA.PO_HEADER_ID
    AND PHA.VENDOR_ID               = POZV.VENDOR_ID
    AND LOC.SHIP_TO_ORGANIZATION_ID = ITM.ORGANIZATION_ID (  +)
    AND PLA.ITEM_ID                 = ITM.INVENTORY_ITEM_ID (+)
    AND PLA.PO_LINE_ID              = LOC.PO_LINE_ID
    AND LOC.prc_bu_id               = bu_Prc.bu_id
    -- AND ITM.INVENTORY_ITEM_ID       = IC.INVENTORY_ITEM_ID
    and PDA.LINE_LOCATION_ID        =LOC.LINE_LOCATION_ID
	AND PHA.SEGMENT1        ='RPO100017'