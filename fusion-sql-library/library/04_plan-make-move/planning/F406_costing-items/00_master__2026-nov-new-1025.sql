-- ============================================================
-- REPORT  : Costing Items (planning)
-- MODULE  : 04_plan-make-move / planning
-- TABLES  : CST_COST_BOOKS_B, CST_SCENARIOS, CST_STD_COSTS, CST_VAL_UNIT_COMBINATIONS, CST_VAL_UNITS_B, EGP_CATEGORIES_VL, EGP_CATEGORY_SETS_B, EGP_COMPONENTS_B, EGP_ITEM_CATEGORIES, EGP_ITEM_CLASSES_VL, EGP_STRUCTURES_B, EGP_SYSTEM_ITEMS_B, EGP_SYSTEM_ITEMS_V, INV_ORG_PARAMETERS_V, MSC_DEMANDS, MSC_PARAMETERS, MSC_PLAN_DEFINITIONS, MSC_SYSTEM_ITEMS, PO_HEADERS_ALL, PO_LINES_ALL, PO_RECEIPTS, PO_SYSTEM_PARAMETERS_ALL, POZ_SUPPLIERS_V, RCV_TRANSACTIONS
-- PARAMS  : :P_CATEGORY_OWNER, :P_START_FISCAL_MONTH
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 1025.sql (last saved 2026-11-25)
-- FAMILY  : F406 (master)
-- TAGS    : costing, items
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
/*
================================================================================
REPORT NAME: 24 Month FCPPV for Procurement
PURPOSE: Presents future price projections in 24 monthly buckets (2-year horizon)
and compares them against the Current Fiscal Year Standard Cost and the
Previous Forecast.
/*
**************************************************************************
Data Model Name/ReportName:FCPPV for Procurement DM/FCPPV for Procurement Report
Path : /shared/Custom/Procurement/Purchasing/FCPPV for Procurement
Purpose:
************************************************************************
Change History:
************************************************************************
** Ver   Date           Author              Description
** --   --------       -------           -------------------------------
** 1    10/07/26       Uday Bhaskar         Initial version 1.0
** 1.1  25/08/26       		                Fixed FY1 vs FY2 Costing AVG variance:
**                                          mfc_rollup now splits avg_forecast_cost
**                                          into avg_forecast_cost_year1 (months 1-12)
**                                          and avg_forecast_cost_year2 (months 13-24),
**                                          each compared against current published
**                                          Standard Cost per requirement:
**                                          1 - (FY Costing AVG / Item Standard Cost)
**************************************************************************
*/
WITH time_horizon AS
     (
            SELECT
                   /*+ materialize */
                   LEVEL                                                                                                           AS month_offset
                 , ADD_MONTHS(TO_DATE(:p_start_fiscal_month, 'Mon-RR', 'NLS_DATE_LANGUAGE=ENGLISH'), LEVEL - 1)                    AS period_date
                 , TO_CHAR(ADD_MONTHS(TO_DATE(:p_start_fiscal_month, 'Mon-RR', 'NLS_DATE_LANGUAGE=ENGLISH'), LEVEL - 1), 'MON-YY') AS period_name
                 , TO_CHAR(ADD_MONTHS(TO_DATE(:p_start_fiscal_month, 'Mon-RR', 'NLS_DATE_LANGUAGE=ENGLISH'), LEVEL - 1), 'YYYY')   AS fiscal_year
            FROM   dual CONNECT BY LEVEL <= 36 )
   , po_receipts AS
     (
              SELECT
                       /*+ materialize parallel(rt 8) parallel(pla 8) parallel(pha 8) use_hash(pla pha pos) */
                       pla.item_id
                     , pos.inventory_organization_id
                     , MAX(rt.transaction_date)                                                                    AS last_used_date
                     , MAX(pla.unit_price) KEEP (DENSE_RANK LAST ORDER BY rt.transaction_date, rt.transaction_id)  AS last_in_cost
                     , MAX(aps.vendor_name) KEEP (DENSE_RANK LAST ORDER BY rt.transaction_date, rt.transaction_id) AS primary_supplier
              FROM     fusion.rcv_transactions                                                                     rt
                     , fusion.po_lines_all                                                                         pla
                     , fusion.po_headers_all                                                                       pha
                     , fusion.poz_suppliers_v                                                                      aps
                     , po_system_parameters_all                                                                    pos
              WHERE    rt.po_line_id       = pla.po_line_id
              AND      pla.po_header_id    = pha.po_header_id
              AND      pha.vendor_id       = aps.vendor_id
              AND      pha.prc_bu_id       = pos.prc_bu_id
              AND      rt.transaction_type = 'RECEIVE'
              GROUP BY pla.item_id
                     , pos.inventory_organization_id )
   , item_structures AS
     (
              SELECT
                       /*+ materialize parallel(ecb 8) use_hash(ecb child_esi)
                       index_ffs(esb EGP_STRUCTURES_B_N5) */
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
              FROM     egp_structures_b                                           esb
                     , egp_components_b                                           ecb
                     , egp_system_items_b                                         child_esi
                     , egp_item_classes_vl                                        eicb
              WHERE    esb.bill_sequence_id            = ecb.bill_sequence_id
              AND      ecb.pk1_value                   = child_esi.inventory_item_id
              AND      child_esi.organization_id       = esb.pk2_value
              AND      child_esi.item_catalog_group_id = eicb.item_class_id
              AND      eicb.item_class_name IN ('Die Specification'
                                              , 'Pkg Specification')
              GROUP BY esb.pk1_value
                     , esb.pk2_value )
   , standard_costs AS
     (
            SELECT
                   /*+ materialize parallel(csc 8) use_hash(csc cvub esi cs) */
                   csc.std_cost_id
                 , esi.item_number
                 , cvuc.cost_org_code
                 , cvuc.inv_org_code
                 , csc.inventory_org_id AS organization_id
                 , csc.inventory_item_id
                 , ROUND(csc.total_cost, 5)  AS standard_cost
                 , NULL                      AS freight_overhead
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
            AND    (
                     cvub.val_unit_code = 'KCO_CST_ORG_'
                     ||cvuc.inv_org_code
                     ||'_INV'
                     OR cvub.val_unit_code = 'KCO_CST_ORG_'
                     ||cvuc.inv_org_code
                     ||'_EXP')
            AND    csc.status_code                          = 'PUBLISHED'
            AND    csc.effective_start_date                 <= SYSDATE
            AND    NVL(csc.effective_end_date, SYSDATE + 1) > SYSDATE )
   , volume_forecasts AS
     (
              SELECT
                       /*+ materialize parallel(md 8) use_hash(md msi mp mpd) */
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
                     , msc_system_items     msi
                     , msc_parameters       mp
              WHERE    md.plan_id                                 = mpd.plan_id
              AND      md.plan_id                                 = msi.plan_id
              AND      md.organization_id                         = msi.organization_id
              AND      md.inventory_item_id                       = msi.inventory_item_id
              AND      md.organization_id                         = mp.organization_id
              AND      TRUNC(md.using_assembly_demand_date, 'MM') = th.period_date
              GROUP BY md.inventory_item_id
                     , md.organization_id
                     , th.month_offset
                     , mpd.compile_designator
                     , mp.organization_code
                     , msi.item_name )
   , monthly_forecast_costs AS
     (
              SELECT
                       /*+ materialize parallel(csc 8) use_hash(csc cvub esi cs th) */
                       cvuc.cost_org_code
                     , cvuc.inv_org_code
                     , esi.item_number
                     , ROUND(AVG(csc.total_cost), 5) AS forecast_cost
                     , esi.inventory_item_id
                     , th.month_offset
                     , th.fiscal_year
              FROM     cst_cost_books_b          ccbb
                     , cst_val_unit_combinations cvuc
                     , cst_val_units_b           cvub
                     , cst_std_costs             csc
                     , egp_system_items_b        esi
                     , cst_scenarios             cs
                     , time_horizon              th
              WHERE    ccbb.cost_book_id                           = cvub.cost_book_id
              AND      csc.val_unit_id                             = cvub.val_unit_id
              AND      csc.cost_book_id                            = ccbb.cost_book_id
              AND      esi.inventory_item_id                       = csc.inventory_item_id
              AND      esi.organization_id                         = csc.inventory_org_id
              AND      csc.scenario_id                             = cs.scenario_id
              AND      ccbb.cost_book_code                         = 'KCO Reporting Cost Book'
              AND      TO_CHAR(csc.effective_start_date, 'MON-YY') = th.period_name
              AND      cvub.val_unit_code                          = 'KCO CO-'
                       ||cvuc.inv_org_code
              AND      cvuc.enabled_flag = 'Y'
              GROUP BY cvuc.cost_org_code
                     , cvuc.inv_org_code
                     , esi.item_number
                     , esi.inventory_item_id
                     , th.month_offset
                     , th.fiscal_year )
   ,
     /* One scan replaces 26 correlated scans of the materialized cost CTE.
        v1.1: avg_forecast_cost is now split into avg_forecast_cost_year1
        (month_offset 1-12) and avg_forecast_cost_year2 (month_offset 13-24)
        so that the FY1 vs FY2 variance calculations are no longer identical. */
     mfc_rollup AS
     (
              SELECT
                       /*+ materialize */
                       inventory_item_id
                     , inv_org_code
                     , AVG(
                         CASE
                         WHEN
                           month_offset BETWEEN 1 AND 12
                         THEN
                           forecast_cost
                         END) AS avg_forecast_cost_year1
                     , AVG(
                         CASE
                         WHEN
                           month_offset BETWEEN 13 AND 24
                         THEN
                           forecast_cost
                         END) AS avg_forecast_cost_year2
						 , AVG(
                         CASE
                         WHEN
                           month_offset BETWEEN 25 AND 36
                         THEN
                           forecast_cost
                         END) AS avg_forecast_cost_year3
                     , MAX(
                         CASE
                         WHEN
                           month_offset = 1
                         THEN
                           forecast_cost
                         END) AS forecast_cost_m1
                     , MAX(
                         CASE
                         WHEN
                           month_offset = 2
                         THEN
                           forecast_cost
                         END) AS forecast_cost_m2
                     , MAX(
                         CASE
                         WHEN
                           month_offset = 3
                         THEN
                           forecast_cost
                         END) AS forecast_cost_m3
                     , MAX(
                         CASE
                         WHEN
                           month_offset = 4
                         THEN
                           forecast_cost
                         END) AS forecast_cost_m4
                     , MAX(
                         CASE
                         WHEN
                           month_offset = 5
                         THEN
                           forecast_cost
                         END) AS forecast_cost_m5
                     , MAX(
                         CASE
                         WHEN
                           month_offset = 6
                         THEN
                           forecast_cost
                         END) AS forecast_cost_m6
                     , MAX(
                         CASE
                         WHEN
                           month_offset = 7
                         THEN
                           forecast_cost
                         END) AS forecast_cost_m7
                     , MAX(
                         CASE
                         WHEN
                           month_offset = 8
                         THEN
                           forecast_cost
                         END) AS forecast_cost_m8
                     , MAX(
                         CASE
                         WHEN
                           month_offset = 9
                         THEN
                           forecast_cost
                         END) AS forecast_cost_m9
                     , MAX(
                         CASE
                         WHEN
                           month_offset = 10
                         THEN
                           forecast_cost
                         END) AS forecast_cost_m10
                     , MAX(
                         CASE
                         WHEN
                           month_offset = 11
                         THEN
                           forecast_cost
                         END) AS forecast_cost_m11
                     , MAX(
                         CASE
                         WHEN
                           month_offset = 12
                         THEN
                           forecast_cost
                         END) AS forecast_cost_m12
                     , MAX(
                         CASE
                         WHEN
                           month_offset = 13
                         THEN
                           forecast_cost
                         END) AS forecast_cost_m13
                     , MAX(
                         CASE
                         WHEN
                           month_offset = 14
                         THEN
                           forecast_cost
                         END) AS forecast_cost_m14
                     , MAX(
                         CASE
                         WHEN
                           month_offset = 15
                         THEN
                           forecast_cost
                         END) AS forecast_cost_m15
                     , MAX(
                         CASE
                         WHEN
                           month_offset = 16
                         THEN
                           forecast_cost
                         END) AS forecast_cost_m16
                     , MAX(
                         CASE
                         WHEN
                           month_offset = 17
                         THEN
                           forecast_cost
                         END) AS forecast_cost_m17
                     , MAX(
                         CASE
                         WHEN
                           month_offset = 18
                         THEN
                           forecast_cost
                         END) AS forecast_cost_m18
                     , MAX(
                         CASE
                         WHEN
                           month_offset = 19
                         THEN
                           forecast_cost
                         END) AS forecast_cost_m19
                     , MAX(
                         CASE
                         WHEN
                           month_offset = 20
                         THEN
                           forecast_cost
                         END) AS forecast_cost_m20
                     , MAX(
                         CASE
                         WHEN
                           month_offset = 21
                         THEN
                           forecast_cost
                         END) AS forecast_cost_m21
                     , MAX(
                         CASE
                         WHEN
                           month_offset = 22
                         THEN
                           forecast_cost
                         END) AS forecast_cost_m22
                     , MAX(
                         CASE
                         WHEN
                           month_offset = 23
                         THEN
                           forecast_cost
                         END) AS forecast_cost_m23
                     , MAX(
                         CASE
                         WHEN
                           month_offset = 24
                         THEN
                           forecast_cost
                         END) AS forecast_cost_m24
              FROM     monthly_forecast_costs
              GROUP BY inventory_item_id
                     , inv_org_code )
   , vf_by_name AS
     (
              SELECT
                       /*+ materialize */
                       item_name
                     , organization_code
                     , SUM(volume) AS total_volume
              FROM     volume_forecasts
              GROUP BY item_name
                     , organization_code )
   , vf_by_id AS
     (
              SELECT
                       /*+ materialize */
                       inventory_item_id
                     , organization_id
                     , SUM(volume) AS total_volume
              FROM     volume_forecasts
              GROUP BY inventory_item_id
                     , organization_id )
   , item_cat AS
     (
            SELECT
                   /*+ materialize */
                   eic.inventory_item_id
                 , eic.organization_id
                 , ecv.category_name   AS inventory_class
                 , ecv.attribute1      AS category_manager
            FROM   egp_item_categories eic
                 , egp_categories_vl   ecv
                 , egp_category_sets_b ecsb
            WHERE  eic.category_id     = ecv.category_id
            AND    eic.category_set_id = ecsb.category_set_id
            AND    ecsb.catalog_code   = 'Enterprise_Product_Catalog' )
