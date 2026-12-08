-- ============================================================
-- REPORT  : Query (planning)
-- MODULE  : 04_plan-make-move / planning
-- TABLES  : MSC_DEMANDS, MSC_PARAMETERS, MSC_PLAN_DEFINITIONS, MSC_SYSTEM_ITEMS
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 972.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : query
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
                md.inventory_item_id
              , md.organization_id
              -- , th.month_offset
              , SUM(NVL(md.using_requirement_quantity, 0)) AS volume
              , mpd.compile_designator
              , mp.organization_code
              , msi.item_name
       FROM     msc_demands          md
              , msc_plan_definitions mpd
              -- , time_horizon         th
              , msc_system_items     MSI
              , msc_parameters       mp
       WHERE    md.plan_id           = mpd.plan_id
       AND      md.plan_id           = msi.plan_id
       AND      md.organization_id   = msi.organization_id
       AND      md.inventory_item_id = msi.inventory_item_id
       AND      md.organization_id   = mp.organization_id
                -- AND      mp.compile_designator                      = :p_mrp_plan_name
       -- AND      (
                  -- mpd.compile_designator = :p_mrp_plan_name
                  -- OR :p_mrp_plan_name IS NULL)
       -- AND      TRUNC(md.using_assembly_demand_date, 'MM') = th.period_date
       GROUP BY md.inventory_item_id
              , md.organization_id
              -- , th.month_offset
              , mpd.compile_designator
              , mp.organization_code
              , msi.item_name