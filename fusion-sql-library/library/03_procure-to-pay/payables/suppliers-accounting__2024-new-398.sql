-- ============================================================
-- REPORT  : Suppliers Accounting (payables)
-- MODULE  : 03_procure-to-pay / payables
-- TABLES  : AP_TERMS_TL, GL_CODE_COMBINATIONS, GL_LEGAL_ENTITIES_BSVS, HR_OPERATING_UNITS, IBY_EXT_PARTY_PMT_MTHDS, IBY_EXTERNAL_PAYEES_ALL, POZ_SITE_ASSIGNMENTS_ALL_M, POZ_SUPPLIER_SITES_V, POZ_SUPPLIERS_V, XLE_ENTITY_PROFILES
-- PARAMS  : :SUPPLIERNAME
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 398.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : suppliers, accounting
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
7SELECT
  legEnt.name LE_NAME
  , hou.name BU_Name
  ,psv.vendor_name
  , pssv.vendor_site_code
  ,pssv.TERMS_DATE_BASIS
  ,apttl.NAME terms_name
  ,ibeppm.payment_method_code
  , gcc.segment1||'.'||gcc.segment2||'.'||gcc.segment3||'.'||gcc.segment4||'.'||gcc.segment5||'.'||gcc.segment6||'.'||gcc.segment7||'.'||gcc.segment8 liability_distribution
FROM
  xle_entity_profiles legEnt
  , hr_operating_units hou
  , GL_LEGAL_ENTITIES_BSVS glev
  , poz_suppliers_v psv
  , poz_supplier_sites_v pssv
  , poz_site_assignments_all_m psaam
  , ap_terms_tl apttl
  , gl_code_combinations gcc
  , iby_external_payees_all ibep
  , iby_ext_party_pmt_mthds ibeppm
WHERE
  1                                 =1
and hou.DEFAULT_LEGAL_CONTEXT_ID(+) = legEnt.LEGAL_ENTITY_ID
AND glev.legal_entity_id            = legEnt.legal_entity_id
  -- AND glev.FLEX_SEGMENT_VALUE IN ( select regexp_substr(:Company_code,'[^,]+', 1, level)
  -- from dual
  -- connect by level <= regexp_count(:Company_code,'[^,]+'))
AND psv.vendor_id              = pssv.vendor_id
AND psaam.vendor_site_id       = pssv.vendor_site_id
AND gcc.code_combination_id(+) = psaam.accts_pay_code_combination_id
AND apttl.term_id              =pssv.terms_id
AND apttl.LANGUAGE             ='US'
AND psv.party_id               = ibep.payee_party_id
AND ibeppm.ext_pmt_party_id    = ibep.ext_payee_id
AND ibep.supplier_site_id      = pssv.vendor_site_id
  -- AND ibeppm.primary_flag = 'Y'
  -- AND pssv.purchasing_site_flag ='Y'
  -- AND pssv.primary_pay_site_flag ='Y'
AND pssv.prc_bu_id = hou.organization_id
  -- AND psv.vendor_name IN ( select regexp_substr(:SupplierName,'[^,]+', 1, level)
  -- from dual
  -- connect by level <= regexp_count(:SupplierName,'[^,]+'))
AND psv.vendor_name IN (:SupplierName)