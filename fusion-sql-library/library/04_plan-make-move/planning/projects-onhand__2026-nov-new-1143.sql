-- ============================================================
-- REPORT  : Projects Onhand (planning)
-- MODULE  : 04_plan-make-move / planning
-- TABLES  : EGP_CATEGORIES_VL, EGP_ITEM_CAT_ASSIGNMENTS, EGP_MSC, EGP_SYSTEM_ITEMS_VL, FND_LOOKUPS, MSC_AP_ORGANIZATIONS_V, MSC_DATA_33013_DYD, MSC_DIMENSION_TIM_DYD, MSC_GLOBAL_TRADING_PARTNERS, MSC_ITEM_SOURCING, MSC_PLAN_DEFINITIONS, MSC_SR_RECEIPT_ORG, MSC_SR_SOURCE_ORG, MSC_SUPPLIES, MSC_SYSTEM_ITEMS
-- PARAMS  : :P_CATEGORY, :P_COMPILE_DESIGNATOR, :P_DATE_FROM, :P_DATE_TO, :P_FISCAL_PERIOD, :P_FISCAL_YEAR, :P_INVENTORY_CLASS, :P_ITEM_NAME, :P_ORGANIZATION_CODE, :P_PLANNER_CODE, :P_SUPPLIER_OR_ORGANIZATION, :P_TRANSACTIONCATEGORY
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 1143.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : projects, onhand
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
WITH egp_msc AS
     (
              SELECT
                       /*+ MATERIALIZE */
                       item_number
                     , item_class_code
                     , MIN(inventory_item_id) AS inventory_item_id
              FROM     egp_system_items_vl
              GROUP BY item_number
                     , item_class_code
              -- NOTE: returns 1 row per (item_number, item_class_code).
              -- Items with multiple classes (e.g. Formula + Generic_Formula)
              -- will still produce multiple output rows downstream.
              -- To collapse to one row per item, replace with:
              --
              -- egp_msc AS (
              --     SELECT item_number, item_class_code, inventory_item_id
              --     FROM (
              --         SELECT
              --             item_number, item_class_code, inventory_item_id,
              --             ROW_NUMBER() OVER (
              --                 PARTITION BY item_number
              --                 ORDER BY CASE item_class_code WHEN 'Formula' THEN 1 ELSE 2 END
              --             ) AS rn
              --         FROM egp_system_items_vl
              --     )
              --     WHERE rn = 1
              -- )
     )
   , sourcing AS
     (
            SELECT
                   /*+ MATERIALIZE */
                   sourcing_rule_id
                 , SUPPLIER_OR_ORGANIZATION
            FROM   (
                          SELECT
                                 srh.sourcing_rule_id
                               ,
                                 CASE
                                   src.SOURCE_TYPE
                                 WHEN
                                   3
                                 THEN
                                   gtp.PARTNER_NAME
                                 ELSE
                                   org.ORGANIZATION_NAME
                                 END AS SUPPLIER_OR_ORGANIZATION
                               , ROW_NUMBER() OVER
                                                   (
                                                     PARTITION BY srh.sourcing_rule_id
                                                     ORDER BY src.rank ASC NULLS LAST
                                                   )
                                                             AS rn
                          FROM   msc_sr_receipt_org          srh
                               , msc_sr_source_org           src
                               , msc_global_trading_partners gtp
                               , msc_ap_organizations_v      org
                          WHERE  src.sr_receipt_id      = srh.sr_receipt_id
                          AND    gtp.tp_id(          +) = src.source_partner_id
                          AND    org.organization_id(+) = src.source_organization_id )
            WHERE  rn = 1
            -- FIX: dedups multi-source sourcing rules by picking the primary
            -- (lowest RANK) source, eliminating the fan-out that was
            -- doubling/quadrupling downstream rows.
     )
   , plan_id_filter AS
     (
            SELECT
                   /*+ MATERIALIZE */
                   plan_id
                 , compile_designator
            FROM   msc_plan_definitions
            WHERE  (
                     :p_compile_designator IS NULL
                     OR compile_designator = :p_compile_designator) )
   , item_base AS
     (
            SELECT
                   /*+ MATERIALIZE */
                   msi.plan_id
                 , msi.inventory_item_id
                 , msi.organization_id
                 , msi.item_name
                 , msi.full_lead_time
                 , msi.organization_code
                 , msi.planner_code
                 , msi.description
                 , pf.compile_designator
            FROM   msc_system_items msi
                 , plan_id_filter   pf
            WHERE  msi.plan_id = pf.plan_id
            AND    (
                     :p_organization_code IS NULL
                     OR msi.organization_code IN (:p_organization_code) )
            AND    (
                     :p_planner_code IS NULL
                     OR msi.planner_code = :p_planner_code ) )
   , category_data AS
     (
            SELECT
                   /*+ MATERIALIZE */
                   ica.inventory_item_id
                 , ecv.category_name
            FROM   egp_item_cat_assignments ica
                 , egp_categories_vl        ecv
            WHERE  ica.category_id     = ecv.category_id
            AND    ica.category_set_id = 300000011743334 )
   , item_sourcing_dedup AS
     (
              SELECT
                       /*+ MATERIALIZE */
                       plan_id
                     , inventory_item_id
                     , organization_id
                     , MIN(sourcing_rule_id) AS sourcing_rule_id
              FROM     msc_item_sourcing
              GROUP BY plan_id
                     , inventory_item_id
                     , organization_id )
   , supplies_scoped AS
     (
       -- FIX: msc_supplies can legitimately contain multiple rows per
       -- (plan_id, item, org, order_type, schedule_date) -- e.g. multiple
       -- on-hand lots/dispositions landing the same day. Since no quantity
       -- or lot-distinguishing column is being surfaced in the final report,
       -- these rows appear as exact duplicates downstream. This CTE now
       -- dedupes to one representative row per
       -- (plan_id, item, org, order_type, TRUNC(schedule_date)),
       -- picking the lowest transaction_id as a stable, deterministic tiebreaker.
       SELECT
              /*+ MATERIALIZE */
              inventory_item_id
            , organization_id
            , plan_id
            , order_type
            , new_schedule_date
       FROM   (
                     SELECT
                            ms.inventory_item_id
                          , ms.organization_id
                          , ms.plan_id
                          , ms.order_type
                          , ms.new_schedule_date
                          , ROW_NUMBER() OVER
                                              (
                                                PARTITION BY ms.plan_id
                                                , ms.inventory_item_id
                                                , ms.organization_id
                                                , ms.order_type
                                                , TO_CHAR(TRUNC(ms.new_schedule_date), 'MM')
                                                , TO_CHAR(TRUNC(ms.new_schedule_date), 'YYYY')
                                                ORDER BY ms.transaction_id
                                              )
                                             AS rn
                     FROM   msc_supplies     ms
                          , plan_id_filter   pf
                          , msc_system_items msi3
                     WHERE  ms.plan_id           = pf.plan_id
                     AND    ms.inventory_item_id = msi3.inventory_item_id
                     AND    ms.organization_id   = msi3.organization_id
                     AND    msi3.plan_id         = pf.plan_id
                     AND    (
                              :p_item_name IS NULL
                              OR msi3.item_name = :p_item_name )
                     AND    (
                              :p_organization_code IS NULL
                              OR msi3.organization_code IN (:p_organization_code) ) )
       WHERE  rn = 1 )
   , projected_onhand_weekly AS
     (
              SELECT
                       /*+ MATERIALIZE */
                       msi2.plan_id
                     , msi2.inventory_item_id
                     , msi2.organization_id
                     , TRUNC(t.from_date, 'IW')                                                    AS period_week
                     , MAX(NVL(d.projected_onhand, 0)) KEEP (DENSE_RANK LAST ORDER BY t.from_date) AS projected_on_hand
              FROM     MSC_DATA_33013_DYD                                                          d
                     , MSC_DIMENSION_TIM_DYD                                                       t
                     , msc_system_items                                                            msi2
                     , plan_id_filter                                                              pf
              WHERE    d.tim_lvl_member_id = t.tim_lvl_member_id
              AND      d.org_lvl_member_id = msi2.organization_id
              AND      d.prd_lvl_member_id = msi2.inventory_item_id
              AND      msi2.plan_id        = pf.plan_id
              AND      (
                         :p_item_name IS NULL
                         OR msi2.item_name = :p_item_name )
              AND      (
                         :p_organization_code IS NULL
                         OR msi2.organization_code IN (:p_organization_code) )
              GROUP BY msi2.plan_id
                     , msi2.inventory_item_id
                     , msi2.organization_id
                     , TRUNC(t.from_date, 'IW') )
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
   , week_24_pob AS
     (
            SELECT
                   /*+ MATERIALIZE */
                   plan_id
                 , inventory_item_id
                 , organization_id
                 , period_week       AS week_24_date
                 , projected_on_hand AS projected_on_hand_week_24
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
                          FROM   projected_onhand_weekly )
            WHERE  rn = 24 )
