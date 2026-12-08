-- ============================================================
-- REPORT  : Purchase Orders Assets (planning)
-- MODULE  : 04_plan-make-move / planning
-- TABLES  : EGO_ITEM_EFF_B, EGP_SYSTEM_ITEMS_VL, FND_FLEX_VALUE_SETS, FND_FLEX_VALUES, FND_FLEX_VALUES_TL, FND_LOOKUPS, MSC_DATA_33001_DYD, MSC_DEMANDS, MSC_PLAN_DEFINITIONS, PO_QTY
-- PARAMS  : :P_COMPILE_DESIGNATOR, :P_DATE_FROM, :P_DATE_TO, :P_ORGANIZATION_CODE
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 936.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : purchase-orders, assets
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
--SKU 110626
SELECT
    item_name,
    organization_code,
    compile_designator,
    asset_group,
    dpg_code_desc,
    period_week,
    on_hand,
    in_transit,
    planned_orders,
    purchase_orders,
    work_orders,
    transfer_orders,
    purchase_requisitions,
    scheduled_receipts,
    total_supply,
    dependent_demand,
    sales_orders,
    total_demand,
    final_safety_stock,
    sum_me_goalinventory,
    sum_of_rsltfcstsellunit,
    DESCRIPTION,
    sum_me_inventorysellunit,
    item_DESCRIPTION,
    Net_Lbs,
    projected_available_balance,
    average_demand,
    months_of_supply,
    TotalPalletUtilized,
    ROUND(
        (TotalPalletUtilized / NULLIF(TO_NUMBER(DESCRIPTION), 0)) * 100,
    2) AS SKUPalletUtilizationPct,
    excess_inventory,
    units_per_pallet,
    me_inventory_in_pallets,
    average_demand_in_pallets,
    MonthsOfSupplyInPallets,
    ExcessInventoryInPallets,
    FYperiod,
    Var_ME_Goal_InventoryVSME_Inventory_Sell_Unit

