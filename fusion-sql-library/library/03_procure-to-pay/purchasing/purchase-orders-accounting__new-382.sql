-- ============================================================
-- REPORT  : Purchase Orders Accounting (purchasing)
-- MODULE  : 03_procure-to-pay / purchasing
-- TABLES  : PO_HEADERS_ALL, PO_VERSIONS
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 382.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : purchase-orders, accounting
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
select
  co_num
-- , count(co_num)
, HEADER.Segment1
from
  po_versions Version
, PO_HEADERS_ALL Header
-- , po_line_location_all pll
where
  Header.PO_HEADER_ID = Version.PO_HEADER_ID
  and co_num >3
-- group by
  -- co_num
-- , HEADER.Segment1
-- having 
  -- count(co_num) >3