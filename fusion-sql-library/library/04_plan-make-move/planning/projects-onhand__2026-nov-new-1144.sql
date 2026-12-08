-- ============================================================
-- REPORT  : Projects Onhand (planning)
-- MODULE  : 04_plan-make-move / planning
-- TABLES  : EGP_CATEGORIES_VL, EGP_ITEM_CAT_ASSIGNMENTS, EGP_MSC, EGP_SYSTEM_ITEMS_VL, FND_LOOKUPS, MSC_AP_ORGANIZATIONS_V, MSC_DATA_64012_DYD, MSC_DIMENSION_TIM_DYD, MSC_GLOBAL_TRADING_PARTNERS, MSC_ITEM_SOURCING, MSC_PLAN_DEFINITIONS, MSC_SR_RECEIPT_ORG, MSC_SR_SOURCE_ORG, MSC_SUPPLIES, MSC_SYSTEM_ITEMS
-- PARAMS  : :P_CATEGORY, :P_COMPILE_DESIGNATOR, :P_DATE_FROM, :P_DATE_TO, :P_FISCAL_PERIOD, :P_FISCAL_YEAR, :P_INVENTORY_CLASS, :P_ITEM_NAME, :P_SUPPLIER_OR_ORGANIZATION, :P_TRANSACTIONCATEGORY
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 1144.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : projects, onhand
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
WITH egp_msc AS
     (
              SELECT
                       item_number
                     , item_class_code
                     , Min(inventory_item_id) inventory_item_id
              FROM     egp_system_items_vl
                       -- WHERE  item_number = '303-1025'
              GROUP BY item_number
                     , item_class_code)
   , item_base AS
     (
            SELECT
                   msi.plan_id
                 , msi.inventory_item_id
                 , msi.organization_id
                 , msi.item_name
                 , msi.full_lead_time
                 , msi.organization_code
                 , msi.planner_code
                 , msi.description
                 , mp.compile_designator
            FROM   msc_system_items     msi
                 , msc_plan_definitions mp
            WHERE  msi.plan_id = mp.plan_id
                   -- AND mp.compile_designator = 'MRP Supply Plan Daily'
                   -- AND msi.organization_code = 'WA605'
            AND    (
                     :p_compile_designator IS NULL
                     OR mp.compile_designator = :p_compile_designator ) )
   , category_data AS
     (
            SELECT
                   ica.inventory_item_id
                 , ecv.category_name
            FROM   egp_item_cat_assignments ica
                 , egp_categories_vl        ecv
            WHERE  ica.category_id     = ecv.category_id
            and    ecv.category_name   like 'Raw Material%'
            AND    ica.category_set_id = 300000011743334)
   , item_sourcing_dedup AS
     (
              SELECT
                       plan_id
                     , inventory_item_id
                     , organization_id
                     , Min(sourcing_rule_id) AS sourcing_rule_id
              FROM     msc_item_sourcing
              GROUP BY plan_id
                     , inventory_item_id
                     , organization_id)
   , sourcing AS
     (
            SELECT
                   /*+ MATERIALIZE */
                   srh.sourcing_rule_id
                 ,
                   CASE
                     src.source_type
                   WHEN
                     3
                   THEN
                     gtp.partner_name
                   ELSE
                     org.organization_name
                   END                         AS SUPPLIER_OR_ORGANIZATION
            FROM   msc_sr_receipt_org          srh
                 , msc_sr_source_org           src
                 , msc_global_trading_partners gtp
                 , msc_ap_organizations_v      org
            WHERE  src.sr_receipt_id      = srh.sr_receipt_id
            AND    gtp.tp_id(          +) = src.source_partner_id
            AND    org.organization_id(+) = src.source_organization_id)
   , plan_id_filter AS
     (
            SELECT
                   /*+ MATERIALIZE */
                   plan_id
            FROM   msc_plan_definitions
            --WHERE  compile_designator = 'MRP Plan'
     )
   ,
     -- FIX 1: Sunday-based week bucketing to match Oracle's planning calendar
     -- (previously used TRUNC(t.from_date,'IW') which always truncates to Monday,
     --  causing every week label to be off by 1 day vs. the UI, e.g. 7/20 instead of 7/19)
     projected_onhand_weekly AS
     (
              SELECT
                       /*+ MATERIALIZE */
                       msi2.plan_id
                     , msi2.inventory_item_id
                     , msi2.organization_id
                     , (t.from_date - (TO_CHAR(t.from_date, 'D') - 1))                            AS period_week
                     , MAX(NVL(d.projected_onhand,0)) KEEP (DENSE_RANK LAST ORDER BY t.from_date) projected_on_hand
              FROM -- msc_data_1012_dyd      d,
                       MSC_DATA_64012_DYD    d
                     , msc_dimension_tim_dyd t
                     , msc_system_items      msi2
                     , plan_id_filter        pf
              WHERE    d.tim_lvl_member_id = t.tim_lvl_member_id
              AND      d.prd_lvl_member_id = msi2.inventory_item_id
              AND      d.org_lvl_member_id = msi2.organization_id
              AND      msi2.plan_id        = pf.plan_id
              GROUP BY msi2.plan_id
                     , msi2.inventory_item_id
                     , msi2.organization_id
                     , (t.from_date - (TO_CHAR(t.from_date, 'D') - 1)) )
   ,
     -- FIX 2: Anchor "week 24" to an actual calendar date (current week start + 23 weeks)
     -- instead of ROW_NUMBER() position, which drifted between runs whenever the
     -- underlying weekly snapshot had gaps or extra/missing rows.
     week_24_pob AS
     (
            SELECT
                   /*+ MATERIALIZE */
                   plan_id
                 , inventory_item_id
                 , organization_id
                 , period_week       AS week_24_date
                 , projected_on_hand AS projected_on_hand_week_24
            FROM   projected_onhand_weekly
            WHERE  period_week = (TRUNC(SYSDATE) - (TO_CHAR(TRUNC(SYSDATE), 'D') - 1)) + 23*7)
   , first_negative_pob AS
     (
            SELECT
                   /*+ MATERIALIZE */
                   plan_id
                 , inventory_item_id
                 , organization_id
                 , period_week       AS first_negative_week
                 , projected_on_hand AS projected_on_hand_at_shortage
            FROM   (
                          SELECT
                                 plan_id
                               , inventory_item_id
                               , organization_id
                               , period_week
                               , projected_on_hand
                               , ROW_NUMBER() OVER
                                                   (
                                                     PARTITION BY plan_id
                                                     , inventory_item_id
                                                     , organization_id
                                                     ORDER BY period_week
                                                   )
                                 AS rn
                          FROM   projected_onhand_weekly
                          WHERE  projected_on_hand < 0 )
            WHERE  rn = 1 )
   ,
     -- FIX 3: Deduplicated supply_summary - previously grouped by order_type too,
     -- which produced one row per order_type (On Hand, Planned Order, etc.) per item/org.
     -- Now returns a single earliest-scheduled row per plan/item/org.
     supply_summary AS
     (
            SELECT
                   plan_id
                 , inventory_item_id
                 , organization_id
                 , order_type
                 , new_schedule_date
            FROM   (
                          SELECT
                                 plan_id
                               , inventory_item_id
                               , organization_id
                               , order_type
                               , new_schedule_date
                               , ROW_NUMBER() OVER
                                                   (
                                                     PARTITION BY plan_id
                                                     , inventory_item_id
                                                     , organization_id
                                                     ORDER BY new_schedule_date
                                                   )
                                 AS rn
                          FROM   msc_supplies )
            WHERE  rn = 1 )
