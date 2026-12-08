-- ============================================================
-- REPORT  : Purchase Orders (purchasing)
-- MODULE  : 03_procure-to-pay / purchasing
-- TABLES  : PO_HEADERS_ALL, PO_LINES_ALL
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 294.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : purchase-orders
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
select pLa.*

from
  po_lines_all pla
, po_headers_all pha

where pha.po_header_id = pla.po_header_id
and type_lookup_code = 'BLANKET'
and COMMITTED_AMOUNT is not null
-- and PURCHASE_BASIS  'GOODS'