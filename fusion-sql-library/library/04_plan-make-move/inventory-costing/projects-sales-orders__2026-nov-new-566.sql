-- ============================================================
-- REPORT  : Projects Sales Orders (inventory-costing)
-- MODULE  : 04_plan-make-move / inventory-costing
-- TABLES  : EGP_SYSTEM_ITEMS_VL, INV_MATERIAL_TXNS, INV_MATERIAL_TXNS_TEMP, INV_TXN_REQUEST_HEADERS, INV_TXN_REQUEST_LINES
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 566.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : projects, sales-orders
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================

/* WORK ORDER BULK SUPPLY LINES – 26A FINAL SAFE VERSION */

SELECT
     NULL                                   PICK_SLIP_NUMBER
   , H.REQUEST_NUMBER                       REQUEST_NUMBER
   , H.MOVE_ORDER_TYPE                      MOVE_ORDER_TYPE
   , L.LINE_NUMBER                          LINE_NUMBER
   , L.LINE_ID                              LINE_ID
   , L.TRANSACTION_SOURCE_TYPE_ID           TRANSACTION_SOURCE_TYPE_ID
   , WOM.WO_OPERATION_MATERIAL_ID           TRANSACTION_ID
   , NULL                                   PARENT_LINE_ID

   , WOM.INVENTORY_ITEM_ID                  INVENTORY_ITEM_ID
   , MSI.ITEM_NUMBER                        ITEM_NUMBER
   , MSI.DESCRIPTION                        ITEM_DESCRIPTION
   , NULL                                   REVISION

   , WOM.SUPPLY_SUBINVENTORY                FR_SUBINV
   -- , LOC.SEGMENT1                           FR_LOCATOR

   , NULL                                   TO_SUBINV
   , NULL                                   TO_LOCATOR

   , L.PJC_PROJECT_ID                       PROJECT_ID
   , L.PJC_TASK_ID                          TASK_ID

   , NULL                                   C_TO_ACCOUNT_FLEXDAT
   , NULL                          REQUESTER
   , NULL                                   REFERENCE

   , WOM.UOM_CODE                           TRANSACTION_UOM
   , WOM.UOM_CODE                           UOM_NAME
   , WOM.QUANTITY                           TRANSACTION_QTY

   , NULL                                   SUB_DROPPING_ORDER
   , NULL                                   LOC_DROPPING_ORDER

   , NULL                                   SEC_UOM
   , NULL                                   SEC_UOM_NAME
   , NULL                                   SEC_TRANSACTION_QTY

   , NULL                                   CF_TO_ACCOUNT
   , NULL                                   CF_SEC_UOM
   , NULL                                   CF_SEC_QTY

   , NULL                                   CF_PROJECT_NUMBER
   , NULL                                   CF_TASK_NUMBER
   , NULL                                   CF_SO_INFO
   , NULL                                   CP_SO_ORDER_NUMBER
   , NULL                                   CP_SO_LINE_NUMBER
   , NULL                                   CP_SO_DELIVERY_NAME
   , WO.WORK_ORDER_NUMBER                   CP_WO_ORDER_NUMBER
   , NULL                                   CP_WO_OPERATION_SEQ_NUMBER
   , NULL                                   CP_WO_WORK_CENTER_CODE
   , NULL                                   CP_WO_WORK_AREA_CODE

   , 1                                      TASK_STATUS_ID
   , 'Open'                                 CF_TASK_STATUS

   , NULL                                   INV_PROJECT_ID
   , NULL                                   INV_TASK_ID
   , NULL                                   INV_PROJECT_NUMBER
   , NULL                                   INV_TASK_NUMBER
   , NULL                                   KANBAN_CARD_NUMBER
   , NULL                                   ZONE_ID
   , NULL                                   ZONE_NAME
  ,  WOM.SUPPLY_TYPE

FROM
     INV_TXN_REQUEST_HEADERS H
   , INV_TXN_REQUEST_LINES   L
   , INV_MATERIAL_TXNS_TEMP  MMTT
   , WIE_WORK_ORDERS_V       WO
   , WIE_WO_OPERATIONS_V     WWO
   , WIE_WO_OPERATION_MATERIALS_V WOM
   , EGP_SYSTEM_ITEMS_vl      MSI
   -- , INV_ITEM_LOCATIONS      LOC
  

WHERE H.HEADER_ID                 = L.HEADER_ID
  AND L.LINE_ID                   = MMTT.MOVE_ORDER_LINE_ID
  AND MMTT.TRANSACTION_SOURCE_ID  = WO.WORK_ORDER_ID
  AND WO.WORK_ORDER_ID            = WWO.WORK_ORDER_ID
  AND WWO.WO_OPERATION_ID         = WOM.WO_OPERATION_ID
  AND WOM.SUPPLY_TYPE             = '4'
  AND MSI.INVENTORY_ITEM_ID       = WOM.INVENTORY_ITEM_ID
  AND MSI.ORGANIZATION_ID         = H.ORGANIZATION_ID
  -- AND LOC.INVENTORY_LOCATION_ID(+) = WOM.SUPPLY_LOCATOR_ID

  -- AND H.ORGANIZATION_ID           = :P_ORG_ID
  AND wo.WORK_ORDER_NUMBER='1045'
  AND msi.item_number='122.0002'

  /* Avoid duplicates if already completed */

  AND NOT EXISTS (
        SELECT 1
          FROM INV_MATERIAL_TXNS MMT
         WHERE MMT.MOVE_ORDER_LINE_ID = L.LINE_ID
      )