-- ============================================================
-- REPORT  : Sales Orders Projects (items)
-- MODULE  : 04_plan-make-move / items
-- TABLES  : EGP_SYSTEM_ITEMS, INV_ORG_PARAMETERS
-- PARAMS  : :P_ITEM_NUMBER, :P_PLANT_NAME, :P_SERIAL_NUMBER, :P_WO_NUMBER
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/new 144.sql (last saved 2026-11-13)
-- FAMILY  : none (single query)
-- TAGS    : sales-orders, projects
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
  ESI.ITEM_NUMBER         AS ITEM_NUMBER
  , ESI.DESCRIPTION       AS ITEM_DESCRIPTION
  , NULL                  AS SERIAL_NUMBER
  , IOP.ORGANIZATION_CODE AS PLANT_NAME
  , WWO.WORK_ORDER_NUMBER  AS WO_NUMBER
  , NULL                  AS PROJECT_NUMBER
FROM EGP_SYSTEM_ITEMS     ESI
  , WIE_WORK_ORDERS_VL    WWO
  , INV_ORG_PARAMETERS    IOP
WHERE 1                   =1
AND ESI.INVENTORY_ITEM_ID = WWO.INVENTORY_ITEM_ID
AND ESI.ORGANIZATION_ID   = WWO.ORGANIZATION_ID
AND WWO.ORGANIZATION_ID   = IOP.ORGANIZATION_ID
AND (
    IOP.ORGANIZATION_CODE IN (:P_PLANT_NAME)
    OR coalesce(:P_PLANT_NAME, NULL) IS NULL )
AND (
   WWO.WORK_ORDER_NUMBER IN (:P_WO_NUMBER)
    OR coalesce(:P_WO_NUMBER, NULL) IS NULL )
AND (
    ESI.ITEM_NUMBER  IN (:P_ITEM_NUMBER)
    OR coalesce(:P_ITEM_NUMBER, NULL) IS NULL )
AND (
    NULL IN (:P_SERIAL_NUMBER)
    OR coalesce(:P_SERIAL_NUMBER, NULL) IS NULL )