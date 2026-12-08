-- ============================================================
-- REPORT  : Projects Sales Orders (inventory-costing)
-- MODULE  : 04_plan-make-move / inventory-costing
-- TABLES  : EGP_SYSTEM_ITEMS_B, INV_TXN_REQUEST_HEADERS, INV_TXN_REQUEST_LINES, PER_USERS
-- PARAMS  : :P_ORG_ID
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 565.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : projects, sales-orders
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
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
   , INV_LOC_WMS_PUB.GET_LOCATOR_SEGMENTS(WOM.SUPPLY_LOCATOR_ID) FR_LOCATOR

   , NULL                                   TO_SUBINV
   , NULL                                   TO_LOCATOR

   , L.PJC_PROJECT_ID                       PROJECT_ID
   , L.PJC_TASK_ID                          TASK_ID

   , NULL                                   C_TO_ACCOUNT_FLEXDAT
   , PER.USERNAME                           REQUESTER
   , NULL                                   REFERENCE

   , WOM.UOM_CODE                           TRANSACTION_UOM
   , WOM.UOM_CODE                           UOM_NAME
   , WOM.REQUIRED_QUANTITY                  TRANSACTION_QTY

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

FROM
     INV_TXN_REQUEST_HEADERS H
   , INV_TXN_REQUEST_LINES   L
   , WIE_WORK_ORDERS_V       WO
   , WIE_WO_OPERATIONS_V     WWO
   , WIE_WO_OPERATION_MATERIALS_V WOM
   , EGP_SYSTEM_ITEMS_B      MSI
   , PER_USERS               PER

WHERE H.HEADER_ID                     = L.HEADER_ID
  AND L.SOURCE_LINE_ID                = WOM.WO_OPERATION_MATERIAL_ID
  AND WOM.WO_OPERATION_ID             = WWO.WO_OPERATION_ID
  AND WWO.WORK_ORDER_ID               = WO.WORK_ORDER_ID
  AND MSI.INVENTORY_ITEM_ID           = WOM.INVENTORY_ITEM_ID
  AND MSI.ORGANIZATION_ID             = H.ORGANIZATION_ID
  AND PER.USERNAME(+)                 = L.CREATED_BY

  AND H.ORGANIZATION_ID               = :P_ORG_ID
  AND WOM.SUPPLY_TYPE                 = 'BULK'

  /* Prevent duplicates */

 /*  AND NOT EXISTS (
        SELECT 1
          FROM INV_MATERIAL_TXNS MMT
         WHERE MMT.MOVE_ORDER_LINE_ID = L.LINE_ID
      )

  AND NOT EXISTS (
        SELECT 1
          FROM INV_MATERIAL_TXNS_TEMP MMTT
         WHERE MMTT.MOVE_ORDER_LINE_ID = L.LINE_ID
      )

  */