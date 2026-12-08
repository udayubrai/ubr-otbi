-- ============================================================
-- REPORT  : Items (inventory-costing)
-- MODULE  : 04_plan-make-move / inventory-costing
-- TABLES  : CST_COST_BOOKS_B, CST_SCENARIOS, CST_STD_COSTS, CST_VAL_UNIT_COMBINATIONS, CST_VAL_UNITS_B, EGP_SYSTEM_ITEMS_B
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 973.sql (last saved 2026-11-25)
-- FAMILY  : F377 (master)
-- TAGS    : items
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
         cvuc.cost_org_code
       , cvuc.inv_org_code
       , esi.item_number
       , ROUND(AVG(csc.total_cost), 5) AS avg_total_cost
       , esi.inventory_item_id
       , csc.INVENTORY_ORG_ID
FROM     cst_cost_books_b          ccbb
       , cst_val_unit_combinations cvuc
       , CST_VAL_UNITS_B           cvub
       , cst_std_costs             csc
       , egp_system_items_b        esi
       , cst_scenarios             cs
WHERE    ccbb.cost_book_id     = cvub.cost_book_id
AND      csc.VAL_UNIT_ID       = cvub.VAL_UNIT_ID
AND      csc.COST_BOOK_ID      = ccbb.cost_book_id
AND      esi.inventory_item_id = csc.inventory_item_id
AND      esi.organization_id   = csc.INVENTORY_ORG_ID
AND      csc.scenario_id       = cs.scenario_id
AND      ccbb.COST_BOOK_CODE   = 'KCO Reporting Cost Book'
AND      cvub.VAL_UNIT_CODE    = 'KCO CO'
         ||'-'
         ||cvuc.INV_ORG_CODE
AND      cvuc.enabled_flag    = 'Y'
AND      esi.inventory_item_id= 100000028618202
GROUP BY cvuc.cost_org_code
       , cvuc.inv_org_code
       , esi.item_number
       , esi.inventory_item_id
       , csc.INVENTORY_ORG_ID