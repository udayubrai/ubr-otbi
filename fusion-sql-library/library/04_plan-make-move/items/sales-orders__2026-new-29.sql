-- ============================================================
-- REPORT  : Sales Orders (items)
-- MODULE  : 04_plan-make-move / items
-- TABLES  : EGP_SYSTEM_ITEMS, FND_LOOKUP_VALUES_VL, FND_LOOKUPS, INV_ORG_PARAMETERS, INV_UNITS_OF_MEASURE_VL
-- PARAMS  : :P_FROM_WO_DATE, :P_FROM_WO_NUM, :P_ORGANIZATION_CODE, :P_TO_WO_DATE, :P_TO_WO_NUM, :P_WO_STATUS_NAME
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/new 29.sql (last saved 2026-11-13)
-- FAMILY  : none (single query)
-- TAGS    : sales-orders
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
/*
*===================================================================================================*
|                   			Work Order Traveller Report                        			 		 |
|--------------------------------------------------------------------------------------------------- |
|                           		MODIFICATION LOG                                         		 |
|--------------------------------------------------------------------------------------------------- |
|   Date         		|   Author          |   Description                    						 |
|--------------------- |------------------ |-------------------------------------------------------- |
| 04 Aug 2025    		| Uday Bhasker      | Creation of the report as per the initial discussion	 |
*===================================================================================================*
*/
SELECT
  IOP.ORGANIZATION_CODE AS BRANCH_PLANT
  , WO.WORK_ORDER_NUMBER AS WORK_ORDER_NUMBER
  , WO.WORK_ORDER_DESCRIPTION AS ROUTING
  , TO_CHAR(WO.PLANNED_START_DATE , 'MM/DD/YYYY', 'NLS_DATE_LANGUAGE =ENGLISH') AS MFG_DATE
  , WO.WORK_ORDER_TYPE AS WORK_ORDER_TYPE
  , WO.PLANNED_START_QUANTITY AS WO_QUANTITY
  , WO.UOM_CODE AS WO_UOM
  , WWDV.WORK_DEF_NAME AS WORK_DEFINITION_NAME
  , OP.OPERATION_SEQ_NUMBER AS OPERATION_SEQ_NUMBER
  , usr_item_type.meaning AS USER_ITEM_TYPE
  , ESI_Comp.ITEM_NUMBER AS COMPONENT
  , ESI_Comp.DESCRIPTION AS DESCRIPTION
  , nvl(OP_ITEMS.QUANTITY,0) AS BOM_CPNB
  , OP_ITEMS.QUANTITY_PER_PRODUCT AS QUANTITY_PER_PRODUCT
  , OP_ITEMS.UOM_CODE AS UOM
  , NVL(OP.SCRAPPED_QUANTITY,0) AS SCRAPPED_QUANTITY
  , WO.COMPLETED_QUANTITY AS COMPLETED_QUANTITY
  , ROUND((WO.PLANNED_START_QUANTITY *OP_ITEMS.QUANTITY),2) AS TOTAL_REQ_QTY
  , ESI.ITEM_NUMBER AS PRODUCTION_ITEM
  , REPLACE(REPLACE(ESI.DESCRIPTION,CHR(13),''),CHR(10),'') AS PRODUCTION_ITEM_DESCRIPTION
  , STATUS.WO_STATUS_NAME AS WO_STATUS_NAME
  , ROUND((NVL(OP.SCRAPPED_QUANTITY,0)/DECODE((NVL(OP.SCRAPPED_QUANTITY,0)+NVL(WO.COMPLETED_QUANTITY,0))
                                              , 0,1)) *100,2) AS SCRAPPED_PER
  , NULL AS TURBOLIZE
  , NULL AS ALLERGENS
  , NULL AS PALLET_PATTERN
  , NULL AS MANUFACTURING_INSTRUCTIONS
  , NULL AS CODING_INSTRUCTIONS
  , NULL AS CODING_INSTRUCTUIONS
  , (
    SELECT
      meaning
    FROM fnd_lookups
    WHERE lookup_type = 'ORA_WIE_WO_TYPE'
    and lookup_code= WO.WORK_ORDER_TYPE ) AS WORK_ORDER_TYPE_MEANING
  , (
    SELECT
      IUOM.UNIT_OF_MEASURE
    FROM INV_UNITS_OF_MEASURE_VL IUOM
    WHERE WO.UOM_CODE = IUOM.UOM_CODE ) AS WO_UOM_CODE
  , (
    SELECT
      LU.MEANING
    FROM FND_LOOKUPS LU
    WHERE LU.LOOKUP_TYPE ='EGP_BOM_BASIS_TYPE'
    AND LU.LOOKUP_CODE = OP_ITEMS.BASIS_TYPE ) AS FIXED_VAR
FROM WIE_WORK_ORDERS_VL WO
  , INV_ORG_PARAMETERS IOP
  , WIS_WORK_DEFINITIONS_V WWDV
  , WIE_WO_OPERATIONS_VL OP
  , WIE_WO_OPERATION_MATERIALS OP_ITEMS
  , EGP_SYSTEM_ITEMS ESI_COMP
  , fnd_lookup_values_vl usr_item_type
  , EGP_SYSTEM_ITEMS ESI
  , WIE_WO_STATUSES_VL STATUS
  -- , WIS_WD_VERSIONS WWV
WHERE 1 =1
AND WO.ORGANIZATION_ID =IOP.ORGANIZATION_ID
AND WO.WORK_DEFINITION_ID = WWDV.WORK_DEFINITION_ID(+)
  -- AND WWDV.WORK_DEFINITION_ID = WWV.WORK_DEFINITION_ID
AND WO.WORK_ORDER_ID = OP.WORK_ORDER_ID
AND OP.WO_OPERATION_ID = OP_ITEMS.WO_OPERATION_ID
AND OP_ITEMS.ORGANIZATION_ID = ESI_COMP.ORGANIZATION_ID
AND OP_ITEMS.INVENTORY_ITEM_ID = ESI_COMP.INVENTORY_ITEM_ID
AND ESI_COMP.item_type = usr_item_type.lookup_code (+)
AND usr_item_type.lookup_type ( +) = 'EGP_ITEM_TYPE'
AND WO.INVENTORY_ITEM_ID =ESI.INVENTORY_ITEM_ID
AND WO.ORGANIZATION_ID =ESI.ORGANIZATION_ID
AND WO.WORK_ORDER_STATUS_ID = STATUS.WO_STATUS_ID
AND WO.WORK_ORDER_NUMBER ='1000'
AND IOP.ORGANIZATION_CODE ='KY110'
AND (
    (
      IOP.ORGANIZATION_CODE) IN ( :P_ORGANIZATION_CODE)
    OR COALESCE (:P_ORGANIZATION_CODE,NULL) IS NULL )
AND (
    (
      trunc(WO.PLANNED_START_DATE)) BETWEEN nvl(:P_FROM_WO_DATE, trunc(WO.PLANNED_START_DATE)) AND nvl(:P_TO_WO_DATE, trunc(WO.PLANNED_START_DATE))
    OR WO.PLANNED_START_DATE IS NULL )
AND (
    (
      :P_FROM_WO_NUM IS NULL )
    OR WO.WORK_ORDER_NUMBER BETWEEN nvl(:P_FROM_WO_NUM,WO.WORK_ORDER_NUMBER) AND nvl(:P_TO_WO_NUM,WO.WORK_ORDER_NUMBER) )
AND (
    (
      STATUS.WO_STATUS_NAME ) IN ( :P_WO_STATUS_NAME)
    OR COALESCE (:P_WO_STATUS_NAME,NULL) IS NULL )