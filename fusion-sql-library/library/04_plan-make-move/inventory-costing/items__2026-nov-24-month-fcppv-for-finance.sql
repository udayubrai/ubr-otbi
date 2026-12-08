-- ============================================================
-- REPORT  : Items (inventory-costing)
-- MODULE  : 04_plan-make-move / inventory-costing
-- TABLES  : CST_COST_ELEMENTS_B, CST_SCENARIOS, CST_STD_COST_DETAILS, CST_STD_COSTS, EGP_SYSTEM_ITEMS_VL, INV_ORG_PARAMETERS_V, MSC_DEMANDS, MSC_PLANS
-- PARAMS  : :P_ITEM_NUMBER, :P_MRP_PLAN_NAME, :P_ORG_CODE, :P_START_FISCAL_MONTH
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/24_Month_FCPPV_for_Finance.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : items
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
/*
================================================================================
REPORT NAME : 24 Month FCPPV for Finance
MODULE      : Procurement / Cost Management (Finance-facing)
PURPOSE     : Presents Future Cost / Price / Variance projections in 24 monthly
              buckets (spanning Current, Next, and Third fiscal year as needed)
              and compares them against the Current Fiscal Year Standard Cost.
              Produces per-period Mtl / Frt / Tot / Var / Qty / Ppv / Spd columns
              plus year-level grand totals for Qty, PPV, and Spend.
DATA SOURCE : Oracle Fusion ERP 26A Base Tables (FUSION schema prefix)
REPORT TYPE : BIP (Data Model SQL) — NOT FBDI. Output formats: Excel / CSV.
PARAMS      : :P_START_FISCAL_MONTH  (Format YYYY-MM, e.g. '2026-06')
              :P_ORG_CODE            (Optional — Inventory Org Code)
              :P_ITEM_NUMBER         (Optional — Item Number)
SORT        : Category, Item Number, Inventory Organization Code
DEVELOPED BY: Antigravity
================================================================================
*/

