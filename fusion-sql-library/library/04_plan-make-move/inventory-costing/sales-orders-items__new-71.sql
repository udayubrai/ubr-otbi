-- ============================================================
-- REPORT  : Sales Orders Items (inventory-costing)
-- MODULE  : 04_plan-make-move / inventory-costing
-- TABLES  : EGP_SYSTEM_ITEMS_VL, INV_ORG_PARAMETERS
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 71.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : sales-orders, items
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
select
  IOP.ORGANIZATION_CODE       as FacilityId
, WOB.WORK_ORDER_NUMBER       as OrderId
, 'Work Order'                as OrderProcessTypeId
, IOP.ORGANIZATION_CODE       as OriginFacilityId
, ESIB.ITEM_NUMBER            as ItemId
, WOB.PLANNED_START_QUANTITY  as OrderedQuantity
, 'Finished Goods'            as ProductTypeId
, WOB.UOM_CODE                as QuantityUomId
, WWO.OPERATION_NAME 		  as Service_Type_ID
, null                        as ProvidedServiceId
, Null                        as Sequence
, null                        as ServiceUomId
, TO_CHAR(WOB.PLANNED_START_DATE,'yyyy-mm-dd hh24:mi:ss')      AS Pick_Up_Start_Date
, TO_CHAR(WOB.PLANNED_COMPLETION_DATE,'yyyy-mm-dd hh24:mi:ss') AS Pick_Up_End_Date
, WWS.WO_STATUS_NAME          AS ProductStatusId
from
  WIE_WORK_ORDERS_B   WOB
, egp_system_items_vl ESIB
, INV_ORG_PARAMETERS  IOP
, WIE_WO_STATUSES_VL  WWS
, WIE_WO_OPERATIONS_VL WWO
where
  1                           =1
  AND IOP.ORGANIZATION_ID     = WOB.ORGANIZATION_ID
  AND WOB.ORGANIZATION_ID     = ESIB.ORGANIZATION_ID
  AND WOB.INVENTORY_ITEM_ID   = ESIB.INVENTORY_ITEM_ID
  and WOB.WORK_ORDER_STATUS_ID= WWS.WO_STATUS_ID(+)
  and WOB.WORK_ORDER_ID=WWO.WORK_ORDER_ID(+)
order by
  WOB.WORK_ORDER_NUMBER