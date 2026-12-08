-- ============================================================
-- REPORT  : Onhand Sales Orders (planning)
-- MODULE  : 04_plan-make-move / planning
-- TABLES  : EGP_SYSTEM_ITEMS_V, FND_LOOKUP_VALUES_TL, INV_ONHAND_QUANTITIES_DETAIL, INV_ORG_PARAMETERS, MSC_PARAMETERS, MSC_SUPPLIES, MSC_SYSTEM_ITEMS
-- PARAMS  : :P_SCHEDULE_SHIP_DATE_FROM, :P_SCHEDULE_SHIP_DATE_TO
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 826.sql (last saved 2026-11-25)
-- FAMILY  : F410 (master)
-- TAGS    : onhand, sales-orders
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
WITH MSI_onhand AS
     (
              SELECT
                       IODL.inventory_item_id
                     , IODL.organization_id
                     , SUM(nvl(IODL.PRIMARY_TRANSACTION_QUANTITY , 0)) onhand_qty
                     , inv.organization_code
                     , ESIB.item_number
              FROM     inv_onhand_quantities_detail IODL
                     , egp_system_items_v           esib
                     , inv_org_parameters           inv
              WHERE    1                     =1
              and      esib.inventory_item_id= iodl.inventory_item_id
              AND      esib.organization_id  = inv.organization_id
              AND      esib.organization_id  = IODL.organization_id
              GROUP BY IODL.inventory_item_id
                     , IODL.organization_id
                     , inv.organization_code
                     , ESIB.item_number )
SELECT
       mp.organization_code
     , mp.organization_code
       ||' - '
       ||MP.ORGANIZATION_NAME CODE_NAME
     , msi.item_name
     , msi.description
     , msi.uom_code AS primary_uom_code
     , null         onhand_quantity
     , null         onhold
     , ms.ORDER_NUMBER
     , null                   po_number
     , null                   region
     , null                   ship_to_site_name
     , null                   city
     , null                   state
     , null                   line_status
     , null                   schedule_ship_date
     , null                   freight_terms_code
     , null                   request_arrival_date
     , ms.new_order_quantity  inbound
     , 0                      outbound
     , nvl(ioqd.onhand_qty,0) Available_qty
     , fnd.meaning            document_type
       -- , ms.new_schedule_date   supply_date
       -- , trunc(from_tz(CAST(WWOB.PLANNED_COMPLETION_DATE AS TIMESTAMP), 'UTC') AT TIME ZONE 'PST') supply_date
     , WWOB.PLANNED_COMPLETION_DATE supply_date

     , WWOB.PLANNED_COMPLETION_DATE as Date_order
     , 2                            sort_order
FROM   msc_supplies                 ms
     , fnd_lookup_values_tl         fnd
     , msc_parameters               mp
     , msc_system_items             msi
     , MSI_onhand                   ioqd
     , wie_work_orders_b            WWOB
WHERE  1               = 1
AND    ms.order_number = WWOB.work_order_number(+)
AND    WWOB.ACTUAL_COMPLETION_DATE is null
AND    ms.organization_id   = mp.organization_id
AND    MS.plan_id           =-1
AND    ms.plan_id           = msi.plan_id
AND    ms.organization_id   = msi.organization_id
AND    ms.inventory_item_id = msi.inventory_item_id
AND    ms.uom_code          = msi.uom_code
AND    ms.order_type        = fnd.lookup_code
AND    fnd.lookup_type      = 'MSC_ORDER_TYPE'
AND    fnd.language         = 'US'
AND    msi.item_name        = ioqd.item_number(       +)
AND    MP.organization_code = ioqd.organization_code( +)
AND    order_type           = '3'
       ---
AND    trunc(from_tz(CAST(WWOB.PLANNED_COMPLETION_DATE AS TIMESTAMP), 'UTC') AT TIME ZONE 'PST') >= nvl(:p_schedule_ship_date_from, trunc(from_tz(CAST(ms.LAST_OP_COMPLETION_DATE AS TIMESTAMP), 'UTC') AT TIME ZONE 'PST'))
       -- AND    (WWOB.PLANNED_COMPLETION_DATE >= nvl(:p_schedule_ship_date_from, ms.LAST_OP_COMPLETION_DATE ) or WWOB.PLANNED_COMPLETION_DATE is null)
       -- AND    (WWOB.PLANNED_COMPLETION_DATE <= nvl(:p_schedule_ship_date_to, ms.LAST_OP_COMPLETION_DATE) or WWOB.PLANNED_COMPLETION_DATE is null)
AND    trunc(from_tz(CAST(WWOB.PLANNED_COMPLETION_DATE AS TIMESTAMP), 'UTC') AT TIME ZONE 'PST') <= nvl(:p_schedule_ship_date_to, trunc(from_tz(CAST(ms.LAST_OP_COMPLETION_DATE AS TIMESTAMP), 'UTC') AT TIME ZONE 'PST'))