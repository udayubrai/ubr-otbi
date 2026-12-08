-- ============================================================
-- REPORT  : Costing Items (planning)
-- MODULE  : 04_plan-make-move / planning
-- TABLES  : CST_COST_BOOKS_B, CST_SCENARIOS, CST_STD_COSTS, CST_VAL_UNIT_COMBINATIONS, CST_VAL_UNITS_B, EGP_ITEM_CLASSES_VL, EGP_SYSTEM_ITEMS_B, EGP_SYSTEM_ITEMS_VL, INV_ORG_PARAMETERS_V, MSC_DEMANDS, MSC_PARAMETERS, MSC_PLAN_DEFINITIONS, MSC_SYSTEM_ITEMS
-- PARAMS  : :P_START_FISCAL_MONTH
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 976.sql (last saved 2026-11-25)
-- FAMILY  : F408 (variant)
-- TAGS    : costing, items
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
/*
================================================================================
REPORT NAME : 24 Month FCPPV for Finance  (Performance-Optimized, v2)
PURPOSE     : Presents Future Price Cost projections in 24 monthly buckets
              (2-year rolling horizon, spanning up to 3 fiscal years) and
              compares Total Standard Cost vs Total Forecast Cost, with
              Volume Forecast, PPV, and Spend by period, plus fiscal-year
              subtotal columns (Current / Next / Third).
DATA SOURCE : Oracle Fusion ERP Release 26A Base Tables
PARAMETER   : :P_START_FISCAL_MONTH (Format: 'Mon-RR', e.g. 'Jan-26')
SCOPE       : Item Type IN ('Ingredients','Packaging');
              Item Status NOT IN ('Obsolete','Inactive')
SORT        : Category, Item Number, Inventory Organization Code
PERFORMANCE : v2 replaces 150+ correlated scalar subqueries (one per period
              column, re-scanning period_facts for every item/org row) with a
              single pass over period_facts using conditional aggregation
              (SUM(CASE WHEN month_offset = n THEN ... END)). This turns an
              O(rows x 24) repeated-scan pattern into a single GROUP BY,
              which the optimizer can satisfy with one hash/sort-aggregate
              instead of 150+ nested-loop re-executions per row.
================================================================================
*/
WITH time_horizon AS
     (
       SELECT
              LEVEL                                                                                            AS month_offset
            , ADD_MONTHS(TO_DATE(:P_START_FISCAL_MONTH, 'Mon-RR', 'NLS_DATE_LANGUAGE=ENGLISH'), LEVEL - 1)     AS period_date
            , TO_CHAR(ADD_MONTHS(TO_DATE(:P_START_FISCAL_MONTH, 'Mon-RR', 'NLS_DATE_LANGUAGE=ENGLISH'), LEVEL - 1), 'MON-YY')  AS period_name
            , TO_CHAR(ADD_MONTHS(TO_DATE(:P_START_FISCAL_MONTH, 'Mon-RR', 'NLS_DATE_LANGUAGE=ENGLISH'), LEVEL - 1), 'YYYY')    AS fiscal_year
       FROM   DUAL
       CONNECT BY LEVEL <= 24
     )
   -- Fiscal year buckets (Current / Next / Third) derived from time_horizon
   , fiscal_years AS
     (
       SELECT DISTINCT
              fiscal_year
            , DENSE_RANK() OVER (ORDER BY fiscal_year) AS fy_rank
       FROM   time_horizon
     )
   -- Standard Cost (Current Published Standard Cost Scenario)
   , standard_costs AS
     (
       SELECT
              esi.inventory_item_id
            , esi.item_number
            , cvuc.inv_org_code
            , ROUND(csc.total_cost, 5) AS mtl_std_cost
            , CAST(NULL AS NUMBER)     AS frt_std_cost
       FROM   cst_cost_books_b          ccbb
            , cst_val_unit_combinations cvuc
            , cst_val_units_b           cvub
            , cst_std_costs             csc
            , egp_system_items_b        esi
            , cst_scenarios             cs
       WHERE  cvub.cost_book_id     = ccbb.cost_book_id
       AND    csc.val_unit_id       = cvub.val_unit_id
       AND    csc.cost_book_id      = ccbb.cost_book_id
       AND    esi.inventory_item_id = csc.inventory_item_id
       AND    esi.organization_id   = csc.inventory_org_id
       AND    csc.scenario_id       = cs.scenario_id
       AND    cs.state_code         = 'PUBLISH'
       AND    ccbb.cost_book_code   = 'KCO Primary Cost Book'
       AND    cvub.val_unit_code    = 'KCO_CST_ORG_' || cvuc.inv_org_code || '_INV'
       AND    csc.status_code                              = 'PUBLISHED'
       AND    csc.effective_start_date                      <= SYSDATE
       AND    NVL(csc.effective_end_date, SYSDATE + 1)      > SYSDATE
     )
   -- Monthly Forecast Costs (Published Reporting Cost Book scenario per period)
   , monthly_forecast_costs AS
     (
       SELECT
              cvuc.inv_org_code
            , esi.inventory_item_id
            , esi.item_number
            , th.month_offset
            , th.fiscal_year
            , ROUND(AVG(csc.total_cost), 5) AS mtl_forecast_cost
            , CAST(NULL AS NUMBER)          AS frt_forecast_cost
       FROM   cst_cost_books_b          ccbb
            , cst_val_unit_combinations cvuc
            , cst_val_units_b           cvub
            , cst_std_costs             csc
            , egp_system_items_b        esi
            , cst_scenarios             cs
            , time_horizon              th
       WHERE  ccbb.cost_book_id     = cvub.cost_book_id
       AND    csc.val_unit_id       = cvub.val_unit_id
       AND    csc.cost_book_id      = ccbb.cost_book_id
       AND    esi.inventory_item_id = csc.inventory_item_id
       AND    esi.organization_id   = csc.inventory_org_id
       AND    csc.scenario_id       = cs.scenario_id
       AND    ccbb.cost_book_code   = 'KCO Reporting Cost Book'
       AND    cvub.val_unit_code    = 'KCO CO-' || cvuc.inv_org_code
       AND    cvuc.enabled_flag     = 'Y'
       AND    TO_CHAR(csc.effective_start_date, 'MON-YY') = th.period_name
       GROUP BY
              cvuc.inv_org_code
            , esi.inventory_item_id
            , esi.item_number
            , th.month_offset
            , th.fiscal_year
     )
   -- Volume Forecast (MRP Dependent Demand)
   , volume_forecasts AS
     (
       SELECT
              md.inventory_item_id
            , md.organization_id
            , mp.organization_code
            , msi.item_name
            , th.month_offset
            , th.fiscal_year
            , SUM(NVL(md.using_requirement_quantity, 0)) AS volume
       FROM   msc_demands          md
            , msc_plan_definitions mpd
            , msc_system_items     msi
            , msc_parameters       mp
            , time_horizon         th
       WHERE  md.plan_id           = mpd.plan_id
       AND    md.plan_id           = msi.plan_id
       AND    md.organization_id   = msi.organization_id
       AND    md.inventory_item_id = msi.inventory_item_id
       AND    md.organization_id   = mp.organization_id
       AND    TRUNC(md.using_assembly_demand_date, 'MM') = th.period_date
	   -- AND    mpd.WORK_AREA_TYPE   = 1
       -- AND    (mpd.compile_designator = :P_MRP_PLAN_NAME OR :P_MRP_PLAN_NAME IS NULL)
       GROUP BY
              md.inventory_item_id
            , md.organization_id
            , mp.organization_code
            , msi.item_name
            , th.month_offset
            , th.fiscal_year
     )
   -- Combined Period Facts: Mtl, Frt, Total, Variance, Qty per item/org/period
   , period_facts AS
     (
       SELECT
              esi.inventory_item_id
            , esi.organization_id
            , iod.organization_code
            , th.month_offset
            , th.fiscal_year
            , NVL(mfc.mtl_forecast_cost, 0)                                     AS mtl_cost
            , NVL(mfc.frt_forecast_cost, 0)                                     AS frt_cost
            , NVL(mfc.mtl_forecast_cost, 0) + NVL(mfc.frt_forecast_cost, 0)     AS tot_cost
            , (NVL(sc.mtl_std_cost, 0) + NVL(sc.frt_std_cost, 0))
              - (NVL(mfc.mtl_forecast_cost, 0) + NVL(mfc.frt_forecast_cost, 0)) AS variance
            , NVL(vf.volume, 0)                                                 AS qty
       FROM   egp_system_items_b     esi
            , inv_org_parameters_v   iod
            , time_horizon           th
            , standard_costs         sc
            , monthly_forecast_costs mfc
            , volume_forecasts       vf
			, egp_item_classes_vl  icv
       WHERE  esi.organization_id = iod.organization_id
       AND    icv.item_class_name IN ('Ingredient', 'Packaging')
       AND    esi.inventory_item_status_code = 'Active'
       AND    sc.inventory_item_id (+)  = esi.inventory_item_id
       AND    sc.inv_org_code (+)       = iod.organization_code
       AND    mfc.inventory_item_id (+) = esi.inventory_item_id
       AND    mfc.inv_org_code (+)      = iod.organization_code
       AND    mfc.month_offset (+)      = th.month_offset
       AND    vf.item_name (+)  = esi.ITEM_NUMBER
       AND    vf.organization_code (+)    = iod.organization_code
       AND    vf.month_offset (+)       = th.month_offset
	          AND    esi.item_catalog_group_id  = icv.item_class_id
     )
   -- Item header attributes (one row per item/org), joined once
   , item_header AS
     (
       SELECT
              esi.inventory_item_id
            , esi.organization_id
            , esi.item_number
            , esi.description
            , iod.organization_code                         AS branch
            , icv.item_class_name                            AS category
            , NVL(sc.mtl_std_cost, 0)                        AS mtl_std_cost
            , NVL(sc.frt_std_cost, 0)                        AS frt_std_cost
            , NVL(sc.mtl_std_cost, 0) + NVL(sc.frt_std_cost, 0) AS total_std_cost
       FROM   egp_system_items_vl   esi
            , inv_org_parameters_v iod
            , egp_item_classes_vl  icv
            , standard_costs       sc

       WHERE  esi.organization_id        = iod.organization_id
       AND    esi.item_catalog_group_id  = icv.item_class_id
       AND    sc.inventory_item_id (+)   = esi.inventory_item_id
       AND    sc.inv_org_code (+)        = iod.organization_code
       AND    icv.item_class_name IN ('Ingredient', 'Packaging')
       AND    esi.inventory_item_status_code =  'Active'
     )
