-- ============================================================
-- REPORT  : Suppliers Receiving (purchasing)
-- MODULE  : 03_procure-to-pay / purchasing
-- TABLES  : EGP_CATEGORIES_VL, EGP_SYSTEM_ITEMS_VL, PO_HEADERS_ALL, PO_LINES_ALL, PO_SYSTEM_PARAMETERS_ALL, POZ_SUPPLIERS_V, RCV_TRANSACTIONS
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 1229.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : suppliers, receiving
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
       /*+ MATERIALIZE */
       DISTINCT pha.segment1 AS po_number
     , sup.vendor_name       AS vendor_name
     , cat.category_name     AS category_name
     , egp.item_number       AS item_number
     , egp.description       AS item_description
     , rt.transaction_id
FROM   rcv_transactions         rt
     , po_headers_all           pha
     , po_lines_all             pol
     , egp_categories_vl        cat
     , poz_suppliers_v          sup
     , PO_SYSTEM_PARAMETERS_ALL POS
     , egp_system_items_vl      EGP
WHERE  1                             =1
AND    pol.PO_HEADER_ID              = pha.PO_HEADER_ID
AND    pha.PRC_BU_ID                 = POS.PRC_BU_ID
AND    pha.TYPE_LOOKUP_CODE          = 'STANDARD'
and    pol.ITEM_ID                   = EGP.inventory_item_id
and    POS.INVENTORY_ORGANIZATION_ID = EGP.organization_id
AND    pha.po_header_id(+)           = rt.po_header_id
AND    pol.po_line_id(  +)           = rt.po_line_id
AND    cat.category_id( +)           = pol.category_id
AND    sup.vendor_id(   +)           = pha.vendor_id
AND    rt.transaction_type           = 'RECEIVE'
       -- AND    rt.transaction_id(+)  = xte.source_id_int_1
	   
	   SELECT 