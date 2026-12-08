-- ============================================================
-- REPORT  : Sales Orders (items)
-- MODULE  : 04_plan-make-move / items
-- TABLES  : EGP_SYSTEM_ITEMS_VL
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 539.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : sales-orders
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
select
       Decode(egp.WIP_SUPPLY_TYPE
            , 1,'Push'
            , 2,'Assembly Pull'
            , 4,'Bulk'
            , 6,'Phantom') Supply_Type
     , DECODE(egp.planning_make_buy_code
            , 2, 'BUY'
            , 1, 'Make') make_or_buy
     , egp.item_number
from   Egp_System_Items_Vl egp
     , WIE_WORK_ORDERS_VL  WorkOrderPEO
WHERE  1                             =1
and    egp.inventory_item_id         =WorkOrderPEO.inventory_item_id
and    egp.organization_id           = WorkOrderPEO.organization_id
AND    WorkOrderPEO.WORK_ORDER_NUMBER='1049'