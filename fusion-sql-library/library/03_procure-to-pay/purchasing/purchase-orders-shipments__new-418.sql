-- ============================================================
-- REPORT  : Purchase Orders Shipments (purchasing)
-- MODULE  : 03_procure-to-pay / purchasing
-- TABLES  : PO_HEADERS_ALL, PO_LINE_LOCATIONS_ALL, PO_LINES_ALL, PO_VERSIONS
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 418.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : purchase-orders, shipments
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
select
  pha.segment1
, pla.line_num
, pll.shipment_num
, pll.attribute_date6
, pov.co_num
FROM
  po_headers_all        pha
, po_lines_all          pla
, po_line_locations_all pll
, po_versions           pov
WHERE
  pha.po_header_id                  =pla.po_header_id
  and pla.po_line_id                =pll.po_line_id
  and pov.po_header_id              =pha.po_header_id
  -- and pll.LINE_LOCATION_ID = 14638
  -- and to_number(pov.co_num)                    not in ('1','0')
  -- and pll.attribute_date6 is not null 