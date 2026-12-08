-- ============================================================
-- REPORT  : Items (inventory-costing)
-- MODULE  : 04_plan-make-move / inventory-costing
-- TABLES  : EGP_SYSTEM_ITEMS_V, INV_MATERIAL_TXNS
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 815.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : items
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
select
       imt.*
from   INV_MATERIAL_TXNS  IMT
     , EGP_SYSTEM_ITEMS_V ESIB
WHERE  1                     =1
AND    IMT.inventory_item_id = esib.inventory_item_id
AND    IMT.ORGANIZATION_ID   = esib.organization_id
AND esib.item_number='302-5285'