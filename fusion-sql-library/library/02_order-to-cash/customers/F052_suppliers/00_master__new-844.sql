-- ============================================================
-- REPORT  : Suppliers (customers)
-- MODULE  : 02_order-to-cash / customers
-- TABLES  : HZ_CONTACT_POINTS, HZ_RELATIONSHIPS, POZ_SUPPLIERS_V
-- PARAMS  : :P_FROM_DATE, :P_TO_DATE
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 844.sql (last saved 2025-07-28)
-- FAMILY  : F052 (master)
-- TAGS    : suppliers
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT DISTINCT
  CASE
    WHEN psv.creation_date > :P_FROM_DATE
      THEN 'Create'
      ELSE 'Update'
  END                 AS Actions
, Email.EMAIL_ADDRESS AS Address
, NULL                AS AlternateEmail
, NULL                AS Department
, FAX.PHONE_EXTENSION            ||
    SupplierPhone.PHONE_AREA_CODE||
    Fax.PHONE_NUMBER AS Fax
, NULL               AS LocaleId
, SupplierPhone.PHONE_EXTENSION  ||
    SupplierPhone.PHONE_AREA_CODE||
    SupplierPhone.PHONE_NUMBER AS MobilePhone
, NULL                         AS Notes
, NULL                         AS "Prefix"
, NULL                         AS Title
, NULL                         AS VendorContactId
, NULL                         AS VendorContactTypeId
, NULL                         AS VendorPk
, psv.VENDOR_ID                   Supplier_vendor_id
FROM
  -- hz_parties        hp_contact
  -- , hz_parties        hp
  HZ_CONTACT_POINTS SupplierPhone
, HZ_CONTACT_POINTS Fax
, HZ_CONTACT_POINTS Email
, POZ_SUPPLIERS_V   psv
, HZ_RELATIONSHIPS  Relationship
, HZ_RELATIONSHIPS  Relationship2
, HZ_RELATIONSHIPS  Relationship3
WHERE
  1 =1
  -- AND hp_contact.party_id(+)              = hp.preferred_contact_person_id
  AND SupplierPhone.OWNER_TABLE_ID(+)     = Relationship.SUBJECT_ID
  AND SupplierPhone.RELATIONSHIP_ID(+)    = Relationship.RELATIONSHIP_ID
  AND SupplierPhone.OWNER_TABLE_NAME(+)   = 'HZ_PARTY'
  AND SupplierPhone.STATUS(+)             = 'A'
  AND SupplierPhone.CONTACT_POINT_TYPE(+) = 'PHONE'
  AND SupplierPhone.PHONE_LINE_TYPE (+)   = 'MOBILE'
  AND Relationship.OBJECT_ID              = psv.party_id
  AND Relationship2.OBJECT_ID             = psv.party_id
  AND Fax.OWNER_TABLE_NAME(+)             = 'HZ_PARTIES'
  AND Fax.OWNER_TABLE_ID(+)               = Relationship2.SUBJECT_ID
  AND Fax.RELATIONSHIP_ID(+)              = Relationship2.RELATIONSHIP_ID
  AND Fax.CONTACT_POINT_TYPE(+)           = 'PHONE'
  AND Fax.PHONE_LINE_TYPE(+)              = 'FAX'
  AND Fax.STATUS(+)                       = 'A'
  AND Relationship3.OBJECT_ID             = psv.party_id
  AND Email.OWNER_TABLE_NAME(+)           = 'HZ_PARTIES'
  AND Email.OWNER_TABLE_ID(+)             = Relationship3.SUBJECT_ID
  AND Email.RELATIONSHIP_ID(+)            = Relationship3.RELATIONSHIP_ID
  AND Email.CONTACT_POINT_TYPE(+)         = 'EMAIL'
  -- and Fax.PHONE_LINE_TYPE(+)              = 'FAX'
  AND Email.STATUS(+) = 'A'
  AND psv.LAST_UPDATE_DATE BETWEEN :P_FROM_DATE AND :P_TO_DATE
  -- AND psv.VENDOR_ID=300000013503161