-- ============================================================
-- REPORT  : Onhand Sales Orders (inventory-costing)
-- MODULE  : 04_plan-make-move / inventory-costing
-- TABLES  : EGP_SYSTEM_ITEMS_VL, HR_ORGANIZATION_UNITS_F_TL, INV_ONHAND_QUANTITIES_DETAIL, INV_ORG_PARAMETERS, INV_RESERVATIONS_DEMAND_V, INV_TRANSFER_ORDER_HEADERS, INV_TRANSFER_ORDER_LINES
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 766.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : onhand, sales-orders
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
            FROM   INV_ORG_PARAMETERS         IOP
                 , HR_ORGANIZATION_UNITS_F_TL HOUF
            WHERE  IOP.ORGANIZATION_ID = HOUF.ORGANIZATION_ID(+)
            AND    USERENV('LANG')     = HOUF.LANGUAGE(       +)
            AND    sysdate BETWEEN HOUF.EFFECTIVE_START_DATE( +) AND HOUF.EFFECTIVE_END_DATE(+) )
   , onhand AS
     (
              SELECT
                       IODL.inventory_item_id
                     , IODL.organization_id
                     , SUM(nvl(IODL.PRIMARY_TRANSACTION_QUANTITY , 0)) onhand_qty
              FROM     inv_onhand_quantities_detail                    IODL
              WHERE    1 = 1
              GROUP BY IODL.inventory_item_id
                     , IODL.organization_id )
SELECT
       Source_Org.ORGANIZATION_CODE
     , item.item_number item_name
     , item.description
     , item.primary_uom_code
     , OH.onhand_qty                                                                                          AS onhand_quantity
     , null                                                                                                   AS onhold
     , itoh.HEADER_NUMBER                                                                                     AS order_number
     , null                                                                                                   AS po_number
     , null                                                                                                   AS region
     , null                                                                                                   AS ship_to_site_name
     , null                                                                                                   AS city
     , null                                                                                                   AS state
     , (inv_transaction_inquiry_pub.get_to_fulfillment_status(itol.Line_id))                                  AS line_status
     , to_char(from_tz(CAST(itol.SCHEDULED_SHIP_DATE AS TIMESTAMP),'UTC') AT TIME ZONE 'PST','YYYY/MM/DD')    AS schedule_ship_date
     , null                                                                                                   AS freight_terms_code
     , to_char(from_tz(CAST(itol.SCHEDULED_ARRIVAL_DATE AS TIMESTAMP),'UTC') AT TIME ZONE 'PST','YYYY/MM/DD') AS request_arrival_date
     , 0                                                                                                      AS inbound
       -- , nvl(irdv.DEMAND_QUANTITY,0)                                                                            AS outbound
     , nvl(OH.onhand_qty,0) AS Available_qty
       -- , irdv.DEMAND_SOURCE_TYPE_NAME                                                                           AS document_type
       ------
     , to_char(from_tz(CAST(SYSDATE AS TIMESTAMP),'UTC') AT TIME ZONE 'PST','YYYY/MM/DD') AS supply_date
     , SYSDATE                                                                            as Date_order
     , 2                                                                                  sort_order
       ---
     , item.inventory_item_id
     , itol.SOURCE_ORGANIZATION_ID
FROM   inv_transfer_order_headers itoh
     , inv_transfer_order_lines   itol
     , ORG_NAMES                  Source_Org
     , ORG_NAMES                  Dest_Org
     , egp_system_items_vl        item
     , onhand                     OH
       , inv_reservations_demand_v  irdv
WHERE  1                                =1
AND    itol.header_id                   = itoh.header_id
AND    itol.inventory_item_id           = item.inventory_item_id
AND    itol.DESTINATION_ORGANIZATION_ID = Item.ORGANIZATION_ID
AND    itol.SOURCE_ORGANIZATION_ID      = Source_Org.ORGANIZATION_ID
AND    itol.DESTINATION_ORGANIZATION_ID = Dest_Org.ORGANIZATION_ID
AND    item.inventory_item_id           = OH.inventory_item_id
AND    item.organization_id             = OH.organization_id
       AND    item.inventory_item_id           = irdv.inventory_item_id
       AND    itol.SOURCE_ORGANIZATION_ID             = irdv.organization_id
       AND    irdv.DEMAND_SOURCE_HEADER_NUMBER = itoh.HEADER_NUMBER
AND    itoh.HEADER_NUMBER ='38002'