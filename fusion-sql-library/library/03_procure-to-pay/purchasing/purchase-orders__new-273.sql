-- ============================================================
-- REPORT  : Purchase Orders (purchasing)
-- MODULE  : 03_procure-to-pay / purchasing
-- TABLES  : PO_LINE_ID
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 273.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : purchase-orders
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
select *
from
  (
    select
      po_header_id  HEADER
    , creation_date dates
    , po_line_id    line
    from
      po_headers_all pha po_lines_all pla
    where
      pha.po_header_id= pla.po_header_id
  ) ABC
  
  where abc.header