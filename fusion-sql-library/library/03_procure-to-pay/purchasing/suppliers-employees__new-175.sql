-- ============================================================
-- REPORT  : Suppliers Employees (purchasing)
-- MODULE  : 03_procure-to-pay / purchasing
-- TABLES  : AP_TERMS_TL, EGP_SYSTEM_ITEMS_B, HR_LOCATIONS_ALL, HR_ORGANIZATION_UNITS_F_TL, HZ_PARTIES, INV_ORG_PARAMETERS, PER_PERSON_NAMES_F, PO_GA_ORG_ASSIGNMENTS, PO_HEADER_ID, PO_LINE_ID, PO_LINE_TYPES_B, PO_LINES_ALL, POZ_SUPPLIER_SITES_ALL_M, POZ_SUPPLIERS
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 175.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : suppliers, employees
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
select count( distinct segment1) from (
SELECT
  ppnf.name_type
, poha.segment1
, poha.type_lookup_code
, haot.name     AS prc_bu_id
, hp.party_name AS vendor_name
, pla.line_num
, plt.line_type_code
, esi.item_number
, pla.quantity pla_quantity
, pla.uom_code
, pla.unit_price
, apt.name payment_terms
, ppnf.last_name ||
  ', '           ||
    ppnf.first_name "Buyer Name"
, poha.document_status
, pss.vendor_site_code
, poha.currency_code
, poha.comments po_desc
, poha.note_to_vendor
, poha.note_to_receiver
, haot1.name          AS org_req_bu_id
, haot1.name          AS org_billto_bu_id
, hrla1.location_name AS org_bill_to_location_id
, pla.allow_price_override_flag
, pgoa.enabled_flag
, poha.po_header_id
, pla.po_line_id
, pgoa.po_header_id org_po_header_id
FROM
  po_headers_all             poha
, hr_organization_units_f_tl haot
, poz_suppliers              ps
, hz_parties                 hp
, po_lines_all               pla
,
   --hz_party_sites             hps,
   ap_terms_tl               apt
, per_person_names_f         ppnf
, poz_supplier_sites_all_m   pss
, egp_system_items_b         esi
, po_line_types_b            plt
, po_ga_org_assignments      pgoa
, hr_locations_all           hrla1
, hr_organization_units_f_tl haot1
, inv_org_parameters         iop
WHERE
  1                         = 1
  AND haot.organization_id(+)  = poha.billto_bu_id
  AND haot.organization_id(+)  = poha.prc_bu_id
  AND ps.vendor_id(+)          = poha.vendor_id
  AND ps.party_id           = hp.party_id(+)
  AND poha.document_status <> 'CLOSED'
  AND poha.document_status <> 'CANCELED'
  AND pla.po_header_id      = poha.po_header_id
  --AND hp.party_id = hps.party_id
  AND apt.term_id(+)           = poha.terms_id
  AND ppnf.person_id(+)        = poha.agent_id
  AND ppnf.name_type (+)       = 'GLOBAL'
  AND pss.vendor_site_id    = poha.vendor_site_id
  AND esi.inventory_item_id(+) = pla.item_id
  AND plt.line_type_id(+)      = pla.line_type_id
  AND poha.type_lookup_code = 'BLANKET'
  AND pgoa.po_header_id(+)     = poha.po_header_id
  AND haot1.organization_id(+) = pgoa.billto_bu_id
  AND haot1.organization_id(+) = pgoa.prc_bu_id
  AND haot1.organization_id(+) = pgoa.req_bu_id
  AND hrla1.location_id(+)     = pgoa.bill_to_location_id
  AND iop.organization_code = 'IMO'
  AND iop.organization_id   = esi.organization_id
  --    AND type_lookup_code = 'BLANKET'
  -- and poha.creation_date >= sysdate-1
ORDER BY
  poha.segment1
, pla.line_num

)