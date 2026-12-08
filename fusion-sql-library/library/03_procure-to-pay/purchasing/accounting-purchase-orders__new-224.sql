-- ============================================================
-- REPORT  : Accounting Purchase Orders (purchasing)
-- MODULE  : 03_procure-to-pay / purchasing
-- TABLES  : INV_UNITS_OF_MEASURE, PO_HEADERS_ALL, PO_LINES_ALL
-- PARAMS  : :P_DOCUMENT_STATUS, :P_SEGMENT1
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 224.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : accounting, purchase-orders
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
select
  PHA.SEGMENT1
, PHA.creation_date
, PHA.document_STATUS
, pla.UOM_CODE
,(select upper(iuom.unit_of_measure) from inv_units_of_measure iuom  where pla.UOM_CODE = iuom.uom_code) Full_UOM

from
  po_headers_all pha
  ,po_lines_all pla
  where 1=1
  and pha.po_header_id = pla.po_header_id
  and (document_STATUS in (:P_document_STATUS) or COALESCE (:P_document_STATUS,null) is null)
  and (SEGMENT1 in (:P_Segment1) or COALESCE (:P_Segment1,null) is null)
  
  

  