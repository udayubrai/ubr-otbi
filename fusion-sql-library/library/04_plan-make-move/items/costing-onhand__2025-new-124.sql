-- ============================================================
-- REPORT  : Costing Onhand (items)
-- MODULE  : 04_plan-make-move / items
-- TABLES  : CST_COST_INV_ORGS, CST_VU_ONHAND_VALUATIONS, EGP_CATEGORIES_B, EGP_CATEGORY_SETS_B, EGP_ITEM_CATEGORIES, EGP_SYSTEM_ITEMS_B, FUN_ALL_BUSINESS_UNITS_V, INV_ORG_PARAMETERS
-- PARAMS  : :P_CAT_CODE, :P_ORG, :P_PERIOD
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2025/new 124@2024-10-01_180048 (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : costing, onhand
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
        cov.inventory_item_id,
        iop.organization_code,
        cov.quantity_onhand,
        round(cov.unit_cost,2) unit_cost,
        round(cov.amount,2) amount
    FROM
        cst_vu_onhand_valuations cov,
        egp_system_items_b       msi,
        egp_item_categories      mic,
        egp_categories_b         ecb,
        cst_cost_inv_orgs        civ,
        inv_org_parameters       iop,
        fun_all_business_units_v bu
    WHERE
            cov.cost_org_id = civ.cost_org_id
        AND civ.inv_org_id = iop.organization_id
        AND iop.business_unit_id = bu.bu_id
        AND cov.inventory_item_id = msi.inventory_item_id
        AND msi.organization_id = iop.organization_id
        AND msi.organization_id = mic.organization_id
        AND msi.inventory_item_id = mic.inventory_item_id
        AND mic.category_id = ecb.category_id
        AND mic.category_set_id = (
            SELECT
                category_set_id
            FROM
                egp_category_sets_b
            WHERE
                catalog_code = 'Inventory_and_Costing_Catalog' OR catalog_code = 'SFC_Cost_Catalog'
        )
        -- AND msi.item_number BETWEEN nvl(:p_item_from, msi.item_number) AND nvl(:p_item_to, msi.item_number)
        AND msi.item_number ='REF-RSOL-000'
        AND ecb.category_code IN ( :p_cat_code )
        AND iop.organization_id = :p_org
        AND cov.period_name = :p_period