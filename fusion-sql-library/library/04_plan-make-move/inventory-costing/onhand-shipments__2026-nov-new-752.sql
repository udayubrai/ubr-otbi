-- ============================================================
-- REPORT  : Onhand Shipments (inventory-costing)
-- MODULE  : 04_plan-make-move / inventory-costing
-- TABLES  : EGP_SYSTEM_ITEMS_V, HR_ORGANIZATION_UNITS_F_TL, INV_MATERIAL_TXNS, INV_ONHAND_QUANTITIES_DETAIL, INV_ORG_PARAMETERS
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 752.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : onhand, shipments
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
WITH onhand AS
     (
              SELECT
                       IODL.inventory_item_id
                     , IODL.organization_id
                     , SUM(nvl(IODL.PRIMARY_TRANSACTION_QUANTITY , 0)) onhand_qty
              FROM     inv_onhand_quantities_detail                    IODL
              WHERE    1 = 1
              GROUP BY IODL.inventory_item_id
                     , IODL.organization_id )
   , ORG_NAMES AS
     (
            SELECT
                   IOP.ORGANIZATION_ID
                 , HOUF.EFFECTIVE_END_DATE   AS EFFECTIVE_END_DATE
                 , HOUF.EFFECTIVE_START_DATE AS EFFECTIVE_START_DATE
                 , HOUF.LANGUAGE             AS LANGUAGE
                 , HOUF.NAME                 AS NAME
                 , IOP.ORGANIZATION_CODE
                 , IOP.ORGANIZATION_CODE
                   ||' - '
                   ||HOUF.NAME                CODE_NAME
            FROM   INV_ORG_PARAMETERS         IOP
                 , HR_ORGANIZATION_UNITS_F_TL HOUF
            WHERE  IOP.ORGANIZATION_ID = HOUF.ORGANIZATION_ID(+)
            AND    USERENV('LANG')     = HOUF.LANGUAGE(       +)
            AND    sysdate BETWEEN HOUF.EFFECTIVE_START_DATE( +) AND HOUF.EFFECTIVE_END_DATE(+) )
SELECT
       INV.organization_code
     , INV.CODE_NAME
     , esib.item_number item_name
     , esib.description
     , esib.primary_uom_code
     , ioqd.onhand_qty                 onhand_quantity
     , null                            onhold
     , to_char(imt.tRX_source_line_ID) Order_number
     , NULL                            po_number
     , NULL                            region
     , NULL                            ship_to_site_name
     , NULL                            city
     , NULL                            state
     , NULL                            line_status
     , imt.TRANSACTION_DATE            schedule_ship_date
     , NULL                            freight_terms_code
     , null                            request_arrival_date
     , 0                               inbound
     , nvl(imt.PRIMARY_QUANTITY,0)     outbound
     , nvl(ioqd.onhand_qty,0)          Available_qty
     , 'Transfer order shipment line'  document_type
     , NULL                            AS supply_date
     , imt.TRANSACTION_DATE            as Date_order
     , 2                               sort_order
from   INV_MATERIAL_TXNS               IMT
     , EGP_SYSTEM_ITEMS_V              ESIB
     , ORG_NAMES                       INV
     , onhand                          ioqd
where  IMT.TRANSACTION_TYPE_ID = 61
AND    IMT.ORGANIZATION_ID     = inv.organization_id
AND    IMT.inventory_item_id   = esib.inventory_item_id
AND    IMT.ORGANIZATION_ID     = esib.organization_id
AND    IMT.inventory_item_id   = ioqd.inventory_item_id
AND    IMT.ORGANIZATION_ID     = ioqd.organization_id
and    IMT.INVENTORY_ITEM_ID   = 100000026384628