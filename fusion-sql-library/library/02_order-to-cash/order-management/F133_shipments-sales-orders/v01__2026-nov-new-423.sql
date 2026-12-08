-- ============================================================
-- REPORT  : Shipments Sales Orders (order-management)
-- MODULE  : 02_order-to-cash / order-management
-- TABLES  : DOO_FULFILL_LINE_DETAILS, DOO_FULFILL_LINES_ALL, DOO_HEADERS_ALL, DOO_LINES_ALL
-- PARAMS  : :SHIPMENT_NUMBER
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 423.sql (last saved 2026-11-25)
-- FAMILY  : F133 (variant)
-- TAGS    : shipments, sales-orders
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
-- select * from doo_headers_all where order_number='100548'
select
                delivery_name
              , dha.header_id
              , dfla1.FULFILL_LINE_ID
from            doo_fulfill_line_details dfld
              , doo_fulfill_lines_all    dfla
              , doo_fulfill_lines_all    dfla1
              , doo_headers_all          dha
              , doo_lines_all            dla
where           1                     =1
AND             TASK_TYPE             = 'Shipment'
AND             delivery_name         = :Shipment_Number
AND             dfld.fulfill_line_id  = dfla.fulfill_line_id
AND             dha.header_id         = dfla.header_id
AND             dha.header_id         = dla.header_id
AND             DLA.ITEM_SUB_TYPE_CODE='KIT-SMC'
AND             dla.line_id           =dfla1.line_id