-- ============================================================
-- REPORT  : Onhand Items (inventory-costing)
-- MODULE  : 04_plan-make-move / inventory-costing
-- TABLES  : EGP_SYSTEM_ITEMS_VL, INV_ONHAND_QUANTITIES_DETAIL, INV_PICK_SLIP_LINES_V, INV_RESERVATIONS
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 638.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : onhand, items
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
WITH res_avail AS
     (
              SELECT
                       IR.inventory_item_id
                     , IR.organization_id
                     , SUM(IR.RESERVATION_QUANTITY) AS TR_QTY_B
                     , PICK.subinventory_code
              FROM     INV_RESERVATIONS      IR
                     , INV_PICK_SLIP_LINES_V pick
              where    1                 =1
              and      IR.RESERVATION_ID = PICK.RESERVATION_ID
              GROUP BY IR.inventory_item_id
                     , IR.organization_id
                     , PICK.subinventory_code )
   , total_avail AS
     (
              SELECT
                       inventory_item_id
                     , organization_id
                     , SUM(transaction_quantity)         AS TR_QTY
                     , SUM(primary_transaction_quantity) AS PTR_QTY
                     , subinventory_code
              FROM     INV_ONHAND_QUANTITIES_DETAIL
              GROUP BY inventory_item_id
                     , organization_id
                     , subinventory_code )
SELECT

FROM     EGP_SYSTEM_ITEMS_VL 

WHERE    1                     =1
