-- ============================================================
-- REPORT  : Query (inventory-costing)
-- MODULE  : 04_plan-make-move / inventory-costing
-- TABLES  : CST_SCENARIOS, CST_STD_COSTS
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 932.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : query
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
select
       *
from   cst_std_costs csc
where  inventory_item_id=100000028618202
and    EXISTS
       (
              select
                     1
              FROM   cst_scenarios CS
              where  csc.scenario_id = cs.scenario_id
              AND    cs.state_code   = 'PUBLISH' )