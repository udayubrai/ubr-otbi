-- ============================================================
-- REPORT  : Sales Orders Items (inventory-costing)
-- MODULE  : 04_plan-make-move / inventory-costing
-- TABLES  : EGP_SYSTEM_ITEMS_VL, INV_ORG_PARAMETERS
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/new 145.sql (last saved 2026-11-13)
-- FAMILY  : none (single query)
-- TAGS    : sales-orders, items
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT DISTINCT
  ESI.ITEM_NUMBER
FROM EGP_SYSTEM_ITEMS_VL ESI
  , WIE_WORK_ORDERS_VL   WWO
WHERE 1                   =1
AND ESI.INVENTORY_ITEM_ID = WWO.INVENTORY_ITEM_ID
AND ESI.ORGANIZATION_ID   = WWO.ORGANIZATION_ID
ORDER BY 1
---------------------
SELECT DISTINCT
  WORK_ORDER_NUMBER
FROM WIE_WORK_ORDERS_VL
WHERE 1=1
ORDER BY 1
----------
SELECT DISTINCT
  IOP.ORGANIZATION_CODE
FROM INV_ORG_PARAMETERS IOP
  , WIE_WORK_ORDERS_VL  WWO
WHERE 1                 =1
AND WWO.ORGANIZATION_ID = IOP.ORGANIZATION_ID
ORDER BY 1