FROM (
    -- ===================== LEVEL 2: Window Functions =====================
    SELECT
        item_name,
        organization_code,
        compile_designator,
        asset_group,
        dpg_code_desc,
        to_char(period_week,'yyyy-mm-dd')           AS period_week,
        to_char(period_week,'yyyymm')               AS FYperiod,
        on_hand,
        in_transit,
        planned_orders,
        purchase_orders,
        work_orders,
        transfer_orders,
        purchase_requisitions,
        scheduled_receipts,
        total_supply,
        dependent_demand,
        sales_orders,
        total_demand,
        final_safety_stock,
        sum_me_goalinventory,
        sum_of_rsltfcstsellunit,
        DESCRIPTION,
        sum_me_inventorysellunit,
        item_DESCRIPTION,
        round(((sum_me_goalinventory / NULLIF(sum_me_inventorysellunit, 0)) * 100),3) AS Var_ME_Goal_InventoryVSME_Inventory_Sell_Unit,
        Net_Lbs,
        tie_high,

        FIRST_VALUE(on_hand) OVER (
            PARTITION BY item_name, organization_code
            ORDER BY period_week
        )
        + SUM(total_supply - on_hand - total_demand) OVER (
            PARTITION BY item_name, organization_code
            ORDER BY period_week
            ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
        )                                           AS projected_available_balance,

        ROUND(
            SUM(total_demand) OVER (
                PARTITION BY item_name, organization_code
                ORDER BY period_week
                ROWS BETWEEN 1 FOLLOWING AND 13 FOLLOWING
            ) / 3,
        2)                                          AS average_demand,

        ROUND(
            sum_me_inventorysellunit /
            NULLIF(
                ROUND(
                    SUM(total_demand) OVER (
                        PARTITION BY item_name, organization_code
                        ORDER BY period_week
                        ROWS BETWEEN 1 FOLLOWING AND 13 FOLLOWING
                    ) / 3,
                2),
            0),
        2)                                          AS months_of_supply,

        FLOOR(NVL((work_orders + planned_orders + transfer_orders + on_hand), 0) / NULLIF(tie_high, 0))
                                                    AS TotalPalletUtilized,

        ROUND(
            sum_me_inventorysellunit - (
                ROUND(
                    SUM(total_demand) OVER (
                        PARTITION BY item_name, organization_code
                        ORDER BY period_week
                        ROWS BETWEEN 1 FOLLOWING AND 13 FOLLOWING
                    ) / 3,
                2) * 1.5
            ),
        2)                                          AS excess_inventory,

        NVL(tie_high, 0)                            AS units_per_pallet,

        ROUND(NVL((work_orders + planned_orders + transfer_orders + on_hand), 0) / NULLIF(tie_high, 0), 0)
                                                    AS me_inventory_in_pallets,

        ROUND(
            ROUND(
                SUM(total_demand) OVER (
                    PARTITION BY item_name, organization_code
                    ORDER BY period_week
                    ROWS BETWEEN 1 FOLLOWING AND 13 FOLLOWING
                ) / 3,
            2) / NULLIF(tie_high, 0),
        2)                                          AS average_demand_in_pallets,

        ROUND(
            (NVL(sum_me_inventorysellunit, 0) / NULLIF(tie_high, 0))
            /
            NULLIF(
                ROUND(
                    SUM(total_demand) OVER (
                        PARTITION BY item_name, organization_code
                        ORDER BY period_week
                        ROWS BETWEEN 1 FOLLOWING AND 13 FOLLOWING
                    ) / 3,
                2) / NULLIF(tie_high, 0),
            0),
        2)                                          AS MonthsOfSupplyInPallets,

        ROUND(
            (NVL(sum_me_inventorysellunit, 0) / NULLIF(tie_high, 0))
            -
            (
                ROUND(
                    SUM(total_demand) OVER (
                        PARTITION BY item_name, organization_code
                        ORDER BY period_week
                        ROWS BETWEEN 1 FOLLOWING AND 13 FOLLOWING
                    ) / 3,
                2) / NULLIF(tie_high, 0)
            ) * 1.5,
        2)                                          AS ExcessInventoryInPallets

    FROM (
        -- ===================== LEVEL 1: Aggregation =====================
        SELECT
            msi.item_name,
            msi.organization_code,
            mpd.compile_designator                  AS compile_designator,
            attr.asset_group,
            attr.dpg_code_desc,
            msi.description                         AS item_DESCRIPTION,
            TRUNC(t.from_date, 'IW')                AS period_week,

            NVL(d.onhand,        0)                 AS on_hand,
            NVL(d.in_transit,    0)                 AS in_transit,
            NVL(d.plnd_orders,   0)                 AS planned_orders,
            NVL(d.po_qty,        0)                 AS purchase_orders,
            NVL(d.wo_qty,        0)                 AS work_orders,
            NVL(d.tf_qty,        0)                 AS transfer_orders,
            NVL(d.pr_qty,        0)                 AS purchase_requisitions,
            NVL(d.sched_rcpt,    0)                 AS scheduled_receipts,
            NVL(d.total_supply,  0)                 AS total_supply,
            NVL(d.dep_dem_qty,   0)                 AS dependent_demand,
            NVL(d.total_demand,  0)
                - NVL(d.dep_dem_qty, 0)             AS sales_orders,
            NVL(d.total_demand,  0)                 AS total_demand,

            NVL(d.ss,            0)                 AS final_safety_stock,

            NVL(d.ss, 0)
                + (NVL(d.plnd_orders, 0) / 2)       AS sum_me_goalinventory,

            (
                SELECT NVL(SUM(md.using_requirement_quantity), 0)
                FROM   msc_demands          md,
                       msc_plan_definitions mpd2
                WHERE  md.plan_id                        = mpd2.plan_id
                AND    mpd2.compile_designator           = 'MPS Supply Plan'
                AND    md.organization_id                = msi.organization_id
                AND    md.inventory_item_id              = msi.inventory_item_id
                AND    TRUNC(md.using_assembly_demand_date, 'IW') = TRUNC(t.from_date, 'IW')
                AND    NVL(md.origination_type, -1) NOT IN (1001, 1002)
            )                                           AS sum_of_rsltfcstsellunit,

            NVL(d.wo_qty,        0)
                + NVL(d.plnd_orders, 0)
                + NVL(d.tf_qty,  0)
                + NVL(d.onhand,  0)                 AS sum_me_inventorysellunit,

            ROUND(
                NVL(attr.net_weight, 0) * NVL(attr.tie_high, 0),
            2)                                      AS Net_Lbs,

            attr.tie_high,
            attr.DESCRIPTION

        FROM
            -- *** CHANGED: UNION ALL of MSC_DATA_3013_DYD and MSC_DATA_33001_DYD ***
            (
                SELECT
                    prd_lvl_member_id,
                    tim_lvl_member_id,
                    org_lvl_member_id,
                    onhand,
                    in_transit,
                    plnd_orders,
                    po_qty,
                    wo_qty,
                    tf_qty,
                    pr_qty,
                    sched_rcpt,
                    total_supply,
                    dep_dem_qty,
                    total_demand,
                    ss
                FROM MSC_DATA_3013_DYD
                UNION ALL
                SELECT
                    prd_lvl_member_id,
                    tim_lvl_member_id,
                    org_lvl_member_id,
                    onhand,
                    in_transit,
                    plnd_orders,
                    po_qty,
                    wo_qty,
                    tf_qty,
                    pr_qty,
                    sched_rcpt,
                    total_supply,
                    dep_dem_qty,
                    total_demand,
                    ss
                FROM MSC_DATA_33001_DYD
            )                                       d,
            MSC_DIMENSION_TIM_DYD                   t,
            msc_system_items                        msi,
            msc_plan_definitions                    mpd,
            egp_system_items_vl                     egp_msc1,
            (
                SELECT
                    inventory_item_id,
                    organization_code,
                    asset_group,
                    dpg_code_desc,
                    tie_high,
                    net_weight,
                    DESCRIPTION,
                    item_number
                FROM (
                    SELECT
                        egp_msc.item_number,
                        egp_msc.inventory_item_id,
                        egp_msc.organization_code,
                        TotalPalletCapacity.DESCRIPTION,
                        effb1.attribute_char1               AS asset_group,
                        dpg.description                     AS dpg_code_desc,
                        (
                            SELECT MIN(eie2.attribute_number1 * eie2.attribute_number2)
                            FROM   ego_item_eff_b eie2
                            WHERE  eie2.inventory_item_id = egp_ego.inventory_item_id
                            AND    eie2.context_code      = 'PalletConfiguration'
                        )                                   AS tie_high,
                        (
                            SELECT MIN(eie2.ATTRIBUTE_NUMBER1)
                            FROM   ego_item_eff_b eie2
                            WHERE  eie2.inventory_item_id = egp_ego.inventory_item_id
                            AND    eie2.context_code      = 'NetWeightDetails'
                        )                                   AS net_weight,
                        ROW_NUMBER() OVER (
                            PARTITION BY egp_msc.inventory_item_id,
                                         egp_msc.organization_code
                            ORDER BY egp_msc.organization_id
                        )                                   AS rn
                    FROM
                        egp_system_items_vl egp_msc,
                        (
                            SELECT inventory_item_id, organization_id, item_number
                            FROM   egp_system_items_vl
                        ) egp_ego,
                        (
                            SELECT inventory_item_id, organization_id, attribute_char1,
                                   ROW_NUMBER() OVER (
                                       PARTITION BY inventory_item_id, organization_id
                                       ORDER BY last_update_date DESC
                                   ) rn
                            FROM   ego_item_eff_b
                            WHERE  context_code = 'Planning Attributes'
                        ) effb1,
                        (
                            SELECT inventory_item_id, organization_id, attribute_char1,
                                   ROW_NUMBER() OVER (
                                       PARTITION BY inventory_item_id, organization_id
                                       ORDER BY last_update_date DESC
                                   ) rn
                            FROM   ego_item_eff_b
                            WHERE  context_code = 'Sales Attributes'
                        ) effb,
                        (
                            SELECT ffv.flex_value, ffvt.description
                            FROM   fnd_flex_value_sets  ffvs,
                                   fnd_flex_values      ffv,
                                   fnd_flex_values_tl   ffvt
                            WHERE  ffv.flex_value_id        = ffvt.flex_value_id
                            AND    ffv.flex_value_set_id    = ffvs.flex_value_set_id
                            AND    ffvt.language            = 'US'
                            AND    ffvs.flex_value_set_name = 'KCO DPG'
                            AND    ffv.enabled_flag         = 'Y'
                        ) dpg,
                        (
                            SELECT DISTINCT TO_NUMBER(DESCRIPTION) AS DESCRIPTION,
                                            lookup_code
                            FROM   fnd_lookups
                            WHERE  lookup_type = 'CUST_WAREHOUSE_CAPACITY'
                        ) TotalPalletCapacity
                    WHERE
                        egp_msc.item_number           = egp_ego.item_number
                    AND TotalPalletCapacity.lookup_code = egp_msc.organization_code
                    AND egp_ego.inventory_item_id     = effb1.inventory_item_id(+)
                    AND egp_ego.organization_id       = effb1.organization_id(+)
                    AND effb1.rn(+)                   = 1
                    AND egp_ego.inventory_item_id     = effb.inventory_item_id(+)
                    AND egp_ego.organization_id       = effb.organization_id(+)
                    AND effb.rn(+)                    = 1
                    AND effb.attribute_char1          = dpg.flex_value(+)
                )
                WHERE rn = 1
            ) attr

        WHERE
            d.tim_lvl_member_id             = t.tim_lvl_member_id
        AND t.tim_level_id                  = 51
        AND d.org_lvl_member_id             = msi.organization_id
        AND d.prd_lvl_member_id             = msi.inventory_item_id
        AND msi.plan_id                     = mpd.plan_id
        AND egp_msc1.item_number            = msi.item_name
        AND egp_msc1.organization_code      = msi.organization_code
        AND msi.item_name                   = attr.item_number
        AND msi.organization_code           = attr.organization_code
        AND ( :p_date_from IS NULL
              OR t.from_date >= TO_DATE(SUBSTR(:p_date_from, 1, 10), 'YYYY-MM-DD') )
        AND ( :p_date_to IS NULL
              OR t.from_date <= TO_DATE(SUBSTR(:p_date_to,   1, 10), 'YYYY-MM-DD') )
        AND ( COALESCE(NULL, :p_organization_code) IS NULL
              OR msi.organization_code IN (:p_organization_code) )
        AND mpd.compile_designator          = :p_compile_designator
    )
)
--WHERE item_name    = '744-6342'
--AND   period_week  = '2026-07-13'
ORDER BY period_week