SELECT
         ib.item_name                                 AS item
       , ib.full_lead_time                            AS lead_time_days
       , ib.organization_code                         AS consolidated_plant
       , ib.planner_code                              AS planner
       , ib.description                               AS item_description
       , cat_d.category_name                          AS category
       , egp_msc.item_class_code                      AS inventory_class
       , ib.compile_designator                        AS plan_name
       , ROUND(ib.full_lead_time / 7, 2)              AS "Lead Time Weeks"
       , TO_CHAR(TRUNC(ms.new_schedule_date), 'MM')   AS fiscal_period
       , TO_CHAR(TRUNC(ms.new_schedule_date), 'YYYY') AS fiscal_year
       , fnd.meaning                                  AS transaction_category
       , src_data.SUPPLIER_OR_ORGANIZATION
       , fnp.first_negative_week
       , fnp.projected_on_hand_at_shortage                                                          AS "Short_Quantity"
       , ROUND((fnp.first_negative_week - TRUNC(SYSDATE)) / 7, 2)                                   AS "Weeks Until Short"
       , ROUND((fnp.first_negative_week - TRUNC(SYSDATE)) / 7, 2) - ROUND(ib.full_lead_time / 7, 2) AS "Weeks to Order"
       , w24.week_24_date
       , w24.projected_on_hand_week_24
