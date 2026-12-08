-- ============================================================
-- REPORT  : Onhand (inventory-costing)
-- MODULE  : 04_plan-make-move / inventory-costing
-- TABLES  : INV_MATERIAL_TXNS, INV_ONHAND_QUANTITIES_DETAIL, INV_RESERVATIONS
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 640.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : onhand
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
    ioh.inventory_item_id,
    ioh.organization_id,
    ioh.subinventory_code,
    ioh.locator_id,
    ioh.lot_number,
    SUM(ioh.primary_transaction_quantity) AS on_hand_qty,
    SUM(ioh.primary_transaction_quantity) - nvl((
        SELECT
            SUM(ir.reservation_quantity)
        FROM
            inv_reservations ir
        WHERE
                ir.inventory_item_id = ioh.inventory_item_id
            AND ir.organization_id = ioh.organization_id
            AND ir.subinventory_code = ioh.subinventory_code
    ),
                                                0)                                    AS available_to_reserve,
    SUM(ioh.primary_transaction_quantity) - nvl((
        SELECT
            SUM(ir.reservation_quantity)
        FROM
            inv_reservations ir
        WHERE
                ir.inventory_item_id = ioh.inventory_item_id
            AND ir.organization_id = ioh.organization_id
            AND ir.subinventory_code = ioh.subinventory_code
    ),
                                                0) - nvl((
        SELECT
            SUM(mmt.transaction_quantity)
        FROM
            inv_material_txns mmt
        WHERE
                mmt.inventory_item_id = ioh.inventory_item_id
            AND mmt.organization_id = ioh.organization_id
            AND mmt.subinventory_code = ioh.subinventory_code
    ),
                                                         0)                                    AS available_to_transact
FROM
    inv_onhand_quantities_detail ioh
WHERE
        ioh.inventory_item_id = 100000102458031
    -- AND ioh.organization_id = :p_org_id
GROUP BY
    ioh.inventory_item_id,
    ioh.organization_id,
    ioh.subinventory_code,
    ioh.locator_id,
    ioh.lot_number
ORDER BY
    ioh.subinventory_code,
    ioh.locator_id