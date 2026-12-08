-- ============================================================
-- REPORT  : Onhand Shipments (inventory-costing)
-- MODULE  : 04_plan-make-move / inventory-costing
-- TABLES  : EGP_SYSTEM_ITEMS_V, HR_ORGANIZATION_UNITS_F_TL, INV_ONHAND_QUANTITIES_DETAIL, INV_ORG_PARAMETERS, INV_SUPPLY
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 814.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : onhand, shipments
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
WITH ORG_NAMES AS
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
            AND    sysdate BETWEEN HOUF.EFFECTIVE_START_DATE( +) AND HOUF.EFFECTIVE_END_DATE(+))
   , onhand AS
     (
              SELECT
                       IODL.inventory_item_id
                     , IODL.organization_id
                     , SUM(nvl(IODL.PRIMARY_TRANSACTION_QUANTITY , 0)) onhand_qty
              FROM     inv_onhand_quantities_detail                    IODL
              WHERE    1                      = 1
              AND      IODL.SUBINVENTORY_CODE !='UNAVAIL'
              GROUP BY IODL.inventory_item_id
                     , IODL.organization_id )
SELECT
                                     INV.organization_code
                                   , INV.CODE_NAME
                                   , esib.item_number item_name
                                   , esib.description
                                   , esib.primary_uom_code
                                   , ioqd.onhand_qty                                                                   onhand_quantity
                                   , NULL                                                                              onhold
                                   , ISP.TRANSFER_ORDER_HEADER_NUMBER                                                  Order_number
                                   , NULL                                                                              po_number
                                   , NULL                                                                              region
                                   , NULL                                                                              ship_to_site_name
                                   , NULL                                                                              city
                                   , NULL                                                                              state
                                   , NULL                                                                              line_status
                                   , trunc(from_tz(CAST(ISP.SHIPPED_DATE AS TIMESTAMP), 'UTC') AT TIME ZONE 'PST') schedule_ship_date
                                   , NULL                                                                              freight_terms_code
                                   , NULL                                                                              request_arrival_date
                                   , NVL(ISP.QUANTITY,0)                                                               inbound
                                   , 0                                                                                 outbound
                                   , NVL(ioqd.onhand_qty,0)                                                            Available_qty
                                   , 'Out transit shipment line'                                                       document_type
                                   , NULL                                                                              AS supply_date
                                   , trunc(from_tz(CAST(ISP.SHIPPED_DATE AS TIMESTAMP), 'UTC') AT TIME ZONE 'PST') AS Date_order
                                   , 2                                                                                 sort_order
                              from   INV_Supply                                                                        ISP
                                   , EGP_SYSTEM_ITEMS_V                                                                ESIB
                                   , ORG_NAMES                                                                         INV
                                   , onhand                                                                            ioqd
                              where  1=1
                                    
                                   
                              AND    ISP.SUPPLY_TYPE_CODE  IN ('SHIPMENT','TRANSFER_ORDER')
                              AND    ISP.item_id = esib.inventory_item_id
                              AND    ISP.TO_ORGANIZATION_ID   = esib.organization_id
                              AND    ISP.item_id = ioqd.inventory_item_id
                              AND    ISP.TO_ORGANIZATION_ID   = ioqd.organization_id
                              AND    ISP.TO_ORGANIZATION_ID   = INV.organization_id
							  AND esib.item_number='724-0320'