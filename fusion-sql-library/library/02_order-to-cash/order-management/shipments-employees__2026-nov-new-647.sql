-- ============================================================
-- REPORT  : Shipments Employees (order-management)
-- MODULE  : 02_order-to-cash / order-management
-- TABLES  : DOO_FULFILL_LINES_ALL, WSH_DELIVERY_ASSIGNMENTS, WSH_DELIVERY_DETAILS, WSH_NEW_DELIVERIES
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 647.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : shipments, employees
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
select
      distinct wdd.source_header_number, wnd.delivery_name
from   wsh_new_deliveries       wnd
     , wsh_delivery_details     wdd
     , wsh_delivery_assignments wda
	 , doo_fulfill_lines_all   dfla
where  1                       =1
-- AND    wdd.source_header_number= 'ORDSTD0000045982'
and    wda.delivery_detail_id  = wdd.delivery_detail_id
and    wnd.delivery_id         = wda.delivery_id
AND    WND.SOURCE_LINE_TYPE    = 'SALES_ORDER'
AND    wdd.source_shipment_id = dfla.fulfill_line_id