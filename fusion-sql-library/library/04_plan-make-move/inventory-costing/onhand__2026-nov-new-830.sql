-- ============================================================
-- REPORT  : Onhand (inventory-costing)
-- MODULE  : 04_plan-make-move / inventory-costing
-- TABLES  : INV_ONHAND_QUANTITIES_DETAIL
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 830.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : onhand
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
         IODL.inventory_item_id
       , IODL.organization_id
       , SUM(nvl(IODL.PRIMARY_TRANSACTION_QUANTITY , 0)) onhand_qty
FROM     inv_onhand_quantities_detail                    IODL
WHERE    1                      = 1
AND      IODL.SUBINVENTORY_CODE !='UNAVAIL'
AND      INVENTORY_ITEM_ID      =100000028558477
GROUP BY IODL.inventory_item_id
       , IODL.organization_id