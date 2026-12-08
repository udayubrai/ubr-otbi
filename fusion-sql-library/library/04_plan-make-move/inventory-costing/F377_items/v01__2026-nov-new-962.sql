-- ============================================================
-- REPORT  : Items (inventory-costing)
-- MODULE  : 04_plan-make-move / inventory-costing
-- TABLES  : CST_COST_BOOKS_B, CST_SCENARIOS, CST_STD_COSTS, CST_VAL_UNIT_COMBINATIONS, CST_VAL_UNITS_B, EGP_SYSTEM_ITEMS_B
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 962.sql (last saved 2026-11-25)
-- FAMILY  : F377 (variant)
-- TAGS    : items
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
       csc.std_cost_id
     , esi.item_number
     , cvuc.cost_org_code
     , cvuc.inv_org_code
     , csc.INVENTORY_ORG_ID organization_id
     , csc.inventory_item_id
     , ROUND(csc.total_cost, 5)  as standard_cost
     , Null                      AS freight_overhead
FROM   cst_cost_books_b          ccbb
     , cst_val_unit_combinations cvuc
     , CST_VAL_UNITS_B           cvub
     , cst_std_costs             csc
     , egp_system_items_b        esi
     , cst_scenarios             cs
WHERE  cvub.cost_book_id     = ccbb.cost_book_id
AND    csc.VAL_UNIT_ID       = cvub.VAL_UNIT_ID
AND    csc.COST_BOOK_ID      = ccbb.cost_book_id
AND    esi.inventory_item_id = csc.inventory_item_id
AND    esi.organization_id   = csc.INVENTORY_ORG_ID
AND    csc.scenario_id       = cs.scenario_id
AND    cs.state_code         = 'PUBLISH'
AND    ccbb.cost_book_code   = 'KCO Primary Cost Book'
AND    (
         cvub.VAL_UNIT_CODE = 'KCO_CST_ORG_'
         ||cvuc.INV_ORG_CODE
         ||'_INV'
         or cvub.VAL_UNIT_CODE = 'KCO_CST_ORG_'
         ||cvuc.INV_ORG_CODE
         ||'_EXP')
AND    (
         CSC.STATUS_CODE                              = 'PUBLISHED'
         AND CSC.EFFECTIVE_START_DATE                 <= SYSDATE
         AND NVL(CSC.EFFECTIVE_END_DATE, SYSDATE + 1) > SYSDATE)
and    esi.item_number='304-0100'
and    INV_ORG_CODE   ='KY110'