-- ============================================================
-- REPORT  : Query (inventory-costing)
-- MODULE  : 04_plan-make-move / inventory-costing
-- TABLES  : INV_ITEM_LOCATIONS, INV_ORG_PARAMETERS, INV_SECONDARY_INVENTORIES
-- PARAMS  : :P_INV_ORG, :P_LOCATOR, :P_SUBINV
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 906.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : query
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT distinct 
         INVENTORY_ORGANIZATION
       -- , MAX(COUNTED_DATE) LOCATOR_LAST_COUNT_DATE
       , SUB_INVENTORY
       -- , CYCLE_COUNT_HEADER_NAME
       , LOCATOR_NAME
FROM
         (
                SELECT  distinct
                       IOP.ORGANIZATION_CODE                                                                                                                                      AS Inventory_Organization
                     -- , CCE.COUNT_DATE                                                                                                                                             AS COUNTED_DATE
                     , ISI.SECONDARY_INVENTORY_NAME                                                                                                                               AS SUB_INVENTORY
                     -- , CCH.CYCLE_COUNT_HEADER_NAME                                                                                                                                AS CYCLE_COUNT_HEADER_NAME
                     , (nvl2(IIL.STRUCTURE_INSTANCE_NUMBER,FND_FLEX_EXT.GET_SEGS('INV','MTLL',IIL.STRUCTURE_INSTANCE_NUMBER,IIL.INVENTORY_LOCATION_ID,IIL.SUBINVENTORY_ID),NULL)) AS LOCATOR_NAME
                FROM
                       INV_ITEM_LOCATIONS        IIL
                     , INV_SECONDARY_INVENTORIES ISI
                     -- , INV_CYCLE_COUNT_ENTRIES   CCE
                     -- , INV_CYCLE_COUNT_HEADERS   CCH
                     , INV_ORG_PARAMETERS        IOP
                WHERE
                       1 =1
                       -- AND CCE.LOCATOR_ID           =IIL.INVENTORY_LOCATION_ID(+)
                       -- AND CCE.CYCLE_COUNT_HEADER_ID(+) = CCH.CYCLE_COUNT_HEADER_ID
                       -- and upper(ISI.SECONDARY_INVENTORY_NAME='MAIN'
                       -- and CCE.LOCATOR_ID(+)        = IIL.INVENTORY_LOCATION_ID
                       AND IIL.SUBINVENTORY_CODE(+) = ISI.SECONDARY_INVENTORY_NAME
                       AND ISI.ORGANIZATION_ID      = IOP.ORGANIZATION_ID
                       AND
                       (
                              IOP.ORGANIZATION_ID IN (:P_Inv_Org)
                              OR COALESCE(:P_Inv_Org, NULL) IS NULL
                       )
                       AND
                       (
                              ISI.SECONDARY_INVENTORY_NAME IN (:P_SubInv)
                              OR COALESCE(:P_SubInv, NULL) IS NULL
                       )
         )
WHERE
         1=1
         and
         (
                  LOCATOR_NAME IN (:P_Locator)
                  OR COALESCE(:P_Locator, NULL) IS NULL
         )
GROUP BY
         INVENTORY_ORGANIZATION
       , SUB_INVENTORY
       , CYCLE_COUNT_HEADER_NAME
       , LOCATOR_NAME
	   order by SUB_INVENTORY, LOCATOR_NAME