SELECT
         /*+ parallel(esi 8) parallel(iod 8) use_hash(iod istr pr sc ic mfc vf_name vf_id) */
         esi.item_number
         ||'-'
         ||iod.organization_code AS cid
       , esi.inventory_item_id
       , esi.organization_id
       , esi.item_number       AS item_number
       , iod.organization_code AS org_code
       , esi.description       AS item_description
       , ic.inventory_class   AS inv_class
       , icv.item_class_name
       , ic.category_manager   AS planner
       , istr.die_line
       , istr.pkg_number
       , pr.last_used_date
       , pr.last_in_cost
       , pr.primary_supplier
       , sc.standard_cost
       , sc.freight_overhead  AS freight
       , vf_name.total_volume AS fy_vol_year1
       , vf_id.total_volume   AS fy_vol_year2
       /* v1.1: FY1 Costing AVG now populated (was hardcoded NULL) */
       , mfc.avg_forecast_cost_year1                                        AS costing_avg_year1
       , mfc.avg_forecast_cost_year2                                        AS costing_avg_year2
       , mfc.avg_forecast_cost_year3                                        AS costing_avg_year3
       /* v1.1: each FY's own average is compared against current published
          Standard Cost, per requirement: 1 - (FY Costing AVG / Item Standard Cost) */
       , 1 - (mfc.avg_forecast_cost_year1 / NULLIF(sc.standard_cost, 0))    AS fc_vs_std_variance_year1
       , 1 - (mfc.avg_forecast_cost_year2 / NULLIF(sc.standard_cost, 0))    AS fc_vs_std_variance_year2
       , 1 - (mfc.avg_forecast_cost_year3 / NULLIF(sc.standard_cost, 0))    AS fc_vs_std_variance_year3
       , NULL                                                      AS new_costing_avg
       , NULL                                                      AS costing_delta
       , NULL                                                      AS forecast_delta
       , mfc.forecast_cost_m1
       , mfc.forecast_cost_m2
       , mfc.forecast_cost_m3
       , mfc.forecast_cost_m4
       , mfc.forecast_cost_m5
       , mfc.forecast_cost_m6
       , mfc.forecast_cost_m7
       , mfc.forecast_cost_m8
       , mfc.forecast_cost_m9
       , mfc.forecast_cost_m10
       , mfc.forecast_cost_m11
       , mfc.forecast_cost_m12
       , mfc.forecast_cost_m13
       , mfc.forecast_cost_m14
       , mfc.forecast_cost_m15
       , mfc.forecast_cost_m16
       , mfc.forecast_cost_m17
       , mfc.forecast_cost_m18
       , mfc.forecast_cost_m19
       , mfc.forecast_cost_m20
       , mfc.forecast_cost_m21
       , mfc.forecast_cost_m22
       , mfc.forecast_cost_m23
       , mfc.forecast_cost_m24
