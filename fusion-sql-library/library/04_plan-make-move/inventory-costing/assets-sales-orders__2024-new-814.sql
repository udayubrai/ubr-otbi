-- ============================================================
-- REPORT  : Assets Sales Orders (inventory-costing)
-- MODULE  : 04_plan-make-move / inventory-costing
-- TABLES  : EGP_SYSTEM_ITEMS_B, FUN_ALL_BUSINESS_UNITS_V, INV_ORG_PARAMETERS_V
-- PARAMS  : :P_BU_NAME, :P_END_DATE, :P_START_DATE
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 814.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : assets, sales-orders
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
  wob.WORK_ORDER_SUB_TYPE AS Department_Code
  , cab.asset_number
  , (
    SELECT
      description
    FROM
      cse_assets_tl
    WHERE
      asset_id   = cab.asset_id
    AND language = 'US' ) asset_description
  , (
    SELECT
      item_number
    FROM
      egp_system_items_b
    WHERE
      inventory_item_id = wob.inventory_item_id
    AND ROWNUM          = 1 ) asset_group
  , wob.work_order_number
  , (
    SELECT
      WORK_ORDER_DESCRIPTION
    FROM
      WIE_WORK_ORDERS_TL
    WHERE
      WORK_ORDER_ID = wob.WORK_ORDER_ID
    AND language    = 'US' ) work_order_description
  , (
    SELECT
      wo_status_name
    FROM
      wie_wo_statuses_tl
    WHERE
      wo_status_id = wob.work_order_status_id
    AND language   = 'US' ) work_order_status
  , to_Char(wob.planned_start_date,'DD-MM-YYYY')scheduled_start_date
  , to_Char(wob.actual_completion_date,'DD-MM-YYYY') completion_date
  ,
  -- trunc(wob.planned_start_date) - Trunc(sysdate) due_days,
  nvl(trunc(wob.PLANNED_COMPLETION_DATE) - trunc(wob.actual_completion_date),0)due_days
  , cab.ATTRIBUTE_CHAR1 AS Location_Code
FROM
  wie_work_orders_b wob
  , wie_wo_assets wa
  , cse_assets_b cab
  , FUN_ALL_BUSINESS_UNITS_V FABU
  , INV_ORG_PARAMETERS_V IOPV
WHERE
  wob.work_order_id    = wa.work_order_id
AND wa.asset_id        = cab.asset_id
and wob.ORGANIZATION_ID=IOPV.ORGANIZATION_ID
AND FABU.BU_ID         =IOPV.BUSINESS_UNIT_ID
AND (
    FABU.BU_NAME IN (:P_BU_NAME)
  OR Coalesce(:P_BU_NAME, NULL) IS NULL )
AND wob.released_date BETWEEN NVL(:p_start_date,wob.creation_date)
AND NVL(:p_end_date,wob.creation_date)
  -- AND wob.work_order_number = 'IFI_MNT_1004'