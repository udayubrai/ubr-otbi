-- ============================================================
-- REPORT  : Onhand Sales Orders (order-management)
-- MODULE  : 02_order-to-cash / order-management
-- TABLES  : DOO_FULFILL_LINES_ALL, DOO_HEADERS_ALL, DOO_LINES_ALL, DOO_STATUSES_VL, EGP_SYSTEM_ITEMS_V, HR_ORGANIZATION_UNITS_F_TL, INV_ONHAND_QUANTITIES_DETAIL, INV_ORG_PARAMETERS, INV_RESERVATIONS_DEMAND_V
-- PARAMS  : :P_ITEM, :P_ORG_NAME, :P_SCHEDULE_SHIP_DATE_FROM, :P_SCHEDULE_SHIP_DATE_TO
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 750.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : onhand, sales-orders
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
WITH onhand AS
     (
              SELECT
                       IODL.INVENTORY_ITEM_ID
                     , IODL.ORGANIZATION_ID
                     , SUM(NVL(IODL.PRIMARY_TRANSACTION_QUANTITY , 0)) ONHAND_QTY
              FROM     INV_ONHAND_QUANTITIES_DETAIL                    IODL
              WHERE    1 = 1
              GROUP BY IODL.INVENTORY_ITEM_ID
                     , IODL.ORGANIZATION_ID )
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
            AND    SYSDATE BETWEEN HOUF.EFFECTIVE_START_DATE( +) AND HOUF.EFFECTIVE_END_DATE(+) )
SELECT
       INV.organization_code
     , INV.CODE_NAME
     , esib.item_number item_name
     , esib.description
     , esib.primary_uom_code
     , ioqd.onhand_qty onhand_quantity
     , null            onhold
     , dha.order_number
     , NULL                           po_number
     , NULL                           region
     , NULL                           ship_to_site_name
     , NULL                           city
     , NULL                           state
     , dsv.display_name               line_status
     , dfla.schedule_ship_date        schedule_ship_date
     , NULL                           freight_terms_code
     , dfla.request_arrival_date      request_arrival_date
     , 0                              inbound
     , nvl(irdv.DEMAND_QUANTITY,0)    outbound
     , nvl(ioqd.onhand_qty,0)         Available_qty
     , 'Transfer order shipment line' document_type
     , NULL                           AS supply_date
     , dfla.schedule_ship_date        as Date_order
     , 2                              sort_order
       --------
from   DOO_HEADERS_ALL           DHA
     , DOO_LINES_ALL             DLA
     , EGP_SYSTEM_ITEMS_V        ESIB
     , DOO_FULFILL_LINES_ALL     DFLA
     , DOO_STATUSES_VL           DSV
     , ORG_NAMES                 INV
     , INV_RESERVATIONS_DEMAND_V IRDV
     , ONHAND                    IOQD
where  1                             = 1
AND    dha.SOURCE_DOCUMENT_TYPE_CODE = 'TO'
AND    dha.submitted_flag            = 'Y'
AND    dfla.fulfill_org_id           = inv.organization_id
AND    dha.header_id                 = dla.header_id
AND    dla.line_id                   = dfla.line_id
AND    dsv.status_code               = dfla.status_code
AND    dfla.inventory_item_id        = esib.inventory_item_id
AND    dfla.fulfill_org_id           = esib.organization_id
AND    dsv.status_code               = dfla.status_code
AND    esib.inventory_item_id        = irdv.inventory_item_id
AND    esib.ORGANIZATION_ID          = irdv.organization_id
AND    dfla.inventory_item_id        = ioqd.inventory_item_id
AND    dfla.fulfill_org_id           = ioqd.organization_id
AND    irdv.DEMAND_SOURCE_TYPE_ID    = 10
       --------
AND    trunc(from_tz(CAST(dfla.schedule_ship_date AS TIMESTAMP), 'UTC') AT TIME ZONE 'PST') >= nvl(:p_schedule_ship_date_from, trunc(from_tz(CAST(dfla.schedule_ship_date AS TIMESTAMP), 'UTC') AT TIME ZONE 'PST'))
AND    trunc(from_tz(CAST(dfla.schedule_ship_date AS TIMESTAMP), 'UTC') AT TIME ZONE 'PST') <= nvl(:p_schedule_ship_date_to, trunc(from_tz(CAST(dfla.schedule_ship_date AS TIMESTAMP), 'UTC') AT TIME ZONE 'PST'))
AND    (
         esib.item_number IN (:p_item)
         OR COALESCE (:p_item,NULL) IS NULL )
AND    (
         inv.organization_code IN (:p_org_name)
         OR COALESCE (:p_org_name,NULL) IS NULL )
and    dha.order_number = '38002'