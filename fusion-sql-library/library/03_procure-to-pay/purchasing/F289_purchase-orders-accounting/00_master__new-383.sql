-- ============================================================
-- REPORT  : Purchase Orders Accounting (purchasing)
-- MODULE  : 03_procure-to-pay / purchasing
-- TABLES  : PO_HEADERS_ALL, PO_LINE_LOCATIONS_ALL, PO_LINES_ALL
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 383.sql (last saved 2025-07-28)
-- FAMILY  : F289 (master)
-- TAGS    : purchase-orders, accounting
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
select
  -- co_num
  -- , count(co_num)
  HEADER.Segment1
  -- , Version.co_num
, pll.attribute_date6
  -- , Version.CHANGE_ORDER_STATUS
, Header.PO_HEADER_ID
from
  -- po_versions Version
 PO_HEADERS_ALL        Header
, po_lines_all          pla
, po_line_locations_all pll
where
  1=1
  -- and Header.PO_HEADER_ID     = Version.PO_HEADER_ID
  and Header.PO_HEADER_ID = pll.PO_HEADER_ID
  and pla.po_line_id      = pll.po_line_id
  and Header.PO_HEADER_ID = pla.PO_HEADER_ID
  and HEADER.Segment1     = 'PH-1234-C'
  -- and co_num          >3
  -- group by
  -- co_num
  -- , HEADER.Segment1
  -- having
  -- count(co_num) >3