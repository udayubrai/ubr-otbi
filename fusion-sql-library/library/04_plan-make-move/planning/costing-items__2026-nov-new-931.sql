-- ============================================================
-- REPORT  : Costing Items (planning)
-- MODULE  : 04_plan-make-move / planning
-- TABLES  : CST_COST_BOOKS_B, CST_SCENARIOS, CST_STD_COST_DETAILS, CST_STD_COSTS, CST_VAL_UNIT_COMBINATIONS, CST_VAL_UNITS_B, EGP_COMPONENTS_B, EGP_ITEM_CLASSES_VL, EGP_STRUCTURES_B, EGP_SYSTEM_ITEMS_B, EGP_SYSTEM_ITEMS_V, INV_ORG_PARAMETERS_V, MSC_DEMANDS, MSC_PARAMETERS, MSC_PLAN_DEFINITIONS, MSC_SYSTEM_ITEMS, PO_HEADERS_ALL, PO_LINES_ALL, PO_RECEIPTS, PO_SYSTEM_PARAMETERS_ALL, POZ_SUPPLIERS_V, RCV_TRANSACTIONS
-- PARAMS  : :P_CATEGORY_OWNER, :P_ITEM_NAME, :P_MRP_PLAN_NAME, :P_ORG_CODE, :P_START_FISCAL_MONTH
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 931.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : costing, items
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
/*
================================================================================
REPORT NAME: 24 Month FCPPV for Procurement
PURPOSE: Presents future price projections in 24 monthly buckets (2-year horizon)
and compares them against the Current Fiscal Year Standard Cost and the
Previous Forecast.
DATA SOURCE: Oracle Fusion ERP Release 26B Base Tables (with FUSION schema prefix)
DEVELOPED BY: Antigravity
================================================================================
*/
-- 1. Generate the 24-month horizon based on the starting fiscal month input parameter
-- Parameter :P_START_FISCAL_MONTH (Format: YYYY-MM, e.g., '2026-06')
-- 100000028618202--304-0100
-- 100000028618538--405-4000
-- 300000011619607--COST_ELEMENT_CODE=Freight
WITH time_horizon AS
     (
            SELECT
                   level AS month_offset
                 , ADD_MONTHS(TO_DATE(:p_start_fiscal_month
                   ||'-01', 'YYYY-MM-DD'), level - 1) AS period_date
                 , TO_CHAR(ADD_MONTHS(TO_DATE(:p_start_fiscal_month
                   ||'-01', 'YYYY-MM-DD'), level - 1), 'MON-YY') AS period_name
                 , TO_CHAR(ADD_MONTHS(TO_DATE(:p_start_fiscal_month
                   ||'-01', 'YYYY-MM-DD'), level - 1), 'YYYY') AS fiscal_year
            FROM   DUAL CONNECT BY level <= 24 )
     -- 2. Retrieve Latest PO Receipt Date, Price, and Supplier Name
   , po_receipts AS
     (
              SELECT
                       pla.item_id
                     , POS.INVENTORY_ORGANIZATION_ID
                     , MAX(rt.transaction_date)                                                                    AS last_used_date
                     , MAX(pla.unit_price) KEEP (DENSE_RANK LAST ORDER BY rt.transaction_date, rt.transaction_id)  AS last_in_cost
                     , MAX(aps.vendor_name) KEEP (DENSE_RANK LAST ORDER BY rt.transaction_date, rt.transaction_id) AS primary_supplier
              FROM     rcv_transactions                                                                            rt
                     , po_lines_all                                                                                pla
                     , po_headers_all                                                                              pha
                     , POZ_SUPPLIERS_V                                                                             aps
                     , PO_SYSTEM_PARAMETERS_ALL                                                                    POS
              WHERE    rt.po_line_id       = pla.po_line_id
              AND      pla.po_header_id    = pha.po_header_id
              AND      pha.vendor_id       = aps.vendor_id
              AND      PHA.PRC_BU_ID       = POS.PRC_BU_ID
              AND      rt.transaction_type = 'RECEIVE'
              GROUP BY pla.item_id
                     , POS.INVENTORY_ORGANIZATION_ID )
     -- 3. Retrieve Child Items from Item Structure for 'Die Specification' and 'Pkg Specification'
   , item_structures AS
     (
              SELECT
                       esb.pk1_value AS parent_item_id
                     , esb.pk2_value AS organization_id
                     , LISTAGG(
                         CASE
                         WHEN
                           eicb.item_class_name = 'Die Specification'
                         THEN
                           child_esi.item_number
                         END, ', ') WITHIN GROUP (ORDER BY child_esi.item_number) AS die_line
                     , LISTAGG(
                         CASE
                         WHEN
                           eicb.item_class_name = 'Pkg Specification'
                         THEN
                           child_esi.item_number
                         END, ', ') WITHIN GROUP (ORDER BY child_esi.item_number) AS pkg_number
              FROM     egp_structures_b                                    esb
                     , egp_components_b                                    ecb
                     , egp_system_items_b                                  child_esi
                     , EGP_ITEM_CLASSES_VL                                 eicb
              WHERE    esb.bill_sequence_id = ecb.bill_sequence_id
                       -- AND      ecb.component_item_id = child_esi.inventory_item_id
              AND      ecb.pk1_value                   = child_esi.inventory_item_id
              AND      child_esi.organization_id       = esb.pk2_value
              AND      child_esi.ITEM_CATALOG_GROUP_ID = eicb.item_class_id
              AND      eicb.item_class_name IN ('Ingredient'
                                              , 'Packaging')
              GROUP BY esb.pk1_value
                     , esb.pk2_value )
     -- 4. Standard Costs  Freight Overheads
     /* , standard_costs AS
     (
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
     AND      ccs.status_code = 'IN_SUCCESS'
     -- AND      csc.inventory_item_id = cicd.inventory_item_id (+)
     -- AND      csc.organization_id = cicd.organization_id (+)
     -- AND      cic.scenario_id = cicd.scenario_id (+)
     AND      cicd.cost_element_id = cce.cost_element_id (+)
     AND      cce.cost_element_code (+) = 'Freight'
     GROUP BY csc.inventory_item_id
     , csc.organization_id
     , csc.TOTAL_COST ) */
   , standard_costs AS
     (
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
                     AND NVL(CSC.EFFECTIVE_END_DATE, SYSDATE + 1) > SYSDATE))
     -- 5. Forecast Volume Data (MRP Dependent Demand in Planning Schema)
   , volume_forecasts AS
     (
              SELECT
                       md.inventory_item_id
                     , md.organization_id
                     , th.month_offset
                     , SUM(NVL(md.using_requirement_quantity, 0)) AS volume
                     , mpd.compile_designator
                     , mp.organization_code
                     , msi.item_name
              FROM     msc_demands          md
                     , msc_plan_definitions mpd
                     , time_horizon         th
                     , msc_system_items     MSI
                     , msc_parameters       mp
              WHERE    md.plan_id           = mpd.plan_id
              AND      md.plan_id           = msi.plan_id
              AND      md.organization_id   = msi.organization_id
              AND      md.inventory_item_id = msi.inventory_item_id
              AND      md.organization_id   = mp.organization_id
                       -- AND      mp.compile_designator                      = :p_mrp_plan_name
              AND      (
                         mpd.compile_designator = :p_mrp_plan_name
                         OR :p_mrp_plan_name IS NULL)
              AND      TRUNC(md.using_assembly_demand_date, 'MM') = th.period_date
              GROUP BY md.inventory_item_id
                     , md.organization_id
                     , th.month_offset
                     , mpd.compile_designator
                     , mp.organization_code
                     , msi.item_name )
     -- 6. Monthly Published Cost Scenarios (Forecast Costing)
   , monthly_forecast_costs AS
     (
              SELECT
                       cic.inventory_item_id
                     , cic.INVENTORY_ORG_ID organization_id
                     , th.month_offset
                     , th.fiscal_year
                     , AVG(cicd.UNIT_COST)         AS forecast_cost
              FROM     CST_STD_COSTS        cic
                     , CST_STD_COST_DETAILS cicd
                     , cst_scenarios        ccs
                     , time_horizon                th
              WHERE    cic.scenario_id                             = ccs.scenario_id
              AND      cic.STD_COST_ID                             = cicd.STD_COST_ID(+)
              AND      TO_CHAR(ccs.EFFECTIVE_START_DATE, 'MON-YY') = th.period_name
              AND      ccs.status_code                             = 'IN_SUCCESS'
              GROUP BY cic.inventory_item_id
                     , cic.INVENTORY_ORG_ID
                     , th.month_offset
                     , th.fiscal_year )
