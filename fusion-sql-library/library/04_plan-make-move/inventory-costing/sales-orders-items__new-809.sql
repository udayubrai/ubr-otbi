-- ============================================================
-- REPORT  : Sales Orders Items (inventory-costing)
-- MODULE  : 04_plan-make-move / inventory-costing
-- TABLES  : EGP_SYSTEM_ITEMS_VL, INV_ORG_PARAMETERS
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 809.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : sales-orders, items
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
select
  IOP.ORGANIZATION_CODE as FacilityId
, WOB.WORK_ORDER_NUMBER  as OrderId
, 'Work Order' as OrderProcessTypeId
, IOP.ORGANIZATION_CODE as OriginFacilityId
, ESIB.ITEM_NUMBER as ItemId
, WOB.PLANNED_START_QUANTITY as OrderedQuantity
, 'Finished Goods' as ProductTypeId
, WOB.UOM_CODE as QuantityUomId
, null as ProvidedServiceId
, Null as Sequence
, null as ServiceUomId
from
  WIE_WORK_ORDERS_B   WOB
, egp_system_items_vl ESIB
, INV_ORG_PARAMETERS  IOP
where
  1                         =1
  AND IOP.ORGANIZATION_ID   = WOB.ORGANIZATION_ID
  AND WOB.ORGANIZATION_ID   = ESIB.ORGANIZATION_ID
  AND WOB.INVENTORY_ITEM_ID = ESIB.INVENTORY_ITEM_ID
  order by WOB.WORK_ORDER_NUMBER