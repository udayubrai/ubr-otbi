-- ============================================================
-- REPORT  : Onhand Items (planning)
-- MODULE  : 04_plan-make-move / planning
-- TABLES  : EGP_SYSTEM_ITEMS_V, FND_LOOKUP_VALUES_TL, INV_ONHAND_QUANTITIES_DETAIL, INV_ORG_PARAMETERS, MSC_PARAMETERS, MSC_SUPPLIES, MSC_SYSTEM_ITEMS
-- PARAMS  : :P_ITEM, :P_ORG_NAME, :P_SCHEDULE_SHIP_DATE_FROM, :P_SCHEDULE_SHIP_DATE_TO
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 757.sql (last saved 2026-11-25)
-- FAMILY  : F410 (variant)
-- TAGS    : onhand, items
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
WITH onhand AS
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
     , msi.item_name
     , msi.description
     , msi.uom_code AS primary_uom_code
     , null         onhand_quantity
     , null         onhold
     , ms.ORDER_NUMBER
     , null                                       po_number
     , null                                       region
     , null                                       ship_to_site_name
     , null                                       city
     , null                                       state
     , null                                       line_status
     , null                                       schedule_ship_date
     , null                                       freight_terms_code
     , null                                       request_arrival_date
     , ms.new_order_quantity                      inbound
     , 0                                          outbound
     , ioqd.onhand_qty                            Available_qty
     , fnd.meaning                                document_type
     , to_char(ms.new_schedule_date,'MM/DD/YYYY') supply_date
     , ms.new_schedule_date                       as Date_order
     , ms.inventory_item_id
FROM   msc_supplies         ms
     , fnd_lookup_values_tl fnd
     , msc_parameters       mp
     , msc_system_items     msi
     , onhand               ioqd
WHERE  1                    = 1
AND    ms.organization_id   = mp.organization_id
AND    ms.plan_id           = msi.plan_id
AND    ms.organization_id   = msi.organization_id
AND    ms.inventory_item_id = msi.inventory_item_id
AND    ms.uom_code          = msi.uom_code
AND    ms.order_type        = fnd.lookup_code
AND    fnd.lookup_type      = 'MSC_ORDER_TYPE'
AND    fnd.language         = 'US'
AND    msi.item_name        = ioqd.item_number(       +)
AND    MP.organization_code = ioqd.organization_code( +)
AND    order_type IN ( '3' )
AND    trunc(from_tz(CAST(ms.new_schedule_date AS TIMESTAMP), 'UTC') AT TIME ZONE 'PST') >= nvl(:p_schedule_ship_date_from, trunc(from_tz(CAST(ms.new_schedule_date AS TIMESTAMP), 'UTC') AT TIME ZONE 'PST'))
AND    trunc(from_tz(CAST(ms.new_schedule_date AS TIMESTAMP), 'UTC') AT TIME ZONE 'PST') <= nvl(:p_schedule_ship_date_to, trunc(from_tz(CAST(ms.new_schedule_date AS TIMESTAMP), 'UTC') AT TIME ZONE 'PST'))
AND    (
         msi.item_name IN ( :p_item )
         OR least(:p_item) IS NULL )
AND    (
         mp.organization_code IN ( :p_org_name )
         OR least(:p_org_name) IS NULL )