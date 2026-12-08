-- ============================================================
-- REPORT  : Suppliers (customers)
-- MODULE  : 02_order-to-cash / customers
-- TABLES  : HZ_CONTACT_POINTS, HZ_PARTIES, HZ_RELATIONSHIPS, POZ_SUPPLIERS_V
-- PARAMS  : :P_FROM_DATE, :P_TO_DATE
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 828.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : suppliers
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
select
  Case when psv.creation_date > :P_FROM_DATE then 'Create' else 'Update' end as Actions
, null as Address
, null as AlternateEmail
, null as Department
, Fax.PHONE_NUMBER as Fax
, null as LocaleId
, SupplierPhone.PHONE_NUMBER as MobilePhone
, null as Notes
, null as "Prefix"
, null as Title
, null as VendorContactId
, null as VendorContactTypeId
, null as VendorPk
, psv.VENDOR_ID Supplier_vendor_id
from
  hz_parties        hp_contact
, hz_parties        hp
, HZ_CONTACT_POINTS SupplierPhone
, HZ_CONTACT_POINTS        Fax
, POZ_SUPPLIERS_V psv
, HZ_RELATIONSHIPS         Relationship

where
  1                                       =1
  AND hp_contact.party_id(+)              = hp.preferred_contact_person_id
  and SupplierPhone.OWNER_TABLE_ID(+)               = Relationship.SUBJECT_ID
  and SupplierPhone.RELATIONSHIP_ID(+)              = Relationship.RELATIONSHIP_ID
  AND SupplierPhone.OWNER_TABLE_NAME(+)   = 'HZ_PARTY'
  AND SupplierPhone.STATUS(+)             = 'A'
  AND SupplierPhone.CONTACT_POINT_TYPE(+) = 'PHONE'
  AND SupplierPhone.PHONE_LINE_TYPE (+)   = 'GEN'
    and Relationship.OBJECT_ID             = psv.party_id
	  AND Fax.OWNER_TABLE_NAME(+)               = 'HZ_PARTIES'
  and Fax.OWNER_TABLE_ID(+)                 = Relationship.SUBJECT_ID
  and Fax.RELATIONSHIP_ID(+)                = Relationship.RELATIONSHIP_ID
  and Fax.CONTACT_POINT_TYPE(+)             = 'PHONE'
  and Fax.PHONE_LINE_TYPE(+)                = 'FAX'
  and Fax.STATUS(+)                         = 'A'
  and psv.LAST_UPDATE_DATE BETWEEN :P_FROM_DATE AND :P_TO_DATE