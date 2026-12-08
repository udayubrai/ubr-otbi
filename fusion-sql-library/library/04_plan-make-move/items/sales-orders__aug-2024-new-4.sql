-- ============================================================
-- REPORT  : Sales Orders (items)
-- MODULE  : 04_plan-make-move / items
-- TABLES  : EGP_SYSTEM_ITEMS, INV_ORG_PARAMETERS
-- PARAMS  : :P_BU, :P_FROM_DATE, :P_PRODUCT, :P_TO_DATE, :P_WORK_ORDER
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : Aug 2024/new 4.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : sales-orders
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
Select
  wwo.work_order_id
  , wwo.work_order_number Product_Id
  , wws.wo_status_name Status
  , wwo.planned_start_quantity Scheduled_Quantity
  , (wwo.planned_start_quantity-NVL(wwo.completed_quantity,0)) Remaining_Quantity
  , esi.item_number Item_Id
  , REPLACE(REPLACE(esi.description,CHR(13),''),CHR(10),'') Description
  , wwo.creation_date
From
  wie_work_orders_b wwo
  , wie_wo_statuses_vl wws
  , egp_system_items esi
  , inv_org_parameters iop
  -- , fun_all_business_units_v FUN
Where
  1                         =1
and wwo.work_order_status_id=wws.wo_status_id
and wwo.inventory_item_id   =esi.inventory_item_id
and wwo.organization_id     =esi.organization_id
and wwo.organization_id     =iop.organization_id
-- and iop.business_unit_id    =fun.bu_id
and IOP.organization_code=:p_BU
and Trunc(wwo.creation_date) between :p_From_Date and :p_To_Date
  -- and wwo.work_order_id=:p_Work_Order
AND (
    wwo.work_order_number IN (:p_Work_Order )
  OR coalesce(:p_Work_Order, NULL) IS NULL )
AND (
    esi.item_number IN (:p_Product )
  OR coalesce(:p_Product, NULL) IS NULL )
  -- and esi.inventory_item_id=:p_Product
Order by
  wwo.work_order_number