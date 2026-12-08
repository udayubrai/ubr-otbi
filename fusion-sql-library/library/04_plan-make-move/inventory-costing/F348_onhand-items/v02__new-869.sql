-- ============================================================
-- REPORT  : Onhand Items (inventory-costing)
-- MODULE  : 04_plan-make-move / inventory-costing
-- TABLES  : EGP_SYSTEM_ITEMS_V, INV_ONHAND_QUANTITIES_DETAIL, INV_ORG_PARAMETERS, INV_RESERVATIONS
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 869.sql (last saved 2025-07-28)
-- FAMILY  : F348 (variant)
-- TAGS    : onhand, items
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
select
  IOP.ORGANIZATION_CODE AS Organization
, ESIV.ITEM_Number      AS Item
, ESIV.DESCRIPTION      AS Item_Description
, ESIV.ITEM_TYPE        AS Item_Type
, (
    select distinct 
      IOQ.SUBINVENTORY_CODE
    from
      INV_ONHAND_QUANTITIES_DETAIL IOQ
    where
      1                         =1
      and ESIV.INVENTORY_ITEM_ID=IOQ.INVENTORY_ITEM_ID
      and ESIV.ORGANIZATION_ID  =IOQ.ORGANIZATION_ID
	  and ROWNUM=1
  )
  AS Subinventory
, (
  (
    select
      SUM(NVL(IOQ.TRANSACTION_QUANTITY, 0))
    from
      INV_ONHAND_QUANTITIES_DETAIL IOQ
    where
      1                         =1
      and ESIV.INVENTORY_ITEM_ID=IOQ.INVENTORY_ITEM_ID
      and ESIV.ORGANIZATION_ID  =IOQ.ORGANIZATION_ID
  )
  - nvl(
         (
           select
             sum(reservation_quantity)
           from
             inv_reservations
           where
             inventory_item_id     =ESIV.inventory_item_id
             and organization_id   =ESIV.organization_id
             and subinventory_code =
             (
               select distinct 
                 IOQ.SUBINVENTORY_CODE
               from
                 INV_ONHAND_QUANTITIES_DETAIL IOQ
               where
                 1                         =1
                 and ESIV.INVENTORY_ITEM_ID=IOQ.INVENTORY_ITEM_ID
                 and ESIV.ORGANIZATION_ID  =IOQ.ORGANIZATION_ID
				 and ROWNUM=1
             )
        )
        ,0)) AS Allocatable_Item_Quantity
, (
    select
      SUM(NVL(IOQ.TRANSACTION_QUANTITY, 0))
    from
      INV_ONHAND_QUANTITIES_DETAIL IOQ
    where
      1                         =1
      and ESIV.INVENTORY_ITEM_ID=IOQ.INVENTORY_ITEM_ID
      and ESIV.ORGANIZATION_ID  =IOQ.ORGANIZATION_ID
  )
  AS Total_Available_Quantity
FROM
  -- INV_ONHAND_QUANTITIES_DETAIL IOQ
  EGP_SYSTEM_ITEMS_V ESIV
, INV_ORG_PARAMETERS IOP
where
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
order by
  ESIV.ITEM_Number, IOP.ORGANIZATION_CODE