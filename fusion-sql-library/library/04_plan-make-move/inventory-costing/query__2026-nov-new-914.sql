-- ============================================================
-- REPORT  : Query (inventory-costing)
-- MODULE  : 04_plan-make-move / inventory-costing
-- TABLES  : CST_COST_ELEMENTS_B, CST_SCENARIOS, CST_STD_COST_DETAILS, CST_STD_COSTS
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 914.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : query
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
         csc.inventory_item_id
       , csc.organization_id
       , csc.TOTAL_COST AS standard_cost
       , SUM(NVL(cicd.UNIT_COST, 0)) AS freight_overhead
FROM     fusion.cst_scenarios ccs
       , cst_std_costs csc
       , cst_std_cost_details cicd
       , fusion.cst_cost_elements_b cce
WHERE    csc.scenario_id = ccs.scenario_id
AND      csc.std_cost_id = cicd.std_cost_id
         -- AND      ccs.status_code = 'IN_SUCCESS'
         -- AND      csc.inventory_item_id = cicd.inventory_item_id (+)
         -- AND      csc.organization_id = cicd.organization_id (+)
         -- AND      cic.scenario_id = cicd.scenario_id (+)
AND      cicd.cost_element_id = cce.cost_element_id (+)
AND      cce.cost_element_code (+) = 'Freight'
AND      csc.inventory_item_id =100000028618202
GROUP BY csc.inventory_item_id
       , csc.organization_id
       , csc.TOTAL_COST