FROM     egp_system_items_v   esi
       , inv_org_parameters_v iod
       , item_structures      istr
       , po_receipts          pr
       , standard_costs       sc
       , egp_item_classes_vl  icv
       , item_cat             ic
       , mfc_rollup           mfc
       , vf_by_name           vf_name
       , vf_by_id             vf_id
WHERE    esi.organization_id       = iod.organization_id
AND      esi.inventory_item_id     = istr.parent_item_id(         +)
AND      esi.organization_id       = istr.organization_id(        +)
AND      esi.inventory_item_id     = pr.item_id(                  +)
AND      esi.organization_id       = pr.inventory_organization_id(+)
AND      esi.inventory_item_id     = ic.inventory_item_id(        +)
AND      esi.organization_id       = ic.organization_id(          +)
AND      esi.inventory_item_id     = sc.inventory_item_id(        +)
AND      iod.organization_code     = sc.inv_org_code(             +)
AND      esi.item_catalog_group_id = icv.item_class_id
AND      icv.ITEM_CLASS_CODE IN ('Ingredient','Packaging')
AND      esi.inventory_item_id     = mfc.inventory_item_id(    +)
AND      iod.organization_code     = mfc.inv_org_code(         +)
AND      esi.item_number           = vf_name.item_name(        +)
AND      iod.organization_code     = vf_name.organization_code(+)
AND      esi.inventory_item_id     = vf_id.inventory_item_id(  +)
AND      esi.organization_id       = vf_id.organization_id(    +)
AND      (
           ic.category_manager = :p_category_owner
           OR :p_category_owner IS NULL)
ORDER BY esi.item_number
       , iod.organization_code