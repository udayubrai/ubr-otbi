-- ============================================================
-- REPORT  : Query (inventory-costing)
-- MODULE  : 04_plan-make-move / inventory-costing
-- TABLES  : INV_MATERIAL_TXNS, INV_SERIAL_NUMBERS
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/new 172.sql (last saved 2026-11-13)
-- FAMILY  : none (single query)
-- TAGS    : query
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
  SERIAL_NUMBER
FROM INV_SERIAL_NUMBERS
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
    AND ROWNUM                           =1)