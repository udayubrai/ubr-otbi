-- ============================================================
-- REPORT  : Query (suppliers)
-- MODULE  : 03_procure-to-pay / suppliers
-- TABLES  : HZ_PARTIES, HZ_PARTY_SITES, POZ_ALL_SUPPLIER_CONTACTS_V, POZ_SUPP_SITES_CONTACTS_V, POZ_SUPPLIER_CONTACTS, POZ_SUPPLIERS
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 859.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : query
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
  Party.*
FROM
  POZ_SUPP_SITES_CONTACTS_V   SupplierFactLessFact
, POZ_ALL_SUPPLIER_CONTACTS_V AllSupplierContacts
, POZ_SUPPLIER_CONTACTS       SuppAddrContacts
, POZ_SUPPLIERS               Supplier
, HZ_PARTIES                  Party
, HZ_PARTY_SITES              PartySite
WHERE
  1                                      =1
  AND SupplierFactLessFact.SUPP_PARTY_ID = AllSupplierContacts.SUP_PARTY_ID
  AND Supplier.PARTY_ID                  = Party.PARTY_ID
  AND Supplier.VENDOR_ID                 = SupplierFactLessFact.VENDOR_ID
AND SupplierFactLessFact.PARTY_SITE_ID   = PartySite.PARTY_SITE_ID
  and AllSupplierContacts.PER_PARTY_ID   = SuppAddrContacts.PER_PARTY_ID(+)
  AND SuppAddrContacts.ORG_PARTY_SITE_ID = PartySite.PARTY_SITE_ID(+)
    and Party.PARTY_NAME                   = 'Carpenters Manufactory Limited'