-- ============================================================
-- REPORT  : Items Onhand (inventory-costing)
-- MODULE  : 04_plan-make-move / inventory-costing
-- TABLES  : EGP_SYSTEM_ITEMS_VL, INV_ONHAND_QUANTITIES_DETAIL
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 630.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : items, onhand
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
         SUM(IOD.primary_transaction_quantity)
       , iod.subinventory_code
       , esib.item_number
       , ESIB.organization_id
FROM     inv_onhand_quantities_detail iod
       , EGP_SYSTEM_ITEMS_VL          ESIB
WHERE    iod.inventory_item_id = ESIB.inventory_item_id
AND      iod.organization_id   = ESIB.organization_id
AND      ESIB.organization_id  =300000052564169
group by iod.subinventory_code
       , esib.item_number
       , ESIB.organization_id
order by esib.item_number
       , iod.subinventory_code
       , ESIB.organization_id