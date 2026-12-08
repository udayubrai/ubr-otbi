-- ============================================================
-- REPORT  : Projects Sales Orders (inventory-costing)
-- MODULE  : 04_plan-make-move / inventory-costing
-- TABLES  : EGP_SYSTEM_ITEMS, GL_CODE_COMBINATIONS, INV_EMPLOYEES_CURRENT_V, INV_ITEM_LOCATIONS, INV_MATERIAL_TXNS, INV_SECONDARY_INVENTORIES, INV_TXN_REQUEST_HEADERS, INV_TXN_REQUEST_LINES, INV_ZONES, PER_USERS
-- PARAMS  : :P_ORG_ID
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 518.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : projects, sales-orders
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
 SELECT
                     MMT.PICK_SLIP_NUMBER
                   , MTRH.REQUEST_NUMBER
                   , MTRH.MOVE_ORDER_TYPE
                   , MTRL.LINE_NUMBER
                   , MTRL.LINE_ID
                   , MTRL.TRANSACTION_SOURCE_TYPE_ID
                   , MMT.TRANSACTION_ID
                   , TO_NUMBER(NULL) PARENT_LINE_ID
                   , MMT.INVENTORY_ITEM_ID
                   , MSI.ITEM_NUMBER --null C_ITEM_FLEXDAT
                   , MSI.DESCRIPTION ITEM_DESCRIPTION
                   , MMT.REVISION
                   , MMT.SUBINVENTORY_CODE FR_SUBINV
                   , DECODE(MMT.LOCATOR_ID
                          , NULL, ''
                          , INV_PROJECT.GET_LOCSEGS(MMT.LOCATOR_ID, :P_ORG_ID)) FR_LOCATOR
                   , MMT.TRANSFER_SUBINVENTORY                                  TO_SUBINV
                   , DECODE(MMT.TRANSFER_LOCATOR_ID
                          , NULL, ''
                          , INV_PROJECT.GET_LOCSEGS(MMT.TRANSFER_LOCATOR_ID, :P_ORG_ID)) TO_LOCATOR
                   , MTRL.PJC_PROJECT_ID                                                 PROJECT_ID
                   , MTRL.PJC_TASK_ID                                                    TASK_ID
                   , DECODE(MMT.DISTRIBUTION_ACCOUNT_ID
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
                     END                                                AS REQUESTER
                   , MMT.TRANSACTION_REFERENCE                          REFERENCE
                   , MMT.TRANSACTION_UOM                                TRANSACTION_UOM
                   , INV_MO_PICK_SLIP.get_uom_name(MMT.TRANSACTION_UOM) UOM_NAME
                   , ABS(MMT.TRANSACTION_QUANTITY)                      TRANSACTION_QTY
                   , (
                            SELECT
                                   DROPPING_ORDER
                            FROM   INV_SECONDARY_INVENTORIES
                            WHERE  SECONDARY_INVENTORY_NAME = MMT.TRANSFER_SUBINVENTORY
                            AND    ORGANIZATION_ID          = MMT.ORGANIZATION_ID) SUB_DROPPING_ORDER
                   , (
                            SELECT
                                   DROPPING_ORDER
                            FROM   INV_ITEM_LOCATIONS
                            WHERE  INVENTORY_LOCATION_ID = MMT.TRANSFER_LOCATOR_ID
                            AND    ORGANIZATION_ID       = MMT.ORGANIZATION_ID) LOC_DROPPING_ORDER
                   , MMT.SECONDARY_UOM_CODE                                     SEC_UOM
                   , INV_MO_PICK_SLIP.get_uom_name(MMT.SECONDARY_UOM_CODE)      SEC_UOM_NAME
                   , ABS(MMT.SECONDARY_TRANSACTION_QUANTITY)                    SEC_TRANSACTION_QTY
                  
                   , INV_MO_PICK_SLIP.cf_sec_uomformula(MMT.INVENTORY_ITEM_ID, MMT.SECONDARY_UOM_CODE)                  CF_SEC_UOM
                   , INV_MO_PICK_SLIP.cf_sec_qtyformula(MMT.INVENTORY_ITEM_ID, ABS(MMT.SECONDARY_TRANSACTION_QUANTITY)) CF_SEC_QTY
                   , INV_MO_PICK_SLIP.cf_project_numberformula(MTRL.PJC_PROJECT_ID)                                     CF_PROJECT_NUMBER
                   , INV_MO_PICK_SLIP.cf_task_numberformula(MTRL.PJC_TASK_ID,MTRL.PJC_PROJECT_ID)                       CF_TASK_NUMBER
                   , INV_MO_PICK_SLIP.cf_so_infoformula(LINE_ID, MOVE_ORDER_TYPE)                                       CF_SO_INFO
                   , INV_MO_PICK_SLIP.CP_SO_ORDER_NUMBER_p                                                              CP_SO_ORDER_NUMBER
                   , INV_MO_PICK_SLIP.CP_SO_LINE_NUMBER_p                                                               CP_SO_LINE_NUMBER
                   , INV_MO_PICK_SLIP.CP_SO_DELIVERY_NAME_p                                                             CP_SO_DELIVERY_NAME
                   , INV_MO_PICK_SLIP.CP_WO_ORDER_NUMBER_P                                                              CP_WO_ORDER_NUMBER
                   , INV_MO_PICK_SLIP.CP_WO_OPERATION_SEQ_NUMBER_P                                                      CP_WO_OPERATION_SEQ_NUMBER
                   , INV_MO_PICK_SLIP.CP_WO_WORK_CENTER_CODE_P                                                          CP_WO_WORK_CENTER_CODE
                   , INV_MO_PICK_SLIP.CP_WO_WORK_AREA_CODE_P                                                            CP_WO_WORK_AREA_CODE
                   , 3                                                                                                  TASK_STATUS_ID --INV_PICK_SLIP_TASK_STATUS (1- UnAllocated, 2-Allocated, 3-Completed)
                   , INV_MO_PICK_SLIP.cf_task_statusformula(3)                                                          CF_TASK_STATUS
                   , MMT.PROJECT_ID                                                                                     INV_PROJECT_ID
                   , MMT.TASK_ID                                                                                        INV_TASK_ID
                   , INV_MO_PICK_SLIP.cf_project_numberformula(MMT.PROJECT_ID)                                          INV_PROJECT_NUMBER
                   , INV_MO_PICK_SLIP.cf_task_numberformula(MMT.TASK_ID, MMT.PROJECT_ID)                                INV_TASK_NUMBER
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
                       END) KANBAN_CARD_NUMBER
                   , MMT.ZONE_ID
                   , (
                       CASE
                       WHEN
                         MMT.ZONE_ID IS NULL
                       THEN
                         NULL
                       ELSE
                         (
                                SELECT
                                       ZONE_NAME
                                FROM   INV_ZONES IZ
                                WHERE  ZONE_ID = IZ.ZONE_ID)
                       END)                  AS ZONE_NAME
              FROM   INV_MATERIAL_TXNS       MMT --MTL_MATERIAL_TRANSACTIONS
                   , INV_TXN_REQUEST_HEADERS MTRH
                   , INV_TXN_REQUEST_LINES   MTRL
                   , EGP_SYSTEM_ITEMS        MSI
                   , GL_CODE_COMBINATIONS    GCC
                   , PER_USERS PER --FND_USER
                
              WHERE  MMT.ORGANIZATION_ID              = :P_ORG_ID
              AND    MMT.MOVE_ORDER_LINE_ID           = MTRL.LINE_ID
              AND    MTRL.HEADER_ID                   = MTRH.HEADER_ID
              AND    MSI.ORGANIZATION_ID              = MMT.ORGANIZATION_ID
              AND    MSI.INVENTORY_ITEM_ID            = MMT.INVENTORY_ITEM_ID
              AND    PER.USERNAME                     = MTRL.CREATED_BY
              AND    PER.ACTIVE_FLAG                  = 'Y'
              AND    GCC.CODE_COMBINATION_ID(+)       = MMT.DISTRIBUTION_ACCOUNT_ID
			  AND MSI.ITEM_NUMBER ='122.0002'
              -- AND    NVL(MMT.TRANSACTION_QUANTITY, 0) < 0