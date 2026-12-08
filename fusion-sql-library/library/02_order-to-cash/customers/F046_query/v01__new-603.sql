-- ============================================================
-- REPORT  : Query (customers)
-- MODULE  : 02_order-to-cash / customers
-- TABLES  : HZ_CONTACT_POINTS, HZ_RELATIONSHIP_TYPES, HZ_RELATIONSHIPS
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 603.sql (last saved 2025-07-28)
-- FAMILY  : F046 (variant)
-- TAGS    : query
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
  ContactPoint.CONTACT_POINT_ID
, ContactPoint.CONTACT_POINT_TYPE
, ContactPoint.OWNER_TABLE_ID
, ContactPoint.RELATIONSHIP_ID
, RelationshipType.RELATIONSHIP_TYPE_ID
, RelationshipType.ROLE
, PHONE_AREA_CODE
, RAW_PHONE_NUMBER
FROM
  HZ_CONTACT_POINTS     ContactPoint
, HZ_RELATIONSHIPS      Relationship
, HZ_RELATIONSHIP_TYPES RelationshipType
WHERE
  ContactPoint.OWNER_TABLE_ID                = Relationship.SUBJECT_ID
  AND ContactPoint.RELATIONSHIP_ID           = Relationship.RELATIONSHIP_ID
  AND Relationship.RELATIONSHIP_TYPE         = RelationshipType.RELATIONSHIP_TYPE(+)
  AND Relationship.OBJECT_TYPE               = RelationshipType.OBJECT_TYPE(+)
  AND Relationship.RELATIONSHIP_CODE         = RelationshipType.FORWARD_REL_CODE(+)
  AND Relationship.SUBJECT_TYPE              = RelationshipType.SUBJECT_TYPE(+)
  AND ContactPoint.STATUS                    = 'A'
  AND ContactPoint.OWNER_TABLE_NAME          = 'HZ_PARTIES'
  AND ContactPoint.RELATIONSHIP_ID IS NOT NULL
  AND CONTACT_POINT_TYPE                     = 'PHONE'