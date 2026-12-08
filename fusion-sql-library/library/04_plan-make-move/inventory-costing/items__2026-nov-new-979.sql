-- ============================================================
-- REPORT  : Items (inventory-costing)
-- MODULE  : 04_plan-make-move / inventory-costing
-- TABLES  : EGP_SYSTEM_ITEMS_VL, INV_ORG_PARAMETERS_V, INV_PICK_SLIP_LINES_V, INV_RESERVATIONS
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 979.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : items
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
         IR.INVENTORY_ITEM_ID
       , IR.ORGANIZATION_ID
       , SUM(IR.RESERVATION_QUANTITY) AS TR_QTY_B
       , IR.SUBINVENTORY_CODE
       , iod.organization_code
       , esi.item_number
FROM     INV_RESERVATIONS      IR
       , EGP_SYSTEM_ITEMS_VL   ESI
       , INV_ORG_PARAMETERS_V  IOD
       , INV_PICK_SLIP_LINES_V pick
WHERE    1                    =1
AND      IR.INVENTORY_ITEM_ID = ESI.INVENTORY_ITEM_ID
AND      IR.ORGANIZATION_ID   = ESI.ORGANIZATION_ID
AND      IR.ORGANIZATION_ID   = IOD.ORGANIZATION_ID
and      IR.RESERVATION_ID    = PICK.RESERVATION_ID
GROUP BY IR.INVENTORY_ITEM_ID
       , IR.ORGANIZATION_ID
       , IR.SUBINVENTORY_CODE
       , iod.organization_code
       , esi.item_number