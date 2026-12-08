-- ============================================================
-- REPORT  : Banks Suppliers (payables)
-- MODULE  : 03_procure-to-pay / payables
-- TABLES  : CE_BANK_BRANCHES_V, FND_TERRITORIES_VL, HZ_PARTY_SITES, IBY_ACCOUNT_OWNERS, IBY_EXT_BANK_ACCOUNTS, IBY_EXTERNAL_PAYEES_ALL, IBY_PMT_INSTR_USES_ALL, POZ_SUPPLIER_ADDRESS_V, POZ_SUPPLIER_SITES_ALL_M, POZ_SUPPLIERS_V
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : SN_Supplier_extract.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : banks, suppliers
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
  asp.segment1 vendor_num
  , asp.vendor_name
  , asa.vendor_site_code
  , cbbv.bank_name
  , cbbv.bank_number
  , cbbv.bank_branch_name
  , cbbv.branch_number
  , ieb.bank_account_num
  , ieb.iban
  , SupplierAddress.ADDRESS1
  , SupplierAddress.POSTAL_CODE
  , SupplierAddress.PARTY_SITE_NAME Address_Name
  , Territory.TERRITORY_SHORT_NAME Country
FROM
  iby_pmt_instr_uses_all instrument
  , iby_account_owners owners
  , iby_external_payees_all payees
  , iby_ext_bank_accounts ieb
  , POZ_SUPPLIER_SITES_ALL_M ASA
  , HZ_PARTY_SITES PartySiteF
  , poz_suppliers_v asp
  , ce_bank_branches_v cbbv
  , POZ_SUPPLIER_ADDRESS_V SupplierAddress
  , FND_TERRITORIES_VL Territory
WHERE
  1                            =1
AND owners.primary_flag        = 'Y'
AND owners.ext_bank_account_id = ieb.ext_bank_account_id
AND owners.ext_bank_account_id = instrument.instrument_id
AND payees.ext_payee_id        = instrument.ext_pmt_party_id
AND payees.payee_party_id      = owners.account_owner_party_id
AND payees.supplier_site_id    = asa.vendor_site_id
AND asa.vendor_id              = asp.vendor_id
AND cbbv.branch_party_id( +)   = ieb.branch_id
AND asa.PARTY_SITE_ID            = PartySiteF.PARTY_SITE_ID
AND PartySiteF.PARTY_SITE_ID   = SupplierAddress.PARTY_SITE_ID
AND SupplierAddress.COUNTRY    = Territory.TERRITORY_CODE(+)
order by
  1,3