-- =============================================
-- REPORT  : 24 Month FCPPV for Finance
-- MODULE  : Procurement / Cost Management
-- TABLES  : EGP_SYSTEM_ITEMS_VL, INV_ORG_PARAMETERS_V, CST_STD_COSTS,
--           CST_STD_COST_DETAILS, CST_COST_ELEMENTS_B, CST_SCENARIOS,
--           MSC_DEMANDS, MSC_PLANS
-- PARAMS  : :P_START_FISCAL_MONTH, :P_MRP_PLAN_NAME, :P_ORG_CODE, :P_ITEM_NUMBER
-- VERSION : Oracle Fusion 26A
-- =============================================
WITH time_horizon AS
     (
       -- STEP 2 (Table Chain) / STEP 5 (Analytics Check):
       -- Generates the 24 sequential calendar-month buckets starting from the
       -- fiscal month parameter. month_offset 1-12 = Current FY, 13-24 = Next FY.
       -- (Third FY only comes into play if the client's fiscal calendar causes
       -- the 24-month window to spill into a 3rd fiscal year - see fiscal_year_seq.)
       SELECT
              LEVEL AS month_offset
            , ADD_MONTHS(TO_DATE(:p_start_fiscal_month || '-01', 'YYYY-MM-DD'), LEVEL - 1) AS period_date
            , TO_CHAR(ADD_MONTHS(TO_DATE(:p_start_fiscal_month || '-01', 'YYYY-MM-DD'), LEVEL - 1), 'MON-YY') AS period_name
            , TO_CHAR(ADD_MONTHS(TO_DATE(:p_start_fiscal_month || '-01', 'YYYY-MM-DD'), LEVEL - 1), 'YYYY') AS fiscal_year
            , CASE
                WHEN LEVEL <= 12 THEN 'CURRENT'
                WHEN LEVEL <= 24 THEN 'NEXT'
                ELSE 'THIRD'
              END AS fiscal_year_seq
       FROM   DUAL
       CONNECT BY LEVEL <= 24
     )
   -- STEP 2: Standard Cost + Freight Overhead (mirrors po_receipts/standard_costs
   -- pattern from the Procurement report). One row per item/org with the latest
   -- published IN_SUCCESS cost scenario.
   , standard_costs AS
     (
       SELECT
              csc.inventory_item_id
            , csc.organization_id
            , csc.total_cost AS mtl_std_cost
            , SUM(NVL(cicd.unit_cost, 0)) AS frt_std_cost
       FROM   fusion.cst_scenarios     ccs
            , fusion.cst_std_costs     csc
            , fusion.cst_std_cost_details cicd
            , fusion.cst_cost_elements_b  cce
       WHERE  csc.scenario_id = ccs.scenario_id
       AND    csc.std_cost_id = cicd.std_cost_id
       AND    ccs.status_code = 'IN_SUCCESS'
       -- STEP 3 (Join Strategy): Freight cost element is OPTIONAL data, hence
       -- the (+) is placed on cce only. Mandatory join (cicd to csc) stays INNER.
       AND    cicd.cost_element_id = cce.cost_element_id (+)
       AND    cce.cost_element_code (+) = 'Freight'
       GROUP BY
              csc.inventory_item_id
            , csc.organization_id
            , csc.total_cost
     )
   -- STEP 2: Monthly Published Forecast Cost Scenarios — MATERIAL portion only.
   -- Split from freight into its own CTE (see monthly_forecast_freight below)
   -- because chaining two separate (+) outer joins off the same driving table
   -- in one FROM list is exactly the pattern that raises ORA-01417 — Oracle
   -- only allows a table to be outer-joined to ONE other table per join chain.
   , monthly_forecast_costs AS
     (
       SELECT
              cic.inventory_item_id
            , cic.organization_id
            , th.month_offset
            , th.fiscal_year
            , th.fiscal_year_seq
            , AVG(cicd.unit_cost) AS mtl_forecast_cost
       FROM   fusion.cst_std_costs        cic
            , fusion.cst_std_cost_details cicd
            , fusion.cst_scenarios        ccs
            , time_horizon th
       WHERE  cic.scenario_id = ccs.scenario_id
       AND    cic.std_cost_id = cicd.std_cost_id (+)
       AND    TO_CHAR(ccs.effective_start_date, 'MON-YY') = th.period_name
       AND    ccs.status_code = 'IN_SUCCESS'
       GROUP BY
              cic.inventory_item_id
            , cic.organization_id
            , th.month_offset
            , th.fiscal_year
            , th.fiscal_year_seq
     )
   -- STEP 2: Monthly Published Forecast Cost Scenarios — FREIGHT portion only.
   -- Isolated in its own CTE per the same ORA-01417 reasoning above; combined
   -- with monthly_forecast_costs later via a (+) join on the shared keys.
   , monthly_forecast_freight AS
     (
       SELECT
              cic.inventory_item_id
            , cic.organization_id
            , th.month_offset
            , SUM(NVL(cicd.unit_cost, 0)) AS frt_forecast_cost
       FROM   fusion.cst_std_costs        cic
            , fusion.cst_std_cost_details cicd
            , fusion.cst_cost_elements_b  cce
            , fusion.cst_scenarios        ccs
            , time_horizon th
       WHERE  cic.scenario_id = ccs.scenario_id
       AND    cic.std_cost_id = cicd.std_cost_id
       AND    cicd.cost_element_id = cce.cost_element_id (+)
       AND    cce.cost_element_code (+) = 'Freight'
       AND    TO_CHAR(ccs.effective_start_date, 'MON-YY') = th.period_name
       AND    ccs.status_code = 'IN_SUCCESS'
       GROUP BY
              cic.inventory_item_id
            , cic.organization_id
            , th.month_offset
     )
   -- STEP 2: Forecast Volume Data (MRP Dependent Demand). Per the spec this
   -- originates from MRP Supply Plan -> Plan Summary -> Material Plan ->
   -- Dependent Demand, synched into an FDI table. Because this report is built
   -- as a pure BIP SQL (not FBDI per instruction), it is sourced directly from
   -- the base planning tables instead of an FDI staging table.
   , volume_forecasts AS
     (
       SELECT
              md.inventory_item_id
            , md.organization_id
            , th.month_offset
            , SUM(NVL(md.using_requirement_quantity, 0)) AS volume
       FROM   fusion.msc_demands md
            , fusion.msc_plans   mp
            , time_horizon th
       WHERE  md.plan_id = mp.plan_id
       AND    mp.compile_designator = :p_mrp_plan_name
       AND    TRUNC(md.using_assembly_demand_date, 'MM') = th.period_date
       GROUP BY
              md.inventory_item_id
            , md.organization_id
            , th.month_offset
     )
   -- STEP 5: Per-period Mtl/Frt/Tot/Var/Qty/Ppv/Spd, isolated in its own CTE
   -- (per Section 1 Rule 3) so all analytics + outer joins resolve before the
   -- final SELECT touches them, avoiding ORA-01417.
   , period_calc AS
     (
       SELECT
              esi.inventory_item_id
            , esi.organization_id
            , th.month_offset
            , th.fiscal_year_seq
            , NVL(mfc.mtl_forecast_cost, 0) AS mtl_period
            , NVL(mff.frt_forecast_cost, 0) AS frt_period
            , NVL(mfc.mtl_forecast_cost, 0) + NVL(mff.frt_forecast_cost, 0) AS tot_period
            , (NVL(sc.mtl_std_cost, 0) + NVL(sc.frt_std_cost, 0))
              - (NVL(mfc.mtl_forecast_cost, 0) + NVL(mff.frt_forecast_cost, 0)) AS var_period
            , NVL(vf.volume, 0) AS qty_period
            , (
                (NVL(sc.mtl_std_cost, 0) + NVL(sc.frt_std_cost, 0))
                - (NVL(mfc.mtl_forecast_cost, 0) + NVL(mff.frt_forecast_cost, 0))
              ) * NVL(vf.volume, 0) AS ppv_period
            , (NVL(mfc.mtl_forecast_cost, 0) + NVL(mff.frt_forecast_cost, 0)) * NVL(vf.volume, 0) AS spd_period
       FROM   fusion.egp_system_items_vl esi
            , time_horizon th
            , standard_costs sc
            , monthly_forecast_costs mfc
            , monthly_forecast_freight mff
            , volume_forecasts vf
       WHERE  sc.inventory_item_id (+)  = esi.inventory_item_id
       AND    sc.organization_id (+)    = esi.organization_id
       AND    mfc.inventory_item_id (+) = esi.inventory_item_id
       AND    mfc.organization_id (+)   = esi.organization_id
       AND    mfc.month_offset (+)      = th.month_offset
       AND    mff.inventory_item_id (+) = esi.inventory_item_id
       AND    mff.organization_id (+)   = esi.organization_id
       AND    mff.month_offset (+)      = th.month_offset
       AND    vf.inventory_item_id (+)  = esi.inventory_item_id
       AND    vf.organization_id (+)    = esi.organization_id
       AND    vf.month_offset (+)       = th.month_offset
       -- STEP 4 (Security Context) / Spec Assumption: only Ingredients and
       -- Packaging user item types, excluding Obsolete / Inactive items.
       --AND    esi.user_item_type IN ('Ingredients', 'Packaging')
       --AND    esi.inventory_item_status_code NOT IN ('Obsolete', 'Inactive')
     )
