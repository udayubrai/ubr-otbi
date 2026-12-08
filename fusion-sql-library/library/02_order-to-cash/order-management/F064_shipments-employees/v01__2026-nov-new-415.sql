-- ============================================================
-- REPORT  : Shipments Employees (order-management)
-- MODULE  : 02_order-to-cash / order-management
-- TABLES  : WSH_DELIVERY_ASSIGNMENTS, WSH_DELIVERY_DETAILS, WSH_NEW_DELIVERIES
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 415.sql (last saved 2026-11-25)
-- FAMILY  : F064 (variant)
-- TAGS    : shipments, employees
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT distinct
                wnd.delivery_id
              , wdd.ship_set_name
FROM            wsh_delivery_details     wdd
              , wsh_delivery_assignments wda
              , wsh_new_deliveries       wnd
WHERE           1                      =1
AND             wdd.delivery_detail_id = wda.delivery_detail_id
AND             wda.delivery_id        = wnd.delivery_id
                -- AND             WND.delivery_id        = 361619 	
AND             SOURCE_HEADER_NUMBER='100548'