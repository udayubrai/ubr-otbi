-- ============================================================
-- REPORT  : Purchase Orders Shipments (purchasing)
-- MODULE  : 03_procure-to-pay / purchasing
-- TABLES  : PO_HEADERS_ALL, PO_LINE_LOCATION_ALL, PO_LINES_ALL
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 265.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : purchase-orders, shipments
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
select
  pll.attribute13
from
  po_line_location_all pll
, po_headers_all pha
,po_lines_all pla

where pha.po_header_id = pla.po_header_id
and pla.po_line_id = pll.po_line_id
and pha.segment1= tol.attribute_char1
and pla.line_num= tol.attribute_char2
and pll.shipment_num=tol.attribute_char3