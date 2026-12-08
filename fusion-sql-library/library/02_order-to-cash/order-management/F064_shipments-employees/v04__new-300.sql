-- ============================================================
-- REPORT  : Shipments Employees (order-management)
-- MODULE  : 02_order-to-cash / order-management
-- TABLES  : WSH_DELIVERY_ASSIGNMENTS, WSH_DELIVERY_DETAILS, WSH_NEW_DELIVERIES
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 300.sql (last saved 2025-07-28)
-- FAMILY  : F064 (variant)
-- TAGS    : shipments, employees
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
select wda.*
from
  wsh_new_deliveries       wnd
 , wsh_delivery_details     wdd
, wsh_delivery_assignments wda
where
  1                          =1
  AND wdd.delivery_detail_id = wda.delivery_detail_id(+)
  AND wda.delivery_id        = wnd.delivery_id(+)
 -- and wdd.SPLIT_FROM_DELIVERY_DETAIL_ID is not null
 and wda.DELIVERY_ID is not null
 AND wdd.source_line_type (+)           LIKE 'TRANSFER_ORDER%'
 and wnd.DELIVERY_ID is  null
 
 
 select wdd.*
from

 wsh_delivery_details     wdd

where
  1                          =1

 and wdd.SPLIT_FROM_DELIVERY_DETAIL_ID is not null