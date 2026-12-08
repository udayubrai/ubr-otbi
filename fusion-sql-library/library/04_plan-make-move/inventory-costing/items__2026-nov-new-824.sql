-- ============================================================
-- REPORT  : Items (inventory-costing)
-- MODULE  : 04_plan-make-move / inventory-costing
-- TABLES  : EGP_SYSTEM_ITEMS_V, INV_SUPPLY
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 824.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : items
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
select
       ISP.*
from   inv_supply         ISP
     , EGP_SYSTEM_ITEMS_V ESIB
where  TRANSFER_ORDER_HEADER_NUMBER ='6002'
AND    ISP.item_id                  = esib.inventory_item_id
AND    ISP.TO_ORGANIZATION_ID       = esib.organization_id
AND    esib.item_number             ='724-0320'