-- ============================================================
-- REPORT  : Suppliers Purchase Orders (purchasing)
-- MODULE  : 03_procure-to-pay / purchasing
-- TABLES  : HZ_PARTIES, PO_HEADERS_ALL, PO_LINE_LOCATIONS_ALL, PO_LINES_ALL, POZ_SUPPLIER_SITES_ALL_M, POZ_SUPPLIERS
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 145.sql (last saved 2025-07-28)
-- FAMILY  : F303 (master)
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
	 , vendor_type_lookup_code
     FROM
       poz_suppliers            s
     , hz_parties               hp
     , poz_supplier_sites_all_m ss
     WHERE
       1                =1
       AND s.party_id   = hp.party_id
       AND ss.vendor_id = s.vendor_id
	   and hp.party_name like'%Fifosys Ltd%'
       AND s.vendor_type_lookup_code != 'INDIRECT'
   )
 select
   count(*)
 FROM
   po_headers_all        PH
 , po_lines_all          PL
 , po_line_locations_all PLL
 , Supplier_Details sd
 WHERE
   1                     =1
   AND PH.po_header_id   = PL.po_header_id
   AND pl.po_line_id     = pll.po_line_id
   AND pll.po_header_id  = ph.po_header_id
   and type_lookup_code = 'STANDARD'
   -- and pll.prc_bu_id is null
   AND ph.vendor_site_id = sd.vendor_site_id
   AND ph.vendor_id      = sd.vendor_id