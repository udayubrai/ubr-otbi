-- ============================================================
-- REPORT  : Onhand Items (inventory-costing)
-- MODULE  : 04_plan-make-move / inventory-costing
-- TABLES  : CST_ATTR_ONHAND_VALUATIONS, EGP_SYSTEM_ITEMS_VL
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : item cost.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : onhand, items
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
with itemcost as
(

-- Item cost derivation when input is  inventory module details like  Inventory org (warehouse), Subinventory and locator
-- If Costing module is involed please refer to cst_vu_onhand_valuations table which maintains at val_unit_id level

select
       caov.inventory_item_id
     , caov.inventory_org_id
	 , item.item_number
	 , item.organization_code
	 -- , subinventory_code -- use gropuing based on the need
	 -- , locator_id  -- use gropuing based on the need
	 , trunc(sysdate) as_of_date 
     , sum(caov.quantity_onhand) onhand
     , round(avg(caov.vu_unit_cost),2) unit_cost
from
       cst_attr_onhand_valuations caov
	   ,egp_system_items_vl item 
where
       1=1
and caov.inventory_item_id = item.inventory_item_id
and caov.inventory_org_id = item.organization_id
and    trunc(sysdate) between caov.start_date and caov.end_date   -- open up as of date and filter accordingly. 
group by
       caov.inventory_org_id
     , caov.inventory_item_id
	 , item.item_number
	 , item.organization_code	 
	 -- , subinventory_code   -- use gropuing based on the need
	 -- , locator_id	  -- use gropuing based on the need
)
select * from itemcost
where 1=1
and item_number = '7230256'
