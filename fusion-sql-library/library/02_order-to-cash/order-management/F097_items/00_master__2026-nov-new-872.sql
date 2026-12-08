-- ============================================================
-- REPORT  : Items (order-management)
-- MODULE  : 02_order-to-cash / order-management
-- TABLES  : DOO_FULFILL_LINES_ALL, EGP_SYSTEM_ITEMS_B, INV_ORG_PARAMETERS
-- PARAMS  : :P_ITEM, :P_ORG_NAME
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 872.sql (last saved 2026-11-25)
-- FAMILY  : F097 (master)
-- TAGS    : items
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
                       /*+ MATERIALIZE */
                       ESIV.item_number
                     , ESIV.inventory_item_id
              FROM     egp_system_items_b    ESIV
                     , inv_org_parameters    IOP
                     , DOO_FULFILL_LINES_ALL DFLA
              WHERE    IOP.organization_code = (:p_org_name)
              AND      (
                         ESIV.item_number IN (:p_item)
                         OR COALESCE(:p_item, NULL) IS NULL )
              AND      ESIV.organization_id   = IOP.organization_id
              AND      DFLA.inventory_item_id = ESIV.inventory_item_id
              AND      DFLA.fulfill_org_id    = ESIV.organization_id
			  and item_number='100008'
              GROUP BY ESIV.item_number
                     , ESIV.inventory_item_id