-------------------Modification has been done till here------------------	
-- 7. Final Report Query combining all blocks using (+) joins
SELECT
         -- Item Supplier Info
         esi.item_number
         ||'-'
         ||iod.organization_code AS cid
       , esi.inventory_item_id
       , esi.organization_id
       , esi.item_number       AS item_number
       , iod.organization_code AS org_code
         -- , iod.organization_name AS org_name
       , esi.description AS item_description
       , esi.attribute1  AS planner
       , -- Maps to Category Manager DFF
         istr.die_line       AS die_line
       , istr.pkg_number     AS pkg_number
       , pr.last_used_date   AS last_used_date
       , pr.last_in_cost     AS last_in_cost
       , pr.primary_supplier AS primary_supplier
       ,
         -- Costing Info
         sc.standard_cost    AS standard_cost
       , sc.freight_overhead AS freight
       ,
         -- Volumes and Averages per Fiscal Year
         -- Sum Volumes by Fiscal Year Segments
         (
                SELECT
                       SUM(vf.volume)
                FROM   volume_forecasts vf
                     , time_horizon     th
                WHERE  vf.item_name (         +) = esi.item_number
                AND    vf.organization_code ( +) = iod.organization_code
                AND    vf.month_offset           = th.month_offset
                AND    th.fiscal_year            = TO_CHAR(TO_DATE(:p_start_fiscal_month
                       ||'-01', 'YYYY-MM-DD'), 'YYYY')) AS fy_vol_year1
       , (
                SELECT
                       SUM(vf.volume)
                FROM   volume_forecasts vf
                     , time_horizon     th
                WHERE  vf.item_name (         +) = esi.item_number
                AND    vf.organization_code ( +) = iod.organization_code
                AND    vf.month_offset           = th.month_offset
                AND    th.fiscal_year            = TO_CHAR(ADD_MONTHS(TO_DATE(:p_start_fiscal_month
                       ||'-01', 'YYYY-MM-DD'), 12), 'YYYY')) AS fy_vol_year2
       ,
         -- Costing Averages by Fiscal Year Segments
         (
                SELECT
                       AVG(mfc.forecast_cost)
                FROM   monthly_forecast_costs mfc
                     , time_horizon           th
                WHERE  mfc.inventory_item_id (+) = esi.inventory_item_id
                AND    mfc.organization_id (  +) = esi.organization_id
                AND    mfc.month_offset          = th.month_offset
                AND    th.fiscal_year            = TO_CHAR(TO_DATE(:p_start_fiscal_month
                       ||'-01', 'YYYY-MM-DD'), 'YYYY')) AS costing_avg_year1
       , (
                SELECT
                       AVG(mfc.forecast_cost)
                FROM   monthly_forecast_costs mfc
                     , time_horizon           th
                WHERE  mfc.inventory_item_id (+) = esi.inventory_item_id
                AND    mfc.organization_id (  +) = esi.organization_id
                AND    mfc.month_offset          = th.month_offset
                AND    th.fiscal_year            = TO_CHAR(ADD_MONTHS(TO_DATE(:p_start_fiscal_month
                       ||'-01', 'YYYY-MM-DD'), 12), 'YYYY')) AS costing_avg_year2
       ,
         -- Variances: 1 - (Average Forecast Cost / Item Standard Cost)
         1 - (
         (
                SELECT
                       AVG(mfc.forecast_cost)
                FROM   monthly_forecast_costs mfc
                     , time_horizon           th
                WHERE  mfc.inventory_item_id (+) = esi.inventory_item_id
                AND    mfc.organization_id (  +) = esi.organization_id
                AND    mfc.month_offset          = th.month_offset
                AND    th.fiscal_year            = TO_CHAR(TO_DATE(:p_start_fiscal_month
                       ||'-01', 'YYYY-MM-DD'), 'YYYY')) / NULLIF(sc.standard_cost, 0) ) AS fc_vs_std_variance_year1
       , 1 - (
         (
                SELECT
                       AVG(mfc.forecast_cost)
                FROM   monthly_forecast_costs mfc
                     , time_horizon           th
                WHERE  mfc.inventory_item_id (+) = esi.inventory_item_id
                AND    mfc.organization_id (  +) = esi.organization_id
                AND    mfc.month_offset          = th.month_offset
                AND    th.fiscal_year            = TO_CHAR(ADD_MONTHS(TO_DATE(:p_start_fiscal_month
                       ||'-01', 'YYYY-MM-DD'), 12), 'YYYY')) / NULLIF(sc.standard_cost, 0) ) AS fc_vs_std_variance_year2
       ,
         -- Placeholders for Manual Calculations in Excel (as requested to be blank in output)
         NULL AS new_costing_avg
       , NULL AS costing_delta
       , NULL AS forecast_delta
       ,
         -- 24 Month Bucket Columns (Monthly Forecast Costs)
         (
                SELECT
                       mfc.forecast_cost
                FROM   monthly_forecast_costs mfc
                WHERE  mfc.inventory_item_id (+) = esi.inventory_item_id
                AND    mfc.organization_id (  +) = esi.organization_id
                AND    mfc.month_offset (     +) = 1) AS forecast_cost_m1
       , (
                SELECT
                       mfc.forecast_cost
                FROM   monthly_forecast_costs mfc
                WHERE  mfc.inventory_item_id (+) = esi.inventory_item_id
                AND    mfc.organization_id (  +) = esi.organization_id
                AND    mfc.month_offset (     +) = 2) AS forecast_cost_m2
       , (
                SELECT
                       mfc.forecast_cost
                FROM   monthly_forecast_costs mfc
                WHERE  mfc.inventory_item_id (+) = esi.inventory_item_id
                AND    mfc.organization_id (  +) = esi.organization_id
                AND    mfc.month_offset (     +) = 3) AS forecast_cost_m3
       , (
                SELECT
                       mfc.forecast_cost
                FROM   monthly_forecast_costs mfc
                WHERE  mfc.inventory_item_id (+) = esi.inventory_item_id
                AND    mfc.organization_id (  +) = esi.organization_id
                AND    mfc.month_offset (     +) = 4) AS forecast_cost_m4
       , (
                SELECT
                       mfc.forecast_cost
                FROM   monthly_forecast_costs mfc
                WHERE  mfc.inventory_item_id (+) = esi.inventory_item_id
                AND    mfc.organization_id (  +) = esi.organization_id
                AND    mfc.month_offset (     +) = 5) AS forecast_cost_m5
       , (
                SELECT
                       mfc.forecast_cost
                FROM   monthly_forecast_costs mfc
                WHERE  mfc.inventory_item_id (+) = esi.inventory_item_id
                AND    mfc.organization_id (  +) = esi.organization_id
                AND    mfc.month_offset (     +) = 6) AS forecast_cost_m6
       , (
                SELECT
                       mfc.forecast_cost
                FROM   monthly_forecast_costs mfc
                WHERE  mfc.inventory_item_id (+) = esi.inventory_item_id
                AND    mfc.organization_id (  +) = esi.organization_id
                AND    mfc.month_offset (     +) = 7) AS forecast_cost_m7
       , (
                SELECT
                       mfc.forecast_cost
                FROM   monthly_forecast_costs mfc
                WHERE  mfc.inventory_item_id (+) = esi.inventory_item_id
                AND    mfc.organization_id (  +) = esi.organization_id
                AND    mfc.month_offset (     +) = 8) AS forecast_cost_m8
       , (
                SELECT
                       mfc.forecast_cost
                FROM   monthly_forecast_costs mfc
                WHERE  mfc.inventory_item_id (+) = esi.inventory_item_id
                AND    mfc.organization_id (  +) = esi.organization_id
                AND    mfc.month_offset (     +) = 9) AS forecast_cost_m9
       , (
                SELECT
                       mfc.forecast_cost
                FROM   monthly_forecast_costs mfc
                WHERE  mfc.inventory_item_id (+) = esi.inventory_item_id
                AND    mfc.organization_id (  +) = esi.organization_id
                AND    mfc.month_offset (     +) = 10) AS forecast_cost_m10
       , (
                SELECT
                       mfc.forecast_cost
                FROM   monthly_forecast_costs mfc
                WHERE  mfc.inventory_item_id (+) = esi.inventory_item_id
                AND    mfc.organization_id (  +) = esi.organization_id
                AND    mfc.month_offset (     +) = 11) AS forecast_cost_m11
       , (
                SELECT
                       mfc.forecast_cost
                FROM   monthly_forecast_costs mfc
                WHERE  mfc.inventory_item_id (+) = esi.inventory_item_id
                AND    mfc.organization_id (  +) = esi.organization_id
                AND    mfc.month_offset (     +) = 12) AS forecast_cost_m12
       , (
                SELECT
                       mfc.forecast_cost
                FROM   monthly_forecast_costs mfc
                WHERE  mfc.inventory_item_id (+) = esi.inventory_item_id
                AND    mfc.organization_id (  +) = esi.organization_id
                AND    mfc.month_offset (     +) = 13) AS forecast_cost_m13
       , (
                SELECT
                       mfc.forecast_cost
                FROM   monthly_forecast_costs mfc
                WHERE  mfc.inventory_item_id (+) = esi.inventory_item_id
                AND    mfc.organization_id (  +) = esi.organization_id
                AND    mfc.month_offset (     +) = 14) AS forecast_cost_m14
       , (
                SELECT
                       mfc.forecast_cost
                FROM   monthly_forecast_costs mfc
                WHERE  mfc.inventory_item_id (+) = esi.inventory_item_id
                AND    mfc.organization_id (  +) = esi.organization_id
                AND    mfc.month_offset (     +) = 15) AS forecast_cost_m15
       , (
                SELECT
                       mfc.forecast_cost
                FROM   monthly_forecast_costs mfc
                WHERE  mfc.inventory_item_id (+) = esi.inventory_item_id
                AND    mfc.organization_id (  +) = esi.organization_id
                AND    mfc.month_offset (     +) = 16) AS forecast_cost_m16
       , (
                SELECT
                       mfc.forecast_cost
                FROM   monthly_forecast_costs mfc
                WHERE  mfc.inventory_item_id (+) = esi.inventory_item_id
                AND    mfc.organization_id (  +) = esi.organization_id
                AND    mfc.month_offset (     +) = 17) AS forecast_cost_m17
       , (
                SELECT
                       mfc.forecast_cost
                FROM   monthly_forecast_costs mfc
                WHERE  mfc.inventory_item_id (+) = esi.inventory_item_id
                AND    mfc.organization_id (  +) = esi.organization_id
                AND    mfc.month_offset (     +) = 18) AS forecast_cost_m18
       , (
                SELECT
                       mfc.forecast_cost
                FROM   monthly_forecast_costs mfc
                WHERE  mfc.inventory_item_id (+) = esi.inventory_item_id
                AND    mfc.organization_id (  +) = esi.organization_id
                AND    mfc.month_offset (     +) = 19) AS forecast_cost_m19
       , (
                SELECT
                       mfc.forecast_cost
                FROM   monthly_forecast_costs mfc
                WHERE  mfc.inventory_item_id (+) = esi.inventory_item_id
                AND    mfc.organization_id (  +) = esi.organization_id
                AND    mfc.month_offset (     +) = 20) AS forecast_cost_m20
       , (
                SELECT
                       mfc.forecast_cost
                FROM   monthly_forecast_costs mfc
                WHERE  mfc.inventory_item_id (+) = esi.inventory_item_id
                AND    mfc.organization_id (  +) = esi.organization_id
                AND    mfc.month_offset (     +) = 21) AS forecast_cost_m21
       , (
                SELECT
                       mfc.forecast_cost
                FROM   monthly_forecast_costs mfc
                WHERE  mfc.inventory_item_id (+) = esi.inventory_item_id
                AND    mfc.organization_id (  +) = esi.organization_id
                AND    mfc.month_offset (     +) = 22) AS forecast_cost_m22
       , (
                SELECT
                       mfc.forecast_cost
                FROM   monthly_forecast_costs mfc
                WHERE  mfc.inventory_item_id (+) = esi.inventory_item_id
                AND    mfc.organization_id (  +) = esi.organization_id
                AND    mfc.month_offset (     +) = 23) AS forecast_cost_m23
       , (
                SELECT
                       mfc.forecast_cost
                FROM   monthly_forecast_costs mfc
                WHERE  mfc.inventory_item_id (+) = esi.inventory_item_id
                AND    mfc.organization_id (  +) = esi.organization_id
                AND    mfc.month_offset (     +) = 24) AS forecast_cost_m24