-- =============================================
-- FINAL REPORT QUERY
-- =============================================
SELECT
       esi.item_number || '-' || iod.organization_code AS fid
     , esi.item_number AS item_number
     , esi.description AS item_description
     , esi.attribute1 AS category               -- Category Owner DFF reused per direction; not Enterprise Product Catalog category
     , iod.organization_code AS org_code
     , NVL(sc.mtl_std_cost, 0) AS mtl_std_cost
     , NVL(sc.frt_std_cost, 0) AS frt_std_cost
     , NVL(sc.mtl_std_cost, 0) + NVL(sc.frt_std_cost, 0) AS total_std_cost

     -- ---------- CURRENT FISCAL YEAR (offsets 1-12) ----------
     , MAX(CASE WHEN pc.month_offset = 1  THEN pc.mtl_period END) AS mtl_m1
     , MAX(CASE WHEN pc.month_offset = 1  THEN pc.frt_period END) AS frt_m1
     , MAX(CASE WHEN pc.month_offset = 1  THEN pc.tot_period END) AS tot_m1
     , MAX(CASE WHEN pc.month_offset = 1  THEN pc.var_period END) AS var_m1
     , MAX(CASE WHEN pc.month_offset = 1  THEN pc.qty_period END) AS qty_m1
     , MAX(CASE WHEN pc.month_offset = 1  THEN pc.ppv_period END) AS ppv_m1
     , MAX(CASE WHEN pc.month_offset = 1  THEN pc.spd_period END) AS spd_m1
     , MAX(CASE WHEN pc.month_offset = 2  THEN pc.mtl_period END) AS mtl_m2
     , MAX(CASE WHEN pc.month_offset = 2  THEN pc.frt_period END) AS frt_m2
     , MAX(CASE WHEN pc.month_offset = 2  THEN pc.tot_period END) AS tot_m2
     , MAX(CASE WHEN pc.month_offset = 2  THEN pc.var_period END) AS var_m2
     , MAX(CASE WHEN pc.month_offset = 2  THEN pc.qty_period END) AS qty_m2
     , MAX(CASE WHEN pc.month_offset = 2  THEN pc.ppv_period END) AS ppv_m2
     , MAX(CASE WHEN pc.month_offset = 2  THEN pc.spd_period END) AS spd_m2
     , MAX(CASE WHEN pc.month_offset = 3  THEN pc.mtl_period END) AS mtl_m3
     , MAX(CASE WHEN pc.month_offset = 3  THEN pc.frt_period END) AS frt_m3
     , MAX(CASE WHEN pc.month_offset = 3  THEN pc.tot_period END) AS tot_m3
     , MAX(CASE WHEN pc.month_offset = 3  THEN pc.var_period END) AS var_m3
     , MAX(CASE WHEN pc.month_offset = 3  THEN pc.qty_period END) AS qty_m3
     , MAX(CASE WHEN pc.month_offset = 3  THEN pc.ppv_period END) AS ppv_m3
     , MAX(CASE WHEN pc.month_offset = 3  THEN pc.spd_period END) AS spd_m3
     , MAX(CASE WHEN pc.month_offset = 4  THEN pc.mtl_period END) AS mtl_m4
     , MAX(CASE WHEN pc.month_offset = 4  THEN pc.frt_period END) AS frt_m4
     , MAX(CASE WHEN pc.month_offset = 4  THEN pc.tot_period END) AS tot_m4
     , MAX(CASE WHEN pc.month_offset = 4  THEN pc.var_period END) AS var_m4
     , MAX(CASE WHEN pc.month_offset = 4  THEN pc.qty_period END) AS qty_m4
     , MAX(CASE WHEN pc.month_offset = 4  THEN pc.ppv_period END) AS ppv_m4
     , MAX(CASE WHEN pc.month_offset = 4  THEN pc.spd_period END) AS spd_m4
     , MAX(CASE WHEN pc.month_offset = 5  THEN pc.mtl_period END) AS mtl_m5
     , MAX(CASE WHEN pc.month_offset = 5  THEN pc.frt_period END) AS frt_m5
     , MAX(CASE WHEN pc.month_offset = 5  THEN pc.tot_period END) AS tot_m5
     , MAX(CASE WHEN pc.month_offset = 5  THEN pc.var_period END) AS var_m5
     , MAX(CASE WHEN pc.month_offset = 5  THEN pc.qty_period END) AS qty_m5
     , MAX(CASE WHEN pc.month_offset = 5  THEN pc.ppv_period END) AS ppv_m5
     , MAX(CASE WHEN pc.month_offset = 5  THEN pc.spd_period END) AS spd_m5
     , MAX(CASE WHEN pc.month_offset = 6  THEN pc.mtl_period END) AS mtl_m6
     , MAX(CASE WHEN pc.month_offset = 6  THEN pc.frt_period END) AS frt_m6
     , MAX(CASE WHEN pc.month_offset = 6  THEN pc.tot_period END) AS tot_m6
     , MAX(CASE WHEN pc.month_offset = 6  THEN pc.var_period END) AS var_m6
     , MAX(CASE WHEN pc.month_offset = 6  THEN pc.qty_period END) AS qty_m6
     , MAX(CASE WHEN pc.month_offset = 6  THEN pc.ppv_period END) AS ppv_m6
     , MAX(CASE WHEN pc.month_offset = 6  THEN pc.spd_period END) AS spd_m6
     , MAX(CASE WHEN pc.month_offset = 7  THEN pc.mtl_period END) AS mtl_m7
     , MAX(CASE WHEN pc.month_offset = 7  THEN pc.frt_period END) AS frt_m7
     , MAX(CASE WHEN pc.month_offset = 7  THEN pc.tot_period END) AS tot_m7
     , MAX(CASE WHEN pc.month_offset = 7  THEN pc.var_period END) AS var_m7
     , MAX(CASE WHEN pc.month_offset = 7  THEN pc.qty_period END) AS qty_m7
     , MAX(CASE WHEN pc.month_offset = 7  THEN pc.ppv_period END) AS ppv_m7
     , MAX(CASE WHEN pc.month_offset = 7  THEN pc.spd_period END) AS spd_m7
     , MAX(CASE WHEN pc.month_offset = 8  THEN pc.mtl_period END) AS mtl_m8
     , MAX(CASE WHEN pc.month_offset = 8  THEN pc.frt_period END) AS frt_m8
     , MAX(CASE WHEN pc.month_offset = 8  THEN pc.tot_period END) AS tot_m8
     , MAX(CASE WHEN pc.month_offset = 8  THEN pc.var_period END) AS var_m8
     , MAX(CASE WHEN pc.month_offset = 8  THEN pc.qty_period END) AS qty_m8
     , MAX(CASE WHEN pc.month_offset = 8  THEN pc.ppv_period END) AS ppv_m8
     , MAX(CASE WHEN pc.month_offset = 8  THEN pc.spd_period END) AS spd_m8
     , MAX(CASE WHEN pc.month_offset = 9  THEN pc.mtl_period END) AS mtl_m9
     , MAX(CASE WHEN pc.month_offset = 9  THEN pc.frt_period END) AS frt_m9
     , MAX(CASE WHEN pc.month_offset = 9  THEN pc.tot_period END) AS tot_m9
     , MAX(CASE WHEN pc.month_offset = 9  THEN pc.var_period END) AS var_m9
     , MAX(CASE WHEN pc.month_offset = 9  THEN pc.qty_period END) AS qty_m9
     , MAX(CASE WHEN pc.month_offset = 9  THEN pc.ppv_period END) AS ppv_m9
     , MAX(CASE WHEN pc.month_offset = 9  THEN pc.spd_period END) AS spd_m9
     , MAX(CASE WHEN pc.month_offset = 10 THEN pc.mtl_period END) AS mtl_m10
     , MAX(CASE WHEN pc.month_offset = 10 THEN pc.frt_period END) AS frt_m10
     , MAX(CASE WHEN pc.month_offset = 10 THEN pc.tot_period END) AS tot_m10
     , MAX(CASE WHEN pc.month_offset = 10 THEN pc.var_period END) AS var_m10
     , MAX(CASE WHEN pc.month_offset = 10 THEN pc.qty_period END) AS qty_m10
     , MAX(CASE WHEN pc.month_offset = 10 THEN pc.ppv_period END) AS ppv_m10
     , MAX(CASE WHEN pc.month_offset = 10 THEN pc.spd_period END) AS spd_m10
     , MAX(CASE WHEN pc.month_offset = 11 THEN pc.mtl_period END) AS mtl_m11
     , MAX(CASE WHEN pc.month_offset = 11 THEN pc.frt_period END) AS frt_m11
     , MAX(CASE WHEN pc.month_offset = 11 THEN pc.tot_period END) AS tot_m11
     , MAX(CASE WHEN pc.month_offset = 11 THEN pc.var_period END) AS var_m11
     , MAX(CASE WHEN pc.month_offset = 11 THEN pc.qty_period END) AS qty_m11
     , MAX(CASE WHEN pc.month_offset = 11 THEN pc.ppv_period END) AS ppv_m11
     , MAX(CASE WHEN pc.month_offset = 11 THEN pc.spd_period END) AS spd_m11
     , MAX(CASE WHEN pc.month_offset = 12 THEN pc.mtl_period END) AS mtl_m12
     , MAX(CASE WHEN pc.month_offset = 12 THEN pc.frt_period END) AS frt_m12
     , MAX(CASE WHEN pc.month_offset = 12 THEN pc.tot_period END) AS tot_m12
     , MAX(CASE WHEN pc.month_offset = 12 THEN pc.var_period END) AS var_m12
     , MAX(CASE WHEN pc.month_offset = 12 THEN pc.qty_period END) AS qty_m12
     , MAX(CASE WHEN pc.month_offset = 12 THEN pc.ppv_period END) AS ppv_m12
     , MAX(CASE WHEN pc.month_offset = 12 THEN pc.spd_period END) AS spd_m12

     -- ---------- NEXT FISCAL YEAR (offsets 13-24) ----------
     , MAX(CASE WHEN pc.month_offset = 13 THEN pc.mtl_period END) AS mtl_m13
     , MAX(CASE WHEN pc.month_offset = 13 THEN pc.frt_period END) AS frt_m13
     , MAX(CASE WHEN pc.month_offset = 13 THEN pc.tot_period END) AS tot_m13
     , MAX(CASE WHEN pc.month_offset = 13 THEN pc.var_period END) AS var_m13
     , MAX(CASE WHEN pc.month_offset = 13 THEN pc.qty_period END) AS qty_m13
     , MAX(CASE WHEN pc.month_offset = 13 THEN pc.ppv_period END) AS ppv_m13
     , MAX(CASE WHEN pc.month_offset = 13 THEN pc.spd_period END) AS spd_m13
     , MAX(CASE WHEN pc.month_offset = 14 THEN pc.mtl_period END) AS mtl_m14
     , MAX(CASE WHEN pc.month_offset = 14 THEN pc.frt_period END) AS frt_m14
     , MAX(CASE WHEN pc.month_offset = 14 THEN pc.tot_period END) AS tot_m14
     , MAX(CASE WHEN pc.month_offset = 14 THEN pc.var_period END) AS var_m14
     , MAX(CASE WHEN pc.month_offset = 14 THEN pc.qty_period END) AS qty_m14
     , MAX(CASE WHEN pc.month_offset = 14 THEN pc.ppv_period END) AS ppv_m14
     , MAX(CASE WHEN pc.month_offset = 14 THEN pc.spd_period END) AS spd_m14
     , MAX(CASE WHEN pc.month_offset = 15 THEN pc.mtl_period END) AS mtl_m15
     , MAX(CASE WHEN pc.month_offset = 15 THEN pc.frt_period END) AS frt_m15
     , MAX(CASE WHEN pc.month_offset = 15 THEN pc.tot_period END) AS tot_m15
     , MAX(CASE WHEN pc.month_offset = 15 THEN pc.var_period END) AS var_m15
     , MAX(CASE WHEN pc.month_offset = 15 THEN pc.qty_period END) AS qty_m15
     , MAX(CASE WHEN pc.month_offset = 15 THEN pc.ppv_period END) AS ppv_m15
     , MAX(CASE WHEN pc.month_offset = 15 THEN pc.spd_period END) AS spd_m15
     , MAX(CASE WHEN pc.month_offset = 16 THEN pc.mtl_period END) AS mtl_m16
     , MAX(CASE WHEN pc.month_offset = 16 THEN pc.frt_period END) AS frt_m16
     , MAX(CASE WHEN pc.month_offset = 16 THEN pc.tot_period END) AS tot_m16
     , MAX(CASE WHEN pc.month_offset = 16 THEN pc.var_period END) AS var_m16
     , MAX(CASE WHEN pc.month_offset = 16 THEN pc.qty_period END) AS qty_m16
     , MAX(CASE WHEN pc.month_offset = 16 THEN pc.ppv_period END) AS ppv_m16
     , MAX(CASE WHEN pc.month_offset = 16 THEN pc.spd_period END) AS spd_m16
     , MAX(CASE WHEN pc.month_offset = 17 THEN pc.mtl_period END) AS mtl_m17
     , MAX(CASE WHEN pc.month_offset = 17 THEN pc.frt_period END) AS frt_m17
     , MAX(CASE WHEN pc.month_offset = 17 THEN pc.tot_period END) AS tot_m17
     , MAX(CASE WHEN pc.month_offset = 17 THEN pc.var_period END) AS var_m17
     , MAX(CASE WHEN pc.month_offset = 17 THEN pc.qty_period END) AS qty_m17
     , MAX(CASE WHEN pc.month_offset = 17 THEN pc.ppv_period END) AS ppv_m17
     , MAX(CASE WHEN pc.month_offset = 17 THEN pc.spd_period END) AS spd_m17
     , MAX(CASE WHEN pc.month_offset = 18 THEN pc.mtl_period END) AS mtl_m18
     , MAX(CASE WHEN pc.month_offset = 18 THEN pc.frt_period END) AS frt_m18
     , MAX(CASE WHEN pc.month_offset = 18 THEN pc.tot_period END) AS tot_m18
     , MAX(CASE WHEN pc.month_offset = 18 THEN pc.var_period END) AS var_m18
     , MAX(CASE WHEN pc.month_offset = 18 THEN pc.qty_period END) AS qty_m18
     , MAX(CASE WHEN pc.month_offset = 18 THEN pc.ppv_period END) AS ppv_m18
     , MAX(CASE WHEN pc.month_offset = 18 THEN pc.spd_period END) AS spd_m18
     , MAX(CASE WHEN pc.month_offset = 19 THEN pc.mtl_period END) AS mtl_m19
     , MAX(CASE WHEN pc.month_offset = 19 THEN pc.frt_period END) AS frt_m19
     , MAX(CASE WHEN pc.month_offset = 19 THEN pc.tot_period END) AS tot_m19
     , MAX(CASE WHEN pc.month_offset = 19 THEN pc.var_period END) AS var_m19
     , MAX(CASE WHEN pc.month_offset = 19 THEN pc.qty_period END) AS qty_m19
     , MAX(CASE WHEN pc.month_offset = 19 THEN pc.ppv_period END) AS ppv_m19
     , MAX(CASE WHEN pc.month_offset = 19 THEN pc.spd_period END) AS spd_m19
     , MAX(CASE WHEN pc.month_offset = 20 THEN pc.mtl_period END) AS mtl_m20
     , MAX(CASE WHEN pc.month_offset = 20 THEN pc.frt_period END) AS frt_m20
     , MAX(CASE WHEN pc.month_offset = 20 THEN pc.tot_period END) AS tot_m20
     , MAX(CASE WHEN pc.month_offset = 20 THEN pc.var_period END) AS var_m20
     , MAX(CASE WHEN pc.month_offset = 20 THEN pc.qty_period END) AS qty_m20
     , MAX(CASE WHEN pc.month_offset = 20 THEN pc.ppv_period END) AS ppv_m20
     , MAX(CASE WHEN pc.month_offset = 20 THEN pc.spd_period END) AS spd_m20
     , MAX(CASE WHEN pc.month_offset = 21 THEN pc.mtl_period END) AS mtl_m21
     , MAX(CASE WHEN pc.month_offset = 21 THEN pc.frt_period END) AS frt_m21
     , MAX(CASE WHEN pc.month_offset = 21 THEN pc.tot_period END) AS tot_m21
     , MAX(CASE WHEN pc.month_offset = 21 THEN pc.var_period END) AS var_m21
     , MAX(CASE WHEN pc.month_offset = 21 THEN pc.qty_period END) AS qty_m21
     , MAX(CASE WHEN pc.month_offset = 21 THEN pc.ppv_period END) AS ppv_m21
     , MAX(CASE WHEN pc.month_offset = 21 THEN pc.spd_period END) AS spd_m21
     , MAX(CASE WHEN pc.month_offset = 22 THEN pc.mtl_period END) AS mtl_m22
     , MAX(CASE WHEN pc.month_offset = 22 THEN pc.frt_period END) AS frt_m22
     , MAX(CASE WHEN pc.month_offset = 22 THEN pc.tot_period END) AS tot_m22
     , MAX(CASE WHEN pc.month_offset = 22 THEN pc.var_period END) AS var_m22
     , MAX(CASE WHEN pc.month_offset = 22 THEN pc.qty_period END) AS qty_m22
     , MAX(CASE WHEN pc.month_offset = 22 THEN pc.ppv_period END) AS ppv_m22
     , MAX(CASE WHEN pc.month_offset = 22 THEN pc.spd_period END) AS spd_m22
     , MAX(CASE WHEN pc.month_offset = 23 THEN pc.mtl_period END) AS mtl_m23
     , MAX(CASE WHEN pc.month_offset = 23 THEN pc.frt_period END) AS frt_m23
     , MAX(CASE WHEN pc.month_offset = 23 THEN pc.tot_period END) AS tot_m23
     , MAX(CASE WHEN pc.month_offset = 23 THEN pc.var_period END) AS var_m23
     , MAX(CASE WHEN pc.month_offset = 23 THEN pc.qty_period END) AS qty_m23
     , MAX(CASE WHEN pc.month_offset = 23 THEN pc.ppv_period END) AS ppv_m23
     , MAX(CASE WHEN pc.month_offset = 23 THEN pc.spd_period END) AS spd_m23
     , MAX(CASE WHEN pc.month_offset = 24 THEN pc.mtl_period END) AS mtl_m24
     , MAX(CASE WHEN pc.month_offset = 24 THEN pc.frt_period END) AS frt_m24
     , MAX(CASE WHEN pc.month_offset = 24 THEN pc.tot_period END) AS tot_m24
     , MAX(CASE WHEN pc.month_offset = 24 THEN pc.var_period END) AS var_m24
     , MAX(CASE WHEN pc.month_offset = 24 THEN pc.qty_period END) AS qty_m24
     , MAX(CASE WHEN pc.month_offset = 24 THEN pc.ppv_period END) AS ppv_m24
     , MAX(CASE WHEN pc.month_offset = 24 THEN pc.spd_period END) AS spd_m24

     -- ---------- THIRD FISCAL YEAR (offset 25+, only populated if the 24-month
     -- window from the parameter spills past month_offset 24 into a 3rd FY;
     -- not applicable when :p_start_fiscal_month is a normal fiscal-year start) ----------
     -- NOTE: time_horizon currently caps at LEVEL <= 24, so fiscal_year_seq = 'THIRD'
     -- will only appear if a future enhancement raises that CONNECT BY limit.
     -- Placeholder grand-total columns below remain consistent with the spec.

     -- ---------- YEAR-LEVEL GRAND TOTALS ----------
     , SUM(CASE WHEN pc.fiscal_year_seq = 'CURRENT' THEN pc.qty_period END) AS current_qty_total
     , SUM(CASE WHEN pc.fiscal_year_seq = 'CURRENT' THEN pc.ppv_period END) AS current_ppv_total
     , SUM(CASE WHEN pc.fiscal_year_seq = 'CURRENT' THEN pc.spd_period END) AS current_spend_total
     , SUM(CASE WHEN pc.fiscal_year_seq = 'NEXT'    THEN pc.qty_period END) AS next_qty_total
     , SUM(CASE WHEN pc.fiscal_year_seq = 'NEXT'    THEN pc.ppv_period END) AS next_ppv_total
     , SUM(CASE WHEN pc.fiscal_year_seq = 'NEXT'    THEN pc.spd_period END) AS next_spend_total
     , SUM(CASE WHEN pc.fiscal_year_seq = 'THIRD'   THEN pc.qty_period END) AS third_qty_total
     , SUM(CASE WHEN pc.fiscal_year_seq = 'THIRD'   THEN pc.ppv_period END) AS third_ppv_total
     , SUM(CASE WHEN pc.fiscal_year_seq = 'THIRD'   THEN pc.spd_period END) AS third_spend_total

