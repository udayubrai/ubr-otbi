-- ============================================================
-- REPORT  : Accounting (suppliers)
-- MODULE  : 03_procure-to-pay / suppliers
-- TABLES  : HZ_LOCATIONS, HZ_PARTY_SITES, POZ_ALL_SUPPLIER_CONTACTS_V, POZ_SUPP_SITES_CONTACTS_V, POZ_SUPPLIER_CONTACTS, POZ_SUPPLIER_SITES_ALL_M, POZ_SUPPLIERS
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 761.sql (last saved 2025-07-28)
-- FAMILY  : F331 (master)
-- TAGS    : accounting
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
-- 300000003131988
with contact AS
     (
            SELECT
                   AllSupplierContacts.SUP_PARTY_ID
                 , AllSupplierContacts.PER_PARTY_ID
                 , AllSupplierContacts.PERSON_FIRST_NAME
                 , AllSupplierContacts.PERSON_LAST_NAME
                 , AllSupplierContacts.EMAIL_ADDRESS
                 , AllSupplierContacts.PHONE_NUMBER
                 , AllSupplierContacts.PHONE_COUNTRY_CODE
                 , AllSupplierContacts.PHONE_AREA_CODE
                   -- , AllSupplierContacts.PHONE_EXTENSION
                   -- , AllSupplierContacts.EMAIL_ADDRESS
                 , SuppAddrContacts.INACTIVE_DATE AS INACTIVE_DATE2
                 , PartySite.PARTY_SITE_ID        AS PARTY_SITE_ID3
                 , SupplierFactLessFact.VENDOR_ID
                 , SupplierFactLessFact.VENDOR_SITE_ID
            FROM
                   POZ_ALL_SUPPLIER_CONTACTS_V AllSupplierContacts
                 , POZ_SUPPLIER_CONTACTS       SuppAddrContacts
                 , HZ_PARTY_SITES              PartySite
                 , POZ_SUPP_SITES_CONTACTS_V   SupplierFactLessFact
            WHERE
                   AllSupplierContacts.PER_PARTY_ID         = SuppAddrContacts.PER_PARTY_ID(+)
                   AND SuppAddrContacts.ORG_PARTY_SITE_ID   = PartySite.PARTY_SITE_ID(+)
                   AND AllSupplierContacts.SUP_PARTY_ID     = SupplierFactLessFact.SUPP_PARTY_ID (+)
                   AND AllSupplierContacts.PER_PARTY_ID     = SupplierFactLessFact.PERSON_PARTY_ID(+)
                   AND SuppAddrContacts.INACTIVE_DATE IS NULL
     )
select *
from
       (
              select distinct
                     hl.address1           as Address1
                   , hl.address2           as Address2
                   , hl.address3           as Address3
                   , hl.City               as City
                   , hl.country            as Country
                   , hl.county             as County
                   , PSC.EMAIL_ADDRESS     as Email
                   , PSC.PERSON_FIRST_NAME as FirstName
                   , PSC.PERSON_LAST_NAME  as LastName
                   , PSC.PHONE_COUNTRY_CODE     ||
                            PSC.PHONE_AREA_CODE ||
                            PSC.PHONE_NUMBER as Phone
                   , hl.Postal_Code          as PostalCode
                   , HL.STATE                as State
                   , null                    as EdiOnBoardingStatusId
                   , null                    as "Size"
                   , null                    as Code
                   , null                    as Description
                   , null                    as "Type"
                   , null                    as OnBoardingStatusId
                   , null                    as VendorCategoryId
                   , pv.vendor_id            as Supplier_vendor_id
                   , ste.VENDOR_SITE_ID      AS VENDOR_SITE_ID
                   , ste.VENDOR_SITE_CODE    as VENDOR_SITE_CODE
                   , PV.segment1             as vendornum
                   ,'INTEGRATION'               INTEGRATION_TYPE
              from
                     poz_supplier_sites_all_m ste
                   , hz_locations             hl
                   , poz_suppliers            pv
                   , contact                  PSC
              where
                     1                      =1
                     AND hl.location_id     = ste.location_id
                     and ste.vendor_id      = pv.vendor_id
                     and ste.VENDOR_SITE_ID = psc.VENDOR_SITE_ID
					 and pv.vendor_id=300000003131988
              -- AND ste.INACTIVE_DATE is NOT null
              -- and pv.segment1        ='11837'
              UNION ALL
              select distinct
                     hl.address1           as Address1
                   , hl.address2           as Address2
                   , hl.address3           as Address3
                   , hl.City               as City
                   , hl.country            as Country
                   , hl.county             as County
                   , PSC.EMAIL_ADDRESS     as Email
                   , PSC.PERSON_FIRST_NAME as FirstName
                   , PSC.PERSON_LAST_NAME  as LastName
                   , PSC.PHONE_COUNTRY_CODE     ||
                            PSC.PHONE_AREA_CODE ||
                            PSC.PHONE_NUMBER as Phone
                   , hl.Postal_Code          as PostalCode
                   , HL.STATE                as State
                   , null                    as EdiOnBoardingStatusId
                   , null                    as "Size"
                   , null                    as Code
                   , null                    as Description
                   , null                    as "Type"
                   , null                    as OnBoardingStatusId
                   , null                    as VendorCategoryId
                   , pv.vendor_id            as Supplier_vendor_id
                   , ste.VENDOR_SITE_ID      AS VENDOR_SITE_ID
                   , ste.VENDOR_SITE_CODE    as VENDOR_SITE_CODE
                   , PV.segment1             as vendornum
                   , 'CONVERSION'               INTEGRATION_TYPE
              from
                     poz_supplier_sites_all_m ste
                   , hz_locations             hl
                   , poz_suppliers            pv
                   , contact                  PSC
              where
                     1                           =1
                     AND hl.location_id         = ste.location_id
                     and ste.vendor_id           = pv.vendor_id
                     and ste.VENDOR_SITE_ID      = psc.VENDOR_SITE_ID(+)
                     AND ste.INACTIVE_DATE is null
					 and pv.vendor_id=300000003131988
                     -- and pv.segment1        ='11837'
       )
-- where
       -- INTEGRATION_TYPE IN (:P_INTEGRATION_TYPE)