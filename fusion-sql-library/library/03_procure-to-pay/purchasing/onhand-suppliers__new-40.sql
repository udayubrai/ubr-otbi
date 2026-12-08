-- ============================================================
-- REPORT  : Onhand Suppliers (purchasing)
-- MODULE  : 03_procure-to-pay / purchasing
-- TABLES  : EGP_SYSTEM_ITEMS_VL, HZ_PARTIES, INV_ONHAND_QUANTITIES_DETAIL, INV_ORG_PARAMETERS, INV_SECONDARY_INVENTORIES, PO_HEADERS_ALL, PO_LINE_LOCATIONS_ALL, PO_LINES_ALL, PO_SYSTEM_PARAMETERS_ALL
-- PARAMS  : :P_INV_BU
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 40.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : onhand, suppliers
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
select Count (*) from (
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
    , egp.item_number
    FROM
      PO_LINE_LOCATIONS_ALL    PurchasingDocumentShipment
    , PO_LINES_ALL             PurchasingDocumentLine
    , PO_HEADERS_ALL           PurchasingDocumentHeader
    , PO_SYSTEM_PARAMETERS_ALL POSystemParameters
    , egp_system_items_vl      EGP
    WHERE
      PurchasingDocumentShipment.PO_LINE_ID            = PurchasingDocumentLine.PO_LINE_ID
      AND PurchasingDocumentLine.PO_HEADER_ID          = PurchasingDocumentHeader.PO_HEADER_ID
      AND PurchasingDocumentHeader.PRC_BU_ID           = POSystemParameters.PRC_BU_ID
      AND PurchasingDocumentHeader.TYPE_LOOKUP_CODE    = 'STANDARD'
      and PurchasingDocumentLine.ITEM_ID               = EGP.inventory_item_id
      and POSystemParameters.INVENTORY_ORGANIZATION_ID = EGP.organization_id
  )
select
  inventory_item_id
, item_number
, organization_id1596
, description2511
, max_minmax_quantity
, min_minmax_quantity
, Sum(Stock_QTY) Stock_QTY
, supplier_name
, po_num
, organization_code
, SECONDARY_INVENTORY_NAME
from
  (
    SELECT distinct 
      itembasepeo.inventory_item_id
    , itembasepeo.item_number
    , itembasepeo.organization_id AS organization_id1596
    , itembasepeo.description     AS description2511
    , itembasepeo.max_minmax_quantity
    , itembasepeo.min_minmax_quantity
    , InventoryOnhandPEO.transaction_quantity                                                    AS Stock_QTY
    , Listagg(distinct Supplier.PARTY_NAME ,',')over(partition by itembasepeo.inventory_item_id) AS supplier_name
    , Listagg(distinct pha.segment1 ,',')over(partition by itembasepeo.inventory_item_id)        AS po_num
    , OrganizationParameterPEO.organization_code
    , InvSubinvPEO.SECONDARY_INVENTORY_NAME
    FROM
      egp_system_items_vl          itembasepeo
    , INV_ONHAND_QUANTITIES_DETAIL InventoryOnhandPEO
    , INV_ORG_PARAMETERS           OrganizationParameterPEO
    , Supplier
    , Purchase_order            PHA
    , INV_SECONDARY_INVENTORIES InvSubinvPEO
    WHERE
      1                                            =1
      AND itembasepeo.organization_id              = InventoryOnhandPEO.organization_id
      AND itembasepeo.inventory_item_id            = InventoryOnhandPEO.inventory_item_id
      AND itembasepeo.inventory_item_id            = PHA.ITEM_ID(+)
      and OrganizationParameterPEO.organization_id = PHA.SHIP_TO_ORGANIZATION_ID(+)
      AND itembasepeo.template_item_flag           = 'N'
      AND itembasepeo.ORGANIZATION_ID              = OrganizationParameterPEO.ORGANIZATION_ID
      and PHA.vendor_id                            = supplier.vendor_id(+)
      and InvSubinvPEO.SECONDARY_INVENTORY_NAME    = InventoryOnhandPEO.SUBINVENTORY_CODE
	  and itembasepeo.ORGANIZATION_ID   = InvSubinvPEO.ORGANIZATION_ID
      AND
      (
        OrganizationParameterPEO.organization_code IN (:P_INV_BU)
        OR coalesce(:P_INV_BU,null)is null
      )
      -- and itembasepeo.item_number = '11.011-24-24'
      -- and itembasepeo.organization_id   = PHA.INVENTORY_ORGANIZATION_ID(+)
  )
where
  1=1
having
  SUM(Stock_QTY)< min_minmax_quantity
group by
  inventory_item_id
, item_number
, organization_id1596
, description2511
, max_minmax_quantity
, min_minmax_quantity
, supplier_name
, po_num
, organization_code
, SECONDARY_INVENTORY_NAME
order by
  item_number
  )