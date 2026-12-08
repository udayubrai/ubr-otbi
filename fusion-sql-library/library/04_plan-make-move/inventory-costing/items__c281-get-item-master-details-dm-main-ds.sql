-- ============================================================
-- REPORT  : Items (inventory-costing)
-- MODULE  : 04_plan-make-move / inventory-costing
-- TABLES  : EGP_SYSTEM_ITEMS_B, INV_ORG_PARAMETERS
-- PARAMS  : :P_FROM_DATE, :P_ORG, :P_TO_DATE
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : C281- Get Item Master Details DM-Main DS.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : items
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
    esib.item_number,
    iop.organization_code
FROM
    egp_system_items_b esib,
    inv_org_parameters iop
WHERE
        esib.organization_id = iop.organization_id
    AND esib.inventory_item_status_code NOT IN ( 'InProcess', 'NonTrans', 'Inactive' )
    AND esib.item_type NOT IN ( 'EXP', 'P', 'STYLE' )
    AND iop.organization_code IN (:p_org)
    AND esib.last_update_date BETWEEN nvl(:p_from_date, esib.last_update_date) AND nvl(:p_to_date, esib.last_update_date)