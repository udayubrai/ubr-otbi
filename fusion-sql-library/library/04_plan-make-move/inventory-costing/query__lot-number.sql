-- ============================================================
-- REPORT  : Query (inventory-costing)
-- MODULE  : 04_plan-make-move / inventory-costing
-- TABLES  : INV_LOT_NUMBERS, INV_MATERIAL_TXNS, INV_ORG_PARAMETERS, INV_TRANSACTION_LOT_NUMBERS
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : Lot_number.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : query
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
with lot as
        (
                SELECT
                        InventoryTransactionPEO.TRANSACTION_ID
                      , InventoryTransactionPEO.INVENTORY_ITEM_ID
                      , InventoryTransactionPEO.ORGANIZATION_ID AS ORGANIZATION_ID604
                      , InventoryTransactionPEO.SUBINVENTORY_CODE
                      , InventoryTransactionPEO.TRANSACTION_QUANTITY
                      , InventoryTranLotDetailPEO.INVENTORY_ITEM_ID
                      , InvLotPEO.LOT_NUMBER
                      , InventoryTranLotDetailPEO.ORGANIZATION_ID
                FROM
                        INV_MATERIAL_TXNS InventoryTransactionPEO
                      , INV_ORG_PARAMETERS ItemOrganizationParameterPEO
                      , INV_TRANSACTION_LOT_NUMBERS InventoryTranLotDetailPEO
                      , INV_LOT_NUMBERS InvLotPEO
                WHERE
                        (
                                InventoryTransactionPEO.ORGANIZATION_ID        = ItemOrganizationParameterPEO.ORGANIZATION_ID(+)
                        AND InventoryTransactionPEO.TRANSACTION_ID             = InventoryTranLotDetailPEO.TRANSACTION_ID(    +)
                        AND InventoryTranLotDetailPEO.LDPEO_ORGANIZATION_ID1   = InvLotPEO.ORGANIZATION_ID(                   +)
                        AND InventoryTranLotDetailPEO.LDPEO_INVENTORY_ITEM_ID1 = InvLotPEO.INVENTORY_ITEM_ID(                 +)
                        AND InventoryTranLotDetailPEO.LDPEO_LOT_NUMBER         = InvLotPEO.LOT_NUMBER(                        +) ) )