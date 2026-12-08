-- ============================================================
-- REPORT  : Suppliers Employees (purchasing)
-- MODULE  : 03_procure-to-pay / purchasing
-- TABLES  : HR_LOCATIONS_ALL, HR_ORGANIZATION_UNITS, HZ_PARTIES, PER_PERSON_NAMES_F, PO_DISTRIBUTIONS_ALL, PO_HEADERS_ALL, PO_LINE_LOCATIONS_ALL, PO_LINES_ALL, POZ_ALL_SUPPLIER_CONTACTS_V, POZ_SUPPLIER_SITES_ALL_M, POZ_SUPPLIERS, XLE_ENTITY_PROFILES
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 894.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : suppliers, employees
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
  hz.party_name        AS supplier_name
, xlp.name             AS soldto_legal_entity
, hr.name              AS procument_bu
, hr1.name             AS req_bu_name
, hr2.name             AS billto_bu_name
, hla.location_name    AS ship_to_location
, hla1.location_name   AS bill_to_location
, poz.vendor_site_code AS supplier_site
, pp.first_name||
    pp.last_name                           AS buyer
, ph.document_status                       AS "status"
, ph.segment1                              AS "order"
, TO_CHAR((ph.creation_date),'dd-mm-yyyy') AS creation_date
, pa.name                                  AS supplier_contact
, pl.line_status
, pl.item_description AS type_description
, pl. unit_price      AS unit_of_measure
, pl.quantity
, pl.item_id AS item
FROM
  po_headers_all              ph
, poz_suppliers               ps
, hz_parties                  hz
, xle_entity_profiles         xlp
, hr_organization_units       hr
, hr_organization_units       hr1
, hr_organization_units       hr2
, hr_locations_all            hla
, hr_locations_all            hla1
, poz_supplier_sites_all_m    poz
, per_person_names_f          pp
, poz_all_supplier_contacts_v pa
, po_lines_all                pl
, po_line_locations_all       pll
, po_distributions_all        pd
WHERE
  ph. vendor_id               = ps.vendor_id
  AND ps.party_id             = hz.party_id
  AND ph.soldto_le_id         =xlp.legal_entity_id
  AND ph.prc_bu_id            = hr.organization_id
  AND ph.segment1             ='110'
  AND ph.req_bu_id            =hr1.organization_id
  AND ph.billto_bu_id         =hr2.organization_id
  AND ph.ship_to_location_id  =hla.location_id
  AND ph.bill_to_location_id  =hla1.location_id
  AND ph.vendor_site_id       =poz.vendor_site_id
  AND ph.agent_id             =pp.person_id
  AND pp.name_type            ='GLOBAL'
  AND pa.sup_party_id         =ps.party_id
  AND ph.po_header_id         =pl.po_header_id
  AND pl.po_line_id           =pll.po_line_id
  AND pll.LINE_LOCATION_ID =pd.LINE_LOCATION_ID