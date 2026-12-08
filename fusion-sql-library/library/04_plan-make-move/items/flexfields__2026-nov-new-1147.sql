-- ============================================================
-- REPORT  : Flexfields (items)
-- MODULE  : 04_plan-make-move / items
-- TABLES  : EGO_ITEM_EFF_B, EGP_SYSTEM_ITEMS_B
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 1147.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : flexfields
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
       EGO_ITEM_EFF_B.ORGANIZATION_ID
     , EGO_ITEM_EFF_B.INVENTORY_ITEM_ID
     , NVL(EGO_ITEM_EFF_B.ATTRIBUTE_NUMBER1, 0) AS NET_WEIGHT
     , acd_type
FROM   EGO_ITEM_EFF_B
WHERE  EGO_ITEM_EFF_B.CONTEXT_CODE      = 'NetWeightDetails'
AND    EGO_ITEM_EFF_B.INVENTORY_ITEM_ID =
(select distinct
                INVENTORY_ITEM_ID
from            egp_system_items_b
where           item_number='591-3132')