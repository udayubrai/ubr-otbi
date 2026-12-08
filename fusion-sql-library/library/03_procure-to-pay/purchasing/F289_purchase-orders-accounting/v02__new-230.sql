-- ============================================================
-- REPORT  : Purchase Orders (purchasing)
-- MODULE  : 03_procure-to-pay / purchasing
-- TABLES  : PO_HEADERS_ALL, PO_LINE_LOCATIONS_ALL, PO_LINES_ALL
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 230.sql (last saved 2025-07-28)
-- FAMILY  : F289 (variant)
-- TAGS    : purchase-orders
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
-- PO_HEADER_ID (5591)
SELECT
  COUNT(pll.LINE_LOCATION_ID) LINE_LOCATION_ID
  -- , COUNT(pla.po_line_id) po_line_id
FROM
  po_lines_all          pla
, po_headers_all        pha
, po_line_locations_all pll
WHERE
  1                        =1
  AND pha.po_header_id     = pla.po_header_id
  AND pla.po_line_id       = pll.po_line_id(+)
  AND pha.TYPE_LOOKUP_CODE = 'STANDARD'