-- ============================================================
-- REPORT  : Sales Orders (order-management)
-- MODULE  : 02_order-to-cash / order-management
-- TABLES  : DOO_FULFILL_LINES_ALL, DOO_HEADERS_ALL, DOO_LINES_ALL
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 138.sql (last saved 2025-07-28)
-- FAMILY  : F079 (variant)
-- TAGS    : sales-orders
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
select
       DFLA.*
from
       DOO_HEADERS_ALL       DHA
     , DOO_LINES_ALL         DLA
     , DOO_FULFILL_LINES_ALL DFLA
     , DOO_FULFILL_LINES_ALL DFLA_Cancelled
where
       DHA.HEADER_ID           =DLA.HEADER_ID
       AND DLA.LINE_ID         =DFLA.LINE_ID
       AND DHA.SUBMITTED_FLAG  ='Y'
       -- AND DFLA.STATUS_CODE    = 'CLOSED'
	   AND DHA.order_number='311'
	   AND DFLA.FULFILL_LINE_ID= DFLA_Cancelled.SPLIT_FROM_FLINE_ID(+)