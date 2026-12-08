-- ============================================================
-- REPORT  : Onhand Items (inventory-costing)
-- MODULE  : 04_plan-make-move / inventory-costing
-- TABLES  : EGP_SYSTEM_ITEMS_V, FND_LOOKUP_VALUES_TL, INV_MATERIAL_STATUSES_TL, INV_MATERIAL_TXNS, INV_ONHAND_QUANTITIES_DETAIL, INV_ORG_PARAMETERS, INV_SECONDARY, INV_SECONDARY_INVENTORIES
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 909.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : onhand, items
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
WITH INV_SECONDARY AS
     (
            SELECT
                   InvSubinvPEO.AVAILABILITY_TYPE
                 , InvSubinvPEO.INVENTORY_ATP_CODE
                 , InvSubinvPEO.ORGANIZATION_ID
                 , InvSubinvPEO.RESERVABLE_TYPE
                 , InvSubinvPEO.SECONDARY_INVENTORY_NAME
                 , status.STATUS_CODE Material_status
            FROM
                   INV_SECONDARY_INVENTORIES InvSubinvPEO
                 , inv_material_statuses_tl  status
            WHERE
                   1                          =1
                   AND InvSubinvPEO.status_id = status.status_id
     )
   , FND AS
     (
            SELECT
                   V72673585.MEANING
                 , V72673585.LOOKUP_CODE
            FROM
                   FND_LOOKUP_VALUES_TL V72673585
            WHERE
                   V72673585.LOOKUP_TYPE             = 'INV_YES_NO_NUMERIC'
                   AND V72673585.VIEW_APPLICATION_ID = 0
                   AND V72673585.SET_ID              = 0
                   AND V72673585.LANGUAGE            = 'US'
     )
SELECT *
FROM
(
SELECT distinct
         IOP.ORGANIZATION_CODE AS Organization
       , (
                SELECT
                       hou.NAME
                FROM
                       hr_all_organization_units_x hou
                WHERE
                       iop.organization_id = hou.organization_id
         )
                             Warehouse
       , ESIV.ITEM_Number AS Item
       , ESIV.DESCRIPTION AS Item_Description
       , ESIV.ITEM_TYPE   AS Item_Type
       , /* (
                SELECT
                       IOQ.SUBINVENTORY_CODE
                FROM
                       INV_ONHAND_QUANTITIES_DETAIL IOQ
                WHERE
                       1                         =1
                       AND ESIV.INVENTORY_ITEM_ID=IOQ.INVENTORY_ITEM_ID
                       AND ESIV.ORGANIZATION_ID  =IOQ.ORGANIZATION_ID
					   and ioq.SUBINVENTORY_CODE=IMT.SUBINVENTORY_CODE
                       AND ROWNUM                =1
         ) */
		 ISI.SECONDARY_INVENTORY_NAME
         AS Subinventory
       , 
	   -- (
         (
                SELECT
                       SUM(NVL(IOQ.TRANSACTION_QUANTITY, 0))
                FROM
                       INV_ONHAND_QUANTITIES_DETAIL IOQ
                WHERE
                       1                         =1
                       AND ESIV.INVENTORY_ITEM_ID=IOQ.INVENTORY_ITEM_ID
                       AND ESIV.ORGANIZATION_ID  =IOQ.ORGANIZATION_ID
					   and IOQ.SUBINVENTORY_CODE= ISI.SECONDARY_INVENTORY_NAME
         )
         /* - NVL(
                (
                       SELECT
                              SUM(reservation_quantity)
                       FROM
                              inv_reservations
                       WHERE
                              inventory_item_id     =ESIV.inventory_item_id
                              AND organization_id   =ESIV.organization_id
                              AND subinventory_code =ISI.SECONDARY_INVENTORY_NAME
                              /* (
                                     SELECT
                                            IOQ.SUBINVENTORY_CODE
                                     FROM
                                            INV_ONHAND_QUANTITIES_DETAIL IOQ
                                     WHERE
                                            1                         =1
                                            AND ESIV.INVENTORY_ITEM_ID=IOQ.INVENTORY_ITEM_ID
                                            AND ESIV.ORGANIZATION_ID  =IOQ.ORGANIZATION_ID
                                            AND ROWNUM                =1
                              ) */
               -- )
               -- ,0) */
			   -- )    
			   AS Item_Quantity
       , FND_AT.Meaning    AVAILABILITY_TYPE
       , FND_AT.Meaning    INVENTORY_ATP_CODE
       , FND_AT.Meaning    RESERVABLE_TYPE
         -- , IMT.INVENTORY_ITEM_ID
       , ISI.Material_status
FROM
         -- INV_ONHAND_QUANTITIES_DETAIL IOQ
         INV_MATERIAL_TXNS IMT
         -- , INV_TRANSACTION_LOT_NUMBERS ITLN
         -- , INV_LOT_NUMBERS             InvLot
       , EGP_SYSTEM_ITEMS_V ESIV
       , INV_ORG_PARAMETERS IOP
       , INV_SECONDARY      ISI
       , FND                FND_AT
       , FND                FND_IATP
       , FND                FND_RT
WHERE
         1 =1
         -- and ESIV.INVENTORY_ITEM_ID = IOQ.INVENTORY_ITEM_ID(+)
         -- and ESIV.ORGANIZATION_ID   = IOQ.ORGANIZATION_ID(+)
         AND IMT.ORGANIZATION_ID   = ESIV.ORGANIZATION_ID
         AND IMT.INVENTORY_ITEM_ID = ESIV.INVENTORY_ITEM_ID
         -- AND IMT.TRANSACTION_ID              = ITLN.TRANSACTION_ID(+)
         AND ESIV.ORGANIZATION_ID  = IOP.ORGANIZATION_ID
         AND IMT.ORGANIZATION_ID   = ISI.ORGANIZATION_ID(+)
         AND IMT.SUBINVENTORY_CODE = ISI.SECONDARY_INVENTORY_NAME(+)
         and FND_AT.LOOKUP_CODE    = ISI.AVAILABILITY_TYPE
         and FND_IATP.LOOKUP_CODE  = ISI.INVENTORY_ATP_CODE
         and FND_RT.LOOKUP_CODE    = ISI.RESERVABLE_TYPE
         -- AND InvLot.ORGANIZATION_ID (+)      = ITLN.ORGANIZATION_ID
         -- AND InvLot.INVENTORY_ITEM_ID (+)    = ITLN.INVENTORY_ITEM_ID
         -- AND InvLot.LOT_NUMBER (+)           = ITLN.LOT_NUMBER
         AND IMT.SUBINVENTORY_CODE IS NOT NULL
         -- GROUP BY
         -- IOP.ORGANIZATION_CODE
         -- , ESIV.ITEM_Number
         -- , ESIV.DESCRIPTION
         -- , ESIV.ITEM_TYPE
         -- , IOQ.SUBINVENTORY_CODE
         -- and item_number='7233008'
ORDER BY
         ESIV.ITEM_Number
       , IOP.ORGANIZATION_CODE
         )
         WHERE
         Item_Quantity IS NOT NULL