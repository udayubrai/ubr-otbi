-- ============================================================
-- REPORT  : Onhand Items (inventory-costing)
-- MODULE  : 04_plan-make-move / inventory-costing
-- TABLES  : EGP_SYSTEM_ITEMS_B, INV_ONHAND_QUANTITIES_DETAIL
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 721.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : onhand, items
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
select ioqd.*
from
  egp_system_items_b esiv
, inv_onhand_quantities_detail ioqd
where
  item_number='M.10.020.02.01.02'
    AND ioqd.inventory_item_id          = esiv.inventory_item_id
	
	
	select * from inv_onhand_quantities_detail where ONHAND_QUANTITIES_ID = 136006