-- ============================================================
-- REPORT  : Onhand Items (inventory-costing)
-- MODULE  : 04_plan-make-move / inventory-costing
-- TABLES  : EGP_SYSTEM_ITEMS_V, INV_ONHAND_QUANTITIES_DETAIL, INV_ORG_PARAMETERS, INV_RESERVATIONS
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 890.sql (last saved 2025-07-28)
-- FAMILY  : F348 (master)
-- TAGS    : onhand, items
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
/* select
  hou.NAME
FROM
  hr_all_organization_units_x hou
, inv_org_parameters          p
WHERE
  p.organization_id = hou.organization_id  */
  select * from (
SELECT
  IOP.ORGANIZATION_CODE AS Organization
  , (select
  hou.NAME
FROM
  hr_all_organization_units_x hou
WHERE
  iop.organization_id = hou.organization_id) Warehouse
, ESIV.ITEM_Number      AS Item
, ESIV.DESCRIPTION      AS Item_Description
, ESIV.ITEM_TYPE        AS Item_Type
, (
    SELECT DISTINCT
      IOQ.SUBINVENTORY_CODE
    FROM
      INV_ONHAND_QUANTITIES_DETAIL IOQ
    WHERE
      1                         =1
      AND ESIV.INVENTORY_ITEM_ID=IOQ.INVENTORY_ITEM_ID
      AND ESIV.ORGANIZATION_ID  =IOQ.ORGANIZATION_ID
      AND ROWNUM                =1
  )
  AS Subinventory
, (
  (
    SELECT
      SUM(NVL(IOQ.TRANSACTION_QUANTITY, 0))
    FROM
      INV_ONHAND_QUANTITIES_DETAIL IOQ
    WHERE
      1                         =1
      AND ESIV.INVENTORY_ITEM_ID=IOQ.INVENTORY_ITEM_ID
      AND ESIV.ORGANIZATION_ID  =IOQ.ORGANIZATION_ID
  )
  - NVL(
         (
           SELECT
             SUM(reservation_quantity)
           FROM
             inv_reservations
           WHERE
             inventory_item_id     =ESIV.inventory_item_id
             AND organization_id   =ESIV.organization_id
             AND subinventory_code =
             (
               SELECT DISTINCT
                 IOQ.SUBINVENTORY_CODE
               FROM
                 INV_ONHAND_QUANTITIES_DETAIL IOQ
               WHERE
                 1                         =1
                 AND ESIV.INVENTORY_ITEM_ID=IOQ.INVENTORY_ITEM_ID
                 AND ESIV.ORGANIZATION_ID  =IOQ.ORGANIZATION_ID
                 AND ROWNUM                =1
             )
        )
        ,0)) AS Allocatable_Item_Quantity
, (
    SELECT
      SUM(NVL(IOQ.TRANSACTION_QUANTITY, 0))
    FROM
      INV_ONHAND_QUANTITIES_DETAIL IOQ
    WHERE
      1                         =1
      AND ESIV.INVENTORY_ITEM_ID=IOQ.INVENTORY_ITEM_ID
      AND ESIV.ORGANIZATION_ID  =IOQ.ORGANIZATION_ID
  )
  AS Total_Available_Quantity
FROM
  -- INV_ONHAND_QUANTITIES_DETAIL IOQ
  EGP_SYSTEM_ITEMS_V ESIV
, INV_ORG_PARAMETERS IOP
WHERE
  1 =1
  -- and ESIV.INVENTORY_ITEM_ID=IOQ.INVENTORY_ITEM_ID(+)
  -- and ESIV.ORGANIZATION_ID  =IOQ.ORGANIZATION_ID(+)
  AND ESIV.ORGANIZATION_ID = IOP.ORGANIZATION_ID
  -- GROUP BY
  -- IOP.ORGANIZATION_CODE
  -- , ESIV.ITEM_Number
  -- , ESIV.DESCRIPTION
  -- , ESIV.ITEM_TYPE
  -- , IOQ.SUBINVENTORY_CODE
  --and item_number='7233024'
ORDER BY
  ESIV.ITEM_Number
, IOP.ORGANIZATION_CODE
) where Subinventory is not null