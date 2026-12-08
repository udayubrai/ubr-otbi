-- ============================================================
-- REPORT  : Onhand Items (inventory-costing)
-- MODULE  : 04_plan-make-move / inventory-costing
-- TABLES  : EGP_SYSTEM_ITEMS_VL, INV_ONHAND_QUANTITIES_DETAIL, INV_RESERVATIONS
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 703.sql (last saved 2026-11-25)
-- FAMILY  : F369 (master)
-- TAGS    : onhand, items
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
         QTY.Avail_to_Rev
       , QTY.Qty_Item_Number
       , QTY.Qty_ORGANIZATION_ID
       , QTY.inventory_item_id
       , iod.subinventory_code
       , SUM(iod.primary_transaction_quantity) primary_transaction_quantity
FROM     (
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
                     , ESIB.organization_id                                            Qty_ORGANIZATION_ID
                     , ESIB.inventory_item_id
                       ---
                FROM   EGP_SYSTEM_ITEMS_VL ESIB
                WHERE  1              =1
                -- AND    ITEM_NUMBER    ='ZZ_105.0664'
                -- AND    ORGANIZATION_ID='300000052564169'
                --
         ) QTY
       , inv_onhand_quantities_detail iod
WHERE    1                     =1
AND      iod.inventory_item_id = QTY.inventory_item_id
AND      iod.organization_id   = QTY.Qty_ORGANIZATION_ID
GROUP BY QTY.Avail_to_Rev
       , QTY.Qty_Item_Number
       , QTY.Qty_ORGANIZATION_ID
       , QTY.inventory_item_id
       , iod.subinventory_code