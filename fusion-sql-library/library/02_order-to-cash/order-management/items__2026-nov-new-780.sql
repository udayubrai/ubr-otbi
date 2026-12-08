-- ============================================================
-- REPORT  : Items (order-management)
-- MODULE  : 02_order-to-cash / order-management
-- TABLES  : DOO_FULFILL_LINES_ALL, EGP_SYSTEM_ITEMS_VL, INV_ORG_PARAMETERS
-- PARAMS  : :P_ORG_NAME
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 780.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : items
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT DISTINCT
                item_number
FROM            egp_system_items_vl   esiv
              , inv_org_parameters    iop
              , DOO_FULFILL_LINES_ALL DFLA
WHERE           iop.organization_code in (:p_org_name)
AND             esiv.organization_id   = iop.organization_id
AND             dfla.inventory_item_id = esiv.inventory_item_id
AND             dfla.fulfill_org_id    = esiv.organization_id

order by 1

6375 1308 9716 0956