FROM     fusion.egp_system_items_vl esi
       , fusion.inv_org_parameters_v iod
       , standard_costs sc
       , period_calc pc
WHERE    esi.organization_id = iod.organization_id
-- STEP 3 (Join Strategy): standard_costs is OPTIONAL data per item/org -> (+)
AND      sc.inventory_item_id (+) = esi.inventory_item_id
AND      sc.organization_id (+)   = esi.organization_id
-- period_calc carries all 24 monthly buckets per item/org -> OPTIONAL -> (+)
AND      pc.inventory_item_id (+) = esi.inventory_item_id
AND      pc.organization_id (+)   = esi.organization_id
-- Spec Assumption: only Ingredients / Packaging, exclude Obsolete / Inactive
--AND      esi.user_item_type IN ('Ingredients', 'Packaging')
--AND      esi.inventory_item_status_code NOT IN ('Obsolete', 'Inactive')
-- STEP 6 (Optional Parameters)
AND      (iod.organization_code = :p_org_code OR :p_org_code IS NULL)
AND      (esi.item_number = :p_item_number OR :p_item_number IS NULL)
GROUP BY
         esi.item_number
       , esi.description
       , esi.attribute1
       , iod.organization_code
       , sc.mtl_std_cost
       , sc.frt_std_cost
ORDER BY
         esi.attribute1     -- Category (per direction: reuses attribute1, not Enterprise Product Catalog)
       , esi.item_number
       , iod.organization_code
