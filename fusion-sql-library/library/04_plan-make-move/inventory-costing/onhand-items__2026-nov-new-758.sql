-- ============================================================
-- REPORT  : Onhand Items (inventory-costing)
-- MODULE  : 04_plan-make-move / inventory-costing
-- TABLES  : EGP_SYSTEM_ITEMS_V, INV_ONHAND_QUANTITIES_DETAIL, INV_ORG_PARAMETERS
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 758.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : onhand, items
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
         IODL.inventory_item_id
       , IODL.organization_id
       , SUM(nvl(IODL.PRIMARY_TRANSACTION_QUANTITY , 0)) onhand_qty
       , inv.organization_code
       , ESIB.item_number
FROM     inv_onhand_quantities_detail IODL
       , egp_system_items_v           esib
       , inv_org_parameters           inv
WHERE    1                     =1
and      esib.inventory_item_id= iodl.inventory_item_id
AND      esib.organization_id  = inv.organization_id
AND      esib.organization_id  = IODL.organization_id
GROUP BY IODL.inventory_item_id
       , IODL.organization_id
       , inv.organization_code
       , ESIB.item_number