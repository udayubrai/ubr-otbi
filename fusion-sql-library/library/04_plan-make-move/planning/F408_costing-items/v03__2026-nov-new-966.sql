-- ============================================================
-- REPORT  : Costing Items (planning)
-- MODULE  : 04_plan-make-move / planning
-- TABLES  : CST_COST_BOOKS_B, CST_SCENARIOS, CST_STD_COSTS, CST_VAL_UNIT_COMBINATIONS, CST_VAL_UNITS_B, EGP_ITEM_CLASSES_VL, EGP_SYSTEM_ITEMS_B, EGP_SYSTEM_ITEMS_VL, INV_ORG_PARAMETERS_V, MSC_DEMANDS, MSC_PARAMETERS, MSC_PLAN_DEFINITIONS, MSC_SYSTEM_ITEMS
-- PARAMS  : :P_START_FISCAL_MONTH
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 966.sql (last saved 2026-11-25)
-- FAMILY  : F408 (variant)
-- TAGS    : costing, items
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
/*
================================================================================
REPORT NAME : 24 Month FCPPV for Finance
PURPOSE     : Presents Future Price Cost projections in 24 monthly buckets
              (2-year rolling horizon, spanning up to 3 fiscal years) and
              compares Total Standard Cost vs Total Forecast Cost, with
              Volume Forecast, PPV, and Spend by period, plus fiscal-year
              subtotal columns (Current / Next / Third).
DATA SOURCE : Oracle Fusion ERP Release 26A Base Tables
PARAMETER   : :P_START_FISCAL_MONTH (Format: 'Mon-RR', e.g. 'Jan-26')
SCOPE       : User Item Type IN ('Ingredients','Packaging');
              Item Status NOT IN ('Obsolete','Inactive')
SORT        : Category, Item Number, Inventory Organization Code
================================================================================
*/
WITH time_horizon AS
     (
       SELECT
              LEVEL                                                                                            AS month_offset
            , ADD_MONTHS(TO_DATE(:P_START_FISCAL_MONTH, 'Mon-RR', 'NLS_DATE_LANGUAGE=ENGLISH'), LEVEL - 1)     AS period_date
            , TO_CHAR(ADD_MONTHS(TO_DATE(:P_START_FISCAL_MONTH, 'Mon-RR', 'NLS_DATE_LANGUAGE=ENGLISH'), LEVEL - 1), 'MON-YY')  AS period_name
            , TO_CHAR(ADD_MONTHS(TO_DATE(:P_START_FISCAL_MONTH, 'Mon-RR', 'NLS_DATE_LANGUAGE=ENGLISH'), LEVEL - 1), 'YYYY')    AS fiscal_year
            , TO_CHAR(ADD_MONTHS(TO_DATE(:P_START_FISCAL_MONTH, 'Mon-RR', 'NLS_DATE_LANGUAGE=ENGLISH'), LEVEL - 1), 'YYYYMM') AS period_yyyymm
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
   -- Standard Cost (Current Fiscal Year Published Standard Cost Scenario)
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
	   -- AND    mpd.WORK_AREA_TYPE   = 1
       AND    TRUNC(md.using_assembly_demand_date, 'MM') = th.period_date
       -- AND    (mpd.compile_designator = :P_MRP_PLAN_NAME OR :P_MRP_PLAN_NAME IS NULL)
       GROUP BY
              md.inventory_item_id
            , md.organization_id
            , mp.organization_code
            , msi.item_name
            , th.month_offset
            , th.fiscal_year
     )
   -- Combined Period Facts: Mtl, Frt, Total, Variance, Qty, PPV, Spend per month_offset
   , period_facts AS
     (
       SELECT
              th.month_offset
            , th.fiscal_year
            , th.period_yyyymm
            , esi.inventory_item_id
            , esi.organization_id
            , iod.organization_code
            , NVL(mfc.mtl_forecast_cost, 0)                                    AS mtl_cost
            , NVL(mfc.frt_forecast_cost, 0)                                    AS frt_cost
            , NVL(mfc.mtl_forecast_cost, 0) + NVL(mfc.frt_forecast_cost, 0)    AS tot_cost
            , (NVL(sc.mtl_std_cost, 0) + NVL(sc.frt_std_cost, 0))
              - (NVL(mfc.mtl_forecast_cost, 0) + NVL(mfc.frt_forecast_cost, 0)) AS variance
            , NVL(vf.volume, 0)                                                AS qty
       FROM   egp_system_items_b   esi
            , inv_org_parameters_v iod
            , time_horizon         th
            , standard_costs       sc
            , monthly_forecast_costs mfc
            , volume_forecasts     vf
       WHERE  esi.organization_id = iod.organization_id
       AND    sc.inventory_item_id (+)  = esi.inventory_item_id
       AND    sc.inv_org_code (+)       = iod.organization_code
       AND    mfc.inventory_item_id (+) = esi.inventory_item_id
       AND    mfc.inv_org_code (+)      = iod.organization_code
       AND    mfc.month_offset (+)      = th.month_offset
       AND    vf.item_name (+)  = esi.ITEM_NUMBER
       AND    vf.organization_code (+)    = iod.organization_code
       AND    vf.month_offset (+)       = th.month_offset
     )
