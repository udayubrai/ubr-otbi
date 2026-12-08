-- ============================================================
-- REPORT  : Accounting (suppliers)
-- MODULE  : 03_procure-to-pay / suppliers
-- TABLES  : HZ_LOCATIONS, POZ_SUPPLIER_SITES_ALL_M, POZ_SUPPLIERS
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 842.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : accounting
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
select distinct
  hl.address1        as Address1
, hl.address2        as Address2
, hl.address3        as Address3
, hl.City            as City
, null               as Country
, null               as County
, null               as Email
, null               as FirstName
, null               as LastName
, null               as Phone
, hl.Postal_Code     as PostalCode
, null               as "State"
, null               as EdiOnBoardingStatusId
, null               as "Size"
, null               as Code
, null               as Description
, null               as "Type"
, null               as OnBoardingStatusId
, null               as VendorCategoryId
, pv.vendor_id       as Supplier_vendor_id
, ste.VENDOR_SITE_ID AS VENDOR_SITE_ID
, PV.segment1 as vendornum
from
  poz_supplier_sites_all_m ste
, hz_locations             hl
, poz_suppliers            pv
where
  1                  =1
  AND hl.location_id = ste.location_id
  and ste.vendor_id  = pv.vendor_id