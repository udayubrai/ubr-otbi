-- ============================================================
-- REPORT  : Employees Suppliers (planning)
-- MODULE  : 04_plan-make-move / planning
-- TABLES  : HR_ORGANIZATION_UNITS, MSC_ASSIGNMENT_SETS, MSC_SOURCING_RULES, MSC_SR_ASSIGNMENTS, MSC_SR_RECEIPT_ORG, MSC_SR_SOURCE_ORG, MTL_CATEGORIES_KFV, MTL_ITEM_CATEGORIES, MTL_SYSTEM_ITEMS_B, POZ_SUPPLIER_SITES_ALL_M, POZ_SUPPLIERS
-- PARAMS  : :P_ASSIGNMENT_SET_NAME, :P_INVENTORY_ITEM_ID, :P_VENDOR_ID, :P_VENDOR_SITE_ID
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 843.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : employees, suppliers
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
-- ============================================================
-- Sourcing Rule: 'Buy From' Supplier/Site → Sourcing Assignments
-- Logic: Item-level first → fallback to Category-level
-- Oracle Traditional (+) Join Syntax
-- ============================================================

-- ── STEP 1: Item-level Sourcing Assignments ───────────────────────────────
SELECT
    'ITEM'                          AS assignment_level,
    mas.assignment_set_name         AS planning_assignment_set,
    msr.sourcing_rule_name,
    pv.vendor_name                  AS supplier_name,
    pvs.vendor_site_code            AS supplier_site,
    msso.allocation_percent,
    msso.rank                       AS sourcing_rank,
    hou.name                        AS organization_name,
    hou.organization_id,
    msib.segment1                   AS item_number,
    msib.description                AS item_description,
    NULL                            AS category_name
FROM
    msc_sourcing_rules          msr,
    msc_sr_receipt_org          msro,
    msc_sr_source_org           msso,
    msc_sr_assignments          msa,
    msc_assignment_sets         mas,
    poz_suppliers               pv,
    poz_supplier_sites_all_m    pvs,
    hr_organization_units       hou,
    mtl_system_items_b          msib
WHERE
    -- Sourcing Rule → Receipt Org
    msro.sourcing_rule_id       = msr.sourcing_rule_id
    -- Receipt Org → Source Org (Supplier)
    AND msso.sr_receipt_id      = msro.sr_receipt_id
    -- Sourcing Rule → Assignment
    AND msa.sourcing_rule_id    = msr.sourcing_rule_id
    -- Assignment → Assignment Set
    AND mas.assignment_set_id   = msa.assignment_set_id
    -- Supplier join
    AND pv.vendor_id            = msso.vendor_id
    -- Supplier Site join
    AND pvs.vendor_site_id      = msso.vendor_site_id
    -- Organization join
    AND hou.organization_id     = msa.organization_id
    -- Item join
    AND msib.inventory_item_id  = msa.inventory_item_id
    AND msib.organization_id    = msa.organization_id
    -- Filters
    AND msr.sourcing_rule_type  = 1                     -- Buy From (local)
    AND msso.source_type        = 3                     -- Buy From Supplier
    AND msr.status              = 1                     -- Active
    AND msso.vendor_id          = :p_vendor_id          -- Bind: Supplier ID
    AND msso.vendor_site_id     = :p_vendor_site_id     -- Bind: Supplier Site ID
    AND mas.assignment_set_name = :p_assignment_set_name -- Bind: Assignment Set
    AND msa.inventory_item_id   = :p_inventory_item_id  -- Bind: Item ID
    AND msa.assignment_type     IN (3, 4)               -- Item / Item+Org

UNION ALL

-- ── STEP 2: Category-level Fallback (only when no Item-level rows exist) ──
SELECT
    'CATEGORY'                      AS assignment_level,
    mas.assignment_set_name         AS planning_assignment_set,
    msr.sourcing_rule_name,
    pv.vendor_name                  AS supplier_name,
    pvs.vendor_site_code            AS supplier_site,
    msso.allocation_percent,
    msso.rank                       AS sourcing_rank,
    hou.name                        AS organization_name,
    hou.organization_id,
    NULL                            AS item_number,
    NULL                            AS item_description,
    mck.concatenated_segments       AS category_name
FROM
    msc_sourcing_rules          msr,
    msc_sr_receipt_org          msro,
    msc_sr_source_org           msso,
    msc_sr_assignments          msa,
    msc_assignment_sets         mas,
    mtl_item_categories         mic,
    mtl_categories_kfv          mck,
    poz_suppliers               pv,
    poz_supplier_sites_all_m    pvs,
    hr_organization_units       hou
WHERE
    -- Sourcing Rule → Receipt Org
    msro.sourcing_rule_id       = msr.sourcing_rule_id
    -- Receipt Org → Source Org (Supplier)
    AND msso.sr_receipt_id      = msro.sr_receipt_id
    -- Sourcing Rule → Assignment
    AND msa.sourcing_rule_id    = msr.sourcing_rule_id
    -- Assignment → Assignment Set
    AND mas.assignment_set_id   = msa.assignment_set_id
    -- Item → Category mapping
    AND mic.inventory_item_id   = :p_inventory_item_id
    AND mic.category_id         = msa.category_id
    -- Category description
    AND mck.category_id         = msa.category_id
    -- Supplier join
    AND pv.vendor_id            = msso.vendor_id
    -- Supplier Site join
    AND pvs.vendor_site_id      = msso.vendor_site_id
    -- Organization join
    AND hou.organization_id     = msa.organization_id
    -- Filters
    AND msr.sourcing_rule_type  = 1                     -- Buy From (local)
    AND msso.source_type        = 3                     -- Buy From Supplier
    AND msr.status              = 1                     -- Active
    AND msso.vendor_id          = :p_vendor_id          -- Bind: Supplier ID
    AND msso.vendor_site_id     = :p_vendor_site_id     -- Bind: Supplier Site ID
    AND mas.assignment_set_name = :p_assignment_set_name -- Bind: Assignment Set
    AND msa.assignment_type     IN (2, 5)               -- Category / Category+Org
    -- ── Fallback condition: No item-level rows exist ──
    AND NOT EXISTS (
        SELECT 1
        FROM
            msc_sourcing_rules      msr2,
            msc_sr_receipt_org      msro2,
            msc_sr_source_org       msso2,
            msc_sr_assignments      msa2,
            msc_assignment_sets     mas2
        WHERE
            msro2.sourcing_rule_id      = msr2.sourcing_rule_id
            AND msso2.sr_receipt_id     = msro2.sr_receipt_id
            AND msa2.sourcing_rule_id   = msr2.sourcing_rule_id
            AND mas2.assignment_set_id  = msa2.assignment_set_id
            AND msso2.vendor_id         = :p_vendor_id
            AND msso2.vendor_site_id    = :p_vendor_site_id
            AND mas2.assignment_set_name = :p_assignment_set_name
            AND msa2.inventory_item_id  = :p_inventory_item_id
            AND msa2.assignment_type    IN (3, 4)
            AND msr2.sourcing_rule_type = 1
            AND msso2.source_type       = 3
            AND msr2.status             = 1
    )
ORDER BY
    assignment_level,       -- ITEM rows first, CATEGORY second
    sourcing_rank,
    organization_name;