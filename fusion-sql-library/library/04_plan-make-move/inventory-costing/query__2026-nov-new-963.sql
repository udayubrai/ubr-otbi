-- ============================================================
-- REPORT  : Query (inventory-costing)
-- MODULE  : 04_plan-make-move / inventory-costing
-- TABLES  : CST_SCENARIOS, CST_STD_COST_DETAILS, CST_STD_COSTS
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 963.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : query
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
                       cic.inventory_item_id
                     , cic.organization_id
                     -- , th.month_offset
                     -- , th.fiscal_year
                     , AVG(cicd.UNIT_COST)         AS forecast_cost
					 , ccs.status_code 
              FROM     fusion.CST_STD_COSTS        cic
                     , fusion.CST_STD_COST_DETAILS cicd
                     , fusion.cst_scenarios        ccs
                     -- , time_horizon                th
              WHERE    cic.scenario_id                             = ccs.scenario_id
              AND      cic.STD_COST_ID                             = cicd.STD_COST_ID(+)
              -- AND      TO_CHAR(ccs.EFFECTIVE_START_DATE, 'MON-YY') = th.period_name
              -- AND      ccs.status_code                             = 'PUBLISH'
			  AND cic.inventory_item_id= 100000028618202
              GROUP BY cic.inventory_item_id
                     , cic.organization_id
					 , ccs.status_code 
                     -- , th.month_offset
                     -- , th.fiscal_year