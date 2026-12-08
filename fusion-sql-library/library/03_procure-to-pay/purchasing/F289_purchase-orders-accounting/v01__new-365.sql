-- ============================================================
-- REPORT  : Purchase Orders Accounting (purchasing)
-- MODULE  : 03_procure-to-pay / purchasing
-- TABLES  : PO_HEADERS_ALL, PO_LINE_LOCATIONS_ALL, PO_LINES_ALL
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 365.sql (last saved 2025-07-28)
-- FAMILY  : F289 (variant)
-- TAGS    : purchase-orders, accounting
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
select
  pha.po_header_id
, pla.po_line_id
, pll.line_location_id
from
  po_headers_all pha
, po_lines_all pla
, po_line_locations_all pll
where 1=1
  and pha.po_header_id=pla.po_header_id
  and pla.po_line_id = pll.po_line_id
  and pha.segment1= 'PO11010001225'