SELECT
         /*+ LEADING(ib) USE_NL(ms fnd cat_d isd src_data fnp w24) */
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
FROM     item_base ib
       , egp_msc
       , supplies_scoped     ms
       , fnd_lookups         fnd
       , category_data       cat_d
       , item_sourcing_dedup isd
       , sourcing            src_data
       , first_negative_pob  fnp
       , week_24_pob         w24
WHERE    egp_msc.item_number          = ib.item_name
AND      ms.plan_id                   = ib.plan_id
AND      ms.inventory_item_id         = ib.inventory_item_id
AND      ms.organization_id           = ib.organization_id
AND      fnd.lookup_code(          +) = ms.order_type
AND      fnd.lookup_type(          +) = 'MSC_ORDER_TYPE'
AND      cat_d.inventory_item_id(  +) = egp_msc.inventory_item_id
AND      isd.plan_id(              +) = ib.plan_id
AND      isd.inventory_item_id(    +) = ib.inventory_item_id
AND      isd.organization_id(      +) = ib.organization_id
AND      src_data.sourcing_rule_id(+) = isd.sourcing_rule_id
AND      fnp.plan_id(              +) = ib.plan_id
AND      fnp.inventory_item_id(    +) = ib.inventory_item_id
AND      fnp.organization_id(      +) = ib.organization_id
AND      w24.plan_id(              +) = ib.plan_id
AND      w24.inventory_item_id(    +) = ib.inventory_item_id
AND      w24.organization_id(      +) = ib.organization_id
and      egp_msc.item_class_code not in 'Finished_Good'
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
           OR TO_CHAR(TRUNC(ms.new_schedule_date), 'MM') = :p_fiscal_period )
AND      (
           :p_fiscal_year IS NULL
           OR TO_CHAR(TRUNC(ms.new_schedule_date), 'YYYY') = :p_fiscal_year )
         -- FIX: Short_Quantity < 0 filter -- since fnp is LEFT-JOINed (fnp.inventory_item_id(+)),
         -- items with no projected shortage currently surface with a NULL Short_Quantity.
         -- This filter drops those NULL rows so only items with a genuine projected
         -- shortage (Short_Quantity < 0) remain.
AND      fnp.projected_on_hand_at_shortage < 0
ORDER BY ib.organization_code
       , ib.item_name
       , TRUNC(ms.new_schedule_date)