FROM     egp_msc
       , item_base           ib
       , supply_summary      ms
       , fnd_lookups         fnd
       , category_data       cat_d
       , item_sourcing_dedup isd
       , sourcing            src_data
       , week_24_pob         w24
       , first_negative_pob  fnp
WHERE    egp_msc.item_number          = ib.item_name
AND      ms.plan_id                   = ib.plan_id
AND      ms.inventory_item_id         = ib.inventory_item_id
AND      ms.organization_id           = ib.organization_id
AND      fnd.lookup_code(+)           = ms.order_type
AND      fnd.lookup_type(+)           = 'MSC_ORDER_TYPE'
AND      cat_d.inventory_item_id      = egp_msc.inventory_item_id
AND      isd.plan_id(              +) = ib.plan_id
AND      isd.inventory_item_id(    +) = ib.inventory_item_id
AND      isd.organization_id(      +) = ib.organization_id
AND      src_data.sourcing_rule_id(+) = isd.sourcing_rule_id
AND      w24.plan_id(              +) = ib.plan_id
AND      w24.inventory_item_id(    +) = ib.inventory_item_id
AND      w24.organization_id(      +) = ib.organization_id
AND      fnp.plan_id(              +) = ib.plan_id
AND      fnp.inventory_item_id(    +) = ib.inventory_item_id
AND      fnp.organization_id(      +) = ib.organization_id
AND      (
           :p_date_from IS NULL
           OR TRUNC(ms.new_schedule_date) >= TO_DATE(SUBSTR(:p_date_from,1,10),'YYYY-MM-DD') )
AND      (
           :p_date_to IS NULL
           OR TRUNC(ms.new_schedule_date) < TO_DATE(SUBSTR(:p_date_to,1,10),'YYYY-MM-DD') + 1 )
AND      (
           :p_category IS NULL
           OR cat_d.category_name = :p_category )
AND      (
           :p_TransactionCategory IS NULL
           OR fnd.meaning = :p_TransactionCategory )
AND      (
           :p_Inventory_Class IS NULL
           OR egp_msc.item_class_code = :p_Inventory_Class )
AND      (
           :p_item_name IS NULL
           OR ib.item_name = :p_item_name )
AND      (
           :p_Supplier_Or_Organization IS NULL
           OR src_data.SUPPLIER_OR_ORGANIZATION = :p_Supplier_Or_Organization )
AND      (
           :p_fiscal_period IS NULL
           OR TO_CHAR(TRUNC(ms.new_schedule_date), 'MM') = :p_fiscal_period ) -- ADDED
AND      (
           :p_fiscal_year IS NULL
           OR TO_CHAR(TRUNC(ms.new_schedule_date), 'YYYY') = :p_fiscal_year )
ORDER BY ib.organization_code
       , ib.item_name
       , TRUNC(ms.new_schedule_date)