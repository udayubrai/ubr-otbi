-- ============================================================
-- REPORT  : Projects Onhand (planning)
-- MODULE  : 04_plan-make-move / planning
-- TABLES  : EGP_CATEGORIES_VL, EGP_ITEM_CAT_ASSIGNMENTS, EGP_SYSTEM_ITEMS_VL, MSC_AP_ORGANIZATIONS_V, MSC_DATA_9001_DYD, MSC_DIMENSION_TIM_DYD, MSC_GLOBAL_TRADING_PARTNERS, MSC_ITEM_SOURCING, MSC_PLAN_DEFINITIONS, MSC_SR_RECEIPT_ORG, MSC_SR_SOURCE_ORG, MSC_SYSTEM_ITEMS
-- PARAMS  : :P_COMPILE_DESIGNATOR
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 1153.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : projects, onhand
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
WITH egp_msc
     AS (SELECT item_number,
                item_class_code,
                Min(inventory_item_id) inventory_item_id
         FROM   egp_system_items_vl
        -- WHERE  item_number = '303-1025'
         GROUP  BY item_number,
                   item_class_code),
item_base
     AS (SELECT msi.plan_id,
                msi.inventory_item_id,
                msi.organization_id,
                msi.item_name,
                msi.full_lead_time,
                msi.organization_code,
                msi.planner_code,
                msi.description,
                mp.compile_designator
         FROM   msc_system_items msi,
                msc_plan_definitions mp
         WHERE  msi.plan_id = mp.plan_id
               -- AND mp.compile_designator = 'MRP Supply Plan Daily'
               -- AND msi.organization_code = 'WA605'
               AND ( :p_compile_designator IS NULL
                     OR mp.compile_designator = :p_compile_designator )
        ),
     category_data
     AS (SELECT  ica.inventory_item_id,
                                   ecv.category_name
         FROM   egp_item_cat_assignments ica,
                egp_categories_vl ecv
         WHERE  ica.category_id = ecv.category_id
		 and ecv.category_name like 'Raw Material%'
                AND ica.category_set_id = 300000011743334),
     item_sourcing_dedup
     AS (SELECT plan_id,
                                   inventory_item_id,
                                   organization_id,
                                   Min(sourcing_rule_id) AS sourcing_rule_id
         FROM   msc_item_sourcing
         GROUP  BY plan_id,
                   inventory_item_id,
                   organization_id),
     sourcing
     AS (SELECT /*+ MATERIALIZE */ srh.sourcing_rule_id,
                                   CASE src.source_type
                                     WHEN 3 THEN gtp.partner_name
                                     ELSE org.organization_name
                                   END AS SUPPLIER_OR_ORGANIZATION
         FROM   msc_sr_receipt_org srh,
                msc_sr_source_org src,
                msc_global_trading_partners gtp,
                msc_ap_organizations_v org
         WHERE  src.sr_receipt_id = srh.sr_receipt_id
                AND gtp.tp_id(+) = src.source_partner_id
                AND org.organization_id(+) = src.source_organization_id),
     plan_id_filter
     AS (SELECT /*+ MATERIALIZE */ plan_id
         FROM   msc_plan_definitions
        --WHERE  compile_designator = 'MRP Plan'
        ),

     -- FIX 1: Sunday-based week bucketing to match Oracle's planning calendar
     -- (previously used TRUNC(t.from_date,'IW') which always truncates to Monday,
     --  causing every week label to be off by 1 day vs. the UI, e.g. 7/20 instead of 7/19)
projected_onhand_weekly AS
(
    SELECT /*+ MATERIALIZE */
           msi2.plan_id,
           msi2.inventory_item_id,
           msi2.organization_id,
           (t.from_date - (TO_CHAR(t.from_date, 'D') - 1)) AS period_week,
           MAX(NVL(d.projected_onhand,0))
               KEEP (DENSE_RANK LAST ORDER BY t.from_date) projected_on_hand
    FROM   --msc_data_1012_dyd      d,
MSC_DATA_9001_DYD d,
           msc_dimension_tim_dyd  t,
           msc_system_items        msi2,
           plan_id_filter          pf
    WHERE  d.tim_lvl_member_id = t.tim_lvl_member_id
    AND    d.prd_lvl_member_id = msi2.inventory_item_id
    AND    d.org_lvl_member_id = msi2.organization_id
    AND    msi2.plan_id = pf.plan_id
    GROUP BY
           msi2.plan_id,
           msi2.inventory_item_id,
           msi2.organization_id,
           (t.from_date - (TO_CHAR(t.from_date, 'D') - 1))
)
SELECT * FROM projected_onhand_weekly
'201-087507'