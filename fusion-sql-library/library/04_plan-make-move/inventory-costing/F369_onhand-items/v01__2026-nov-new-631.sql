-- ============================================================
-- REPORT  : Onhand Items (inventory-costing)
-- MODULE  : 04_plan-make-move / inventory-costing
-- TABLES  : EGP_SYSTEM_ITEMS_VL, INV_ONHAND_QUANTITIES_DETAIL, INV_RESERVATIONS
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 631.sql (last saved 2026-11-25)
-- FAMILY  : F369 (variant)
-- TAGS    : onhand, items
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
select
       ( nvl(
       (
              SELECT
                     SUM(primary_transaction_quantity)
              FROM   inv_onhand_quantities_detail iod
              WHERE  iod.inventory_item_id = ESIB.inventory_item_id
              AND    iod.organization_id   = ESIB.organization_id ), 0) - nvl(
       (
              SELECT
                     SUM(reservation_quantity)
              FROM   inv_reservations ir
              WHERE  ir.inventory_item_id = ESIB.inventory_item_id
                     --AND    ir.supply_source_type_id = 13 --ON-hand-qty only(Excuding WO,PO,TO)
              AND    ir.organization_id = ESIB.organization_id ), 0) ) Avail_to_Rev
     , ITEM_NUMBER                                                     Qty_Item_Number
     , ORGANIZATION_ID                                                 Qty_ORGANIZATION_ID
FROM   EGP_SYSTEM_ITEMS_VL                                             ESIB
WHERE 1=1  
-- ITEM_NUMBER    ='ZZ_105.0664'
-- AND    ORGANIZATION_ID='300000052564169'