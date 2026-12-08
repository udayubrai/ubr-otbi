-- ============================================================
-- REPORT  : Suppliers Purchase Orders (purchasing)
-- MODULE  : 03_procure-to-pay / purchasing
-- TABLES  : HZ_PARTIES, PO_HEADERS_ALL, PO_LINE_LOCATIONS_ALL, PO_LINES_ALL, POZ_SUPPLIER_SITES_ALL_M, POZ_SUPPLIERS
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 132.sql (last saved 2025-07-28)
-- FAMILY  : F303 (variant)
-- TAGS    : suppliers, purchase-orders
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
WITH Supplier_Details AS
  (
    SELECT
      hp.party_name
    , hp.party_id
    , ss.vendor_site_code
    , s.vendor_id
    , ss.vendor_site_id
	, s.vendor_type_lookup_code
    FROM
      poz_suppliers            s
    , hz_parties               hp
    , poz_supplier_sites_all_m ss
    WHERE
      1                =1
      AND s.party_id   = hp.party_id
      AND ss.vendor_id = s.vendor_id
      AND s.vendor_type_lookup_code = 'DIRECT'
  )

select pha.segment1,sd.vendor_type_lookup_code
from
  po_headers_all pha
, po_line_locations_all pll
, po_lines_all             pla
, Supplier_Details sd

where  1=1 AND pla.po_header_id                = pll.po_header_id(+)
  AND pla.po_line_id                  = pll.po_line_id(+)
  and pla.po_header_id = pha.po_header_id
  -- and pll.DESTINATION_TYPE_CODE != 'EXPENSE'
  and PHA.segment1 like 'PO%'
        AND pha.vendor_site_id = sd.vendor_site_id
      AND pha.vendor_id      = sd.vendor_id
	  