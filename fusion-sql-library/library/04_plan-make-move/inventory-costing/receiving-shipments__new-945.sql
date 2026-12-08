-- ============================================================
-- REPORT  : Receiving Shipments (inventory-costing)
-- MODULE  : 04_plan-make-move / inventory-costing
-- TABLES  : FND_LOOKUPS, INV_MATERIAL_TXNS, INV_TRANSACTION_TYPES_TL, INV_TXN_SOURCE_TYPES_TL
-- PARAMS  : :P_FROM_DATE, :P_TO_DATE
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 945.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : receiving, shipments
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
select
         TXN.TRANSACTION_ID
       , TYP.transaction_type_name                             AS TRANSACTION_TYPE_NAME
       , TO_CHAR(TXN.creation_date,'yyyy-mm-dd hh24:mi:ss')    AS CREATION_DATE
       , TXN.CREATED_BY                                        AS CREATED_BY
       , TXN.INVENTORY_ITEM_ID                                 AS INVENTORY_ITEM_ID
       , TXN.ORGANIZATION_ID                                   AS ORGANIZATION_ID
       , TXN.SUBINVENTORY_CODE                                 AS SUBINVENTORY_CODE
       , TXN.TRANSACTION_TYPE_ID                               AS TRANSACTION_TYPE_ID
       , TXN.TRANSACTION_ACTION_ID                             AS TRANSACTION_ACTION_ID
       , InvLookups.MEANING                                    AS Transaction_Action_Name
       , TXN.TRANSACTION_SOURCE_TYPE_ID                        AS TRANSACTION_SOURCE_TYPE_ID
       , SRC.TRANSACTION_SOURCE_TYPE_NAME                      AS Transaction_Source_Type_Name
       , TXN.TRANSACTION_SOURCE_ID                             AS TRANSACTION_SOURCE_ID
       , TXN.TRANSACTION_QUANTITY                              AS TRANSACTION_QUANTITY
       , TXN.TRANSACTION_UOM                                   AS TRANSACTION_UOM
       , TXN.PRIMARY_QUANTITY                                  AS PRIMARY_QUANTITY
       , TO_CHAR(TXN.TRANSACTION_DATE,'yyyy-mm-dd hh24:mi:ss') AS TRANSACTION_DATE
       , TXN.COSTED_FLAG                                       AS COSTED_FLAG
       , TXN.TRX_SOURCE_LINE_ID                                AS TRX_SOURCE_LINE_ID
       , TXN.TRANSFER_TRANSACTION_ID                           AS TRANSFER_TRANSACTION_ID
       , TXN.RCV_TRANSACTION_ID                                AS RCV_TRANSACTION_ID
       , TXN.SOURCE_CODE                                       AS SOURCE_CODE
       , TXN.SOURCE_LINE_ID                                    AS SOURCE_LINE_ID
       , TXN.TRANSFER_ORGANIZATION_ID                          AS TRANSFER_ORGANIZATION_ID
       , TXN.SHIPMENT_NUMBER                                   AS SHIPMENT_NUMBER
       , TXN.DISTRIBUTION_ACCOUNT_ID                           AS DISTRIBUTION_ACCOUNT_ID
       , TXN.TRANSACTION_REFERENCE                             AS TRANSACTION_REFERENCE
       , TXN.TRANSFER_SUBINVENTORY                             AS TRANSFER_SUBINVENTORY
       , TXN.ORIG_SUBINVENTORY_CODE                            AS ORIG_SUBINVENTORY_CODE
       , TXN.TRANSACTION_SOURCE_NAME                           AS TRANSACTION_SOURCE_NAME
       , TXN.USE_CURRENT_COST_FLAG                             AS USE_CURRENT_COST_FLAG
FROM
         INV_TRANSACTION_TYPES_TL TYP
       , INV_MATERIAL_TXNS        TXN
       , INV_TXN_SOURCE_TYPES_TL  SRC
       , FND_LOOKUPS              InvLookups
WHERE
         1                                  =1
         AND TXN.TRANSACTION_TYPE_ID        = TYP.TRANSACTION_TYPE_ID
         AND TYP.LANGUAGE                   = USERENV('LANG')
         AND TXN.TRANSACTION_SOURCE_TYPE_ID = SRC.TRANSACTION_SOURCE_TYPE_ID
         AND SRC.LANGUAGE                   = USERENV('LANG')
         AND InvLookups.LOOKUP_TYPE         = 'INV_TRANSACTION_ACTION'
         AND TXN.TRANSACTION_ACTION_ID      = InvLookups.LOOKUP_CODE
         AND TXN.TRANSACTION_TYPE_ID IN (42 , 35 , 51 , 32 , 71 , 44 , 2)
         AND
         (
                  TXN.last_update_date BETWEEN :P_FROM_DATE AND :P_TO_DATE
         )
ORDER by
         TRANSACTION_ID