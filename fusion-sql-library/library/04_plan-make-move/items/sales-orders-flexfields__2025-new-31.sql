-- ============================================================
-- REPORT  : Sales Orders Flexfields (items)
-- MODULE  : 04_plan-make-move / items
-- TABLES  : EGO_ITEM_EFF_B, EGP_ITEM_CLASSES_VL, EGP_SYSTEM_ITEMS, FND_LOOKUPS, FND_VS_VALUE_SETS, FND_VS_VALUES_B, FND_VS_VALUES_TL, INV_ORG_PARAMETERS, INV_UNITS_OF_MEASURE_VL
-- PARAMS  : :P_ORGANIZATION_CODE, :P_WO_PLANNED_START_DATE_FROM, :P_WO_PLANNED_START_DATE_TO, :P_WORK_ORDER_NUMBER
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2025/new 31@2024-11-21_185717 (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : sales-orders, flexfields
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
WITH work_centre AS
  (
    SELECT
      WorkCenterPEO.WORK_CENTER_ID
      , WorkCenterTranslationPEO.LANGUAGE
      , WorkCenterTranslationPEO.WORK_CENTER_NAME
      ,wwat.WORK_AREA_NAME
    FROM
      WIS_WORK_CENTERS_B WorkCenterPEO
      , WIS_WORK_CENTERS_TL WorkCenterTranslationPEO
      ,WIS_WORK_AREAS_TL wwat
      ,WIS_WORK_AREAS_B wwab
    WHERE
      WorkCenterPEO.WORK_CENTER_ID                                              = WorkCenterTranslationPEO.WORK_CENTER_ID(+)
    AND WorkCenterTranslationPEO.LANGUAGE(                                   +) = 'US'
    AND wwat.LANGUAGE(                                                       +) = 'US'
    AND wwab.WORK_AREA_ID                                                       = wwat.WORK_AREA_ID
    AND wwab.WORK_AREA_ID                                                       = WorkCenterPEO.WORK_AREA_ID)
  ,WO_LOT AS
  (
    SELECT
      WorkOrderPEO.REJECTED_QUANTITY
      , WorkOrderPEO.WORK_ORDER_ID
      , WorkOrderProductLotPEO.INVENTORY_ITEM_ID
      , WorkOrderProductLotPEO.LOT_NUMBER
      , WorkOrderProductLotPEO.ORGANIZATION_ID
    FROM
      WIE_WORK_ORDERS_B WorkOrderPEO
      , WIS_WORK_METHODS_VL WorkMethodPEO
      , WIE_WO_PRODUCT_LOTS WorkOrderProductLotPEO
    WHERE
      (
        WorkOrderPEO.WORK_METHOD_ID    = WorkMethodPEO.WORK_METHOD_ID
      AND WorkOrderPEO.WORK_ORDER_ID   = WorkOrderProductLotPEO.WORK_ORDER_ID(+))
    AND WorkMethodPEO.WORK_METHOD_CODE <> 'MAINTENANCE')
  ,SUB_BRAND AS
  (
    SELECT
      FVS.DESCRIPTION Segment_Name
      ,FVB.VALUE Segment_Value
      ,FVT.DESCRIPTION Segment_Value_Description
      ,FVS.VALUE_SET_CODE
    FROM
      FND_VS_VALUE_SETS FVS
      ,FND_VS_VALUES_B FVB
      ,FND_VS_VALUES_TL FVT
    WHERE
      FVS.VALUE_SET_ID = FVB.VALUE_SET_ID
    AND FVT.VALUE_ID   = FVB.VALUE_ID
    AND FVT.Language   = 'US'
    and FVS.VALUE_SET_CODE IN ('COMBE_SUB_BRAND'))
  ,ITEM_EFF AS
  (
    select
      EFF.INVENTORY_ITEM_ID
      , EFF.ATTRIBUTE_CHAR1 ITEM_CATEGORY_TYPE
      ,SB.Segment_Value_Description SUB_BRAND_DESC
    FROM
      EGO_ITEM_EFF_B EFF
      ,SUB_BRAND SB
    WHERE
      1                      =1
    AND EFF.CONTEXT_CODE(                      +) ='CMB_Product_Hierarchy'
    and eff.ACD_TYPE (                         +) ='PROD'
    AND EFF.ATTRIBUTE_CHAR1  =SB.Segment_Value(+))
SELECT 
  WO.WORK_ORDER_NUMBER                                      AS Prdn_ID
  ,work_cen.WORK_AREA_NAME                                  AS Area
  ,work_cen.WORK_CENTER_NAME                                AS WC
  ,WO.PLANNED_START_DATE                                    AS Start_Date
  ,TO_CHAR(WO.PLANNED_START_DATE,'HH24:MI:SS')              AS Start_Time
  ,ESI.ITEM_NUMBER                                          AS Item
  , REPLACE(REPLACE(ESI.DESCRIPTION,CHR(13),''),CHR(10),'') AS Descr
  ,LOT.LOT_NUMBER                                           AS Lot_ID
  ,STATUS.WO_STATUS_NAME                                    AS Status
  ,WO.PLANNED_START_QUANTITY                                AS Prdn_Start_Qty
  ,nvl(WO.COMPLETED_QUANTITY,0)                             AS Compl_Qty
  ,(
    SELECT
      IUOM.UNIT_OF_MEASURE
    FROM
      INV_UNITS_OF_MEASURE_VL IUOM
    WHERE
      WO.UOM_CODE = IUOM.UOM_CODE )                         AS Orig_UOM
  ,(WO.PLANNED_START_QUANTITY-NVL(WO.COMPLETED_QUANTITY,0)) AS Balance_Qty
  ,OP.OPERATION_SEQ_NUMBER                                  AS Op_Seq
  ,IOP.organization_code                                    AS Stock_Type
  ,(
    select
      meaning
    from
      fnd_lookups
    where
      lookup_type  = 'ORA_WIE_WO_TYPE'
    and lookup_code= WO.WORK_ORDER_TYPE ) AS Prdn_Type
  ,WO.SCHEDULING_METHOD                   AS Sch_Method
  ,WO.PLANNED_COMPLETION_DATE             AS Due_Date
  -- ,to_char(WO.PLANNED_START_DATE, 'MM-dd-yyyy hh:mm:ss')                  AS Create_DtTm
  ,WO.PLANNED_START_DATE AS Create_DtTm
  ,(
    select
      max(trunc(wot.LAST_UPDATE_DATE))
    from
      wie_operation_transactions wot
    where
      OP.WO_OPERATION_ID = wot.WO_OPERATION_ID) AS Last_Dttm
  , NULL                                        AS Cost_Elmnt
  ,EFF.SUB_BRAND_DESC                           AS ITEM_GROUP
  ,EICV.ITEM_CLASS_NAME                         AS FAMILY
  ,ESI.LONG_DESCRIPTION                         AS LONG_DESCRIPTION
FROM
  WIE_WORK_ORDERS_VL WO
  ,WIE_WO_OPERATIONS_VL OP
  ,work_centre work_cen
  ,WIE_WO_STATUSES_VL STATUS
  ,EGP_SYSTEM_ITEMS ESI
  ,INV_ORG_PARAMETERS IOP
  ,EGP_ITEM_CLASSES_VL EICV
  ,WO_LOT LOT
  ,ITEM_EFF EFF
  -- ,wie_operation_transactions wot
WHERE
  1                               =1
AND WO.WORK_ORDER_ID              = OP.WORK_ORDER_ID
AND OP.COUNT_POINT_OPERATION_FLAG = 'Y'
AND OP.WORK_CENTER_ID             = work_cen.WORK_CENTER_ID(+)
AND WO.INVENTORY_ITEM_ID          =ESI.INVENTORY_ITEM_ID
AND WO.ORGANIZATION_ID            =ESI.ORGANIZATION_ID
AND WO.ORGANIZATION_ID            =IOP.ORGANIZATION_ID
AND ESI.item_catalog_group_id     = EICV.item_class_id( +)
AND WO.WORK_ORDER_STATUS_ID       = STATUS.WO_STATUS_ID
AND WO.WORK_ORDER_ID              = LOT.WORK_ORDER_ID(    +)
AND ESI.INVENTORY_ITEM_ID         =EFF.INVENTORY_ITEM_ID( +)
  -- and OP.WO_OPERATION_ID        = wot.WO_OPERATION_ID(  +)
  -- and OP.WORK_ORDER_ID          = wot.WORK_ORDER_ID(    +)
  -- and OP.ORGANIZATION_ID        = wot.ORGANIZATION_ID(  +)
and STATUS.wo_status_name ='Released'
  -- AND WO.WORK_ORDER_NUMBER='MFG2-100118'
  -- AND WO.WORK_ORDER_NUMBER='MFG2-100096'
AND (
    (
      IOP.organization_code) IN (:P_organization_code)
  OR COALESCE (:P_organization_code,NULL) IS NULL )
AND (
    (
      WO.WORK_ORDER_NUMBER) IN (:P_WORK_ORDER_NUMBER)
  OR COALESCE (:P_WORK_ORDER_NUMBER,NULL) IS NULL )
AND (
    (
      TRUNC(WO.PLANNED_START_DATE) ) BETWEEN NVL(:P_WO_PLANNED_START_DATE_FROM, TRUNC(WO.PLANNED_START_DATE))
  AND NVL(:P_WO_PLANNED_START_DATE_TO, TRUNC(WO.PLANNED_START_DATE)) )
  order by WO.WORK_ORDER_NUMBER, LOT.LOT_NUMBER