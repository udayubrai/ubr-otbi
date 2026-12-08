-- ============================================================
-- REPORT  : Projects Sales Orders (inventory-costing)
-- MODULE  : 04_plan-make-move / inventory-costing
-- TABLES  : EGP_SYSTEM_ITEMS, GL_CODE_COMBINATIONS, INV_EMPLOYEES_CURRENT_V, INV_ITEM_LOCATIONS, INV_SECONDARY_INVENTORIES, INV_TXN_REQUEST_HEADERS, INV_TXN_REQUEST_LINES, PER_USERS
-- PARAMS  : :P_ORG_ID
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 520.sql (last saved 2026-11-25)
-- FAMILY  : F352 (variant)
-- TAGS    : projects, sales-orders
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
 SELECT
                       MTRL.PICK_SLIP_NUMBER
                     , MTRH.REQUEST_NUMBER
                     , MTRH.MOVE_ORDER_TYPE
                     , MTRL.LINE_NUMBER
                     , MTRL.LINE_ID
                     , MTRL.TRANSACTION_SOURCE_TYPE_ID
                     , -99999          AS TRANSACTION_ID
                     , TO_NUMBER(NULL) PARENT_LINE_ID
                     , MTRL.INVENTORY_ITEM_ID
                     , MSI.ITEM_NUMBER --null C_ITEM_FLEXDAT
                     , MSI.DESCRIPTION
                     , MTRL.REVISION
                     , MTRL.FROM_SUBINVENTORY_CODE FR_SUBINV
                     , DECODE(MTRL.FROM_LOCATOR_ID
                            , NULL, ''
                            , INV_PROJECT.GET_LOCSEGS(MTRL.FROM_LOCATOR_ID, :P_ORG_ID)) FR_LOCATOR
                     , MTRL.TO_SUBINVENTORY_CODE                                        TO_SUBINV
                     , DECODE(MTRL.TO_LOCATOR_ID
                            , NULL, ''
                            , INV_PROJECT.GET_LOCSEGS(MTRL.TO_LOCATOR_ID, :P_ORG_ID)) TO_LOCATOR
                     , MTRL.PJC_PROJECT_ID                                            PROJECT_ID
                     , MTRL.PJC_TASK_ID                                               TAKS_ID
                     , DECODE(MTRL.TO_ACCOUNT_ID
                            , '', ''
                            , null) C_TO_ACCOUNT_FLEXDAT
                     ,
                       CASE
                       WHEN
                         MTRL.REQUESTER_ID IS NULL
                       THEN
                         PER.USERNAME
                       ELSE
                         (
                                SELECT
                                       GLOBAL_NAME
                                FROM   INV_EMPLOYEES_CURRENT_V
                                WHERE  PERSON_ID = MTRL.REQUESTER_ID
                                       AND ROWNUM<2)
                       END                                                         AS REQUESTER
                     , MTRL.REFERENCE_NAME                                         REFERENCE
                     , MTRL.UOM_CODE                                               TRANSACTION_UOM
                     , INV_MO_PICK_SLIP.get_uom_name(MTRL.UOM_CODE)                UOM_NAME
                     , ABS(NVL(MTRL.QUANTITY, 0) - NVL(MTRL.QUANTITY_DETAILED, 0)) TRANSACTION_QTY
                     , (
                              SELECT
                                     DROPPING_ORDER
                              FROM   INV_SECONDARY_INVENTORIES
                              WHERE  SECONDARY_INVENTORY_NAME = MTRL.TO_SUBINVENTORY_CODE
                              AND    ORGANIZATION_ID          = MTRL.ORGANIZATION_ID) SUB_DROPPING_ORDER
                     , (
                              SELECT
                                     DROPPING_ORDER
                              FROM   INV_ITEM_LOCATIONS
                              WHERE  INVENTORY_LOCATION_ID = MTRL.TO_LOCATOR_ID
                              AND    ORGANIZATION_ID       = MTRL.ORGANIZATION_ID)                     LOC_DROPPING_ORDER
                     , MTRL.SECONDARY_UOM_CODE                                                         SEC_UOM
                     , INV_MO_PICK_SLIP.get_uom_name(MTRL.SECONDARY_UOM_CODE)                          SEC_UOM_NAME
                     , ABS(NVL(MTRL.SECONDARY_QUANTITY, 0) - NVL(MTRL.SECONDARY_QUANTITY_DETAILED, 0)) SEC_TRANSACTION_QTY
                     
                     , INV_MO_PICK_SLIP.cf_sec_uomformula(MTRL.INVENTORY_ITEM_ID, MTRL.SECONDARY_UOM_CODE)                                                         CF_SEC_UOM
                     , INV_MO_PICK_SLIP.cf_sec_qtyformula(MTRL.INVENTORY_ITEM_ID, ABS(NVL(MTRL.SECONDARY_QUANTITY, 0) - NVL(MTRL.SECONDARY_QUANTITY_DETAILED, 0))) CF_SEC_QTY
                     , INV_MO_PICK_SLIP.cf_project_numberformula(MTRL.PJC_PROJECT_ID)                                                                              CF_PROJECT_NUMBER
                     , INV_MO_PICK_SLIP.cf_task_numberformula(MTRL.PJC_TASK_ID, MTRL.PJC_PROJECT_ID)                                                               CF_TASK_NUMBER
                     , INV_MO_PICK_SLIP.cf_so_infoformula(LINE_ID, MOVE_ORDER_TYPE)                                                                                CF_SO_INFO
                     , INV_MO_PICK_SLIP.CP_SO_ORDER_NUMBER_p                                                                                                       CP_SO_ORDER_NUMBER
                     , INV_MO_PICK_SLIP.CP_SO_LINE_NUMBER_p                                                                                                        CP_SO_LINE_NUMBER
                     , INV_MO_PICK_SLIP.CP_SO_DELIVERY_NAME_p                                                                                                      CP_SO_DELIVERY_NAME
                     , INV_MO_PICK_SLIP.CP_WO_ORDER_NUMBER_P                                                                                                       CP_WO_ORDER_NUMBER
                     , INV_MO_PICK_SLIP.CP_WO_OPERATION_SEQ_NUMBER_P                                                                                               CP_WO_OPERATION_SEQ_NUMBER
                     , INV_MO_PICK_SLIP.CP_WO_WORK_CENTER_CODE_P                                                                                                   CP_WO_WORK_CENTER_CODE
                     , INV_MO_PICK_SLIP.CP_WO_WORK_AREA_CODE_P                                                                                                     CP_WO_WORK_AREA_CODE
                     , 1                                                                                                                                           TASK_STATUS_ID --INV_PICK_SLIP_TASK_STATUS (1- UnAllocated, 2-Allocated, 3-Completed)
                     , INV_MO_PICK_SLIP.cf_task_statusformula(1)                                                                                                   CF_TASK_STATUS
                     , MTRL.PROJECT_ID                                                                                                                             INV_PROJECT_ID
                     , MTRL.TASK_ID                                                                                                                                INV_TASK_ID
                     , INV_MO_PICK_SLIP.cf_project_numberformula(MTRL.PROJECT_ID)                                                                                  INV_PROJECT_NUMBER
                     , INV_MO_PICK_SLIP.cf_task_numberformula(MTRL.TASK_ID, MTRL.PROJECT_ID)                                                                       INV_TASK_NUMBER
                     , (
                         CASE
                         WHEN
                           MTRL.kanban_card_id IS NULL
                         THEN
                           NULL
                         ELSE
                           (
                                  SELECT
                                         kanban_card_number
                                  FROM   wis_kanban_cards wkc
                                  WHERE  kanban_card_id = MTRL.kanban_card_id)
                         END)                  KANBAN_CARD_NUMBER
                     , NULL                    AS ZONE_ID
                     , NULL                    AS ZONE_NAME
              FROM     INV_TXN_REQUEST_HEADERS MTRH
                     , INV_TXN_REQUEST_LINES   MTRL
                     , EGP_SYSTEM_ITEMS        MSI
                     , PER_USERS               PER --FND_USER
                     , GL_CODE_COMBINATIONS GCC
                      
              WHERE    MTRL.ORGANIZATION_ID  = :P_ORG_ID
              AND      MTRL.HEADER_ID        = MTRH.HEADER_ID
              AND      MSI.INVENTORY_ITEM_ID = MTRL.INVENTORY_ITEM_ID
              AND      MSI.ORGANIZATION_ID   = MTRL.ORGANIZATION_ID
              AND      PER.USERNAME          = MTRL.CREATED_BY --FND.USER_ID
              AND      PER.ACTIVE_FLAG       = 'Y'
              AND      NVL(MTRL.QUANTITY, 0) > NVL(MTRL.QUANTITY_DETAILED, 0)
              AND      MTRL.LINE_STATUS IN (3
                                          , 7, 5)
              AND      MTRL.TO_ACCOUNT_ID = GCC.CODE_COMBINATION_ID(+)
			  AND MSI.ITEM_NUMBER ='122.0002'