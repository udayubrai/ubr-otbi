-- ============================================================
-- REPORT  : Shipments Sales Orders (order-management)
-- MODULE  : 02_order-to-cash / order-management
-- TABLES  : DOO_FULFILL_LINE_DETAILS, DOO_FULFILL_LINES_ALL, DOO_HEADERS_ALL, DOO_LINES_ALL
-- PARAMS  : :SHIPMENT_NUMBER
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 436.sql (last saved 2026-11-25)
-- FAMILY  : F133 (master)
-- TAGS    : shipments, sales-orders
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
-- select * from doo_headers_all where order_number='100548'
Select
       dfla.*
FROM   doo_headers_all       dha
     , doo_lines_all         dla
     , doo_fulfill_lines_all dfla
WHERE  1                 =1
AND    dha.submitted_flag='Y'
AND    dha.header_id     = dla.header_id
AND    dla.line_id       = dfla.line_id
and    EXISTS
       (
              select
                     1
              from   doo_fulfill_line_details dfld1
                   , doo_fulfill_lines_all    dfla1
                   , doo_headers_all          dha1
              where  1                                =1
              AND    dfld1.TASK_TYPE                  = 'Shipment'
              AND    dfld1.delivery_name               = :Shipment_Number
              AND    dfld1.fulfill_line_id            = dfla1.fulfill_line_id
              AND    dha1.header_id                   = dfla1.header_id
              AND    dfla1.ROOT_PARENT_FULFILL_LINE_ID= dfla.fulfill_line_id)