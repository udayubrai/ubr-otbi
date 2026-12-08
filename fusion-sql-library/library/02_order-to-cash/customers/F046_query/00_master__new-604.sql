-- ============================================================
-- REPORT  : Query (customers)
-- MODULE  : 02_order-to-cash / customers
-- TABLES  : HZ_CONTACT_POINTS, HZ_RELATIONSHIP_TYPES, HZ_RELATIONSHIPS
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 604.sql (last saved 2025-07-28)
-- FAMILY  : F046 (master)
-- TAGS    : query
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================

SELECT distinct
  -- ContactPoint.CONTACT_POINT_ID
-- , ContactPoint.CONTACT_POINT_TYPE
 ContactPoint.OWNER_TABLE_ID
, ContactPoint.RELATIONSHIP_ID
, RelationshipType.RELATIONSHIP_TYPE_ID
, RelationshipType.ROLE
, PHONE_AREA_CODE          MOBILE_AREA_CODE
, PHONE_COUNTRY_CODE       MOBILE_COUNTRY_CODE
, RAW_PHONE_NUMBER         Unformatted_Mobile_Phone_Number
, PHONE_NUMBER             MOBILE_NUMBER
, CONTACT_POINT_PURPOSE    MOBILE_CONTACT_POINT_PURPOSE
, PRIMARY_BY_PURPOSE       MOBILE_PRIMARY_BY_PURPOSE
, PHONE_EXTENSION          MOBILE_EXTENSION
, NULL                  AS Unformatted_Phone_Number
, NULL                  AS PHONE_AREA_CODE
, null                  as PHONE_NUMBER
, NULL                  AS PHONE_EXTENSION
, NULL                  AS PRIMARY_BY_PURPOSE
, NULL                  AS CONTACT_POINT_PURPOSE
, NULL                  AS PHONE_COUNTRY_CODE
, EMail_Address
, PRIMARY_FLAG    EMail_PRIMARY_FLAG
, NULL         AS EMail_PRIMARY_BY_PURPOSE
, URL
, null as URL_PRIMARY_FLAG
, null as URL_PRIMARY_BY_PURPOSE
    FROM
      HZ_CONTACT_POINTS     ContactPoint
    , HZ_RELATIONSHIPS      Relationship
    , HZ_RELATIONSHIP_TYPES RelationshipType
    WHERE
      (
        (
          ContactPoint.OWNER_TABLE_ID        = Relationship.SUBJECT_ID
          AND ContactPoint.RELATIONSHIP_ID   = Relationship.RELATIONSHIP_ID
          AND Relationship.RELATIONSHIP_TYPE = RelationshipType.RELATIONSHIP_TYPE(+)
          AND Relationship.OBJECT_TYPE       = RelationshipType.OBJECT_TYPE(+)
          AND Relationship.RELATIONSHIP_CODE = RelationshipType.FORWARD_REL_CODE(+)
          AND Relationship.SUBJECT_TYPE      = RelationshipType.SUBJECT_TYPE(+)
          and ContactPoint.STATUS            = 'A'
        )
        AND
        (
          (
            1=1
          )
        )
      )
      AND
      (
        (
          (
            ContactPoint.OWNER_TABLE_NAME = 'HZ_PARTIES'
          )
          AND
          (
            ContactPoint.RELATIONSHIP_ID IS NOT NULL
          )
        )
      )
  