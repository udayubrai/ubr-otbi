-- ============================================================
-- REPORT  : Purchase Orders Accounting (purchasing)
-- MODULE  : 03_procure-to-pay / purchasing
-- TABLES  : PO_HEADERS_ALL, PO_LINE_LOCATIONS_ALL
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 411.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : purchase-orders, accounting
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
select
  ph.segment1
from
  po_headers_all        ph
, po_line_locations_all pll
where
  line_location_id   in (42, 9656, 441, 9357, 13389)
  AND ph.po_header_id=pll.po_header_id
  
  AH-2348-T
  BIT-1343-T
  ES-3589-T