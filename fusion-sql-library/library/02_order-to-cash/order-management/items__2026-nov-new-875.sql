-- ============================================================
-- REPORT  : Items (order-management)
-- MODULE  : 02_order-to-cash / order-management
-- TABLES  : DOO_FULFILL_LINES_ALL, EGP_ITEM_CLASSES_VL, EGP_SYSTEM_ITEMS_B, INV_ORG_PARAMETERS
-- PARAMS  : :P_ORG_NAME
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 875.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : items
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
egp_item_classes_vl ICV where
AND ICV.ITEM_CLASS_CODE     ='Finished_Good'
AND i.item_catalog_group_id = icv.item_class_id
SELECT
         item_number
FROM     egp_system_items_b    esiv
       , inv_org_parameters    iop
       , DOO_FULFILL_LINES_ALL DFLA
       , egp_item_classes_vl   ICV
WHERE    iop.organization_code      = (:p_org_name)
AND      esiv.organization_id       = iop.organization_id
AND      dfla.inventory_item_id     = esiv.inventory_item_id
AND      dfla.fulfill_org_id        = esiv.organization_id
AND      ICV.ITEM_CLASS_CODE        ='Finished_Good'
AND      esiv.item_catalog_group_id = icv.item_class_id
group by item_number
order by 1