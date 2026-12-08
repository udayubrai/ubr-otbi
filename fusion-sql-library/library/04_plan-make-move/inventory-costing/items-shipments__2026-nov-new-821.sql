-- ============================================================
-- REPORT  : Items Shipments (inventory-costing)
-- MODULE  : 04_plan-make-move / inventory-costing
-- TABLES  : EGP_SYSTEM_ITEMS_V, INV_MATERIAL_TXNS, INV_SUPPLY
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 821.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : items, shipments
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
       IMT.*
from   INV_MATERIAL_TXNS  IMT
     , EGP_SYSTEM_ITEMS_V ESIB
WHERE  1                            =1
AND    IMT.TRANSACTION_TYPE_ID      = 62
AND    IMT.inventory_item_id        = esib.inventory_item_id
AND    IMT.TRANSFER_ORGANIZATION_ID = esib.organization_id
AND    esib.item_number             ='724-0320'
----------
SELECT
       ISP.*
from   INV_Supply         ISP
     , EGP_SYSTEM_ITEMS_V ESIB
where  1                      =1
AND    ISP.SUPPLY_TYPE_CODE   ='SHIPMENT'
AND    ISP.item_id            = esib.inventory_item_id
AND    ISP.TO_ORGANIZATION_ID = esib.organization_id
AND    esib.item_number       ='724-0320'