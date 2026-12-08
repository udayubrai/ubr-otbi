-- ============================================================
-- REPORT  : Sales Orders (items)
-- MODULE  : 04_plan-make-move / items
-- TABLES  : EGP_SYSTEM_ITEMS, INV_ORG_PARAMETERS
-- PARAMS  : :P_ORG, :P_PERIOD
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 630.sql (last saved 2026-11-13)
-- FAMILY  : none (single query)
-- TAGS    : sales-orders
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
         WWO.WORK_ORDER_NUMBER          WO_NO
       , WWS.WO_STATUS_NAME             WO_STATUS
       , WWOO.OUTPUT_TYPE               OUTPUT_TYPE
       , ESI.ITEM_NUMBER                ITEM_NUMBER
       , ESI.DESCRIPTION                ITEM_DESCRIPTION
       , NVL(WWOO.COMPLETED_QUANTITY,0) ACTUAL_QTY
       , ESI.PRIMARY_UOM_CODE           UOM
FROM     WIE_WORK_ORDERS_B              WWO
       , INV_ORG_PARAMETERS             IOP
       , WIE_WO_OPERATION_OUTPUTS       WWOO
       , EGP_SYSTEM_ITEMS               ESI
       , WIE_WO_STATUSES_VL             WWS
WHERE    1 = 1
         --AND TO_CHAR(WWO.CREATION_DATE,'Mon-YY','NLS_DATE_LANGUAGE = English')=:p_Period
AND      TO_CHAR(WWO.ACTUAL_START_DATE,'Mon-YY','NLS_DATE_LANGUAGE = English')=:p_Period
AND      WWO.ORGANIZATION_ID      = IOP.ORGANIZATION_ID
AND      WWO.WORK_ORDER_ID        = WWOO.WORK_ORDER_ID
AND      WWOO.OUTPUT_TYPE         = 'BY_PRODUCT'
AND      WWOO.INVENTORY_ITEM_ID   = ESI.INVENTORY_ITEM_ID
AND      WWOO.ORGANIZATION_ID     = ESI.ORGANIZATION_ID
AND      WWO.WORK_ORDER_STATUS_ID = WWS.WO_STATUS_ID
AND      IOP.ORGANIZATION_CODE =:P_ORG
ORDER BY 1