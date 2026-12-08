-- ============================================================
-- REPORT  : Accounting (suppliers)
-- MODULE  : 03_procure-to-pay / suppliers
-- TABLES  : HZ_PARTIES, POZ_SUPPLIER_SITES_ALL_M, POZ_SUPPLIERS
-- PARAMS  : :P_FROM_DATE, :P_TO_DATE
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 839.sql (last saved 2025-07-28)
-- FAMILY  : F332 (variant)
-- TAGS    : accounting
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
select
  null as Organization
, null as SelectedBusinessUnit
, null as "User"
, Case
    when pv.creation_date > :P_FROM_DATE
      then 'Create'
      else 'Update'
  end  as Actions
, null as Active
, null as CompanyAddress
,   hp.party_name||
  '-'          ||
    pss.vendor_site_code   as CompanyName
, null                   as EdiOnBoardingStatusId
, null                   as Extended
, null                   as OnBoardingStatusId
, null                   as ProfileId
, null                   as VanProviderId
, null                   as VendorCategoryId
, null                   as VendorContact
,  pv.segment1||
  '-'          ||
    pss.vendor_site_code            as VendorId
, null                   as VendorOnBoardStrategyId
, null                   as VendorOrgCreated
, null                   as VendorPerformanceGroupId
, pss.vendor_id             Supplier_vendor_id
from
  poz_suppliers            pv
, hz_parties               hp
, poz_supplier_sites_all_m pss
where
  1                 =1
  AND pss.vendor_id = pv.vendor_id
  AND pv.party_id   = hp.party_id
  and pv.LAST_UPDATE_DATE BETWEEN :P_FROM_DATE AND :P_TO_DATE