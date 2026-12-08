-- ============================================================
-- REPORT  : Onhand Items (inventory-costing)
-- MODULE  : 04_plan-make-move / inventory-costing
-- TABLES  : EGP_SYSTEM_ITEMS_V, INV_MATERIAL_TXNS, INV_ONHAND_QUANTITIES_DETAIL, INV_ORG_PARAMETERS
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 908.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : onhand, items
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
       -- InvSubinvPEO.AVAILABILITY_TYPE
       -- , InvSubinvPEO.INVENTORY_ATP_CODE
       -- , InvSubinvPEO.ORGANIZATION_ID
       -- , InvSubinvPEO.RESERVABLE_TYPE
       -- InvSubinvPEO.SECONDARY_INVENTORY_NAME
       -- , status.STATUS_CODE Material_status
      IOP.ORGANIZATION_CODE
     , ESIV.ITEM_NUMBER
     , (
              SELECT
                     SUM(NVL(IOQ.TRANSACTION_QUANTITY, 0))
              FROM
                     INV_ONHAND_QUANTITIES_DETAIL IOQ
              WHERE
                     1                         =1
                     AND ESIV.INVENTORY_ITEM_ID=IOQ.INVENTORY_ITEM_ID
                     AND ESIV.ORGANIZATION_ID  =IOQ.ORGANIZATION_ID
                     and IOQ.SUBINVENTORY_CODE = 'ACTIVE'
       )
       ACTIVE
     , (
              SELECT
                     SUM(NVL(IOQ.TRANSACTION_QUANTITY, 0))
              FROM
                     INV_ONHAND_QUANTITIES_DETAIL IOQ
              WHERE
                     1                         =1
                     AND ESIV.INVENTORY_ITEM_ID=IOQ.INVENTORY_ITEM_ID
                     AND ESIV.ORGANIZATION_ID  =IOQ.ORGANIZATION_ID
                     and IOQ.SUBINVENTORY_CODE = 'STAGING'
       )
       STAGING
FROM
       -- INV_SECONDARY_INVENTORIES InvSubinvPEO
     , INV_ORG_PARAMETERS        IOP
     , EGP_SYSTEM_ITEMS_V        ESIV
     , INV_MATERIAL_TXNS         IMT
WHERE
       1                                =1
       -- AND InvSubinvPEO.ORGANIZATION_ID = IOP.ORGANIZATION_ID
       AND IMT.ORGANIZATION_ID          = ESIV.ORGANIZATION_ID
       AND IMT.INVENTORY_ITEM_ID        = ESIV.INVENTORY_ITEM_ID
       -- AND IMT.ORGANIZATION_ID          = InvSubinvPEO.ORGANIZATION_ID(+)
       -- AND IMT.SUBINVENTORY_CODE        = InvSubinvPEO.SECONDARY_INVENTORY_NAME(+)
       and IOP.ORGANIZATION_CODE in ('CRA'
                                   ,'TRA'
                                   ,'HED')