-- ============================================================
-- REPORT  : Costing Items (planning)
-- MODULE  : 04_plan-make-move / planning
-- TABLES  : CST_COST_BOOKS_B, CST_SCENARIOS, CST_STD_COSTS, CST_VAL_UNIT_COMBINATIONS, CST_VAL_UNITS_B, EGP_ITEM_CLASSES_VL, EGP_SYSTEM_ITEMS_B, EGP_SYSTEM_ITEMS_VL, INV_ORG_PARAMETERS_V, MSC_DEMANDS, MSC_PARAMETERS, MSC_PLAN_DEFINITIONS, MSC_SYSTEM_ITEMS
-- PARAMS  : :P_START_FISCAL_MONTH
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 977.sql (last saved 2026-11-25)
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
                   LEVEL                                                                                                           AS month_offset
                 , ADD_MONTHS(TO_DATE(:P_START_FISCAL_MONTH, 'Mon-RR', 'NLS_DATE_LANGUAGE=ENGLISH'), LEVEL - 1)                    AS period_date
                 , TO_CHAR(ADD_MONTHS(TO_DATE(:P_START_FISCAL_MONTH, 'Mon-RR', 'NLS_DATE_LANGUAGE=ENGLISH'), LEVEL - 1), 'MON-YY') AS period_name
                 , TO_CHAR(ADD_MONTHS(TO_DATE(:P_START_FISCAL_MONTH, 'Mon-RR', 'NLS_DATE_LANGUAGE=ENGLISH'), LEVEL - 1), 'YYYY')   AS fiscal_year
            FROM   DUAL CONNECT BY LEVEL <= 24 )
     -- Fiscal year buckets (Current / Next / Third) derived from time_horizon
   , fiscal_years AS
     (
                     SELECT DISTINCT
                                     fiscal_year
                                   , DENSE_RANK() OVER (ORDER BY fiscal_year) AS fy_rank
                     FROM            time_horizon )
     -- Standard Cost (Current Published Standard Cost Scenario)
   , standard_costs AS
     (
            SELECT
                   esi.inventory_item_id
                 , esi.item_number
                 , cvuc.inv_org_code
                 , ROUND(csc.total_cost, 5)  AS mtl_std_cost
                 , CAST(NULL AS NUMBER)      AS frt_std_cost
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
            AND    cvub.val_unit_code    = 'KCO_CST_ORG_'
                   ||cvuc.inv_org_code
                   ||'_INV'
            AND    csc.status_code                          = 'PUBLISHED'
            AND    csc.effective_start_date                 <= SYSDATE
            AND    NVL(csc.effective_end_date, SYSDATE + 1) > SYSDATE )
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
              FROM     cst_cost_books_b              ccbb
                     , cst_val_unit_combinations     cvuc
                     , cst_val_units_b               cvub
                     , cst_std_costs                 csc
                     , egp_system_items_b            esi
                     , cst_scenarios                 cs
                     , time_horizon                  th
              WHERE    ccbb.cost_book_id     = cvub.cost_book_id
              AND      csc.val_unit_id       = cvub.val_unit_id
              AND      csc.cost_book_id      = ccbb.cost_book_id
              AND      esi.inventory_item_id = csc.inventory_item_id
              AND      esi.organization_id   = csc.inventory_org_id
              AND      csc.scenario_id       = cs.scenario_id
              AND      ccbb.cost_book_code   = 'KCO Reporting Cost Book'
              AND      cvub.val_unit_code    = 'KCO CO-'
                       ||cvuc.inv_org_code
              AND      cvuc.enabled_flag                           = 'Y'
              AND      TO_CHAR(csc.effective_start_date, 'MON-YY') = th.period_name
              GROUP BY cvuc.inv_org_code
                     , esi.inventory_item_id
                     , esi.item_number
                     , th.month_offset
                     , th.fiscal_year )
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
              FROM     msc_demands                                md
                     , msc_plan_definitions                       mpd
                     , msc_system_items                           msi
                     , msc_parameters                             mp
                     , time_horizon                               th
              WHERE    md.plan_id                                 = mpd.plan_id
              AND      md.plan_id                                 = msi.plan_id
              AND      md.organization_id                         = msi.organization_id
              AND      md.inventory_item_id                       = msi.inventory_item_id
              AND      md.organization_id                         = mp.organization_id
              AND      TRUNC(md.using_assembly_demand_date, 'MM') = th.period_date
                       -- AND    mpd.WORK_AREA_TYPE   = 1
                       -- AND    (mpd.compile_designator = :P_MRP_PLAN_NAME OR :P_MRP_PLAN_NAME IS NULL)
              GROUP BY md.inventory_item_id
                     , md.organization_id
                     , mp.organization_code
                     , msi.item_name
                     , th.month_offset
                     , th.fiscal_year )
     -- Combined Period Facts: Mtl, Frt, Total, Variance, Qty per item/org/period
   , period_facts AS
     (
            SELECT
                   esi.inventory_item_id
                 , esi.organization_id
                 , iod.organization_code
                 , esi.item_type
				 , icv.ITEM_CLASS_NAME
                   , th.month_offset
                   , th.fiscal_year
                   , NVL(mfc.mtl_forecast_cost, 0)                                                                                         AS mtl_cost
                   , NVL(mfc.frt_forecast_cost, 0)                                                                                         AS frt_cost
                   , NVL(mfc.mtl_forecast_cost, 0)                       + NVL(mfc.frt_forecast_cost, 0)                                   AS tot_cost
                   , (NVL(sc.mtl_std_cost, 0) + NVL(sc.frt_std_cost, 0)) - (NVL(mfc.mtl_forecast_cost, 0) + NVL(mfc.frt_forecast_cost, 0)) AS variance
                   , NVL(vf.volume, 0)                                                                                                     AS qty
				   , esi.inventory_item_status_code
                   ---------
            FROM   egp_system_items_b   esi
                 , inv_org_parameters_v iod
				 ,  egp_item_classes_vl                           icv
                   , time_horizon           th
                   , standard_costs         sc
                   , monthly_forecast_costs mfc
                   , volume_forecasts                                                                                                      vf
            WHERE  esi.organization_id = iod.organization_id
			AND      esi.ITEM_CATALOG_GROUP_ID = icv.item_class_id
            AND    icv.ITEM_CLASS_NAME IN ('Ingredient'
            , 'Packaging')
            AND    esi.inventory_item_status_code = 'Active'
            AND    sc.inventory_item_id ( +)      = esi.inventory_item_id
            AND    sc.inv_org_code (      +)      = iod.organization_code
            AND    mfc.inventory_item_id (+)      = esi.inventory_item_id
            AND    mfc.inv_org_code (     +)      = iod.organization_code
            AND    mfc.month_offset (     +)      = th.month_offset
            AND    vf.item_name (         +)      = esi.ITEM_NUMBER
            AND    vf.organization_code ( +)      = iod.organization_code
            AND    vf.month_offset (      +)      = th.month_offset
            ---
     )
     -- Item header attributes (one row per item/org), joined once
   , item_header AS
     (
            SELECT
                   esi.inventory_item_id
                 , esi.organization_id
                 , esi.item_number
                 , esi.description
                 , iod.organization_code                             AS branch
                 , icv.item_class_name                               AS category
                 , NVL(sc.mtl_std_cost, 0)                           AS mtl_std_cost
                 , NVL(sc.frt_std_cost, 0)                           AS frt_std_cost
                 , NVL(sc.mtl_std_cost, 0) + NVL(sc.frt_std_cost, 0) AS total_std_cost
                   -----
				  
            FROM   egp_system_items_vl  esi
                 , inv_org_parameters_v iod
                 , egp_item_classes_vl  icv
                 , standard_costs       sc
                 
            WHERE  esi.organization_id       = iod.organization_id
            AND    esi.item_catalog_group_id = icv.item_class_id
            AND    sc.inventory_item_id (+)  = esi.inventory_item_id
            AND    sc.inv_org_code (     +)  = iod.organization_code
                   -- AND    esi.item_type IN ('Ingredients', 'Packaging')
            AND    esi.inventory_item_status_code = 'Active'
             )
select
       *
FROM   period_facts
       -- where  item_name        ='304-0100'
where  inventory_item_id=100000030256938