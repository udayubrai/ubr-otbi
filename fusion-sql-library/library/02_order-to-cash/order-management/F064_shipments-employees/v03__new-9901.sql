-- ============================================================
-- REPORT  : Shipments Employees (order-management)
-- MODULE  : 02_order-to-cash / order-management
-- TABLES  : WSH_DELIVERY_ASSIGNMENTS, WSH_DELIVERY_DETAILS, WSH_NEW_DELIVERIES
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 9901.sql (last saved 2025-07-28)
-- FAMILY  : F064 (variant)
-- TAGS    : shipments, employees
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
select 
  wdd.attribute1
from
  -- inv_org_parameters iop
   wsh_delivery_details wdd
  , wsh_new_deliveries wnd
  , wsh_delivery_assignments wda
where
  1                        =1
-- AND iop.organization_id    = wnd.organization_id
AND wnd.delivery_id        = wda.delivery_id
AND wdd.delivery_detail_id = wda.delivery_detail_id
AND wnd.delivery_id=13022817
-- AND iop.organization_code in (:P_WAREHOUSE)