-------------------------------------------------------------------------------
-- Final Report Query — single GROUP BY, conditional aggregation (no subqueries)
-------------------------------------------------------------------------------
SELECT
       ih.item_number || '-' || ih.branch                                     AS fid
     , ih.item_number                                                        AS item_number
     , ih.description                                                        AS item_description
     , ih.category                                                           AS category
     , ih.branch                                                             AS branch
     , ih.mtl_std_cost                                                       AS mtl_std_cost
     , ih.frt_std_cost                                                       AS frt_std_cost
     , ih.total_std_cost                                                     AS total_std_cost

     -- 24 monthly period buckets: Mtl / Frt / TOT / VAR / QTY / PPV / SPD
     , SUM(CASE WHEN pf.month_offset = 1 THEN pf.mtl_cost END)               AS mtl_p1
     , SUM(CASE WHEN pf.month_offset = 1 THEN pf.frt_cost END)               AS frt_p1
     , SUM(CASE WHEN pf.month_offset = 1 THEN pf.tot_cost END)               AS tot_p1
     , SUM(CASE WHEN pf.month_offset = 1 THEN pf.variance END)              AS var_p1
     , SUM(CASE WHEN pf.month_offset = 1 THEN pf.qty END)                   AS qty_p1
     , SUM(CASE WHEN pf.month_offset = 1 THEN pf.variance * pf.qty END)     AS ppv_p1
     , SUM(CASE WHEN pf.month_offset = 1 THEN pf.tot_cost * pf.qty END)     AS spd_p1
     , SUM(CASE WHEN pf.month_offset = 2 THEN pf.mtl_cost END)               AS mtl_p2
     , SUM(CASE WHEN pf.month_offset = 2 THEN pf.frt_cost END)               AS frt_p2
     , SUM(CASE WHEN pf.month_offset = 2 THEN pf.tot_cost END)               AS tot_p2
     , SUM(CASE WHEN pf.month_offset = 2 THEN pf.variance END)              AS var_p2
     , SUM(CASE WHEN pf.month_offset = 2 THEN pf.qty END)                   AS qty_p2
     , SUM(CASE WHEN pf.month_offset = 2 THEN pf.variance * pf.qty END)     AS ppv_p2
     , SUM(CASE WHEN pf.month_offset = 2 THEN pf.tot_cost * pf.qty END)     AS spd_p2
     , SUM(CASE WHEN pf.month_offset = 3 THEN pf.mtl_cost END)               AS mtl_p3
     , SUM(CASE WHEN pf.month_offset = 3 THEN pf.frt_cost END)               AS frt_p3
     , SUM(CASE WHEN pf.month_offset = 3 THEN pf.tot_cost END)               AS tot_p3
     , SUM(CASE WHEN pf.month_offset = 3 THEN pf.variance END)              AS var_p3
     , SUM(CASE WHEN pf.month_offset = 3 THEN pf.qty END)                   AS qty_p3
     , SUM(CASE WHEN pf.month_offset = 3 THEN pf.variance * pf.qty END)     AS ppv_p3
     , SUM(CASE WHEN pf.month_offset = 3 THEN pf.tot_cost * pf.qty END)     AS spd_p3
     , SUM(CASE WHEN pf.month_offset = 4 THEN pf.mtl_cost END)               AS mtl_p4
     , SUM(CASE WHEN pf.month_offset = 4 THEN pf.frt_cost END)               AS frt_p4
     , SUM(CASE WHEN pf.month_offset = 4 THEN pf.tot_cost END)               AS tot_p4
     , SUM(CASE WHEN pf.month_offset = 4 THEN pf.variance END)              AS var_p4
     , SUM(CASE WHEN pf.month_offset = 4 THEN pf.qty END)                   AS qty_p4
     , SUM(CASE WHEN pf.month_offset = 4 THEN pf.variance * pf.qty END)     AS ppv_p4
     , SUM(CASE WHEN pf.month_offset = 4 THEN pf.tot_cost * pf.qty END)     AS spd_p4
     , SUM(CASE WHEN pf.month_offset = 5 THEN pf.mtl_cost END)               AS mtl_p5
     , SUM(CASE WHEN pf.month_offset = 5 THEN pf.frt_cost END)               AS frt_p5
     , SUM(CASE WHEN pf.month_offset = 5 THEN pf.tot_cost END)               AS tot_p5
     , SUM(CASE WHEN pf.month_offset = 5 THEN pf.variance END)              AS var_p5
     , SUM(CASE WHEN pf.month_offset = 5 THEN pf.qty END)                   AS qty_p5
     , SUM(CASE WHEN pf.month_offset = 5 THEN pf.variance * pf.qty END)     AS ppv_p5
     , SUM(CASE WHEN pf.month_offset = 5 THEN pf.tot_cost * pf.qty END)     AS spd_p5
     , SUM(CASE WHEN pf.month_offset = 6 THEN pf.mtl_cost END)               AS mtl_p6
     , SUM(CASE WHEN pf.month_offset = 6 THEN pf.frt_cost END)               AS frt_p6
     , SUM(CASE WHEN pf.month_offset = 6 THEN pf.tot_cost END)               AS tot_p6
     , SUM(CASE WHEN pf.month_offset = 6 THEN pf.variance END)              AS var_p6
     , SUM(CASE WHEN pf.month_offset = 6 THEN pf.qty END)                   AS qty_p6
     , SUM(CASE WHEN pf.month_offset = 6 THEN pf.variance * pf.qty END)     AS ppv_p6
     , SUM(CASE WHEN pf.month_offset = 6 THEN pf.tot_cost * pf.qty END)     AS spd_p6
     , SUM(CASE WHEN pf.month_offset = 7 THEN pf.mtl_cost END)               AS mtl_p7
     , SUM(CASE WHEN pf.month_offset = 7 THEN pf.frt_cost END)               AS frt_p7
     , SUM(CASE WHEN pf.month_offset = 7 THEN pf.tot_cost END)               AS tot_p7
     , SUM(CASE WHEN pf.month_offset = 7 THEN pf.variance END)              AS var_p7
     , SUM(CASE WHEN pf.month_offset = 7 THEN pf.qty END)                   AS qty_p7
     , SUM(CASE WHEN pf.month_offset = 7 THEN pf.variance * pf.qty END)     AS ppv_p7
     , SUM(CASE WHEN pf.month_offset = 7 THEN pf.tot_cost * pf.qty END)     AS spd_p7
     , SUM(CASE WHEN pf.month_offset = 8 THEN pf.mtl_cost END)               AS mtl_p8
     , SUM(CASE WHEN pf.month_offset = 8 THEN pf.frt_cost END)               AS frt_p8
     , SUM(CASE WHEN pf.month_offset = 8 THEN pf.tot_cost END)               AS tot_p8
     , SUM(CASE WHEN pf.month_offset = 8 THEN pf.variance END)              AS var_p8
     , SUM(CASE WHEN pf.month_offset = 8 THEN pf.qty END)                   AS qty_p8
     , SUM(CASE WHEN pf.month_offset = 8 THEN pf.variance * pf.qty END)     AS ppv_p8
     , SUM(CASE WHEN pf.month_offset = 8 THEN pf.tot_cost * pf.qty END)     AS spd_p8
     , SUM(CASE WHEN pf.month_offset = 9 THEN pf.mtl_cost END)               AS mtl_p9
     , SUM(CASE WHEN pf.month_offset = 9 THEN pf.frt_cost END)               AS frt_p9
     , SUM(CASE WHEN pf.month_offset = 9 THEN pf.tot_cost END)               AS tot_p9
     , SUM(CASE WHEN pf.month_offset = 9 THEN pf.variance END)              AS var_p9
     , SUM(CASE WHEN pf.month_offset = 9 THEN pf.qty END)                   AS qty_p9
     , SUM(CASE WHEN pf.month_offset = 9 THEN pf.variance * pf.qty END)     AS ppv_p9
     , SUM(CASE WHEN pf.month_offset = 9 THEN pf.tot_cost * pf.qty END)     AS spd_p9
     , SUM(CASE WHEN pf.month_offset = 10 THEN pf.mtl_cost END)              AS mtl_p10
     , SUM(CASE WHEN pf.month_offset = 10 THEN pf.frt_cost END)              AS frt_p10
     , SUM(CASE WHEN pf.month_offset = 10 THEN pf.tot_cost END)              AS tot_p10
     , SUM(CASE WHEN pf.month_offset = 10 THEN pf.variance END)             AS var_p10
     , SUM(CASE WHEN pf.month_offset = 10 THEN pf.qty END)                  AS qty_p10
     , SUM(CASE WHEN pf.month_offset = 10 THEN pf.variance * pf.qty END)    AS ppv_p10
     , SUM(CASE WHEN pf.month_offset = 10 THEN pf.tot_cost * pf.qty END)    AS spd_p10
     , SUM(CASE WHEN pf.month_offset = 11 THEN pf.mtl_cost END)              AS mtl_p11
     , SUM(CASE WHEN pf.month_offset = 11 THEN pf.frt_cost END)              AS frt_p11
     , SUM(CASE WHEN pf.month_offset = 11 THEN pf.tot_cost END)              AS tot_p11
     , SUM(CASE WHEN pf.month_offset = 11 THEN pf.variance END)             AS var_p11
     , SUM(CASE WHEN pf.month_offset = 11 THEN pf.qty END)                  AS qty_p11
     , SUM(CASE WHEN pf.month_offset = 11 THEN pf.variance * pf.qty END)    AS ppv_p11
     , SUM(CASE WHEN pf.month_offset = 11 THEN pf.tot_cost * pf.qty END)    AS spd_p11
     , SUM(CASE WHEN pf.month_offset = 12 THEN pf.mtl_cost END)              AS mtl_p12
     , SUM(CASE WHEN pf.month_offset = 12 THEN pf.frt_cost END)              AS frt_p12
     , SUM(CASE WHEN pf.month_offset = 12 THEN pf.tot_cost END)              AS tot_p12
     , SUM(CASE WHEN pf.month_offset = 12 THEN pf.variance END)             AS var_p12
     , SUM(CASE WHEN pf.month_offset = 12 THEN pf.qty END)                  AS qty_p12
     , SUM(CASE WHEN pf.month_offset = 12 THEN pf.variance * pf.qty END)    AS ppv_p12
     , SUM(CASE WHEN pf.month_offset = 12 THEN pf.tot_cost * pf.qty END)    AS spd_p12
     , SUM(CASE WHEN pf.month_offset = 13 THEN pf.mtl_cost END)              AS mtl_p13
     , SUM(CASE WHEN pf.month_offset = 13 THEN pf.frt_cost END)              AS frt_p13
     , SUM(CASE WHEN pf.month_offset = 13 THEN pf.tot_cost END)              AS tot_p13
     , SUM(CASE WHEN pf.month_offset = 13 THEN pf.variance END)             AS var_p13
     , SUM(CASE WHEN pf.month_offset = 13 THEN pf.qty END)                  AS qty_p13
     , SUM(CASE WHEN pf.month_offset = 13 THEN pf.variance * pf.qty END)    AS ppv_p13
     , SUM(CASE WHEN pf.month_offset = 13 THEN pf.tot_cost * pf.qty END)    AS spd_p13
     , SUM(CASE WHEN pf.month_offset = 14 THEN pf.mtl_cost END)              AS mtl_p14
     , SUM(CASE WHEN pf.month_offset = 14 THEN pf.frt_cost END)              AS frt_p14
     , SUM(CASE WHEN pf.month_offset = 14 THEN pf.tot_cost END)              AS tot_p14
     , SUM(CASE WHEN pf.month_offset = 14 THEN pf.variance END)             AS var_p14
     , SUM(CASE WHEN pf.month_offset = 14 THEN pf.qty END)                  AS qty_p14
     , SUM(CASE WHEN pf.month_offset = 14 THEN pf.variance * pf.qty END)    AS ppv_p14
     , SUM(CASE WHEN pf.month_offset = 14 THEN pf.tot_cost * pf.qty END)    AS spd_p14
     , SUM(CASE WHEN pf.month_offset = 15 THEN pf.mtl_cost END)              AS mtl_p15
     , SUM(CASE WHEN pf.month_offset = 15 THEN pf.frt_cost END)              AS frt_p15
     , SUM(CASE WHEN pf.month_offset = 15 THEN pf.tot_cost END)              AS tot_p15
     , SUM(CASE WHEN pf.month_offset = 15 THEN pf.variance END)             AS var_p15
     , SUM(CASE WHEN pf.month_offset = 15 THEN pf.qty END)                  AS qty_p15
     , SUM(CASE WHEN pf.month_offset = 15 THEN pf.variance * pf.qty END)    AS ppv_p15
     , SUM(CASE WHEN pf.month_offset = 15 THEN pf.tot_cost * pf.qty END)    AS spd_p15
     , SUM(CASE WHEN pf.month_offset = 16 THEN pf.mtl_cost END)              AS mtl_p16
     , SUM(CASE WHEN pf.month_offset = 16 THEN pf.frt_cost END)              AS frt_p16
     , SUM(CASE WHEN pf.month_offset = 16 THEN pf.tot_cost END)              AS tot_p16
     , SUM(CASE WHEN pf.month_offset = 16 THEN pf.variance END)             AS var_p16
     , SUM(CASE WHEN pf.month_offset = 16 THEN pf.qty END)                  AS qty_p16
     , SUM(CASE WHEN pf.month_offset = 16 THEN pf.variance * pf.qty END)    AS ppv_p16
     , SUM(CASE WHEN pf.month_offset = 16 THEN pf.tot_cost * pf.qty END)    AS spd_p16
     , SUM(CASE WHEN pf.month_offset = 17 THEN pf.mtl_cost END)              AS mtl_p17
     , SUM(CASE WHEN pf.month_offset = 17 THEN pf.frt_cost END)              AS frt_p17
     , SUM(CASE WHEN pf.month_offset = 17 THEN pf.tot_cost END)              AS tot_p17
     , SUM(CASE WHEN pf.month_offset = 17 THEN pf.variance END)             AS var_p17
     , SUM(CASE WHEN pf.month_offset = 17 THEN pf.qty END)                  AS qty_p17
     , SUM(CASE WHEN pf.month_offset = 17 THEN pf.variance * pf.qty END)    AS ppv_p17
     , SUM(CASE WHEN pf.month_offset = 17 THEN pf.tot_cost * pf.qty END)    AS spd_p17
     , SUM(CASE WHEN pf.month_offset = 18 THEN pf.mtl_cost END)              AS mtl_p18
     , SUM(CASE WHEN pf.month_offset = 18 THEN pf.frt_cost END)              AS frt_p18
     , SUM(CASE WHEN pf.month_offset = 18 THEN pf.tot_cost END)              AS tot_p18
     , SUM(CASE WHEN pf.month_offset = 18 THEN pf.variance END)             AS var_p18
     , SUM(CASE WHEN pf.month_offset = 18 THEN pf.qty END)                  AS qty_p18
     , SUM(CASE WHEN pf.month_offset = 18 THEN pf.variance * pf.qty END)    AS ppv_p18
     , SUM(CASE WHEN pf.month_offset = 18 THEN pf.tot_cost * pf.qty END)    AS spd_p18
     , SUM(CASE WHEN pf.month_offset = 19 THEN pf.mtl_cost END)              AS mtl_p19
     , SUM(CASE WHEN pf.month_offset = 19 THEN pf.frt_cost END)              AS frt_p19
     , SUM(CASE WHEN pf.month_offset = 19 THEN pf.tot_cost END)              AS tot_p19
     , SUM(CASE WHEN pf.month_offset = 19 THEN pf.variance END)             AS var_p19
     , SUM(CASE WHEN pf.month_offset = 19 THEN pf.qty END)                  AS qty_p19
     , SUM(CASE WHEN pf.month_offset = 19 THEN pf.variance * pf.qty END)    AS ppv_p19
     , SUM(CASE WHEN pf.month_offset = 19 THEN pf.tot_cost * pf.qty END)    AS spd_p19
     , SUM(CASE WHEN pf.month_offset = 20 THEN pf.mtl_cost END)              AS mtl_p20
     , SUM(CASE WHEN pf.month_offset = 20 THEN pf.frt_cost END)              AS frt_p20
     , SUM(CASE WHEN pf.month_offset = 20 THEN pf.tot_cost END)              AS tot_p20
     , SUM(CASE WHEN pf.month_offset = 20 THEN pf.variance END)             AS var_p20
     , SUM(CASE WHEN pf.month_offset = 20 THEN pf.qty END)                  AS qty_p20
     , SUM(CASE WHEN pf.month_offset = 20 THEN pf.variance * pf.qty END)    AS ppv_p20
     , SUM(CASE WHEN pf.month_offset = 20 THEN pf.tot_cost * pf.qty END)    AS spd_p20
     , SUM(CASE WHEN pf.month_offset = 21 THEN pf.mtl_cost END)              AS mtl_p21
     , SUM(CASE WHEN pf.month_offset = 21 THEN pf.frt_cost END)              AS frt_p21
     , SUM(CASE WHEN pf.month_offset = 21 THEN pf.tot_cost END)              AS tot_p21
     , SUM(CASE WHEN pf.month_offset = 21 THEN pf.variance END)             AS var_p21
     , SUM(CASE WHEN pf.month_offset = 21 THEN pf.qty END)                  AS qty_p21
     , SUM(CASE WHEN pf.month_offset = 21 THEN pf.variance * pf.qty END)    AS ppv_p21
     , SUM(CASE WHEN pf.month_offset = 21 THEN pf.tot_cost * pf.qty END)    AS spd_p21
     , SUM(CASE WHEN pf.month_offset = 22 THEN pf.mtl_cost END)              AS mtl_p22
     , SUM(CASE WHEN pf.month_offset = 22 THEN pf.frt_cost END)              AS frt_p22
     , SUM(CASE WHEN pf.month_offset = 22 THEN pf.tot_cost END)              AS tot_p22
     , SUM(CASE WHEN pf.month_offset = 22 THEN pf.variance END)             AS var_p22
     , SUM(CASE WHEN pf.month_offset = 22 THEN pf.qty END)                  AS qty_p22
     , SUM(CASE WHEN pf.month_offset = 22 THEN pf.variance * pf.qty END)    AS ppv_p22
     , SUM(CASE WHEN pf.month_offset = 22 THEN pf.tot_cost * pf.qty END)    AS spd_p22
     , SUM(CASE WHEN pf.month_offset = 23 THEN pf.mtl_cost END)              AS mtl_p23
     , SUM(CASE WHEN pf.month_offset = 23 THEN pf.frt_cost END)              AS frt_p23
     , SUM(CASE WHEN pf.month_offset = 23 THEN pf.tot_cost END)              AS tot_p23
     , SUM(CASE WHEN pf.month_offset = 23 THEN pf.variance END)             AS var_p23
     , SUM(CASE WHEN pf.month_offset = 23 THEN pf.qty END)                  AS qty_p23
     , SUM(CASE WHEN pf.month_offset = 23 THEN pf.variance * pf.qty END)    AS ppv_p23
     , SUM(CASE WHEN pf.month_offset = 23 THEN pf.tot_cost * pf.qty END)    AS spd_p23
     , SUM(CASE WHEN pf.month_offset = 24 THEN pf.mtl_cost END)              AS mtl_p24
     , SUM(CASE WHEN pf.month_offset = 24 THEN pf.frt_cost END)              AS frt_p24
     , SUM(CASE WHEN pf.month_offset = 24 THEN pf.tot_cost END)              AS tot_p24
     , SUM(CASE WHEN pf.month_offset = 24 THEN pf.variance END)             AS var_p24
     , SUM(CASE WHEN pf.month_offset = 24 THEN pf.qty END)                  AS qty_p24
     , SUM(CASE WHEN pf.month_offset = 24 THEN pf.variance * pf.qty END)    AS ppv_p24
     , SUM(CASE WHEN pf.month_offset = 24 THEN pf.tot_cost * pf.qty END)    AS spd_p24
	 , pf.fiscal_year

     -- Fiscal-Year Subtotals: Current (fy_rank=1), Next (fy_rank=2), Third (fy_rank=3)
     -- , SUM(CASE WHEN fy.fy_rank = 1 THEN pf.qty END)                        AS current_qty
     -- , SUM(CASE WHEN fy.fy_rank = 1 THEN pf.variance * pf.qty END)          AS current_ppv
     -- , SUM(CASE WHEN fy.fy_rank = 1 THEN pf.tot_cost * pf.qty END)          AS current_spend
     -- , SUM(CASE WHEN fy.fy_rank = 2 THEN pf.qty END)                        AS next_qty
     -- , SUM(CASE WHEN fy.fy_rank = 2 THEN pf.variance * pf.qty END)          AS next_ppv
     -- , SUM(CASE WHEN fy.fy_rank = 2 THEN pf.tot_cost * pf.qty END)          AS next_spend
     -- , SUM(CASE WHEN fy.fy_rank = 3 THEN pf.qty END)                        AS third_qty
     -- , SUM(CASE WHEN fy.fy_rank = 3 THEN pf.variance * pf.qty END)          AS third_ppv
     -- , SUM(CASE WHEN fy.fy_rank = 3 THEN pf.tot_cost * pf.qty END)          AS third_spend

FROM   item_header   ih
     , period_facts   pf
     -- , fiscal_years   fy
WHERE  
1=1
AND  ih.inventory_item_id   = pf.inventory_item_id (+)
AND  ih.organization_id     = pf.organization_id(+)
-- AND  pf.fiscal_year         = fy.fiscal_year
GROUP BY
       ih.item_number
     , ih.description
     , ih.branch
     , ih.category
     , ih.mtl_std_cost
     , ih.frt_std_cost
     , ih.total_std_cost
	 , pf.fiscal_year
ORDER BY
       ih.category
     , ih.item_number
     , ih.branch