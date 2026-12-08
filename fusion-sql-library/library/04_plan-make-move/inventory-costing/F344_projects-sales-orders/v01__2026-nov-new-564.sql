-- ============================================================
-- REPORT  : Projects Sales Orders (inventory-costing)
-- MODULE  : 04_plan-make-move / inventory-costing
-- TABLES  : EGP_SYSTEM_ITEMS, GL_CODE_COMBINATIONS, INV_EMPLOYEES_CURRENT_V, INV_ITEM_LOCATIONS, INV_MATERIAL_TXNS, INV_MATERIAL_TXNS_TEMP, INV_SECONDARY_INVENTORIES, INV_TXN_REQUEST_HEADERS, INV_TXN_REQUEST_LINES, INV_ZONES, PER_USERS
-- PARAMS  : :P_ORG_ID
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 564.sql (last saved 2026-11-25)
-- FAMILY  : F344 (variant)
-- TAGS    : projects, sales-orders
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
select
       *
from   (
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
                   , DECODE(MMT.DISTRIBUTION_ACCOUNT_ID
                          , '', ''
                          ,
                            &CF_TO_ACCOUNT)                                                                             CF_TO_ACCOUNT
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
                     &P_FROM_MMT
              WHERE  MMT.ORGANIZATION_ID              = :P_ORG_ID
              AND    MMT.MOVE_ORDER_LINE_ID           = MTRL.LINE_ID
              AND    MTRL.HEADER_ID                   = MTRH.HEADER_ID
              AND    MSI.ORGANIZATION_ID              = MMT.ORGANIZATION_ID
              AND    MSI.INVENTORY_ITEM_ID            = MMT.INVENTORY_ITEM_ID
              AND    PER.USERNAME                     = MTRL.CREATED_BY
              AND    PER.ACTIVE_FLAG                  = 'Y'
              AND    GCC.CODE_COMBINATION_ID(+)       = MMT.DISTRIBUTION_ACCOUNT_ID
              AND    NVL(MMT.TRANSACTION_QUANTITY, 0) < 0
              AND
                     &P_WHERE_MMT
              
              UNION ALL
              
              SELECT
                     (
                            SELECT
                                   PICK_SLIP_NUMBER
                            FROM   INV_MATERIAL_TXNS_TEMP
                            WHERE  TRANSACTION_TEMP_ID = NVL(MMTT.PARENT_LINE_ID, MMTT.TRANSACTION_TEMP_ID) )PICK_SLIP_NUMBER
                   , MTRH.REQUEST_NUMBER
                   , MTRH.MOVE_ORDER_TYPE
                   , MTRL.LINE_NUMBER
                   , MTRL.LINE_ID
                   , MTRL.TRANSACTION_SOURCE_TYPE_ID
                   , MMTT.TRANSACTION_TEMP_ID TRANSACTION_ID
                   , MMTT.PARENT_LINE_ID
                   , MMTT.INVENTORY_ITEM_ID
                   , MSI.ITEM_NUMBER --null C_ITEM_FLEXDAT
                   , MSI.DESCRIPTION ITEM_DESCRIPTION
                   , MMTT.REVISION
                   , MMTT.SUBINVENTORY_CODE FR_SUBINV
                   , DECODE(MMTT.LOCATOR_ID
                          , NULL, ''
                          , INV_PROJECT.GET_LOCSEGS(MMTT.LOCATOR_ID, :P_ORG_ID)) FR_LOCATOR
                   , MMTT.TRANSFER_SUBINVENTORY                                  TO_SUBINV
                   , DECODE(MMTT.TRANSFER_TO_LOCATION
                          , NULL, ''
                          , INV_PROJECT.GET_LOCSEGS(MMTT.TRANSFER_TO_LOCATION, :P_ORG_ID)) TO_LOCATOR
                   , MTRL.PJC_PROJECT_ID                                                   PROJECT_ID
                   , MTRL.PJC_TASK_ID                                                      TAKS_ID
                   , DECODE(MMTT.DISTRIBUTION_ACCOUNT_ID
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
                     END                                                 AS REQUESTER
                   , MMTT.TRANSACTION_REFERENCE                          REFERENCE
                   , MMTT.TRANSACTION_UOM                                TRANSACTION_UOM
                   , INV_MO_PICK_SLIP.get_uom_name(MMTT.TRANSACTION_UOM) UOM_NAME
                   , ABS(MMTT.TRANSACTION_QUANTITY)                      TRANSACTION_QTY
                   , (
                            SELECT
                                   DROPPING_ORDER
                            FROM   INV_SECONDARY_INVENTORIES
                            WHERE  SECONDARY_INVENTORY_NAME = MMTT.TRANSFER_SUBINVENTORY
                            AND    ORGANIZATION_ID          = MMTT.ORGANIZATION_ID) SUB_DROPPING_ORDER
                   , (
                            SELECT
                                   DROPPING_ORDER
                            FROM   INV_ITEM_LOCATIONS
                            WHERE  INVENTORY_LOCATION_ID = MMTT.TRANSFER_TO_LOCATION
                            AND    ORGANIZATION_ID       = MMTT.ORGANIZATION_ID) LOC_DROPPING_ORDER
                   , MMTT.SECONDARY_UOM_CODE                                     SEC_UOM
                   , INV_MO_PICK_SLIP.get_uom_name(MMTT.SECONDARY_UOM_CODE)      SEC_UOM_NAME
                   , ABS(MMTT.SECONDARY_TRANSACTION_QUANTITY)                    SEC_TRANSACTION_QTY
                   , DECODE(MMTT.DISTRIBUTION_ACCOUNT_ID
                          , '', ''
                          ,
                            &CF_TO_ACCOUNT)                                                                               CF_TO_ACCOUNT
                   , INV_MO_PICK_SLIP.cf_sec_uomformula(MMTT.INVENTORY_ITEM_ID, MMTT.SECONDARY_UOM_CODE)                  CF_SEC_UOM
                   , INV_MO_PICK_SLIP.cf_sec_qtyformula(MMTT.INVENTORY_ITEM_ID, ABS(MMTT.SECONDARY_TRANSACTION_QUANTITY)) CF_SEC_QTY
                   , INV_MO_PICK_SLIP.cf_project_numberformula(MTRL.PJC_PROJECT_ID)                                       CF_PROJECT_NUMBER
                   , INV_MO_PICK_SLIP.cf_task_numberformula(MTRL.PJC_TASK_ID, MTRL.PJC_PROJECT_ID)                        CF_TASK_NUMBER
                   , INV_MO_PICK_SLIP.cf_so_infoformula(MTRL.LINE_ID, MTRH.MOVE_ORDER_TYPE)                               CF_SO_INFO
                   , INV_MO_PICK_SLIP.CP_SO_ORDER_NUMBER_p                                                                CP_SO_ORDER_NUMBER
                   , INV_MO_PICK_SLIP.CP_SO_LINE_NUMBER_p                                                                 CP_SO_LINE_NUMBER
                   , INV_MO_PICK_SLIP.CP_SO_DELIVERY_NAME_p                                                               CP_SO_DELIVERY_NAME
                   , INV_MO_PICK_SLIP.CP_WO_ORDER_NUMBER_P                                                                CP_WO_ORDER_NUMBER
                   , INV_MO_PICK_SLIP.CP_WO_OPERATION_SEQ_NUMBER_P                                                        CP_WO_OPERATION_SEQ_NUMBER
                   , INV_MO_PICK_SLIP.CP_WO_WORK_CENTER_CODE_P                                                            CP_WO_WORK_CENTER_CODE
                   , INV_MO_PICK_SLIP.CP_WO_WORK_AREA_CODE_P                                                              CP_WO_WORK_AREA_CODE
                   , 2                                                                                                    TASK_STATUS_ID --INV_PICK_SLIP_TASK_STATUS (1- UnAllocated, 2-Allocated, 3-Completed)
                   , INV_MO_PICK_SLIP.cf_task_statusformula(2)                                                            CF_TASK_STATUS
                   , MMTT.PROJECT_ID                                                                                      INV_PROJECT_ID
                   , MMTT.TASK_ID                                                                                         INV_TASK_ID
                   , INV_MO_PICK_SLIP.cf_project_numberformula(MMTT.PROJECT_ID)                                           INV_PROJECT_NUMBER
                   , INV_MO_PICK_SLIP.cf_task_numberformula(MMTT.TASK_ID, MMTT.PROJECT_ID)                                INV_TASK_NUMBER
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
                   , MMTT.ZONE_ID
                   , (
                       CASE
                       WHEN
                         MMTT.ZONE_ID IS NULL
                       THEN
                         NULL
                       ELSE
                         (
                                SELECT
                                       ZONE_NAME
                                FROM   INV_ZONES IZ
                                WHERE  MMTT.ZONE_ID = IZ.ZONE_ID)
                       END)                  AS ZONE_NAME
              FROM   INV_MATERIAL_TXNS_TEMP  MMTT
                   , INV_TXN_REQUEST_HEADERS MTRH
                   , INV_TXN_REQUEST_LINES   MTRL
                   , EGP_SYSTEM_ITEMS        MSI
                   , GL_CODE_COMBINATIONS    GCC
                   , PER_USERS               PER --FND_USER
              WHERE  MMTT.ORGANIZATION_ID              = :P_ORG_ID
              AND    MTRL.LINE_ID                      = MMTT.MOVE_ORDER_LINE_ID
              AND    MTRL.HEADER_ID                    = MTRH.HEADER_ID
              AND    MSI.INVENTORY_ITEM_ID             = MMTT.INVENTORY_ITEM_ID
              AND    MSI.ORGANIZATION_ID               = MMTT.ORGANIZATION_ID
              AND    GCC.CODE_COMBINATION_ID(+)        = MMTT.DISTRIBUTION_ACCOUNT_ID
              AND    PER.USERNAME                      = MTRL.CREATED_BY --FND.USER_ID
              AND    PER.ACTIVE_FLAG                   = 'Y'
              AND    NVL(MMTT.TRANSACTION_QUANTITY, 0) > 0
              AND    NOT EXISTS
                     (
                            SELECT
                                   1
                            FROM   INV_MATERIAL_TXNS_TEMP
                            WHERE  PARENT_LINE_ID = MMTT.TRANSACTION_TEMP_ID)
              AND    NVL(MMTT.PARENT_LINE_ID, MMTT.TRANSACTION_TEMP_ID) IN
                     (
                            SELECT
                                   NVL(MMTT.PARENT_LINE_ID, MMTT.TRANSACTION_TEMP_ID)
                            FROM   INV_MATERIAL_TXNS_TEMP MMTT
                                 , INV_TXN_REQUEST_LINES  MTRL
                                 , INV_TXN_REQUEST_HEADERS MTRH
                                   &P_FROM_MMTT
                            WHERE  MMTT.ORGANIZATION_ID = :P_ORG_ID
                            AND    MTRL.LINE_ID         = MMTT.MOVE_ORDER_LINE_ID
                            AND    MTRH.HEADER_ID       = MTRL.HEADER_ID
                            AND
                                   &P_WHERE_MMTT )
              
              UNION ALL
              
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
                     , DECODE(MTRL.TO_ACCOUNT_ID
                            , '', ''
                            ,
                              &CF_TO_ACCOUNT)                                                                                                                      CF_TO_ACCOUNT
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
                       &P_FROM_MTRL
              WHERE    MTRL.ORGANIZATION_ID  = :P_ORG_ID
              AND      MTRL.HEADER_ID        = MTRH.HEADER_ID
              AND      MSI.INVENTORY_ITEM_ID = MTRL.INVENTORY_ITEM_ID
              AND      MSI.ORGANIZATION_ID   = MTRL.ORGANIZATION_ID
              AND      PER.USERNAME          = MTRL.CREATED_BY --FND.USER_ID
              AND      PER.ACTIVE_FLAG       = 'Y'
              AND      NVL(MTRL.QUANTITY, 0) > NVL(MTRL.QUANTITY_DETAILED, 0)
              AND      MTRL.LINE_STATUS IN (3
                                          , 7,5)
              AND      MTRL.TO_ACCOUNT_ID = GCC.CODE_COMBINATION_ID(+)
              AND
                       &P_WHERE_MTRL
              ORDER BY 1
                     , 8
                     , 29
                     , 30
                     , 27
                     , 28
                     , 2
                     , 3
                     , 4
                     , 5
                     , 6
                     , 7
                     , 9
                     , 31
                     , 11
                     , 12
                     , 13
                     , 14
                     , 15
                     , 16
                     , 17
                     , 18
                     , 32
                     , 20
                     , 21
                     , 22
                     , 23
              
              UNION ALL
              /* WORK ORDER BULK SUPPLY LINES — NOT PRESENT IN MMT/MMTT */
              SELECT
                     NULL PICK_SLIP_NUMBER
                   , MTRH.REQUEST_NUMBER
                   , MTRH.MOVE_ORDER_TYPE
                   , MTRL.LINE_NUMBER
                   , MTRL.LINE_ID
                   , MTRL.TRANSACTION_SOURCE_TYPE_ID
                   , WOM.WORK_ORDER_MATERIAL_ID TRANSACTION_ID
                   , NULL                       PARENT_LINE_ID
                   , WOM.INVENTORY_ITEM_ID
                   , MSI.ITEM_NUMBER
                   , MSI.DESCRIPTION         ITEM_DESCRIPTION
                   , NULL                    REVISION
                   , WOM.SUPPLY_SUBINVENTORY FR_SUBINV
                   , DECODE(WOM.SUPPLY_LOCATOR_ID
                          , NULL, ''
                          , INV_PROJECT.GET_LOCSEGS(WOM.SUPPLY_LOCATOR_ID, :P_ORG_ID)) FR_LOCATOR
                   , NULL                                                              TO_SUBINV
                   , NULL                                                              TO_LOCATOR
                   , MTRL.PJC_PROJECT_ID                                               PROJECT_ID
                   , MTRL.PJC_TASK_ID                                                  TASK_ID
                   , NULL                                                              C_TO_ACCOUNT_FLEXDAT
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
                              WHERE  PERSON_ID  = MTRL.REQUESTER_ID
                                     AND ROWNUM < 2)
                     END                                                                           REQUESTER
                   , NULL                                                                          REFERENCE
                   , WOM.UOM_CODE                                                                  TRANSACTION_UOM
                   , INV_MO_PICK_SLIP.get_uom_name(WOM.UOM_CODE)                                   UOM_NAME
                   , WOM.REQUIRED_QUANTITY                                                         TRANSACTION_QTY
                   , NULL                                                                          SUB_DROPPING_ORDER
                   , NULL                                                                          LOC_DROPPING_ORDER
                   , NULL                                                                          SEC_UOM
                   , NULL                                                                          SEC_UOM_NAME
                   , NULL                                                                          SEC_TRANSACTION_QTY
                   , NULL                                                                          CF_TO_ACCOUNT
                   , NULL                                                                          CF_SEC_UOM
                   , NULL                                                                          CF_SEC_QTY
                   , INV_MO_PICK_SLIP.cf_project_numberformula(MTRL.PJC_PROJECT_ID)                CF_PROJECT_NUMBER
                   , INV_MO_PICK_SLIP.cf_task_numberformula(MTRL.PJC_TASK_ID, MTRL.PJC_PROJECT_ID) CF_TASK_NUMBER
                   , INV_MO_PICK_SLIP.cf_so_infoformula(MTRL.LINE_ID, MTRH.MOVE_ORDER_TYPE)        CF_SO_INFO
                   , NULL                                                                          CP_SO_ORDER_NUMBER
                   , NULL                                                                          CP_SO_LINE_NUMBER
                   , NULL                                                                          CP_SO_DELIVERY_NAME
                   , WO.WORK_ORDER_NUMBER                                                          CP_WO_ORDER_NUMBER
                   , NULL                                                                          CP_WO_OPERATION_SEQ_NUMBER
                   , NULL                                                                          CP_WO_WORK_CENTER_CODE
                   , NULL                                                                          CP_WO_WORK_AREA_CODE
                   , 1                                                                             TASK_STATUS_ID
                   , INV_MO_PICK_SLIP.cf_task_statusformula(1)                                     CF_TASK_STATUS
                   , NULL                                                                          INV_PROJECT_ID
                   , NULL                                                                          INV_TASK_ID
                   , NULL                                                                          INV_PROJECT_NUMBER
                   , NULL                                                                          INV_TASK_NUMBER
                   , NULL                                                                          KANBAN_CARD_NUMBER
                   , NULL                                                                          ZONE_ID
                   , NULL                                                                          ZONE_NAME
              FROM   INV_TXN_REQUEST_HEADERS                                                       MTRH
                   , INV_TXN_REQUEST_LINES                                                         MTRL
                   , WIE_WORK_ORDER_MATERIALS                                                      WOM
                   , WIE_WORK_ORDERS_B                                                             WO
                   , EGP_SYSTEM_ITEMS                                                              MSI
                   , PER_USERS                                                                     PER
              WHERE  MTRH.ORGANIZATION_ID       = :P_ORG_ID
              AND    MTRL.HEADER_ID             = MTRH.HEADER_ID
              AND    WOM.WORK_ORDER_MATERIAL_ID = MTRL.SOURCE_LINE_ID
              AND    WOM.WORK_ORDER_ID          = WO.WORK_ORDER_ID
              AND    WOM.SUPPLY_TYPE            = 'BULK'
              AND    MSI.INVENTORY_ITEM_ID      = WOM.INVENTORY_ITEM_ID
              AND    MSI.ORGANIZATION_ID        = MTRH.ORGANIZATION_ID
              AND    PER.USERNAME               = MTRL.CREATED_BY
              AND    PER.ACTIVE_FLAG            = 'Y'
                     /* Prevent duplicates if MMT/MMTT already exist */
              AND    NOT EXISTS
                     (
                            SELECT
                                   1
                            FROM   INV_MATERIAL_TXNS MMT
                            WHERE  MMT.MOVE_ORDER_LINE_ID = MTRL.LINE_ID )
              AND    NOT EXISTS
                     (
                            SELECT
                                   1
                            FROM   INV_MATERIAL_TXNS_TEMP MMTT
                            WHERE  MMTT.MOVE_ORDER_LINE_ID = MTRL.LINE_ID )
              AND
                     &P_WHERE_MMT )
       &P_ORDER_BY