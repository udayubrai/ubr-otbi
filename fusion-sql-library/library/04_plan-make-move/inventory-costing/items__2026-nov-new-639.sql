-- ============================================================
-- REPORT  : Items (inventory-costing)
-- MODULE  : 04_plan-make-move / inventory-costing
-- TABLES  : EGP_SYSTEM_ITEMS_VL, INV_RESERVATIONS
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 639.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : items
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
/* SELECT
SUM(primary_transaction_quantity)
, iod.inventory_item_id
, iod.organization_id
, IOD.subinventory_code
FROM     inv_onhand_quantities_detail iod
, EGP_SYSTEM_ITEMS_VL          ESIB
WHERE    iod.inventory_item_id = ESIB.inventory_item_id
AND      iod.organization_id   = ESIB.organization_id
AND item_number='550.0028'
GROUP BY iod.inventory_item_id
, iod.organization_id
, IOD.subinventory_code */
SELECT ir.*
      /*  SUM(reservation_quantity)
     , ir.inventory_item_id
     , ir.organization_id
     , Ir.subinventory_code */
FROM   inv_reservations    ir
     , EGP_SYSTEM_ITEMS_VL ESIB
WHERE  ir.inventory_item_id = ESIB.inventory_item_id
       --AND    ir.supply_source_type_id = 13 --ON-hand-qty only(Excuding WO,PO,TO)
AND    ir.organization_id = ESIB.organization_id
AND item_number='550.0028'
GROUP BY ir.inventory_item_id
     , ir.organization_id
     , Ir.subinventory_code

    -------------