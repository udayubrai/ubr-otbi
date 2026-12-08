-- ============================================================
-- REPORT  : Onhand Sales Orders (inventory-costing)
-- MODULE  : 04_plan-make-move / inventory-costing
-- TABLES  : EGP_SYSTEM_ITEMS_VL, FND_LOOKUP_VALUES, INV_MATERIAL_STATUSES_VL, INV_ONHAND_QUANTITIES_DETAIL, INV_ORG_PARAMETERS, INV_RESERVATIONS, INV_SECONDARY_INVENTORIES
-- PARAMS  : :P_ORG_ID
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 503.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : onhand, sales-orders
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
       WWOB.WORK_ORDER_NUMBER
     , WWOB.WORK_ORDER_DESCRIPTION
     , WWOB.COMPLETED_QUANTITY
     , WWOB.PLANNED_START_QUANTITY
     , WWOB.PLANNED_START_DATE
     , WWOB.PLANNED_COMPLETION_DATE
     , IOP.ORGANIZATION_CODE
	 , WWOB.ORGANIZATION_ID
     , ESIB.ITEM_NUMBER
     , ESIB.DESCRIPTION
FROM   WIE_WORK_ORDERS_VL  WWOB
     , EGP_SYSTEM_ITEMS_VL ESIB
     , INV_ORG_PARAMETERS  IOP
WHERE  1                      =1
AND    IOP.ORGANIZATION_ID    = WWOB.ORGANIZATION_ID
AND    WWOB.ORGANIZATION_ID   = ESIB.ORGANIZATION_ID
AND    WWOB.INVENTORY_ITEM_ID = ESIB.INVENTORY_ITEM_ID
AND    IOP.ORGANIZATION_ID  = :p_org_id
-- AND    WWOB.WORK_ORDER_NUMBER IN ('1031')
                                -- , '1000')
								
								  select ( nvl((
        SELECT
            SUM(primary_transaction_quantity)
        FROM
            inv_onhand_quantities_detail iod
        WHERE
            iod.inventory_item_id = a.inventory_item_id
            AND iod.organization_id = a.organization_id
            AND iod.subinventory_code IN(
                SELECT
                    isi.secondary_inventory_name
                FROM
                    fnd_lookup_values           lk, inv_material_statuses_vl    imv, inv_secondary_inventories   isi
                WHERE
                    lk.lookup_code = imv.status_code
                    AND lk.language = 'US'
                    AND lk.lookup_type = 'XXX_INCL_ACTIVE_SUBINV'
                    AND isi.status_id = imv.status_id
                    AND isi.organization_id = a.organization_id
            )
    ), 0) - nvl((
        SELECT
            SUM(reservation_quantity)
        FROM
            inv_reservations ir
        WHERE
            ir.inventory_item_id = a.inventory_item_id
            AND ir.supply_source_type_id = 13 --ON-hand-qty only(Excuding WO,PO,TO)
            AND ir.organization_id = a.organization_id
    ), 0) ) 
	