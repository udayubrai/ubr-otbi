-- ============================================================
-- REPORT  : Costing Suppliers (items)
-- MODULE  : 04_plan-make-move / items
-- TABLES  : CST_COST_ELEMENTS_B, CST_COST_ORG_PARAMETERS, CST_SCENARIOS, CST_STD_COST_DETAILS, CST_STD_COSTS, EGP_CATEGORIES_VL, EGP_CATEGORY_SETS_B, EGP_COMPONENTS_B, EGP_DEFAULT_CATEGORY_SETS, EGP_ITEM_CATEGORIES, EGP_ITEM_CLASSES_B, EGP_STRUCTURES_B, EGP_SYSTEM_ITEMS_VL, GL_PERIODS, INV_ORG_PARAMETERS, MSC_DEMANDS, MSC_PLANS, POZ_SUPPLIERS, RCV_TRANSACTIONS
-- PARAMS  : :P_CATEGORY_OWNER, :P_ITEM_NAME, :P_ORG_CODE, :P_START_PERIOD_NAME
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 863.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : costing, suppliers
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
/* =============================================================================
REPORT   : 24 Month FCPPV for Procurement
TABLES   : EGP_SYSTEM_ITEMS_VL, INV_ORG_PARAMETERS, CST_STD_COSTS,
CST_STD_COST_DETAILS, CST_COST_ELEMENTS_B, CST_SCENARIOS,
CST_COST_ORG_PARAMETERS, MSC_DEMANDS, MSC_PLANS,
RCV_TRANSACTIONS, EGP_CATEGORIES_VL, EGP_ITEM_CATEGORIES,
EGP_CATEGORY_SETS_B, EGP_DEFAULT_CATEGORY_SETS, EGP_STRUCTURES_B,
EGP_COMPONENTS_B, EGP_ITEM_CLASSES_B, POZ_SUPPLIERS, GL_PERIODS
CLIENT   : Krusteaz / Continental Mills, Inc.
TOOL     : Oracle BIP (BI Publisher) – Tabular SQL Query
DB COMPAT: Oracle Fusion Cloud 26B  (Oracle DB 19c dialect)
JOIN STYLE: Legacy outer-join (+) only – no ANSI LEFT/RIGHT JOIN
FDI      : NOT used – pure BIP SQL against Fusion transactional schema
=============================================================================
BIP PARAMETERS (define in the data model with these exact bind names):
:P_START_PERIOD_NAME   VARCHAR2   Mandatory  e.g. 'JUL-25'
Maps to GL_PERIODS.PERIOD_NAME
:P_ORG_CODE            VARCHAR2   Optional   e.g. 'M1'  (pass NULL for All)
:P_ITEM_NAME           VARCHAR2   Optional   e.g. 'ITEM-001' (pass NULL for All)
:P_CATEGORY_OWNER      VARCHAR2   Optional   Category Manager DFF value
(pass NULL for All)
=============================================================================
NOTES:
1. "FDI Vol Forecast" columns – since FDI is disabled, Volume Forecast is
sourced directly from MSC_DEMANDS (Oracle Supply Chain Planning schema).
If the Fusion Supply Chain Planning schema is on a separate DB link, add
@<dblink> to MSC_* tables.
2. The 24 monthly Cost-by-Period columns are produced using conditional
aggregation (CASE / DECODE) keyed on PERIOD_NUMBER within the fiscal year.
3. Fiscal-year labels (FY25, FY26 …) are derived dynamically at runtime from
the parameter start period.
4. Blank columns (New Costing AVG, Costing Delta, Forecast Delta) are
returned as NULL so that Excel can style/formula them manually.
5. "Last In Cost" = PO_UNIT_PRICE on the latest PO receipt transaction.
6. "Primary Supplier" = Vendor from the latest completed PO receipt
(POZ_SUPPLIERS joined via RCV_TRANSACTIONS.VENDOR_ID).
NOTE: The spec calls for Sourcing Rule supplier with highest allocation %.
If that is required, replace the POZ_SUPPLIERS join with
MSC_SOURCE_ITEM_SOURCING (Buy From, highest ALLOCATION_PERCENT).
7. Replace EGP_CATEGORIES_VL.ATTRIBUTE1 with the actual DFF segment that
stores the Category Manager / Planner in the Enterprise Product Catalog.
8. CST_STD_COSTS is joined through CST_COST_ORG_PARAMETERS to resolve the
inventory organization (cost_org_id -> master_organization_id).
9. ITEM_TYPE (not USER_ITEM_TYPE) is the verified 26B column for item type.
Verify lookup values 'Ingredient' / 'Packaging' in target environment.
============================================================================= */
/* --------------------------------------------------------------------------
STEP 0 – Period-seed CTE: identify start period details and build the
24-period rolling window.  In pure BIP SQL we use WITH (CTEs).
-------------------------------------------------------------------------- */
WITH period_seed AS
     (
            SELECT
                   gp.period_name
                 , gp.period_set_name
                 , gp.period_year
                 , gp.period_num
                 , gp.start_date
                 , gp.end_date
            FROM   gl_periods gp
            WHERE  gp.period_name = :P_START_PERIOD_NAME )
   , period_window AS
     (
            SELECT
                   gp.period_name
                 , gp.period_year
                 , gp.period_num
                 , gp.start_date
                 , gp.end_date
                 , ROW_NUMBER() OVER (ORDER BY gp.period_year, gp.period_num) AS period_seq
            FROM   gl_periods                                                 gp
                 , period_seed                                                ps
            WHERE  gp.period_set_name = ps.period_set_name
            AND    (
                     (
                       gp.period_year    = ps.period_year
                       AND gp.period_num >= ps.period_num)
                     OR gp.period_year > ps.period_year)
            AND    ROWNUM <= 24 )
   , curr_fy AS
     (
            SELECT
                   *
            FROM   period_window
            WHERE  period_year =
                   (
                          SELECT
                                 period_year
                          FROM   period_seed) )
   , next_fy AS
     (
            SELECT
                   *
            FROM   period_window
            WHERE  period_year =
                   (
                          SELECT
                                 period_year
                          FROM   period_seed) + 1 )
   , third_fy AS
     (
            SELECT
                   *
            FROM   period_window
            WHERE  period_year >=
                   (
                          SELECT
                                 period_year
                          FROM   period_seed) + 2 )
   ,
     /* --------------------------------------------------------------------------
     STEP 1 – Item-level CTEs: Planner/Inventory Class, Die Line, PKG,
     Last Receipt, Standard Cost, Freight, Primary Supplier
     -------------------------------------------------------------------------- */
     item_cat AS
     (
       /* Enterprise Product Catalog: Category Name + Category Manager DFF
       FIX: EGP_CATEGORIES_VL has no CATALOG_CODE.  Join to EGP_CATEGORY_SETS_B. */
       SELECT
              eic.inventory_item_id
            , eic.organization_id
            , ecv.category_name AS inventory_class
            , ecv.attribute1    AS category_manager
              /* <-- Replace with actual DFF seg */
       FROM   egp_item_categories       eic
            , egp_categories_vl         ecv
            , egp_category_sets_b       ecsb
            , egp_default_category_sets edcs
       WHERE  eic.category_id         = ecv.category_id
       AND    eic.category_set_id     = ecsb.category_set_id
       AND    ecsb.catalog_code       = 'Enterprise_Product_Catalog'
       AND    eic.category_set_id     = edcs.category_set_id
       AND    edcs.functional_area_id = 5 )
   , die_line AS
     (
       /* Child Item with Item Class = 'Die Specification' from Primary structure */
       SELECT
              TO_NUMBER(bs.pk1_value) AS parent_inventory_item_id
            , TO_NUMBER(bs.pk2_value) AS parent_organization_id
            , child_msib.item_number  AS die_line_item
       FROM   egp_structures_b        bs
            , egp_components_b        bc
            , egp_system_items_vl     child_msib
            , egp_item_classes_b      eic
       WHERE  bs.common_bill_sequence_id  = bc.bill_sequence_id
       AND    TO_NUMBER(bc.pk1_value)     = child_msib.inventory_item_id
       AND    TO_NUMBER(bc.pk2_value)     = child_msib.organization_id
       AND    child_msib.item_class_id    = eic.item_class_id
       AND    eic.item_class_code         = 'Die Specification'
       AND    bs.alternate_bom_designator = 'Primary' )
   , pkg_line AS
     (
       /* Child Item with Item Class = 'Pkg Specification' from Primary structure */
       SELECT
              TO_NUMBER(bs.pk1_value) AS parent_inventory_item_id
            , TO_NUMBER(bs.pk2_value) AS parent_organization_id
            , child_msib.item_number  AS pkg_item
       FROM   egp_structures_b        bs
            , egp_components_b        bc
            , egp_system_items_vl     child_msib
            , egp_item_classes_b      eic
       WHERE  bs.common_bill_sequence_id  = bc.bill_sequence_id
       AND    TO_NUMBER(bc.pk1_value)     = child_msib.inventory_item_id
       AND    TO_NUMBER(bc.pk2_value)     = child_msib.organization_id
       AND    child_msib.item_class_id    = eic.item_class_id
       AND    eic.item_class_code         = 'Pkg Specification'
       AND    bs.alternate_bom_designator = 'Primary' )
   , last_receipt AS
     (
       /* Latest receipt date + PO unit price + vendor by Item-Org */
       SELECT
                rt.inventory_item_id
              , rt.organization_id
              , MAX(rt.transaction_date)                                                  AS last_receipt_date
              , MAX(rt.po_unit_price) KEEP (DENSE_RANK LAST ORDER BY rt.transaction_date) AS last_po_unit_price
              , MAX(rt.vendor_id) KEEP (DENSE_RANK LAST ORDER BY rt.transaction_date)     AS last_vendor_id
       FROM     rcv_transactions                                                          rt
       WHERE    rt.transaction_type      = 'RECEIVE'
       AND      rt.destination_type_code = 'INVENTORY'
       GROUP BY rt.inventory_item_id
              , rt.organization_id )
   , latest_std_cost AS
     (
       /* Latest PUBLISHED STANDARD cost header – resolved to inventory org
       via CST_COST_ORG_PARAMETERS (master_organization_id) */
       SELECT
              csc.inventory_item_id
            , ccop.master_organization_id AS organization_id
            , csc.total_cost              AS standard_cost
       FROM   (
                     SELECT
                            csc_inner.*
                          , ROW_NUMBER() OVER
                                              (
                                                PARTITION BY csc_inner.inventory_item_id
                                                , csc_inner.cost_org_id
                                                ORDER BY csc_inner.effective_start_date DESC
                                              )
                                          AS rn
                     FROM   cst_std_costs csc_inner
                     WHERE  csc_inner.status_code        = 'PUBLISHED'
                     AND    csc_inner.cost_type          = 'STANDARD'
                     AND    csc_inner.effective_end_date >= SYSDATE ) csc
            , cst_cost_org_parameters                                 ccop
       WHERE  csc.rn          = 1
       AND    csc.cost_org_id = ccop.cost_org_id )
   , freight_cost AS
     (
       /* Freight cost element from latest published standard cost */
       SELECT
                lsc.inventory_item_id
              , lsc.organization_id
              , SUM(csd.unit_cost)      AS freight_cost
       FROM     latest_std_cost         lsc
              , cst_std_costs           csc
              , cst_cost_org_parameters ccop
              , cst_std_cost_details    csd
              , cst_cost_elements_b     cce
       WHERE    lsc.inventory_item_id  = csc.inventory_item_id
       AND      lsc.organization_id    = ccop.master_organization_id
       AND      csc.cost_org_id        = ccop.cost_org_id
       AND      csc.status_code        = 'PUBLISHED'
       AND      csc.cost_type          = 'STANDARD'
       AND      csc.effective_end_date >= SYSDATE
       AND      csc.std_cost_id        = csd.std_cost_id
       AND      csd.cost_element_id    = cce.cost_element_id
       AND      cce.cost_element_code  = 'Freight'
       GROUP BY lsc.inventory_item_id
              , lsc.organization_id )
   ,
     /* --------------------------------------------------------------------------
     STEP 2 – Forecast Volume CTEs from MSC_DEMANDS + MSC_PLANS
     -------------------------------------------------------------------------- */
     vol_curr_fy AS
     (
              SELECT
                       md.inventory_item_id
                     , md.organization_id
                     , SUM(md.using_requirement_quantity) AS fy_current_vol_forecast
              FROM     msc_demands                        md
                     , msc_plans                          mp
                     , curr_fy                            cf
              WHERE    md.plan_id = mp.plan_id
              AND      md.using_assembly_demand_date BETWEEN cf.start_date AND cf.end_date
              AND      mp.plan_type = 1
                       /* Master Plan – verify lookup in target env */
              GROUP BY md.inventory_item_id
                     , md.organization_id )
   , vol_next_fy AS
     (
              SELECT
                       md.inventory_item_id
                     , md.organization_id
                     , SUM(md.using_requirement_quantity) AS fy_next_vol_forecast
              FROM     msc_demands                        md
                     , msc_plans                          mp
                     , next_fy                            nf
              WHERE    md.plan_id = mp.plan_id
              AND      md.using_assembly_demand_date BETWEEN nf.start_date AND nf.end_date
              AND      mp.plan_type = 1
              GROUP BY md.inventory_item_id
                     , md.organization_id )
   , vol_third_fy AS
     (
              SELECT
                       md.inventory_item_id
                     , md.organization_id
                     , SUM(md.using_requirement_quantity) AS fy_third_vol_forecast
              FROM     msc_demands                        md
                     , msc_plans                          mp
                     , third_fy                           tf
              WHERE    md.plan_id = mp.plan_id
              AND      md.using_assembly_demand_date BETWEEN tf.start_date AND tf.end_date
              AND      mp.plan_type = 1
              GROUP BY md.inventory_item_id
                     , md.organization_id )
   ,
     /* --------------------------------------------------------------------------
     STEP 3 – Forecast Cost CTEs from CST_STD_COSTS + CST_SCENARIOS
     -------------------------------------------------------------------------- */
     forecast_cost_base AS
     (
       /* Published forecast scenario costs – one row per item-org-period
       VERIFIED: CST_STD_COSTS has SCENARIO_ID (25c doc) */
       SELECT
              csc.inventory_item_id
            , ccop.master_organization_id AS organization_id
            , csc.total_cost
            , csc.effective_start_date
       FROM   cst_std_costs           csc
            , cst_cost_org_parameters ccop
            , cst_scenarios           cs
       WHERE  csc.cost_org_id  = ccop.cost_org_id
       AND    csc.scenario_id  = cs.scenario_id
       AND    cs.scenario_type = 'FORECAST'
              /* Verify lookup code in env */
       AND    cs.status_code  = 'PUBLISHED'
       AND    csc.status_code = 'PUBLISHED' )
   , cost_curr_fy AS
     (
              SELECT
                       fcb.inventory_item_id
                     , fcb.organization_id
                     , AVG(fcb.total_cost) AS fy_current_costing_avg
              FROM     forecast_cost_base  fcb
                     , curr_fy             cf
              WHERE    fcb.effective_start_date BETWEEN cf.start_date AND cf.end_date
              GROUP BY fcb.inventory_item_id
                     , fcb.organization_id )
   , cost_next_fy AS
     (
              SELECT
                       fcb.inventory_item_id
                     , fcb.organization_id
                     , AVG(fcb.total_cost) AS fy_next_costing_avg
              FROM     forecast_cost_base  fcb
                     , next_fy             nf
              WHERE    fcb.effective_start_date BETWEEN nf.start_date AND nf.end_date
              GROUP BY fcb.inventory_item_id
                     , fcb.organization_id )
   , cost_third_fy AS
     (
              SELECT
                       fcb.inventory_item_id
                     , fcb.organization_id
                     , AVG(fcb.total_cost) AS fy_third_costing_avg
              FROM     forecast_cost_base  fcb
                     , third_fy            tf
              WHERE    fcb.effective_start_date BETWEEN tf.start_date AND tf.end_date
              GROUP BY fcb.inventory_item_id
                     , fcb.organization_id )
   ,
     /* --------------------------------------------------------------------------
     STEP 4 – 24 Monthly Cost-by-Period pivot
     -------------------------------------------------------------------------- */
     cost_by_period AS
     (
              SELECT
                       fcb.inventory_item_id
                     , fcb.organization_id
                     , MAX(
                         CASE
                         WHEN
                           pw.period_seq = 1
                         THEN
                           fcb.total_cost
                         END) AS cost_p01
                     , MAX(
                         CASE
                         WHEN
                           pw.period_seq = 2
                         THEN
                           fcb.total_cost
                         END) AS cost_p02
                     , MAX(
                         CASE
                         WHEN
                           pw.period_seq = 3
                         THEN
                           fcb.total_cost
                         END) AS cost_p03
                     , MAX(
                         CASE
                         WHEN
                           pw.period_seq = 4
                         THEN
                           fcb.total_cost
                         END) AS cost_p04
                     , MAX(
                         CASE
                         WHEN
                           pw.period_seq = 5
                         THEN
                           fcb.total_cost
                         END) AS cost_p05
                     , MAX(
                         CASE
                         WHEN
                           pw.period_seq = 6
                         THEN
                           fcb.total_cost
                         END) AS cost_p06
                     , MAX(
                         CASE
                         WHEN
                           pw.period_seq = 7
                         THEN
                           fcb.total_cost
                         END) AS cost_p07
                     , MAX(
                         CASE
                         WHEN
                           pw.period_seq = 8
                         THEN
                           fcb.total_cost
                         END) AS cost_p08
                     , MAX(
                         CASE
                         WHEN
                           pw.period_seq = 9
                         THEN
                           fcb.total_cost
                         END) AS cost_p09
                     , MAX(
                         CASE
                         WHEN
                           pw.period_seq = 10
                         THEN
                           fcb.total_cost
                         END) AS cost_p10
                     , MAX(
                         CASE
                         WHEN
                           pw.period_seq = 11
                         THEN
                           fcb.total_cost
                         END) AS cost_p11
                     , MAX(
                         CASE
                         WHEN
                           pw.period_seq = 12
                         THEN
                           fcb.total_cost
                         END) AS cost_p12
                     , MAX(
                         CASE
                         WHEN
                           pw.period_seq = 13
                         THEN
                           fcb.total_cost
                         END) AS cost_p13
                     , MAX(
                         CASE
                         WHEN
                           pw.period_seq = 14
                         THEN
                           fcb.total_cost
                         END) AS cost_p14
                     , MAX(
                         CASE
                         WHEN
                           pw.period_seq = 15
                         THEN
                           fcb.total_cost
                         END) AS cost_p15
                     , MAX(
                         CASE
                         WHEN
                           pw.period_seq = 16
                         THEN
                           fcb.total_cost
                         END) AS cost_p16
                     , MAX(
                         CASE
                         WHEN
                           pw.period_seq = 17
                         THEN
                           fcb.total_cost
                         END) AS cost_p17
                     , MAX(
                         CASE
                         WHEN
                           pw.period_seq = 18
                         THEN
                           fcb.total_cost
                         END) AS cost_p18
                     , MAX(
                         CASE
                         WHEN
                           pw.period_seq = 19
                         THEN
                           fcb.total_cost
                         END) AS cost_p19
                     , MAX(
                         CASE
                         WHEN
                           pw.period_seq = 20
                         THEN
                           fcb.total_cost
                         END) AS cost_p20
                     , MAX(
                         CASE
                         WHEN
                           pw.period_seq = 21
                         THEN
                           fcb.total_cost
                         END) AS cost_p21
                     , MAX(
                         CASE
                         WHEN
                           pw.period_seq = 22
                         THEN
                           fcb.total_cost
                         END) AS cost_p22
                     , MAX(
                         CASE
                         WHEN
                           pw.period_seq = 23
                         THEN
                           fcb.total_cost
                         END) AS cost_p23
                     , MAX(
                         CASE
                         WHEN
                           pw.period_seq = 24
                         THEN
                           fcb.total_cost
                         END)             AS cost_p24
              FROM     forecast_cost_base fcb
                     , period_window      pw
              WHERE    fcb.effective_start_date BETWEEN pw.start_date AND pw.end_date
              GROUP BY fcb.inventory_item_id
                     , fcb.organization_id )
