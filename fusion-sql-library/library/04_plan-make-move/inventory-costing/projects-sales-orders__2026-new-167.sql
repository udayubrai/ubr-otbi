-- ============================================================
-- REPORT  : Projects Sales Orders (inventory-costing)
-- MODULE  : 04_plan-make-move / inventory-costing
-- TABLES  : EGP_SYSTEM_ITEMS, FND_LOOKUP_VALUES_VL, INV_MATERIAL_TXNS, INV_ORG_PARAMETERS, INV_SERIAL_NUMBERS
-- PARAMS  : :P_ITEM_NUMBER, :P_PLANT_NAME, :P_WO_NUMBER
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/new 167.sql (last saved 2026-11-13)
-- FAMILY  : none (single query)
-- TAGS    : projects, sales-orders
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
/*
*===========================================================================================================*
|                   			GSI Printed Shipping Label Report		                        	 		|
|-----------------------------------------------------------------------------------------------------------|
|                           		MODIFICATION LOG                                         		 		|
|-----------------------------------------------------------------------------------------------------------|
|   Date         		|   Author          |   Description                    						 		|
|---------------------  |------------------ |---------------------------------------------------------------|
| 8 Oct 2025    		| Uday Bhasker      | Initial Development as per FDD					 			|
*===========================================================================================================*
*/
SELECT
  ESI.ITEM_NUMBER   AS ITEM_NUMBER
  , ESI.DESCRIPTION AS ITEM_DESCRIPTION
  , (
    SELECT
      ISN.SERIAL_NUMBER
    FROM INV_SERIAL_NUMBERS ISN
    WHERE ISN.INVENTORY_ITEM_ID= ESI.INVENTORY_ITEM_ID
    AND ISN.LAST_TRANSACTION_ID IN
      (
        SELECT
          TRANSACTION_ID
        FROM INV_MATERIAL_TXNS IMT
        WHERE IMT.TRANSACTION_SOURCE_TYPE_ID = 5
        AND IMT.TRANSACTION_TYPE_ID          = 44
        AND WWO.ORGANIZATION_ID              = IMT.ORGANIZATION_ID
        AND WWO.WORK_ORDER_ID                = IMT.TRANSACTION_SOURCE_ID
        AND ROWNUM                           =1)) AS SERIAL_NUMBER
  , IOP.ORGANIZATION_CODE                         AS PLANT_NAME
  , WWO.WORK_ORDER_NUMBER                         AS WO_NUMBER
  , wwo.PJC_PROJECT_NUMBER                        AS PROJECT_NUMBER
  , STATUS.WO_STATUS_NAME                         AS WO_STATUS_NAME
  , usr_item_type.meaning                         AS user_item_type
FROM EGP_SYSTEM_ITEMS                             ESI
  , WIE_WORK_ORDERS_VL                            WWO
  , INV_ORG_PARAMETERS                            IOP
  , WIE_WO_STATUSES_VL                            STATUS
  , fnd_lookup_values_vl                          usr_item_type
  -- , WIE_WO_PRODUCT_SERIALS                        wwps
WHERE 1                      =1
AND ESI.INVENTORY_ITEM_ID    = WWO.INVENTORY_ITEM_ID
AND ESI.ORGANIZATION_ID      = WWO.ORGANIZATION_ID
AND WWO.ORGANIZATION_ID      = IOP.ORGANIZATION_ID
AND wwo.WORK_ORDER_STATUS_ID = STATUS.WO_STATUS_ID
  --AND STATUS.WO_STATUS_NAME     = 'Completed'
AND ESI.item_type             = usr_item_type.lookup_code
AND usr_item_type.lookup_type = 'EGP_ITEM_TYPE'
and usr_item_type.LOOKUP_CODE ='BOM'
  -- and wwo.WORK_ORDER_ID         = wwps.WORK_ORDER_ID(  +)
  -- and wwo.ORGANIZATION_ID       = wwps.ORGANIZATION_ID(+)
AND (
    IOP.ORGANIZATION_CODE IN (:P_PLANT_NAME)
    OR coalesce(:P_PLANT_NAME, NULL) IS NULL )
AND (
    WWO.WORK_ORDER_NUMBER IN (:P_WO_NUMBER)
    OR coalesce(:P_WO_NUMBER, NULL) IS NULL )
AND (
    ESI.ITEM_NUMBER IN (:P_ITEM_NUMBER)
    OR coalesce(:P_ITEM_NUMBER, NULL) IS NULL )
  -- AND (
  -- wwps.SERIAL_NUMBER IN (:P_SERIAL_NUMBER)
  -- OR coalesce(:P_SERIAL_NUMBER, NULL) IS NULL )
order by WO_NUMBER