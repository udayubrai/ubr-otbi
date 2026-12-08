-- ============================================================
-- REPORT  : Onhand Items (inventory-costing)
-- MODULE  : 04_plan-make-move / inventory-costing
-- TABLES  : EGP_SYSTEM_ITEMS_B, INV_ONHAND_QUANTITIES_DETAIL
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 39.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : onhand, items
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
 SELECT
                   inventory_item_id
                 , organization_id
                 , SUM(transaction_quantity)         AS TR_QTY
                 , SUM(primary_transaction_quantity) AS PTR_QTY
                   -- , subinventory_code
            FROM
                   INV_ONHAND_QUANTITIES_DETAIL
				   where inventory_item_id in (select inventory_item_id from egp_system_items_b where item_number='7295114' and rownum=1)
            GROUP BY
                   inventory_item_id
                 , organization_id