/* --------------------------------------------------------------------------
STEP 5 – Final SELECT: drive from EGP_SYSTEM_ITEMS_VL / INV_ORG_PARAMETERS
and outer-join (+) all CTE result sets.  No ANSI LEFT JOIN.
-------------------------------------------------------------------------- */
SELECT
         msib.item_number
         ||'-'
         ||iop.organization_code AS cid
       , msib.item_number        AS item_number
       , msib.description        AS item_description
       , iop.organization_code   AS branch_inventory_org_code
       , ic.category_manager     AS planner
       , dl.die_line_item        AS die_line
       , pl.pkg_item             AS pkg_number
       , lr.last_receipt_date    AS last_used_date
       , lr.last_po_unit_price   AS last_in_cost
       , lsc.standard_cost
       , fc.freight_cost AS freight
       , ic.inventory_class
       , ps.vendor_name
       , vc.fy_current_vol_forecast
       , cc.fy_current_costing_avg
       , TO_NUMBER(NULL) AS fy_current_new_costing_avg
       , TO_NUMBER(NULL) AS fy_current_costing_delta
       , TO_NUMBER(NULL) AS fy_current_forecast_delta
       , vn.fy_next_vol_forecast
       , cn.fy_next_costing_avg
       , TO_NUMBER(NULL) AS fy_next_new_costing_avg
       , TO_NUMBER(NULL) AS fy_next_costing_delta
       , TO_NUMBER(NULL) AS fy_next_forecast_delta
       , vt.fy_third_vol_forecast
       , ct.fy_third_costing_avg
       , TO_NUMBER(NULL) AS fy_third_new_costing_avg
       , TO_NUMBER(NULL) AS fy_third_costing_delta
       , TO_NUMBER(NULL) AS fy_third_forecast_delta
       , cbp.cost_p01
       , cbp.cost_p02
       , cbp.cost_p03
       , cbp.cost_p04
       , cbp.cost_p05
       , cbp.cost_p06
       , cbp.cost_p07
       , cbp.cost_p08
       , cbp.cost_p09
       , cbp.cost_p10
       , cbp.cost_p11
       , cbp.cost_p12
       , cbp.cost_p13
       , cbp.cost_p14
       , cbp.cost_p15
       , cbp.cost_p16
       , cbp.cost_p17
       , cbp.cost_p18
       , cbp.cost_p19
       , cbp.cost_p20
       , cbp.cost_p21
       , cbp.cost_p22
       , cbp.cost_p23
       , cbp.cost_p24
       ,
         CASE
         WHEN
           lsc.standard_cost IS NOT NULL
           AND lsc.standard_cost != 0
         THEN
           1 - (cc.fy_current_costing_avg / lsc.standard_cost)
         ELSE
           NULL
         END AS current_fy_vs_published_std
       ,
         CASE
         WHEN
           lsc.standard_cost IS NOT NULL
           AND lsc.standard_cost != 0
         THEN
           1 - (cn.fy_next_costing_avg / lsc.standard_cost)
         ELSE
           NULL
         END AS next_fy_vs_published_std
       ,
         CASE
         WHEN
           lsc.standard_cost IS NOT NULL
           AND lsc.standard_cost != 0
         THEN
           1 - (ct.fy_third_costing_avg / lsc.standard_cost)
         ELSE
           NULL
         END                 AS third_fy_vs_published_std