FROM     egp_system_items_V                     esi
       , INV_ORG_PARAMETERS_V                   iod
       , item_structures                               istr
       , po_receipts                                   pr
       , standard_costs                                sc
WHERE    esi.organization_id = iod.organization_id
         -- Join item specifications/structures
AND      esi.inventory_item_id = istr.parent_item_id ( +)
AND      esi.organization_id   = istr.organization_id (+)
         -- Join PO Receipts data
AND      esi.inventory_item_id = pr.item_id (                  +)
AND      esi.organization_id   = pr.INVENTORY_ORGANIZATION_ID (+)
         -- Join standard costs
AND      esi.inventory_item_id = sc.inventory_item_id (+)
AND      iod.organization_code   = sc.inv_org_code (  +)
         -- Data Scope
         --  Filters
         -- AND      esi.user_item_type IN ('Ingredients'
         -- , 'Packaging')
         -- AND      esi.inventory_item_status_code NOT IN ('Obsolete'
         -- , 'Inactive')
         -- Optional Parameters / Input Prompts
AND      (
           iod.organization_id = :p_org_code
           OR :p_org_code IS NULL)
AND      (
           esi.item_number = :p_item_name
           OR :p_item_name IS NULL)
AND      (
           esi.attribute1 = :p_category_owner
           OR :p_category_owner IS NULL) -- Maps to Category Owner DFF
ORDER BY esi.item_number
       ,iod.organization_code