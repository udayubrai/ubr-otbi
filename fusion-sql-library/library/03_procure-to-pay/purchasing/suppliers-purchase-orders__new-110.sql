-- ============================================================
-- REPORT  : Suppliers Purchase Orders (purchasing)
-- MODULE  : 03_procure-to-pay / purchasing
-- TABLES  : PO_HEADERS_ALL, POZ_SUPPLIERS
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 110.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : suppliers, purchase-orders
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT Header.segment1
  , Header.po_header_id
  , Supplier.VENDOR_TYPE_LOOKUP_CODE

FROM po_headers_all Header

  , poz_suppliers Supplier
WHERE Header.VENDOR_ID = Supplier.VENDOR_ID 
AND Supplier.VENDOR_TYPE_LOOKUP_CODE IN ('INDIRECT' )
																					 
																					 
																					 
																					 
																					 
																					 -- PO110001011-Direct										 
																					 
																					 
																					 
																					 -- PO110001011-Direct