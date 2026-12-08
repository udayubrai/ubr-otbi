-- ============================================================
-- REPORT  : Costing Items (planning)
-- MODULE  : 04_plan-make-move / planning
-- TABLES  : CST_COST_BOOKS_B, CST_SCENARIOS, CST_STD_COSTS, CST_VAL_UNIT_COMBINATIONS, CST_VAL_UNITS_B, EGP_ITEM_CLASSES_VL, EGP_SYSTEM_ITEMS_B, EGP_SYSTEM_ITEMS_VL, INV_ORG_PARAMETERS_V, MSC_DEMANDS, MSC_PARAMETERS, MSC_PLAN_DEFINITIONS, MSC_SYSTEM_ITEMS
-- PARAMS  : :P_START_FISCAL_MONTH
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 978.sql (last saved 2026-11-25)
-- FAMILY  : F408 (master)
-- TAGS    : costing, items
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
/*
================================================================================
REPORT NAME : 24 Month FCPPV for Finance  (Pivot-Ready, Long/Narrow Format v3)
PURPOSE     : Emits ONE ROW PER ITEM / ORG / PERIOD, with all metrics as
columns on that row (mtl, frt, tot, var, qty, ppv, spd).
This is NOT the final 200-column report — it is the BI Publisher
DATA MODEL feed. The RTF template pivots period_offset (1..24)
into columns at RENDER TIME using <?for-each-group?>, so the
SQL never needs a 200-column SELECT list.
DATA SOURCE : Oracle Fusion ERP Release 26A Base Tables
PARAMETER   : :P_START_FISCAL_MONTH (Format: 'Mon-RR', e.g. 'Jan-26')
SCOPE       : Item Class IN ('Ingredient','Packaging'); Item Status = 'Active'
SORT        : Category, Item Number, Branch, Period Offset
(sort by period_offset is REQUIRED for correct group breaks
in the RTF pivot template)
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
              GROUP BY md.inventory_item_id
                     , md.organization_id
                     , mp.organization_code
                     , msi.item_name
                     , th.month_offset
                     , th.fiscal_year )
     -- Item header attributes (one row per item/org)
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
            FROM   egp_system_items_vl                               esi
                 , inv_org_parameters_v                              iod
                 , egp_item_classes_vl                               icv
                 , standard_costs                                    sc
            WHERE  esi.organization_id       = iod.organization_id
            AND    esi.item_catalog_group_id = icv.item_class_id
            AND    sc.inventory_item_id (+)  = esi.inventory_item_id
            AND    sc.inv_org_code (     +)  = iod.organization_code
            AND    icv.item_class_name IN ('Ingredient'
                                         , 'Packaging')
            AND    esi.inventory_item_status_code = 'Active' )
-------------------------------------------------------------------------------
-- Final Report Query — LONG/NARROW output
-- ONE ROW PER item_number + branch + period_offset (24 rows per item/org)
-- The RTF template groups on (item_number, branch), then loops
-- period_offset 1..24 inside that group to build the pivoted columns.
-------------------------------------------------------------------------------
SELECT
         ih.item_number
         ||'-'
         ||ih.branch       AS fid
       , ih.item_number    AS item_number
       , ih.description    AS item_description
       , ih.category       AS category
       , ih.branch         AS branch
       , ih.mtl_std_cost   AS mtl_std_cost
       , ih.frt_std_cost   AS frt_std_cost
       , ih.total_std_cost AS total_std_cost
       , th.month_offset   AS period_offset
       , th.period_name    AS period_label
       , th.fiscal_year    AS fiscal_year
       , fy.fy_rank        AS fy_rank
         -----------------
       , NVL(mfc.mtl_forecast_cost, 0)                                                                                                               AS mtl_cost
       , NVL(mfc.frt_forecast_cost, 0)                                                                                                               AS frt_cost
       , NVL(mfc.mtl_forecast_cost, 0)                       + NVL(mfc.frt_forecast_cost, 0)                                                         AS tot_cost
       , (NVL(ih.mtl_std_cost, 0) + NVL(ih.frt_std_cost, 0)) - (NVL(mfc.mtl_forecast_cost, 0) + NVL(mfc.frt_forecast_cost, 0))                       AS variance
       , NVL(vf.volume, 0)                                                                                                                           AS qty
       , ((NVL(ih.mtl_std_cost, 0) + NVL(ih.frt_std_cost, 0)) - (NVL(mfc.mtl_forecast_cost, 0) + NVL(mfc.frt_forecast_cost, 0))) * NVL(vf.volume, 0) AS ppv
       , (NVL(mfc.mtl_forecast_cost, 0)                       + NVL(mfc.frt_forecast_cost, 0))                                   * NVL(vf.volume, 0) AS spend
FROM     item_header                                                                                                                                 ih
       , time_horizon                                                                                                                                th
       , fiscal_years                                                                                                                                fy
       , monthly_forecast_costs                                                                                                                      mfc
       , volume_forecasts                                                                                                                            vf
WHERE    fy.fiscal_year            = th.fiscal_year
AND      mfc.inventory_item_id (+) = ih.inventory_item_id
AND      mfc.inv_org_code (     +) = ih.branch
AND      mfc.month_offset (     +) = th.month_offset
AND      vf.item_name (         +) = ih.item_number
AND      vf.organization_code ( +) = ih.branch
AND      vf.month_offset (      +) = th.month_offset
ORDER BY ih.category
       , ih.item_number
       , ih.branch
       , th.month_offset
 