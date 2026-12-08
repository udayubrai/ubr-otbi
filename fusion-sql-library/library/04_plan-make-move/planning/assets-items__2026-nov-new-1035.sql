-- ============================================================
-- REPORT  : Assets Items (planning)
-- MODULE  : 04_plan-make-move / planning
-- TABLES  : EGO_ITEM_EFF_B, EGP_SYSTEM_ITEMS_VL, FND_FLEX_VALUE_SETS, FND_FLEX_VALUES, FND_FLEX_VALUES_TL, FND_LOOKUPS, MSC_DEMANDS, MSC_PLAN_DEFINITIONS, MSC_SAFETY_STOCKS, MSC_SUPPLIES, MSC_SYSTEM_ITEMS
-- PARAMS  : :P_COMPILE_DESIGNATOR, :P_DATE_FROM, :P_DATE_TO, :P_ORGANIZATION_CODE
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 1035.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : assets, items
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
--Location Query --110626 (FIXED: removed duplicate rows caused by tie_high in outer GROUP BY)
WITH t AS
     (
       -- ================= SUPPLY =================
       SELECT
              msi.item_name
            , msi.organization_code
            , msi.inventory_item_id
            , mpd.compile_designator
            , ms.new_schedule_date AS txn_date
            , msi.DESCRIPTION AS item_DESCRIPTION
            , ms.order_type
            , NULL AS origination_type
            ,
              CASE
              WHEN
                ms.order_type IN (18
                                , 7)
              THEN
                NVL(ms.firm_quantity, ms.new_order_quantity)
              ELSE
                NVL(ms.new_order_quantity, ms.firm_quantity)
              END AS qty
            , 'SUPPLY' AS src
            , NULL AS qty_in_lb
       FROM   msc_system_items msi
            , msc_plan_definitions mpd
            , msc_supplies ms
       WHERE  msi.plan_id = mpd.plan_id
       AND    msi.plan_id = ms.plan_id
       AND    msi.organization_id = ms.organization_id
       AND    msi.inventory_item_id = ms.inventory_item_id
       AND    mpd.compile_designator = :p_compile_designator
       AND    (
                :p_date_from IS NULL
                OR ms.new_schedule_date >= TO_DATE(SUBSTR(:p_date_from, 1, 10), 'YYYY-MM-DD') )
       AND    (
                :p_date_to IS NULL
                OR ms.new_schedule_date <= TO_DATE(SUBSTR(:p_date_to, 1, 10), 'YYYY-MM-DD') )
       AND    (
                COALESCE(NULL, :p_organization_code) IS NULL
                OR msi.organization_code IN (:p_organization_code) )
       
       UNION ALL
       -- ================= DEMAND =================
       SELECT
              msi.item_name
            , msi.organization_code
            , msi.inventory_item_id
            , mpd.compile_designator
            , md.using_assembly_demand_date AS txn_date
            , msi.DESCRIPTION AS item_DESCRIPTION
            , NULL AS order_type
            , md.origination_type
            , md.using_requirement_quantity AS qty
            , 'DEMAND' AS src
            , NULL AS qty_in_lb
       FROM   msc_system_items msi
            , msc_plan_definitions mpd
            , msc_demands md
       WHERE  msi.plan_id = mpd.plan_id
       AND    msi.plan_id = md.plan_id
       AND    msi.organization_id = md.organization_id
       AND    msi.inventory_item_id = md.inventory_item_id
       AND    mpd.compile_designator = :p_compile_designator
       AND    (
                :p_date_from IS NULL
                OR md.using_assembly_demand_date >= TO_DATE(SUBSTR(:p_date_from, 1, 10), 'YYYY-MM-DD') )
       AND    (
                :p_date_to IS NULL
                OR md.using_assembly_demand_date <= TO_DATE(SUBSTR(:p_date_to, 1, 10), 'YYYY-MM-DD') )
       AND    (
                COALESCE(NULL, :p_organization_code) IS NULL
                OR msi.organization_code IN (:p_organization_code) )
       
       UNION ALL
       -- ================= SAFETY STOCK =================
       SELECT
              msi.item_name
            , msi.organization_code
            , msi.inventory_item_id
            , mpd.compile_designator
            , mss.period_start_date AS txn_date
            , msi.DESCRIPTION AS item_DESCRIPTION
            , NULL AS order_type
            , NULL AS origination_type
            , NVL(mss.safety_stock_quantity, 0) AS qty
            , 'SAFETY' AS src
            , NULL AS qty_in_lb
       FROM   msc_system_items msi
            , msc_plan_definitions mpd
            , msc_safety_stocks mss
       WHERE  msi.plan_id = mpd.plan_id
       AND    mss.plan_id = msi.plan_id
       AND    mss.organization_id = msi.organization_id
       AND    mss.inventory_item_id = msi.inventory_item_id
       AND    mpd.compile_designator = :p_compile_designator
       AND    (
                :p_date_from IS NULL
                OR mss.period_start_date >= TO_DATE(SUBSTR(:p_date_from, 1, 10), 'YYYY-MM-DD') )
       AND    (
                :p_date_to IS NULL
                OR mss.period_start_date <= TO_DATE(SUBSTR(:p_date_to, 1, 10), 'YYYY-MM-DD') )
       AND    (
                COALESCE(NULL, :p_organization_code) IS NULL
                OR msi.organization_code IN (:p_organization_code) ) )
   ,
     -- ================= ATTR =================
     attr AS
     (
            SELECT
                   inventory_item_id
                 , organization_code
                 , asset_group
                 , dpg_code_desc
                 , tie_high
                 , net_weight
                 , DESCRIPTION
                 , item_number
            FROM   (
                          SELECT
                                 egp_msc.item_number
                               , egp_msc.inventory_item_id
                               , egp_msc.organization_code
                               , TotalPalletCapacity.DESCRIPTION
                               , effb1.attribute_char1 AS asset_group
                               , dpg.description AS dpg_code_desc
                               , (
                                        SELECT
                                               MIN(eie2.attribute_number1 * eie2.attribute_number2)
                                        FROM   ego_item_eff_b eie2
                                        WHERE  eie2.inventory_item_id = egp_ego.inventory_item_id
                                        AND    eie2.context_code = 'PalletConfiguration' ) AS tie_high
                               , (
                                        SELECT
                                               MIN(eie2.ATTRIBUTE_NUMBER1)
                                        FROM   ego_item_eff_b eie2
                                        WHERE  eie2.inventory_item_id = egp_ego.inventory_item_id
                                        AND    eie2.context_code = 'NetWeightDetails' ) AS net_weight
                               , ROW_NUMBER() OVER
                                                   (
                                                     PARTITION BY egp_msc.inventory_item_id
                                                     , egp_msc.organization_code
                                                     ORDER BY egp_msc.organization_id
                                                   )
                                 AS rn
                          FROM   egp_system_items_vl egp_msc
                               , (
                                        SELECT
                                               inventory_item_id
                                             , organization_id
                                             , item_number
                                        FROM   egp_system_items_vl ) egp_ego
                               , (
                                        SELECT
                                               inventory_item_id
                                             , organization_id
                                             , attribute_char1
                                             , ROW_NUMBER() OVER
                                                                 (
                                                                   PARTITION BY inventory_item_id
                                                                   , organization_id
                                                                   ORDER BY last_update_date DESC
                                                                 )
                                               rn
                                        FROM   ego_item_eff_b
                                        WHERE  context_code = 'Planning Attributes' ) effb1
                               , (
                                        SELECT
                                               inventory_item_id
                                             , organization_id
                                             , attribute_char1
                                             , ROW_NUMBER() OVER
                                                                 (
                                                                   PARTITION BY inventory_item_id
                                                                   , organization_id
                                                                   ORDER BY last_update_date DESC
                                                                 )
                                               rn
                                        FROM   ego_item_eff_b
                                        WHERE  context_code = 'Sales Attributes' ) effb
                               , (
                                        SELECT
                                               ffv.flex_value
                                             , ffvt.description
                                        FROM   fnd_flex_value_sets ffvs
                                             , fnd_flex_values ffv
                                             , fnd_flex_values_tl ffvt
                                        WHERE  ffv.flex_value_id = ffvt.flex_value_id
                                        AND    ffv.flex_value_set_id = ffvs.flex_value_set_id
                                        AND    ffvt.language = 'US'
                                        AND    ffvs.flex_value_set_name = 'KCO DPG'
                                        AND    ffv.enabled_flag = 'Y' ) dpg
                               , (
                                                 SELECT DISTINCT
                                                                 TO_NUMBER(DESCRIPTION) AS DESCRIPTION
                                                               , lookup_code
                                                 FROM            fnd_lookups
                                                 WHERE           lookup_type = 'CUST_WAREHOUSE_CAPACITY' ) TotalPalletCapacity
                          WHERE  egp_msc.item_number = egp_ego.item_number
                          AND    egp_ego.inventory_item_id = effb1.inventory_item_id(+)
                          AND    egp_ego.organization_id = effb1.organization_id(+)
                          AND    effb1.rn(+) = 1
                          AND    egp_ego.inventory_item_id = effb.inventory_item_id(+)
                          AND    egp_ego.organization_id = effb.organization_id(+)
                          AND    effb.rn(+) = 1
                          AND    effb.attribute_char1 = dpg.flex_value(+)
                          AND    TotalPalletCapacity.lookup_code = egp_msc.organization_code
                          AND    egp_msc.item_class_code = 'Finished_Good' )
            WHERE  rn = 1 )
   ,
     -- ================= JOINED (item + tie_high grain, item-level filters applied here) =================
     joined AS
     (
            SELECT
                   t.organization_code
                 , attr.dpg_code_desc
                 , attr.asset_group
                 , attr.DESCRIPTION AS pallet_capacity_desc
                 , t.inventory_item_id
                 , attr.tie_high
                 , attr.net_weight
                 , t.qty
                 , t.src
                 , t.order_type
                 , t.txn_date
            FROM   t
                 , attr
            WHERE  t.item_name = attr.item_number
            AND    t.organization_code = attr.organization_code
            AND    (
                     :p_date_from IS NULL
                     OR t.txn_date >= TO_DATE(SUBSTR(:p_date_from, 1, 10), 'YYYY-MM-DD') )
            AND    (
                     :p_date_to IS NULL
                     OR t.txn_date <= TO_DATE(SUBSTR(:p_date_to, 1, 10), 'YYYY-MM-DD') )
            AND    (
                     COALESCE(NULL, :p_organization_code) IS NULL
                     OR t.organization_code IN (:p_organization_code) ) )
   ,
     -- ================= ITEM LEVEL (tie_high absorbed here, not at final grain) =================
     item_level AS
     (
              SELECT
                       organization_code
                     , dpg_code_desc
                     , asset_group
                     , pallet_capacity_desc
                     , TO_CHAR( CAST( FROM_TZ(CAST(TRUNC(txn_date, 'IW') AS TIMESTAMP), 'UTC') AT TIME ZONE 'PST' AS TIMESTAMP), 'YYYYMM') AS FYPeriod
                     , inventory_item_id
                     , tie_high
                     , SUM(
                         CASE
                         WHEN
                           src = 'SUPPLY'
                           AND order_type IN (18
                                            , 5)
                         THEN
                           qty
                         ELSE
                           0
                         END) AS item_qty
                     , SUM(
                         CASE
                         WHEN
                           src = 'SUPPLY'
                           AND order_type IN (18
                                            , 5)
                         THEN
                           qty * NVL(net_weight, 0)
                         ELSE
                           0
                         END) AS item_lbs
              FROM     joined
              GROUP BY organization_code
                     , dpg_code_desc
                     , asset_group
                     , pallet_capacity_desc
                     , TO_CHAR( CAST( FROM_TZ(CAST(TRUNC(txn_date, 'IW') AS TIMESTAMP), 'UTC') AT TIME ZONE 'PST' AS TIMESTAMP), 'YYYYMM')
                     , inventory_item_id
                     , tie_high )
-- ================= FINAL: one row per Org / DPG / Asset Group / Period =================
SELECT
         organization_code AS Org1
       , dpg_code_desc AS "DPG Code Desc1"
       , asset_group AS "Asset Group1"
       , FYPeriod AS FYPeriod1
       , TO_NUMBER(pallet_capacity_desc) AS TotalPalletCapacity1
       , SUM(FLOOR(item_qty / NULLIF(tie_high, 0))) AS TotalPalletUtilized1
       , ROUND( SUM(FLOOR(item_qty / NULLIF(tie_high, 0))) / NULLIF(TO_NUMBER(pallet_capacity_desc), 0) * 100, 2) AS PctUtilization1
       , ROUND(SUM(item_lbs), 2) AS SumofME_InventoryLbs1
FROM     item_level
GROUP BY organization_code
       , dpg_code_desc
       , asset_group
       , FYPeriod
       , pallet_capacity_desc
ORDER BY organization_code
       ,
    FYPeriod1