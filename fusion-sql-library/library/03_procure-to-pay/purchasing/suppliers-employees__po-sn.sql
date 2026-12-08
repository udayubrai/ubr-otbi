-- ============================================================
-- REPORT  : Suppliers Employees (purchasing)
-- MODULE  : 03_procure-to-pay / purchasing
-- TABLES  : EGP_SYSTEM_ITEMS, FUN_FIN_BUSINESS_UNITS_V, PER_PERSON_NAMES_F, PER_PERSON_NAMES_F_V, PO_DISTRIBUTIONS_ALL, PO_HEADERS_ALL, PO_LINE_LOCATIONS_ALL, PO_LINES_ALL, POZ_SUPPLIER_SITES_ALL_M, POZ_SUPPLIERS_V
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : PO_SN.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : suppliers, employees
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
  bu_Prc.bu_name Procurement_BU
  ,header.segment1 PO_Number
  ,supplier.vendor_name Supplier_Name
  ,suppliersite.vendor_site_code Supplier_Site
  ,itm.item_number SKU
  ,(
    SELECT
      display_name
    FROM
      per_person_names_f p
    WHERE
      p.person_id          = header.agent_id
    AND p.name_type        = 'GLOBAL'
    AND EFFECTIVE_END_DATE >= SYSDATE ) BUYER
  ,(
    select
      list_name
    from
      per_person_names_f_v per
      ,PO_distributions_all PDA
    where
      Pda.deliver_to_person_id = per.person_id
    and pda.line_location_id   = loc.line_location_id
    and Rownum                 =1) Requestor
FROM
  po_headers_all header
  ,po_lines_all lines
  ,po_line_locations_all loc
  ,fun_fin_business_units_v bu_Prc
  ,egp_system_items itm
  ,poz_suppliers_v supplier
  ,poz_supplier_sites_all_m suppliersite
WHERE
  1                       =1
AND LOC.prc_bu_id         = bu_Prc.bu_id
AND header.po_header_id   = lines.po_header_id
AND lines.item_id         = itm.inventory_item_id (+)
AND lines.po_line_id      = loc.po_line_id
AND header.vendor_id      = supplier.vendor_id
AND header.vendor_site_id = suppliersite.vendor_site_id
AND (
    header.creation_date <= (:1-dec- ) header.creation_date => (:1-dec- ) Date less than---
    date greater THAN