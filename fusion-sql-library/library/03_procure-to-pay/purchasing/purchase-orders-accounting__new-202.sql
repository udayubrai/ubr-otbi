-- ============================================================
-- REPORT  : Purchase Orders Accounting (purchasing)
-- MODULE  : 03_procure-to-pay / purchasing
-- TABLES  : INV_TRANSFER_ORDER_HEADERS, INV_TRANSFER_ORDER_LINES, PO_LINE_ID, PO_LINES_ALL
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 202.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : purchase-orders, accounting
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
select *
from
  (
    select
      ph.po_header_id
    , pl.PO_LINE_ID
    , itoh.header_number
    , itol.line_number
    , itol.attribute_char1 po_num
    , itol.attribute_char2 po_line_num
    , itol.attribute_char3 po_sch_num

    , itol.creation_date
    from
      po_headers_all             PH
    , po_lines_all               pl
    , INV_TRANSFER_ORDER_HEADERS itoh
    , INV_TRANSFER_ORDER_LINES   itol
    where
      1                        =1
      and ph.po_header_id      = pl.po_header_id
      AND itol.attribute_char2 = pl.LINE_NUM
      AND itol.attribute_char1 = ph.SEGMENT1
      and itoh.HEADER_ID       = itol.HEADER_ID
      and ph.SEGMENT1 in ('PO11010000892')
  )
where
  row_num = 1 	