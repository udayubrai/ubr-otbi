-- ============================================================
-- REPORT  : Items (order-management)
-- MODULE  : 02_order-to-cash / order-management
-- TABLES  : DOO_FULFILL_LINES_ALL, EGP_SYSTEM_ITEMS_B, INV_MATERIAL_TXNS, INV_ORG_PARAMETERS
-- PARAMS  : :P_ORG_NAME
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 817.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : items
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
         item_number
FROM     egp_system_items_b esiv
       , inv_org_parameters iop
         -- , DOO_FULFILL_LINES_ALL DFLA
WHERE    iop.organization_code = (:p_org_name)
AND      esiv.organization_id  = iop.organization_id
         --AND      dfla.inventory_item_id = esiv.inventory_item_id
         --AND      dfla.fulfill_org_id    = esiv.organization_id
AND      (
           EXISTS
           (
                  SELECT
                         1
                  FROM   DOO_FULFILL_LINES_ALL SI
                  WHERE  SI.inventory_item_id = esiv.inventory_item_id )
           OR EXISTS
           (
                  SELECT
                         1
                  FROM   INV_MATERIAL_TXNS IMT2
                  WHERE  1                      = 1
                  AND    IMT2.inventory_item_id = esiv.inventory_item_id
                         -- AND    IMT2.ORGANIZATION_ID   = esib.organization_id
                  AND    IMT2.TRANSACTION_TYPE_ID IN (61
                                                    , 62) ) )
group by item_number
order by 1