-- ============================================================
-- REPORT  : Bursting Sales Orders (projects)
-- MODULE  : 05_projects / projects
-- TABLES  : FND_LOOKUP_VALUES_VL, INV_ORG_PARAMETERS, PJC_PROJECT_NUMBER
-- PARAMS  : :P_ITEM_NUMBER, :P_PLANT_NAME, :P_SERIAL_NUMBER, :P_WO_NUMBER
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/new 151.sql (last saved 2026-11-13)
-- FAMILY  : none (single query)
-- TAGS    : bursting, sales-orders
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
  '1'               AS "DELIVERY_KEY"
  , 'Print'         AS "TEMPLATE"
  , 'EN-US'         AS "LOCALE"
  , 'PDF'           AS "OUTPUT_FORMAT"
  , 'PRINT'         AS "DEL_CHANNEL"
  , 'Zebra Printer' AS "PARAMETER4"
  , 'true'                          AS "SAVE_OUTPUT"
  , 'GSI Printed Shipping Labels' AS "OUTPUT_NAME"
from (
    SELECT
      ESI.ITEM_NUMBER          AS ITEM_NUMBER
      , ESI.DESCRIPTION        AS ITEM_DESCRIPTION
      , wwps.SERIAL_NUMBER     AS SERIAL_NUMBER
      , IOP.ORGANIZATION_CODE  AS PLANT_NAME
      , WWO.WORK_ORDER_NUMBER  AS WO_NUMBER
      , wwo.PJC_PROJECT_NUMBER AS PROJECT_NUMBER
      , STATUS.WO_STATUS_NAME  AS WO_STATUS_NAME
      , usr_item_type.meaning  AS user_item_type
    FROM EGP_SYSTEM_ITEMS      ESI
      , WIE_WORK_ORDERS_VL     WWO
      , INV_ORG_PARAMETERS     IOP
      , WIE_WO_STATUSES_VL     STATUS
      , fnd_lookup_values_vl   usr_item_type
      , WIE_WO_PRODUCT_SERIALS wwps
    WHERE 1                       =1
    AND ESI.INVENTORY_ITEM_ID     = WWO.INVENTORY_ITEM_ID
    AND ESI.ORGANIZATION_ID       = WWO.ORGANIZATION_ID
    AND WWO.ORGANIZATION_ID       = IOP.ORGANIZATION_ID
    AND wwo.WORK_ORDER_STATUS_ID  = STATUS.WO_STATUS_ID
    AND STATUS.WO_STATUS_NAME     = 'Completed'
    AND ESI.item_type             = usr_item_type.lookup_code
    AND usr_item_type.lookup_type = 'EGP_ITEM_TYPE'
    and usr_item_type.LOOKUP_CODE ='BOM'
    and wwo.WORK_ORDER_ID         = wwps.WORK_ORDER_ID(  +)
    and wwo.ORGANIZATION_ID       = wwps.ORGANIZATION_ID(+)
    AND (
        IOP.ORGANIZATION_CODE IN (:P_PLANT_NAME)
        OR coalesce(:P_PLANT_NAME, NULL) IS NULL )
    AND (
        WWO.WORK_ORDER_NUMBER IN (:P_WO_NUMBER)
        OR coalesce(:P_WO_NUMBER, NULL) IS NULL )
    AND (
        ESI.ITEM_NUMBER IN (:P_ITEM_NUMBER)
        OR coalesce(:P_ITEM_NUMBER, NULL) IS NULL )
    AND (
        wwps.SERIAL_NUMBER IN (:P_SERIAL_NUMBER)
        OR coalesce(:P_SERIAL_NUMBER, NULL) IS NULL ))