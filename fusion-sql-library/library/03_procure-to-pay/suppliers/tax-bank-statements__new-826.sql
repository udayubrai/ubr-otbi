-- ============================================================
-- REPORT  : Tax Bank Statements (suppliers)
-- MODULE  : 03_procure-to-pay / suppliers
-- TABLES  : HZ_ORGANIZATION_PROFILES, HZ_PARTIES, HZ_PARTY_SITES, POZ_SUPPLIERS, POZ_SUPPLIERS_PII
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 826.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : tax, bank-statements
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
select
  hp.party_name                    Vendor_Name
, ps.segment1                      supplier_number
, ps.vendor_type_lookup_Code       supplier_type
, ps.organization_type_lookup_code Tax_Organization_Type
, ps.business_relationship
, hop.DUNS_NUMBER_C DUNS_NUMBER
, ps.customer_num
, ps.standard_industry_class sic
, hop.party_number           Registry_id
, hop.year_established
, hop.mission_statement
, psp.INCOME_TAX_ID   Taxpayer_ID
, hps.PARTY_SITE_NAME Address_Name
, hp.address1
, hp.address2
, hp.city
, hp.state
, hp.county
, hp_contact.person_last_name||
    ’
, ‘                                   ||
    hp_contact.PERSON_PRE_NAME_ADJUNCT||
    ’ ‘                               ||
    hp_contact.person_first_name Contact_Person
from
  poz_suppliers            ps
, hz_parties               hp
, hz_organization_profiles hop
, POZ_SUPPLIERS_PII        psp
, hz_party_sites           hps
, hz_parties               hp_contact
where
  hp.party_id                = ps.party_id
  AND hop.party_id           = ps.party_id
  AND psp.vendor_id(+)       = ps.vendor_id
  AND hps.party_site_id(+)   = hp.iden_addr_party_site_id
  AND hp_contact.party_id(+) = hp.preferred_contact_person_id
  and hp.party_name          = ‘ABC’