-------------------------------------------------------------------------------
-- Final Report Query
-------------------------------------------------------------------------------
SELECT
       esi.item_number || '-' || iod.organization_code                       AS fid
     , esi.item_number                                                       AS item_number
     , esi.description                                                       AS item_description
     , icv.item_class_name                                                   AS category
     , iod.organization_code                                                 AS branch
     , NVL(sc.mtl_std_cost, 0)                                               AS mtl_std_cost
     , NVL(sc.frt_std_cost, 0)                                               AS frt_std_cost
     , NVL(sc.mtl_std_cost, 0) + NVL(sc.frt_std_cost, 0)                     AS total_std_cost
       -- 24 monthly period buckets: Mtl / Frt / TOT / VAR / QTY / PPV / SPD
     , (SELECT pf.mtl_cost  FROM period_facts pf WHERE pf.inventory_item_id (+) = esi.inventory_item_id AND pf.organization_id (+) = esi.organization_id AND pf.month_offset (+) = 1)  AS mtl_p1
     , (SELECT pf.frt_cost  FROM period_facts pf WHERE pf.inventory_item_id (+) = esi.inventory_item_id AND pf.organization_id (+) = esi.organization_id AND pf.month_offset (+) = 1)  AS frt_p1
     , (SELECT pf.tot_cost  FROM period_facts pf WHERE pf.inventory_item_id (+) = esi.inventory_item_id AND pf.organization_id (+) = esi.organization_id AND pf.month_offset (+) = 1)  AS tot_p1
     , (SELECT pf.variance  FROM period_facts pf WHERE pf.inventory_item_id (+) = esi.inventory_item_id AND pf.organization_id (+) = esi.organization_id AND pf.month_offset (+) = 1)  AS var_p1
     , (SELECT pf.qty       FROM period_facts pf WHERE pf.inventory_item_id (+) = esi.inventory_item_id AND pf.organization_id (+) = esi.organization_id AND pf.month_offset (+) = 1)  AS qty_p1
     , (SELECT pf.variance * pf.qty FROM period_facts pf WHERE pf.inventory_item_id (+) = esi.inventory_item_id AND pf.organization_id (+) = esi.organization_id AND pf.month_offset (+) = 1) AS ppv_p1
     , (SELECT pf.tot_cost  * pf.qty FROM period_facts pf WHERE pf.inventory_item_id (+) = esi.inventory_item_id AND pf.organization_id (+) = esi.organization_id AND pf.month_offset (+) = 1) AS spd_p1

     , (SELECT pf.mtl_cost  FROM period_facts pf WHERE pf.inventory_item_id (+) = esi.inventory_item_id AND pf.organization_id (+) = esi.organization_id AND pf.month_offset (+) = 2)  AS mtl_p2
     , (SELECT pf.frt_cost  FROM period_facts pf WHERE pf.inventory_item_id (+) = esi.inventory_item_id AND pf.organization_id (+) = esi.organization_id AND pf.month_offset (+) = 2)  AS frt_p2
     , (SELECT pf.tot_cost  FROM period_facts pf WHERE pf.inventory_item_id (+) = esi.inventory_item_id AND pf.organization_id (+) = esi.organization_id AND pf.month_offset (+) = 2)  AS tot_p2
     , (SELECT pf.variance  FROM period_facts pf WHERE pf.inventory_item_id (+) = esi.inventory_item_id AND pf.organization_id (+) = esi.organization_id AND pf.month_offset (+) = 2)  AS var_p2
     , (SELECT pf.qty       FROM period_facts pf WHERE pf.inventory_item_id (+) = esi.inventory_item_id AND pf.organization_id (+) = esi.organization_id AND pf.month_offset (+) = 2)  AS qty_p2
     , (SELECT pf.variance * pf.qty FROM period_facts pf WHERE pf.inventory_item_id (+) = esi.inventory_item_id AND pf.organization_id (+) = esi.organization_id AND pf.month_offset (+) = 2) AS ppv_p2
     , (SELECT pf.tot_cost  * pf.qty FROM period_facts pf WHERE pf.inventory_item_id (+) = esi.inventory_item_id AND pf.organization_id (+) = esi.organization_id AND pf.month_offset (+) = 2) AS spd_p2

     , (SELECT pf.mtl_cost  FROM period_facts pf WHERE pf.inventory_item_id (+) = esi.inventory_item_id AND pf.organization_id (+) = esi.organization_id AND pf.month_offset (+) = 3)  AS mtl_p3
     , (SELECT pf.frt_cost  FROM period_facts pf WHERE pf.inventory_item_id (+) = esi.inventory_item_id AND pf.organization_id (+) = esi.organization_id AND pf.month_offset (+) = 3)  AS frt_p3
     , (SELECT pf.tot_cost  FROM period_facts pf WHERE pf.inventory_item_id (+) = esi.inventory_item_id AND pf.organization_id (+) = esi.organization_id AND pf.month_offset (+) = 3)  AS tot_p3
     , (SELECT pf.variance  FROM period_facts pf WHERE pf.inventory_item_id (+) = esi.inventory_item_id AND pf.organization_id (+) = esi.organization_id AND pf.month_offset (+) = 3)  AS var_p3
     , (SELECT pf.qty       FROM period_facts pf WHERE pf.inventory_item_id (+) = esi.inventory_item_id AND pf.organization_id (+) = esi.organization_id AND pf.month_offset (+) = 3)  AS qty_p3
     , (SELECT pf.variance * pf.qty FROM period_facts pf WHERE pf.inventory_item_id (+) = esi.inventory_item_id AND pf.organization_id (+) = esi.organization_id AND pf.month_offset (+) = 3) AS ppv_p3
     , (SELECT pf.tot_cost  * pf.qty FROM period_facts pf WHERE pf.inventory_item_id (+) = esi.inventory_item_id AND pf.organization_id (+) = esi.organization_id AND pf.month_offset (+) = 3) AS spd_p3

     , (SELECT pf.mtl_cost  FROM period_facts pf WHERE pf.inventory_item_id (+) = esi.inventory_item_id AND pf.organization_id (+) = esi.organization_id AND pf.month_offset (+) = 4)  AS mtl_p4
     , (SELECT pf.frt_cost  FROM period_facts pf WHERE pf.inventory_item_id (+) = esi.inventory_item_id AND pf.organization_id (+) = esi.organization_id AND pf.month_offset (+) = 4)  AS frt_p4
     , (SELECT pf.tot_cost  FROM period_facts pf WHERE pf.inventory_item_id (+) = esi.inventory_item_id AND pf.organization_id (+) = esi.organization_id AND pf.month_offset (+) = 4)  AS tot_p4
     , (SELECT pf.variance  FROM period_facts pf WHERE pf.inventory_item_id (+) = esi.inventory_item_id AND pf.organization_id (+) = esi.organization_id AND pf.month_offset (+) = 4)  AS var_p4
     , (SELECT pf.qty       FROM period_facts pf WHERE pf.inventory_item_id (+) = esi.inventory_item_id AND pf.organization_id (+) = esi.organization_id AND pf.month_offset (+) = 4)  AS qty_p4
     , (SELECT pf.variance * pf.qty FROM period_facts pf WHERE pf.inventory_item_id (+) = esi.inventory_item_id AND pf.organization_id (+) = esi.organization_id AND pf.month_offset (+) = 4) AS ppv_p4
     , (SELECT pf.tot_cost  * pf.qty FROM period_facts pf WHERE pf.inventory_item_id (+) = esi.inventory_item_id AND pf.organization_id (+) = esi.organization_id AND pf.month_offset (+) = 4) AS spd_p4

     , (SELECT pf.mtl_cost  FROM period_facts pf WHERE pf.inventory_item_id (+) = esi.inventory_item_id AND pf.organization_id (+) = esi.organization_id AND pf.month_offset (+) = 5)  AS mtl_p5
     , (SELECT pf.frt_cost  FROM period_facts pf WHERE pf.inventory_item_id (+) = esi.inventory_item_id AND pf.organization_id (+) = esi.organization_id AND pf.month_offset (+) = 5)  AS frt_p5
     , (SELECT pf.tot_cost  FROM period_facts pf WHERE pf.inventory_item_id (+) = esi.inventory_item_id AND pf.organization_id (+) = esi.organization_id AND pf.month_offset (+) = 5)  AS tot_p5
     , (SELECT pf.variance  FROM period_facts pf WHERE pf.inventory_item_id (+) = esi.inventory_item_id AND pf.organization_id (+) = esi.organization_id AND pf.month_offset (+) = 5)  AS var_p5
     , (SELECT pf.qty       FROM period_facts pf WHERE pf.inventory_item_id (+) = esi.inventory_item_id AND pf.organization_id (+) = esi.organization_id AND pf.month_offset (+) = 5)  AS qty_p5
     , (SELECT pf.variance * pf.qty FROM period_facts pf WHERE pf.inventory_item_id (+) = esi.inventory_item_id AND pf.organization_id (+) = esi.organization_id AND pf.month_offset (+) = 5) AS ppv_p5
     , (SELECT pf.tot_cost  * pf.qty FROM period_facts pf WHERE pf.inventory_item_id (+) = esi.inventory_item_id AND pf.organization_id (+) = esi.organization_id AND pf.month_offset (+) = 5) AS spd_p5

     , (SELECT pf.mtl_cost  FROM period_facts pf WHERE pf.inventory_item_id (+) = esi.inventory_item_id AND pf.organization_id (+) = esi.organization_id AND pf.month_offset (+) = 6)  AS mtl_p6
     , (SELECT pf.frt_cost  FROM period_facts pf WHERE pf.inventory_item_id (+) = esi.inventory_item_id AND pf.organization_id (+) = esi.organization_id AND pf.month_offset (+) = 6)  AS frt_p6
     , (SELECT pf.tot_cost  FROM period_facts pf WHERE pf.inventory_item_id (+) = esi.inventory_item_id AND pf.organization_id (+) = esi.organization_id AND pf.month_offset (+) = 6)  AS tot_p6
     , (SELECT pf.variance  FROM period_facts pf WHERE pf.inventory_item_id (+) = esi.inventory_item_id AND pf.organization_id (+) = esi.organization_id AND pf.month_offset (+) = 6)  AS var_p6
     , (SELECT pf.qty       FROM period_facts pf WHERE pf.inventory_item_id (+) = esi.inventory_item_id AND pf.organization_id (+) = esi.organization_id AND pf.month_offset (+) = 6)  AS qty_p6
     , (SELECT pf.variance * pf.qty FROM period_facts pf WHERE pf.inventory_item_id (+) = esi.inventory_item_id AND pf.organization_id (+) = esi.organization_id AND pf.month_offset (+) = 6) AS ppv_p6
     , (SELECT pf.tot_cost  * pf.qty FROM period_facts pf WHERE pf.inventory_item_id (+) = esi.inventory_item_id AND pf.organization_id (+) = esi.organization_id AND pf.month_offset (+) = 6) AS spd_p6

     , (SELECT pf.mtl_cost  FROM period_facts pf WHERE pf.inventory_item_id (+) = esi.inventory_item_id AND pf.organization_id (+) = esi.organization_id AND pf.month_offset (+) = 7)  AS mtl_p7
     , (SELECT pf.frt_cost  FROM period_facts pf WHERE pf.inventory_item_id (+) = esi.inventory_item_id AND pf.organization_id (+) = esi.organization_id AND pf.month_offset (+) = 7)  AS frt_p7
     , (SELECT pf.tot_cost  FROM period_facts pf WHERE pf.inventory_item_id (+) = esi.inventory_item_id AND pf.organization_id (+) = esi.organization_id AND pf.month_offset (+) = 7)  AS tot_p7
     , (SELECT pf.variance  FROM period_facts pf WHERE pf.inventory_item_id (+) = esi.inventory_item_id AND pf.organization_id (+) = esi.organization_id AND pf.month_offset (+) = 7)  AS var_p7
     , (SELECT pf.qty       FROM period_facts pf WHERE pf.inventory_item_id (+) = esi.inventory_item_id AND pf.organization_id (+) = esi.organization_id AND pf.month_offset (+) = 7)  AS qty_p7
     , (SELECT pf.variance * pf.qty FROM period_facts pf WHERE pf.inventory_item_id (+) = esi.inventory_item_id AND pf.organization_id (+) = esi.organization_id AND pf.month_offset (+) = 7) AS ppv_p7
     , (SELECT pf.tot_cost  * pf.qty FROM period_facts pf WHERE pf.inventory_item_id (+) = esi.inventory_item_id AND pf.organization_id (+) = esi.organization_id AND pf.month_offset (+) = 7) AS spd_p7

     , (SELECT pf.mtl_cost  FROM period_facts pf WHERE pf.inventory_item_id (+) = esi.inventory_item_id AND pf.organization_id (+) = esi.organization_id AND pf.month_offset (+) = 8)  AS mtl_p8
     , (SELECT pf.frt_cost  FROM period_facts pf WHERE pf.inventory_item_id (+) = esi.inventory_item_id AND pf.organization_id (+) = esi.organization_id AND pf.month_offset (+) = 8)  AS frt_p8
     , (SELECT pf.tot_cost  FROM period_facts pf WHERE pf.inventory_item_id (+) = esi.inventory_item_id AND pf.organization_id (+) = esi.organization_id AND pf.month_offset (+) = 8)  AS tot_p8
     , (SELECT pf.variance  FROM period_facts pf WHERE pf.inventory_item_id (+) = esi.inventory_item_id AND pf.organization_id (+) = esi.organization_id AND pf.month_offset (+) = 8)  AS var_p8
     , (SELECT pf.qty       FROM period_facts pf WHERE pf.inventory_item_id (+) = esi.inventory_item_id AND pf.organization_id (+) = esi.organization_id AND pf.month_offset (+) = 8)  AS qty_p8
     , (SELECT pf.variance * pf.qty FROM period_facts pf WHERE pf.inventory_item_id (+) = esi.inventory_item_id AND pf.organization_id (+) = esi.organization_id AND pf.month_offset (+) = 8) AS ppv_p8
     , (SELECT pf.tot_cost  * pf.qty FROM period_facts pf WHERE pf.inventory_item_id (+) = esi.inventory_item_id AND pf.organization_id (+) = esi.organization_id AND pf.month_offset (+) = 8) AS spd_p8

     , (SELECT pf.mtl_cost  FROM period_facts pf WHERE pf.inventory_item_id (+) = esi.inventory_item_id AND pf.organization_id (+) = esi.organization_id AND pf.month_offset (+) = 9)  AS mtl_p9
     , (SELECT pf.frt_cost  FROM period_facts pf WHERE pf.inventory_item_id (+) = esi.inventory_item_id AND pf.organization_id (+) = esi.organization_id AND pf.month_offset (+) = 9)  AS frt_p9
     , (SELECT pf.tot_cost  FROM period_facts pf WHERE pf.inventory_item_id (+) = esi.inventory_item_id AND pf.organization_id (+) = esi.organization_id AND pf.month_offset (+) = 9)  AS tot_p9
     , (SELECT pf.variance  FROM period_facts pf WHERE pf.inventory_item_id (+) = esi.inventory_item_id AND pf.organization_id (+) = esi.organization_id AND pf.month_offset (+) = 9)  AS var_p9
     , (SELECT pf.qty       FROM period_facts pf WHERE pf.inventory_item_id (+) = esi.inventory_item_id AND pf.organization_id (+) = esi.organization_id AND pf.month_offset (+) = 9)  AS qty_p9
     , (SELECT pf.variance * pf.qty FROM period_facts pf WHERE pf.inventory_item_id (+) = esi.inventory_item_id AND pf.organization_id (+) = esi.organization_id AND pf.month_offset (+) = 9) AS ppv_p9
     , (SELECT pf.tot_cost  * pf.qty FROM period_facts pf WHERE pf.inventory_item_id (+) = esi.inventory_item_id AND pf.organization_id (+) = esi.organization_id AND pf.month_offset (+) = 9) AS spd_p9

     , (SELECT pf.mtl_cost  FROM period_facts pf WHERE pf.inventory_item_id (+) = esi.inventory_item_id AND pf.organization_id (+) = esi.organization_id AND pf.month_offset (+) = 10) AS mtl_p10
     , (SELECT pf.frt_cost  FROM period_facts pf WHERE pf.inventory_item_id (+) = esi.inventory_item_id AND pf.organization_id (+) = esi.organization_id AND pf.month_offset (+) = 10) AS frt_p10
     , (SELECT pf.tot_cost  FROM period_facts pf WHERE pf.inventory_item_id (+) = esi.inventory_item_id AND pf.organization_id (+) = esi.organization_id AND pf.month_offset (+) = 10) AS tot_p10
     , (SELECT pf.variance  FROM period_facts pf WHERE pf.inventory_item_id (+) = esi.inventory_item_id AND pf.organization_id (+) = esi.organization_id AND pf.month_offset (+) = 10) AS var_p10
     , (SELECT pf.qty       FROM period_facts pf WHERE pf.inventory_item_id (+) = esi.inventory_item_id AND pf.organization_id (+) = esi.organization_id AND pf.month_offset (+) = 10) AS qty_p10
     , (SELECT pf.variance * pf.qty FROM period_facts pf WHERE pf.inventory_item_id (+) = esi.inventory_item_id AND pf.organization_id (+) = esi.organization_id AND pf.month_offset (+) = 10) AS ppv_p10
     , (SELECT pf.tot_cost  * pf.qty FROM period_facts pf WHERE pf.inventory_item_id (+) = esi.inventory_item_id AND pf.organization_id (+) = esi.organization_id AND pf.month_offset (+) = 10) AS spd_p10

     , (SELECT pf.mtl_cost  FROM period_facts pf WHERE pf.inventory_item_id (+) = esi.inventory_item_id AND pf.organization_id (+) = esi.organization_id AND pf.month_offset (+) = 11) AS mtl_p11
     , (SELECT pf.frt_cost  FROM period_facts pf WHERE pf.inventory_item_id (+) = esi.inventory_item_id AND pf.organization_id (+) = esi.organization_id AND pf.month_offset (+) = 11) AS frt_p11
     , (SELECT pf.tot_cost  FROM period_facts pf WHERE pf.inventory_item_id (+) = esi.inventory_item_id AND pf.organization_id (+) = esi.organization_id AND pf.month_offset (+) = 11) AS tot_p11
     , (SELECT pf.variance  FROM period_facts pf WHERE pf.inventory_item_id (+) = esi.inventory_item_id AND pf.organization_id (+) = esi.organization_id AND pf.month_offset (+) = 11) AS var_p11
     , (SELECT pf.qty       FROM period_facts pf WHERE pf.inventory_item_id (+) = esi.inventory_item_id AND pf.organization_id (+) = esi.organization_id AND pf.month_offset (+) = 11) AS qty_p11
     , (SELECT pf.variance * pf.qty FROM period_facts pf WHERE pf.inventory_item_id (+) = esi.inventory_item_id AND pf.organization_id (+) = esi.organization_id AND pf.month_offset (+) = 11) AS ppv_p11
     , (SELECT pf.tot_cost  * pf.qty FROM period_facts pf WHERE pf.inventory_item_id (+) = esi.inventory_item_id AND pf.organization_id (+) = esi.organization_id AND pf.month_offset (+) = 11) AS spd_p11

     , (SELECT pf.mtl_cost  FROM period_facts pf WHERE pf.inventory_item_id (+) = esi.inventory_item_id AND pf.organization_id (+) = esi.organization_id AND pf.month_offset (+) = 12) AS mtl_p12
     , (SELECT pf.frt_cost  FROM period_facts pf WHERE pf.inventory_item_id (+) = esi.inventory_item_id AND pf.organization_id (+) = esi.organization_id AND pf.month_offset (+) = 12) AS frt_p12
     , (SELECT pf.tot_cost  FROM period_facts pf WHERE pf.inventory_item_id (+) = esi.inventory_item_id AND pf.organization_id (+) = esi.organization_id AND pf.month_offset (+) = 12) AS tot_p12
     , (SELECT pf.variance  FROM period_facts pf WHERE pf.inventory_item_id (+) = esi.inventory_item_id AND pf.organization_id (+) = esi.organization_id AND pf.month_offset (+) = 12) AS var_p12
     , (SELECT pf.qty       FROM period_facts pf WHERE pf.inventory_item_id (+) = esi.inventory_item_id AND pf.organization_id (+) = esi.organization_id AND pf.month_offset (+) = 12) AS qty_p12
     , (SELECT pf.variance * pf.qty FROM period_facts pf WHERE pf.inventory_item_id (+) = esi.inventory_item_id AND pf.organization_id (+) = esi.organization_id AND pf.month_offset (+) = 12) AS ppv_p12
     , (SELECT pf.tot_cost  * pf.qty FROM period_facts pf WHERE pf.inventory_item_id (+) = esi.inventory_item_id AND pf.organization_id (+) = esi.organization_id AND pf.month_offset (+) = 12) AS spd_p12

     , (SELECT pf.mtl_cost  FROM period_facts pf WHERE pf.inventory_item_id (+) = esi.inventory_item_id AND pf.organization_id (+) = esi.organization_id AND pf.month_offset (+) = 13) AS mtl_p13
     , (SELECT pf.frt_cost  FROM period_facts pf WHERE pf.inventory_item_id (+) = esi.inventory_item_id AND pf.organization_id (+) = esi.organization_id AND pf.month_offset (+) = 13) AS frt_p13
     , (SELECT pf.tot_cost  FROM period_facts pf WHERE pf.inventory_item_id (+) = esi.inventory_item_id AND pf.organization_id (+) = esi.organization_id AND pf.month_offset (+) = 13) AS tot_p13
     , (SELECT pf.variance  FROM period_facts pf WHERE pf.inventory_item_id (+) = esi.inventory_item_id AND pf.organization_id (+) = esi.organization_id AND pf.month_offset (+) = 13) AS var_p13
     , (SELECT pf.qty       FROM period_facts pf WHERE pf.inventory_item_id (+) = esi.inventory_item_id AND pf.organization_id (+) = esi.organization_id AND pf.month_offset (+) = 13) AS qty_p13
     , (SELECT pf.variance * pf.qty FROM period_facts pf WHERE pf.inventory_item_id (+) = esi.inventory_item_id AND pf.organization_id (+) = esi.organization_id AND pf.month_offset (+) = 13) AS ppv_p13
     , (SELECT pf.tot_cost  * pf.qty FROM period_facts pf WHERE pf.inventory_item_id (+) = esi.inventory_item_id AND pf.organization_id (+) = esi.organization_id AND pf.month_offset (+) = 13) AS spd_p13

     , (SELECT pf.mtl_cost  FROM period_facts pf WHERE pf.inventory_item_id (+) = esi.inventory_item_id AND pf.organization_id (+) = esi.organization_id AND pf.month_offset (+) = 14) AS mtl_p14
     , (SELECT pf.frt_cost  FROM period_facts pf WHERE pf.inventory_item_id (+) = esi.inventory_item_id AND pf.organization_id (+) = esi.organization_id AND pf.month_offset (+) = 14) AS frt_p14
     , (SELECT pf.tot_cost  FROM period_facts pf WHERE pf.inventory_item_id (+) = esi.inventory_item_id AND pf.organization_id (+) = esi.organization_id AND pf.month_offset (+) = 14) AS tot_p14
     , (SELECT pf.variance  FROM period_facts pf WHERE pf.inventory_item_id (+) = esi.inventory_item_id AND pf.organization_id (+) = esi.organization_id AND pf.month_offset (+) = 14) AS var_p14
     , (SELECT pf.qty       FROM period_facts pf WHERE pf.inventory_item_id (+) = esi.inventory_item_id AND pf.organization_id (+) = esi.organization_id AND pf.month_offset (+) = 14) AS qty_p14
     , (SELECT pf.variance * pf.qty FROM period_facts pf WHERE pf.inventory_item_id (+) = esi.inventory_item_id AND pf.organization_id (+) = esi.organization_id AND pf.month_offset (+) = 14) AS ppv_p14
     , (SELECT pf.tot_cost  * pf.qty FROM period_facts pf WHERE pf.inventory_item_id (+) = esi.inventory_item_id AND pf.organization_id (+) = esi.organization_id AND pf.month_offset (+) = 14) AS spd_p14

     , (SELECT pf.mtl_cost  FROM period_facts pf WHERE pf.inventory_item_id (+) = esi.inventory_item_id AND pf.organization_id (+) = esi.organization_id AND pf.month_offset (+) = 15) AS mtl_p15
     , (SELECT pf.frt_cost  FROM period_facts pf WHERE pf.inventory_item_id (+) = esi.inventory_item_id AND pf.organization_id (+) = esi.organization_id AND pf.month_offset (+) = 15) AS frt_p15
     , (SELECT pf.tot_cost  FROM period_facts pf WHERE pf.inventory_item_id (+) = esi.inventory_item_id AND pf.organization_id (+) = esi.organization_id AND pf.month_offset (+) = 15) AS tot_p15
     , (SELECT pf.variance  FROM period_facts pf WHERE pf.inventory_item_id (+) = esi.inventory_item_id AND pf.organization_id (+) = esi.organization_id AND pf.month_offset (+) = 15) AS var_p15
     , (SELECT pf.qty       FROM period_facts pf WHERE pf.inventory_item_id (+) = esi.inventory_item_id AND pf.organization_id (+) = esi.organization_id AND pf.month_offset (+) = 15) AS qty_p15
     , (SELECT pf.variance * pf.qty FROM period_facts pf WHERE pf.inventory_item_id (+) = esi.inventory_item_id AND pf.organization_id (+) = esi.organization_id AND pf.month_offset (+) = 15) AS ppv_p15
     , (SELECT pf.tot_cost  * pf.qty FROM period_facts pf WHERE pf.inventory_item_id (+) = esi.inventory_item_id AND pf.organization_id (+) = esi.organization_id AND pf.month_offset (+) = 15) AS spd_p15

     , (SELECT pf.mtl_cost  FROM period_facts pf WHERE pf.inventory_item_id (+) = esi.inventory_item_id AND pf.organization_id (+) = esi.organization_id AND pf.month_offset (+) = 16) AS mtl_p16
     , (SELECT pf.frt_cost  FROM period_facts pf WHERE pf.inventory_item_id (+) = esi.inventory_item_id AND pf.organization_id (+) = esi.organization_id AND pf.month_offset (+) = 16) AS frt_p16
     , (SELECT pf.tot_cost  FROM period_facts pf WHERE pf.inventory_item_id (+) = esi.inventory_item_id AND pf.organization_id (+) = esi.organization_id AND pf.month_offset (+) = 16) AS tot_p16
     , (SELECT pf.variance  FROM period_facts pf WHERE pf.inventory_item_id (+) = esi.inventory_item_id AND pf.organization_id (+) = esi.organization_id AND pf.month_offset (+) = 16) AS var_p16
     , (SELECT pf.qty       FROM period_facts pf WHERE pf.inventory_item_id (+) = esi.inventory_item_id AND pf.organization_id (+) = esi.organization_id AND pf.month_offset (+) = 16) AS qty_p16
     , (SELECT pf.variance * pf.qty FROM period_facts pf WHERE pf.inventory_item_id (+) = esi.inventory_item_id AND pf.organization_id (+) = esi.organization_id AND pf.month_offset (+) = 16) AS ppv_p16
     , (SELECT pf.tot_cost  * pf.qty FROM period_facts pf WHERE pf.inventory_item_id (+) = esi.inventory_item_id AND pf.organization_id (+) = esi.organization_id AND pf.month_offset (+) = 16) AS spd_p16

     , (SELECT pf.mtl_cost  FROM period_facts pf WHERE pf.inventory_item_id (+) = esi.inventory_item_id AND pf.organization_id (+) = esi.organization_id AND pf.month_offset (+) = 17) AS mtl_p17
     , (SELECT pf.frt_cost  FROM period_facts pf WHERE pf.inventory_item_id (+) = esi.inventory_item_id AND pf.organization_id (+) = esi.organization_id AND pf.month_offset (+) = 17) AS frt_p17
     , (SELECT pf.tot_cost  FROM period_facts pf WHERE pf.inventory_item_id (+) = esi.inventory_item_id AND pf.organization_id (+) = esi.organization_id AND pf.month_offset (+) = 17) AS tot_p17
     , (SELECT pf.variance  FROM period_facts pf WHERE pf.inventory_item_id (+) = esi.inventory_item_id AND pf.organization_id (+) = esi.organization_id AND pf.month_offset (+) = 17) AS var_p17
     , (SELECT pf.qty       FROM period_facts pf WHERE pf.inventory_item_id (+) = esi.inventory_item_id AND pf.organization_id (+) = esi.organization_id AND pf.month_offset (+) = 17) AS qty_p17
     , (SELECT pf.variance * pf.qty FROM period_facts pf WHERE pf.inventory_item_id (+) = esi.inventory_item_id AND pf.organization_id (+) = esi.organization_id AND pf.month_offset (+) = 17) AS ppv_p17
     , (SELECT pf.tot_cost  * pf.qty FROM period_facts pf WHERE pf.inventory_item_id (+) = esi.inventory_item_id AND pf.organization_id (+) = esi.organization_id AND pf.month_offset (+) = 17) AS spd_p17

     , (SELECT pf.mtl_cost  FROM period_facts pf WHERE pf.inventory_item_id (+) = esi.inventory_item_id AND pf.organization_id (+) = esi.organization_id AND pf.month_offset (+) = 18) AS mtl_p18
     , (SELECT pf.frt_cost  FROM period_facts pf WHERE pf.inventory_item_id (+) = esi.inventory_item_id AND pf.organization_id (+) = esi.organization_id AND pf.month_offset (+) = 18) AS frt_p18
     , (SELECT pf.tot_cost  FROM period_facts pf WHERE pf.inventory_item_id (+) = esi.inventory_item_id AND pf.organization_id (+) = esi.organization_id AND pf.month_offset (+) = 18) AS tot_p18
     , (SELECT pf.variance  FROM period_facts pf WHERE pf.inventory_item_id (+) = esi.inventory_item_id AND pf.organization_id (+) = esi.organization_id AND pf.month_offset (+) = 18) AS var_p18
     , (SELECT pf.qty       FROM period_facts pf WHERE pf.inventory_item_id (+) = esi.inventory_item_id AND pf.organization_id (+) = esi.organization_id AND pf.month_offset (+) = 18) AS qty_p18
     , (SELECT pf.variance * pf.qty FROM period_facts pf WHERE pf.inventory_item_id (+) = esi.inventory_item_id AND pf.organization_id (+) = esi.organization_id AND pf.month_offset (+) = 18) AS ppv_p18
     , (SELECT pf.tot_cost  * pf.qty FROM period_facts pf WHERE pf.inventory_item_id (+) = esi.inventory_item_id AND pf.organization_id (+) = esi.organization_id AND pf.month_offset (+) = 18) AS spd_p18

     , (SELECT pf.mtl_cost  FROM period_facts pf WHERE pf.inventory_item_id (+) = esi.inventory_item_id AND pf.organization_id (+) = esi.organization_id AND pf.month_offset (+) = 19) AS mtl_p19
     , (SELECT pf.frt_cost  FROM period_facts pf WHERE pf.inventory_item_id (+) = esi.inventory_item_id AND pf.organization_id (+) = esi.organization_id AND pf.month_offset (+) = 19) AS frt_p19
     , (SELECT pf.tot_cost  FROM period_facts pf WHERE pf.inventory_item_id (+) = esi.inventory_item_id AND pf.organization_id (+) = esi.organization_id AND pf.month_offset (+) = 19) AS tot_p19
     , (SELECT pf.variance  FROM period_facts pf WHERE pf.inventory_item_id (+) = esi.inventory_item_id AND pf.organization_id (+) = esi.organization_id AND pf.month_offset (+) = 19) AS var_p19
     , (SELECT pf.qty       FROM period_facts pf WHERE pf.inventory_item_id (+) = esi.inventory_item_id AND pf.organization_id (+) = esi.organization_id AND pf.month_offset (+) = 19) AS qty_p19
     , (SELECT pf.variance * pf.qty FROM period_facts pf WHERE pf.inventory_item_id (+) = esi.inventory_item_id AND pf.organization_id (+) = esi.organization_id AND pf.month_offset (+) = 19) AS ppv_p19
     , (SELECT pf.tot_cost  * pf.qty FROM period_facts pf WHERE pf.inventory_item_id (+) = esi.inventory_item_id AND pf.organization_id (+) = esi.organization_id AND pf.month_offset (+) = 19) AS spd_p19

     , (SELECT pf.mtl_cost  FROM period_facts pf WHERE pf.inventory_item_id (+) = esi.inventory_item_id AND pf.organization_id (+) = esi.organization_id AND pf.month_offset (+) = 20) AS mtl_p20
     , (SELECT pf.frt_cost  FROM period_facts pf WHERE pf.inventory_item_id (+) = esi.inventory_item_id AND pf.organization_id (+) = esi.organization_id AND pf.month_offset (+) = 20) AS frt_p20
     , (SELECT pf.tot_cost  FROM period_facts pf WHERE pf.inventory_item_id (+) = esi.inventory_item_id AND pf.organization_id (+) = esi.organization_id AND pf.month_offset (+) = 20) AS tot_p20
     , (SELECT pf.variance  FROM period_facts pf WHERE pf.inventory_item_id (+) = esi.inventory_item_id AND pf.organization_id (+) = esi.organization_id AND pf.month_offset (+) = 20) AS var_p20
     , (SELECT pf.qty       FROM period_facts pf WHERE pf.inventory_item_id (+) = esi.inventory_item_id AND pf.organization_id (+) = esi.organization_id AND pf.month_offset (+) = 20) AS qty_p20
     , (SELECT pf.variance * pf.qty FROM period_facts pf WHERE pf.inventory_item_id (+) = esi.inventory_item_id AND pf.organization_id (+) = esi.organization_id AND pf.month_offset (+) = 20) AS ppv_p20
     , (SELECT pf.tot_cost  * pf.qty FROM period_facts pf WHERE pf.inventory_item_id (+) = esi.inventory_item_id AND pf.organization_id (+) = esi.organization_id AND pf.month_offset (+) = 20) AS spd_p20

     , (SELECT pf.mtl_cost  FROM period_facts pf WHERE pf.inventory_item_id (+) = esi.inventory_item_id AND pf.organization_id (+) = esi.organization_id AND pf.month_offset (+) = 21) AS mtl_p21
     , (SELECT pf.frt_cost  FROM period_facts pf WHERE pf.inventory_item_id (+) = esi.inventory_item_id AND pf.organization_id (+) = esi.organization_id AND pf.month_offset (+) = 21) AS frt_p21
     , (SELECT pf.tot_cost  FROM period_facts pf WHERE pf.inventory_item_id (+) = esi.inventory_item_id AND pf.organization_id (+) = esi.organization_id AND pf.month_offset (+) = 21) AS tot_p21
     , (SELECT pf.variance  FROM period_facts pf WHERE pf.inventory_item_id (+) = esi.inventory_item_id AND pf.organization_id (+) = esi.organization_id AND pf.month_offset (+) = 21) AS var_p21
     , (SELECT pf.qty       FROM period_facts pf WHERE pf.inventory_item_id (+) = esi.inventory_item_id AND pf.organization_id (+) = esi.organization_id AND pf.month_offset (+) = 21) AS qty_p21
     , (SELECT pf.variance * pf.qty FROM period_facts pf WHERE pf.inventory_item_id (+) = esi.inventory_item_id AND pf.organization_id (+) = esi.organization_id AND pf.month_offset (+) = 21) AS ppv_p21
     , (SELECT pf.tot_cost  * pf.qty FROM period_facts pf WHERE pf.inventory_item_id (+) = esi.inventory_item_id AND pf.organization_id (+) = esi.organization_id AND pf.month_offset (+) = 21) AS spd_p21

     , (SELECT pf.mtl_cost  FROM period_facts pf WHERE pf.inventory_item_id (+) = esi.inventory_item_id AND pf.organization_id (+) = esi.organization_id AND pf.month_offset (+) = 22) AS mtl_p22
     , (SELECT pf.frt_cost  FROM period_facts pf WHERE pf.inventory_item_id (+) = esi.inventory_item_id AND pf.organization_id (+) = esi.organization_id AND pf.month_offset (+) = 22) AS frt_p22
     , (SELECT pf.tot_cost  FROM period_facts pf WHERE pf.inventory_item_id (+) = esi.inventory_item_id AND pf.organization_id (+) = esi.organization_id AND pf.month_offset (+) = 22) AS tot_p22
     , (SELECT pf.variance  FROM period_facts pf WHERE pf.inventory_item_id (+) = esi.inventory_item_id AND pf.organization_id (+) = esi.organization_id AND pf.month_offset (+) = 22) AS var_p22
     , (SELECT pf.qty       FROM period_facts pf WHERE pf.inventory_item_id (+) = esi.inventory_item_id AND pf.organization_id (+) = esi.organization_id AND pf.month_offset (+) = 22) AS qty_p22
     , (SELECT pf.variance * pf.qty FROM period_facts pf WHERE pf.inventory_item_id (+) = esi.inventory_item_id AND pf.organization_id (+) = esi.organization_id AND pf.month_offset (+) = 22) AS ppv_p22
     , (SELECT pf.tot_cost  * pf.qty FROM period_facts pf WHERE pf.inventory_item_id (+) = esi.inventory_item_id AND pf.organization_id (+) = esi.organization_id AND pf.month_offset (+) = 22) AS spd_p22

     , (SELECT pf.mtl_cost  FROM period_facts pf WHERE pf.inventory_item_id (+) = esi.inventory_item_id AND pf.organization_id (+) = esi.organization_id AND pf.month_offset (+) = 23) AS mtl_p23
     , (SELECT pf.frt_cost  FROM period_facts pf WHERE pf.inventory_item_id (+) = esi.inventory_item_id AND pf.organization_id (+) = esi.organization_id AND pf.month_offset (+) = 23) AS frt_p23
     , (SELECT pf.tot_cost  FROM period_facts pf WHERE pf.inventory_item_id (+) = esi.inventory_item_id AND pf.organization_id (+) = esi.organization_id AND pf.month_offset (+) = 23) AS tot_p23
     , (SELECT pf.variance  FROM period_facts pf WHERE pf.inventory_item_id (+) = esi.inventory_item_id AND pf.organization_id (+) = esi.organization_id AND pf.month_offset (+) = 23) AS var_p23
     , (SELECT pf.qty       FROM period_facts pf WHERE pf.inventory_item_id (+) = esi.inventory_item_id AND pf.organization_id (+) = esi.organization_id AND pf.month_offset (+) = 23) AS qty_p23
     , (SELECT pf.variance * pf.qty FROM period_facts pf WHERE pf.inventory_item_id (+) = esi.inventory_item_id AND pf.organization_id (+) = esi.organization_id AND pf.month_offset (+) = 23) AS ppv_p23
     , (SELECT pf.tot_cost  * pf.qty FROM period_facts pf WHERE pf.inventory_item_id (+) = esi.inventory_item_id AND pf.organization_id (+) = esi.organization_id AND pf.month_offset (+) = 23) AS spd_p23

     , (SELECT pf.mtl_cost  FROM period_facts pf WHERE pf.inventory_item_id (+) = esi.inventory_item_id AND pf.organization_id (+) = esi.organization_id AND pf.month_offset (+) = 24) AS mtl_p24
     , (SELECT pf.frt_cost  FROM period_facts pf WHERE pf.inventory_item_id (+) = esi.inventory_item_id AND pf.organization_id (+) = esi.organization_id AND pf.month_offset (+) = 24) AS frt_p24
     , (SELECT pf.tot_cost  FROM period_facts pf WHERE pf.inventory_item_id (+) = esi.inventory_item_id AND pf.organization_id (+) = esi.organization_id AND pf.month_offset (+) = 24) AS tot_p24
     , (SELECT pf.variance  FROM period_facts pf WHERE pf.inventory_item_id (+) = esi.inventory_item_id AND pf.organization_id (+) = esi.organization_id AND pf.month_offset (+) = 24) AS var_p24
     , (SELECT pf.qty       FROM period_facts pf WHERE pf.inventory_item_id (+) = esi.inventory_item_id AND pf.organization_id (+) = esi.organization_id AND pf.month_offset (+) = 24) AS qty_p24
     , (SELECT pf.variance * pf.qty FROM period_facts pf WHERE pf.inventory_item_id (+) = esi.inventory_item_id AND pf.organization_id (+) = esi.organization_id AND pf.month_offset (+) = 24) AS ppv_p24
     , (SELECT pf.tot_cost  * pf.qty FROM period_facts pf WHERE pf.inventory_item_id (+) = esi.inventory_item_id AND pf.organization_id (+) = esi.organization_id AND pf.month_offset (+) = 24) AS spd_p24

       -- Fiscal-Year Subtotals: Current (fy_rank=1), Next (fy_rank=2), Third (fy_rank=3)
     , (SELECT SUM(pf.qty)             FROM period_facts pf, fiscal_years fy WHERE pf.inventory_item_id (+) = esi.inventory_item_id AND pf.organization_id (+) = esi.organization_id AND pf.fiscal_year (+) = fy.fiscal_year AND fy.fy_rank = 1) AS current_qty
     , (SELECT SUM(pf.variance*pf.qty) FROM period_facts pf, fiscal_years fy WHERE pf.inventory_item_id (+) = esi.inventory_item_id AND pf.organization_id (+) = esi.organization_id AND pf.fiscal_year (+) = fy.fiscal_year AND fy.fy_rank = 1) AS current_ppv
     , (SELECT SUM(pf.tot_cost*pf.qty) FROM period_facts pf, fiscal_years fy WHERE pf.inventory_item_id (+) = esi.inventory_item_id AND pf.organization_id (+) = esi.organization_id AND pf.fiscal_year (+) = fy.fiscal_year AND fy.fy_rank = 1) AS current_spend

     , (SELECT SUM(pf.qty)             FROM period_facts pf, fiscal_years fy WHERE pf.inventory_item_id (+) = esi.inventory_item_id AND pf.organization_id (+) = esi.organization_id AND pf.fiscal_year (+) = fy.fiscal_year AND fy.fy_rank = 2) AS next_qty
     , (SELECT SUM(pf.variance*pf.qty) FROM period_facts pf, fiscal_years fy WHERE pf.inventory_item_id (+) = esi.inventory_item_id AND pf.organization_id (+) = esi.organization_id AND pf.fiscal_year (+) = fy.fiscal_year AND fy.fy_rank = 2) AS next_ppv
     , (SELECT SUM(pf.tot_cost*pf.qty) FROM period_facts pf, fiscal_years fy WHERE pf.inventory_item_id (+) = esi.inventory_item_id AND pf.organization_id (+) = esi.organization_id AND pf.fiscal_year (+) = fy.fiscal_year AND fy.fy_rank = 2) AS next_spend

     , (SELECT SUM(pf.qty)             FROM period_facts pf, fiscal_years fy WHERE pf.inventory_item_id (+) = esi.inventory_item_id AND pf.organization_id (+) = esi.organization_id AND pf.fiscal_year (+) = fy.fiscal_year AND fy.fy_rank = 3) AS third_qty
     , (SELECT SUM(pf.variance*pf.qty) FROM period_facts pf, fiscal_years fy WHERE pf.inventory_item_id (+) = esi.inventory_item_id AND pf.organization_id (+) = esi.organization_id AND pf.fiscal_year (+) = fy.fiscal_year AND fy.fy_rank = 3) AS third_ppv
     , (SELECT SUM(pf.tot_cost*pf.qty) FROM period_facts pf, fiscal_years fy WHERE pf.inventory_item_id (+) = esi.inventory_item_id AND pf.organization_id (+) = esi.organization_id AND pf.fiscal_year (+) = fy.fiscal_year AND fy.fy_rank = 3) AS third_spend

FROM   egp_system_items_vl   esi
     , inv_org_parameters_v iod
     , egp_item_classes_vl  icv
     , standard_costs       sc
WHERE  esi.organization_id        = iod.organization_id
AND    esi.item_catalog_group_id  = icv.item_class_id
AND    sc.inventory_item_id (+)   = esi.inventory_item_id
AND    sc.inv_org_code (+)        = iod.organization_code
-- AND    esi.item_type IN ('Ingredients', 'Packaging')
-- AND    esi.inventory_item_status_code NOT IN ('Obsolete', 'Inactive')
ORDER BY
       icv.item_class_name
     , esi.item_number
     , iod.organization_code