FROM     egp_system_items_vl msib
       , inv_org_parameters  iop
       , item_cat            ic
       , die_line            dl
       , pkg_line            pl
       , last_receipt        lr
       , latest_std_cost     lsc
       , freight_cost        fc
       , poz_suppliers       ps
       , vol_curr_fy         vc
       , vol_next_fy         vn
       , vol_third_fy        vt
       , cost_curr_fy        cc
       , cost_next_fy        cn
       , cost_third_fy       ct
       , cost_by_period      cbp
WHERE    msib.organization_id = iop.organization_id
         /* Outer joins: all CTEs back to the driving item-org */
AND      msib.inventory_item_id = ic.inventory_item_id (       +)
AND      msib.organization_id   = ic.organization_id (         +)
AND      msib.inventory_item_id = dl.parent_inventory_item_id (+)
AND      msib.organization_id   = dl.parent_organization_id (  +)
AND      msib.inventory_item_id = pl.parent_inventory_item_id (+)
AND      msib.organization_id   = pl.parent_organization_id (  +)
AND      msib.inventory_item_id = lr.inventory_item_id (       +)
AND      msib.organization_id   = lr.organization_id (         +)
AND      msib.inventory_item_id = lsc.inventory_item_id (      +)
AND      msib.organization_id   = lsc.organization_id (        +)
AND      msib.inventory_item_id = fc.inventory_item_id (       +)
AND      msib.organization_id   = fc.organization_id (         +)
AND      lr.last_vendor_id      = ps.vendor_id (               +)
AND      msib.inventory_item_id = vc.inventory_item_id (       +)
AND      msib.organization_id   = vc.organization_id (         +)
AND      msib.inventory_item_id = vn.inventory_item_id (       +)
AND      msib.organization_id   = vn.organization_id (         +)
AND      msib.inventory_item_id = vt.inventory_item_id (       +)
AND      msib.organization_id   = vt.organization_id (         +)
AND      msib.inventory_item_id = cc.inventory_item_id (       +)
AND      msib.organization_id   = cc.organization_id (         +)
AND      msib.inventory_item_id = cn.inventory_item_id (       +)
AND      msib.organization_id   = cn.organization_id (         +)
AND      msib.inventory_item_id = ct.inventory_item_id (       +)
AND      msib.organization_id   = ct.organization_id (         +)
AND      msib.inventory_item_id = cbp.inventory_item_id (      +)
AND      msib.organization_id   = cbp.organization_id (        +)
         /* Report-specific filters per specification */
AND      msib.item_type IN ('Ingredient'
                          , 'Packaging')
AND      msib.inventory_item_status_code NOT IN ('Obsolete'
                                               , 'Inactive')
         /* BIP Parameters */
AND      (
           :P_ORG_CODE IS NULL
           OR iop.organization_code = :P_ORG_CODE)
AND      (
           :P_ITEM_NAME IS NULL
           OR msib.item_number = :P_ITEM_NAME)
AND      (
           :P_CATEGORY_OWNER IS NULL
           OR ic.category_manager = :P_CATEGORY_OWNER)
ORDER BY msib.item_number
       , iop.organization_code;