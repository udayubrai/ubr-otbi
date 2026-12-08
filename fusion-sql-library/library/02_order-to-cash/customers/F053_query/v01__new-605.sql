-- ============================================================
-- REPORT  : Query (customers)
-- MODULE  : 02_order-to-cash / customers
-- TABLES  : HZ_CUST_ACCOUNT_ROLES, HZ_ORG_CONTACTS, HZ_PARTIES, HZ_RELATIONSHIPS
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 605.sql (last saved 2025-07-28)
-- FAMILY  : F053 (variant)
-- TAGS    : query
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
      ContactPersonParty.PARTY_ID CONTACT_PERSON_ID
    , ContactPersonParty.PERSON_FIRST_NAME
    , ContactPersonParty.PERSON_MIDDLE_NAME
    , ContactPersonParty.PERSON_LAST_NAME
    , ContactPersonParty.PERSON_PRE_NAME_ADJUNCT
    , ContactPersonParty.PRIMARY_PHONE_EXTENSION
    , ContactPersonParty.PRIMARY_PHONE_NUMBER
    , ContactPersonParty.PERSON_NAME_SUFFIX
    , ContactPersonParty.PERSON_LAST_NAME_PREFIX
    , ContactPersonParty.PERSON_PREVIOUS_LAST_NAME
    , ContactPersonParty.PERSON_ACADEMIC_TITLE
    , ContactPersonParty.PERSON_TITLE
    , ContactPersonParty.SALUTATION
	, ContactPersonParty.STATUS
	, ContactPersonParty.EMAIL_ADDRESS
	, ContactPersonParty.PRIMARY_PHONE_LINE_TYPE
	, ContactPersonParty.PRIMARY_PHONE_COUNTRY_CODE
	, ContactPersonParty.PRIMARY_PHONE_AREA_CODE
    , CustomerAccountContact.CUST_ACCOUNT_ROLE_ID
    , CustomerAccountContact.CUST_ACCT_SITE_ID
    , CustomerAccountContact.ORIG_SYSTEM_REFERENCE
    , OrganizationContact.CONTACT_NUMBER
    , OrganizationContact.JOB_TITLE_CODE
    , OrganizationContact.ORG_CONTACT_ID
    , Relationship.RELATIONSHIP_ID
    , CustomerAccountContact.PRIMARY_FLAG
    , CustomerAccountContact.ROLE_TYPE
    FROM
      HZ_CUST_ACCOUNT_ROLES CustomerAccountContact
    , HZ_PARTIES            ContactPersonParty
    , HZ_RELATIONSHIPS      Relationship
    , HZ_ORG_CONTACTS       OrganizationContact
    WHERE
      (
        (
          CustomerAccountContact.CONTACT_PERSON_ID   = ContactPersonParty.PARTY_ID
          AND CustomerAccountContact.RELATIONSHIP_ID = Relationship.RELATIONSHIP_ID(+)
          AND Relationship.RELATIONSHIP_ID           = OrganizationContact.PARTY_RELATIONSHIP_ID(+)
        )
        AND
        (
          (
            1=1
          )
          AND
          (
            1=1
          )
        )
      )
      AND
      (
        (
          (
            (
              Relationship.DIRECTION_CODE = 'P'
            )
            AND
            (
              Relationship.END_DATE >= trunc(sysdate)
            )
            AND
            (
              Relationship.START_DATE <= trunc(sysdate)
            )
          )
        )
        AND
        (
          (
            (
              CustomerAccountContact.STATUS = 'A'
            )
          )
        )
      )