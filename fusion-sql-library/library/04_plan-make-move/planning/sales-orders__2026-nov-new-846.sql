-- ============================================================
-- REPORT  : Sales Orders (planning)
-- MODULE  : 04_plan-make-move / planning
-- TABLES  : MSC_SUPPLIES, MSC_SYSTEM_ITEMS
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 846.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : sales-orders
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
select
       ms.ORDER_NUMBER
     , ms.NEW_ORDER_QUANTITY
     , ms.START_QUANTITY
     , msi.item_name
FROM   msc_supplies     ms
     , msc_system_items msi
where  ms.START_QUANTITY    !=ms.new_order_quantity
AND    ms.organization_id   = msi.organization_id
AND    ms.inventory_item_id = msi.inventory_item_id
AND    ms.order_type IN ('3'
                    , '7')
AND    ms.organization_id = 10023