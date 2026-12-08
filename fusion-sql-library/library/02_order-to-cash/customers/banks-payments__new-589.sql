-- ============================================================
-- REPORT  : Banks Payments (customers)
-- MODULE  : 02_order-to-cash / customers
-- TABLES  : FND_SETID_SETS_VL, HZ_CONTACT_POINTS, HZ_CUST_ACCOUNT_ROLES, HZ_CUST_ACCT_SITES_ALL, HZ_CUST_SITE_USES_ALL, HZ_ORG_CONTACTS, HZ_ORGANIZATION_PROFILES, HZ_PARTIES, HZ_PARTY_SITES, HZ_RELATIONSHIP_TYPES, HZ_RELATIONSHIPS, IBY_EXT_BANK_ACCOUNTS, IBY_EXTERNAL_PAYERS_ALL, IBY_PMT_INSTR_USES_ALL
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 589.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : banks, payments
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
WITH SAWITH0 AS
  (
    select
      T2398270.C69081989  as c2
    , T2398270.C141980689 as c3
    , T2398270.C268922336 as c4
    , T2398270.C94650857  as c5
    , T2398270.C42136419  as c7
    , T2398270.C318910879 as c8
    , T2398270.C251308692 as c9
    , T2398270.C228870017 as c12
    , T2398270.C486150724 as c14
    , T2398270.C283714943 as c15
    , T2398270.C441813341 as c16
    , T2398270.C363591032 as c17
    from
      (
        SELECT
          V131818700.ACCOUNT_NUMBER            AS C69081989
        , V163247373.BANK_ACCOUNT_NAME         AS C141980689
        , V163247373.ORGANIZATION_NAME1        AS C268922336
        , V163247373.MASKED_BANK_ACCOUNT_NUM   AS C94650857
        , V131818700.PARTY_SITE_NAME           AS C42136419
        , V131818700.PARTY_SITE_NUMBER         AS C318910879
        , V215955141.PERSON_FIRST_NAME         AS C251308692
        , V440202196.CONTACT_POINT_VALUE       AS C228870017
        , V163247373.PRIMARY_FLAG              AS C486150724
        , V215955141.PRIMARY_FLAG              AS C283714943
        , V440202196.CONTACT_POINT_TYPE        AS C441813341
        , V440202196.ROLE                      AS C363591032
        , V131818700.ACCOUNT_STATUS            AS C123057362
        , V131818700.CUST_ACCT_ID              AS C306970227
        , V131818700.PARTY_SITE_ID             AS PKA_PartySitePartySiteId0
        , V163247373.INSTRUMENT_PAYMENT_USE_ID AS PKA_InstrumentPaymentUseId0
        , V163247373.EXT_BANK_ACCOUNT_ID       AS PKA_BankAccountExtBankAccount0
        , V163247373.ORGANIZATION_PROFILE_ID1  AS PKA_BankBranchOrganizationPro0
        , V163247373.EFFECTIVE_START_DATE1     AS PKA_BankBranchEffectiveStartD0
        , V163247373.EFFECTIVE_END_DATE1       AS PKA_BankBranchEffectiveEndDat0
        , V215955141.CUST_ACCOUNT_ROLE_ID      AS PKA_CustAccountRoleId0
        , V215955141.PARTY_ID                  AS PKA_ContactPersonPartyPartyId0
        , V440202196.CONTACT_POINT_ID          AS BDep_ContactPointId0
        , V440202196.RELATIONSHIP_TYPE_ID      AS PKA_RelationshipTypeRelations0
        FROM
          (
            SELECT
              CustomerAccount.ACCOUNT_NUMBER
            , CustomerAccount.CUST_ACCOUNT_ID       AS CUST_ACCT_ID
            , CustomerAccount.STATUS                AS ACCOUNT_STATUS
            , CustomerAccountSite.CUST_ACCT_SITE_ID AS ACCT_CUST_ACCT_SITE_ID
            , PartySite.PARTY_SITE_ID
            , PartySite.PARTY_SITE_NAME
            , PartySite.PARTY_SITE_NUMBER
            , CustomerAccountSiteUse.SITE_USE_ID
            , CustomerAccountSite.SET_ID AS CustomerAccountSite_SET_ID
            FROM
              HZ_CUST_ACCOUNTS       CustomerAccount
            , HZ_CUST_ACCT_SITES_ALL CustomerAccountSite
            , FND_SETID_SETS_VL      SetIdSet
            , HZ_PARTY_SITES         PartySite
            , HZ_CUST_SITE_USES_ALL  CustomerAccountSiteUse
            WHERE
              (
                (
                  CustomerAccount.CUST_ACCOUNT_ID           = CustomerAccountSite.CUST_ACCOUNT_ID(+)
                  AND CustomerAccountSite.SET_ID            = SetIdSet.SET_ID(+)
                  AND CustomerAccountSite.PARTY_SITE_ID     = PartySite.PARTY_SITE_ID(+)
                  AND CustomerAccountSite.CUST_ACCT_SITE_ID = CustomerAccountSiteUse.CUST_ACCT_SITE_ID(+)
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
                  AND
                  (
                    1=1
                  )
                )
              )
              AND
              (
                (
                  1=1
                )
              )
          )
          V131818700
        , (
            SELECT
              Use.INSTRUMENT_PAYMENT_USE_ID
            , Use.PRIMARY_FLAG
            , Payers.ACCT_SITE_USE_ID
            , BankAccount.EXT_BANK_ACCOUNT_ID
            , BankAccount.BANK_ACCOUNT_NAME
            , BankAccount.MASKED_BANK_ACCOUNT_NUM
            , BankBranch.ORGANIZATION_PROFILE_ID AS ORGANIZATION_PROFILE_ID1
            , BankBranch.EFFECTIVE_END_DATE      AS EFFECTIVE_END_DATE1
            , BankBranch.EFFECTIVE_START_DATE    AS EFFECTIVE_START_DATE1
            , BankBranch.ORGANIZATION_NAME       AS ORGANIZATION_NAME1
            FROM
              IBY_PMT_INSTR_USES_ALL   Use
            , IBY_EXTERNAL_PAYERS_ALL  Payers
            , IBY_EXT_BANK_ACCOUNTS    BankAccount
            , HZ_ORGANIZATION_PROFILES BankBranch
            WHERE
              (
                Use.EXT_PMT_PARTY_ID      = Payers.EXT_PAYER_ID(+)
                AND Use.INSTRUMENT_ID     = BankAccount.EXT_BANK_ACCOUNT_ID(+)
                AND BankAccount.BRANCH_ID = BankBranch.PARTY_ID(+)
              )
              AND
              (
                (
                  (
                    Use.INSTRUMENT_TYPE = 'BANKACCOUNT'
                  )
                  AND
                  (
                    Use.PAYMENT_FLOW = 'FUNDS_CAPTURE'
                  )
                  AND
                  (
                    Payers.ACCT_SITE_USE_ID IS NOT NULL
                  )
                )
              )
          )
          V163247373
        , (
            SELECT
              ContactPersonParty.PARTY_ID
            , ContactPersonParty.PERSON_FIRST_NAME
            , CustomerAccountContact.CONTACT_PERSON_ID
            , CustomerAccountContact.CUST_ACCOUNT_ROLE_ID
            , CustomerAccountContact.CUST_ACCT_SITE_ID
            , CustomerAccountContact.PRIMARY_FLAG
            , CustomerAccountContact.RELATIONSHIP_ID
			, OrganizationContact.contact_number
            FROM
              HZ_CUST_ACCOUNT_ROLES CustomerAccountContact
            , HZ_PARTIES            ContactPersonParty
            , HZ_ORG_CONTACTS       OrganizationContact
            , HZ_RELATIONSHIPS      Relationship
            WHERE
              (
                (
                  CustomerAccountContact.CONTACT_PERSON_ID = ContactPersonParty.PARTY_ID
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
                    CustomerAccountContact.STATUS = 'A'
                  )
                )
              )
              AND CustomerAccountContact.RELATIONSHIP_ID = Relationship.RELATIONSHIP_ID(+)
              AND Relationship.RELATIONSHIP_ID           = OrganizationContact.PARTY_RELATIONSHIP_ID(+)
          )
          V215955141
        , (
            SELECT
              ContactPoint.CONTACT_POINT_ID
            , ContactPoint.CONTACT_POINT_TYPE
            , (DECODE(ContactPoint.CONTACT_POINT_TYPE
                      , 'EMAIL', ContactPoint.EMAIL_ADDRESS
                      , 'WEB', ContactPoint.URL
                      , 'PHONE' , ContactPoint.RAW_PHONE_NUMBER
                      , 'INSTANT_MESSAGING', ContactPoint.INSTANT_MESSAGING_ADDRESS
                      , NULL)) AS CONTACT_POINT_VALUE
            , ContactPoint.OWNER_TABLE_ID
            , ContactPoint.RELATIONSHIP_ID
            , RelationshipType.RELATIONSHIP_TYPE_ID
            , RelationshipType.ROLE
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
          )
          V440202196
        WHERE
          (
            V131818700.SITE_USE_ID                = V163247373.ACCT_SITE_USE_ID(+)
            AND V131818700.ACCT_CUST_ACCT_SITE_ID = V215955141.CUST_ACCT_SITE_ID(+)
            AND V215955141.RELATIONSHIP_ID        = V440202196.RELATIONSHIP_ID(+)
            AND V215955141.CONTACT_PERSON_ID      = V440202196.OWNER_TABLE_ID(+)
          )
          AND
          (
            (
              (
                V131818700.ACCOUNT_NUMBER = '<ACCOUNT_NUMBER>'
              )
            )
          )
      )
      T2398270
  )
, SAWITH1 AS
  (
    select
      T2398271.C389230568 as c1
    , T2398271.C164164071 as c2
    from
      (
        SELECT
          V72673585.MEANING             AS C389230568
        , V72673585.LOOKUP_CODE         AS C164164071
        , V72673585.LANGUAGE            AS C343259318
        , V72673585.LOOKUP_TYPE         AS C417433804
        , V72673585.VIEW_APPLICATION_ID AS C456636657
        , V72673585.SET_ID              AS C497682495
        FROM
          FND_LOOKUP_VALUES_TL V72673585
        WHERE
          (
            (
              (
                V72673585.LOOKUP_TYPE = 'YES_NO'
              )
            )
            AND
            (
              (
                V72673585.VIEW_APPLICATION_ID = 0
              )
            )
            AND
            (
              (
                V72673585.SET_ID = 0
              )
            )
            AND
            (
              (
                V72673585.LANGUAGE = 'US'
              )
            )
          )
      )
      T2398271
  )
, SAWITH2 AS
  (
    select
      T2398272.C389230568 as c1
    , T2398272.C164164071 as c2
    from
      (
        SELECT
          V72673585.MEANING             AS C389230568
        , V72673585.LOOKUP_CODE         AS C164164071
        , V72673585.LANGUAGE            AS C343259318
        , V72673585.LOOKUP_TYPE         AS C417433804
        , V72673585.VIEW_APPLICATION_ID AS C456636657
        , V72673585.SET_ID              AS C497682495
        FROM
          FND_LOOKUP_VALUES_TL V72673585
        WHERE
          (
            (
              (
                V72673585.LOOKUP_TYPE = 'YES_NO'
              )
            )
            AND
            (
              (
                V72673585.VIEW_APPLICATION_ID = 0
              )
            )
            AND
            (
              (
                V72673585.SET_ID = 0
              )
            )
            AND
            (
              (
                V72673585.LANGUAGE = 'US'
              )
            )
          )
      )
      T2398272
  )
, SAWITH3 AS
  (
    select
      T2398273.C389230568 as c1
    , T2398273.C164164071 as c2
    from
      (
        SELECT
          V72673585.MEANING             AS C389230568
        , V72673585.LOOKUP_CODE         AS C164164071
        , V72673585.LANGUAGE            AS C343259318
        , V72673585.LOOKUP_TYPE         AS C417433804
        , V72673585.VIEW_APPLICATION_ID AS C456636657
        , V72673585.SET_ID              AS C497682495
        FROM
          FND_LOOKUP_VALUES_TL V72673585
        WHERE
          (
            (
              (
                V72673585.LOOKUP_TYPE = 'COMMUNICATION_TYPE'
              )
            )
            AND
            (
              (
                V72673585.VIEW_APPLICATION_ID = 0
              )
            )
            AND
            (
              (
                V72673585.SET_ID = 0
              )
            )
            AND
            (
              (
                V72673585.LANGUAGE = 'US'
              )
            )
          )
      )
      T2398273
  )
, SAWITH4 AS
  (
    select
      T2398274.C13174257  as c1
    , T2398274.C164164071 as c2
    from
      (
        SELECT
          V72673585.DESCRIPTION         AS C13174257
        , V72673585.LOOKUP_CODE         AS C164164071
        , V72673585.LANGUAGE            AS C343259318
        , V72673585.LOOKUP_TYPE         AS C417433804
        , V72673585.VIEW_APPLICATION_ID AS C456636657
        , V72673585.SET_ID              AS C497682495
        FROM
          FND_LOOKUP_VALUES_TL V72673585
        WHERE
          (
            (
              (
                V72673585.LOOKUP_TYPE = 'HZ_RELATIONSHIP_ROLE'
              )
            )
            AND
            (
              (
                V72673585.VIEW_APPLICATION_ID = 0
              )
            )
            AND
            (
              (
                V72673585.SET_ID = 0
              )
            )
            AND
            (
              (
                V72673585.LANGUAGE = 'US'
              )
            )
          )
      )
      T2398274
  )
, SAWITH5 AS
  (
    select
      D1.c2  as c2
    , D1.c3  as c3
    , D1.c4  as c4
    , D1.c5  as c5
    , D2.c1  as c6
    , D1.c14 as c7
    , D1.c7  as c8
    , D1.c8  as c9
    , D1.c9  as c10
    , D3.c1  as c11
    , D1.c15 as c12
    , D4.c1  as c13
    , D1.c16 as c14
    , D1.c12 as c15
    , D5.c1  as c16
    , D1.c17 as c17
    from
      ( ( ( SAWITH0 D1
      left outer join
        SAWITH1 D2
        On
          D1.c14 = D2.c2)
      left outer join
        SAWITH2 D3
        On
          D1.c15 = D3.c2)
      left outer join
        SAWITH3 D4
        On
          D1.c16 = D4.c2)
      left outer join
        SAWITH4 D5
        On
          D1.c17 = D5.c2
  )
, SAWITH6 AS
  (
    select
      D901.c2                  as c2
    , D901.c3                  as c3
    , D901.c4                  as c4
    , D901.c5                  as c5
    , nvl(D901.c6 , D901.c7)   as c6
    , D901.c8                  as c7
    , D901.c9                  as c8
    , D901.c10                 as c9
    , nvl(D901.c11 , D901.c12) as c10
    , nvl(D901.c13 , D901.c14) as c11
    , D901.c15                 as c12
    , nvl(D901.c16 , D901.c17) as c13
    , D901.c7                  as c14
    , D901.c12                 as c15
    , D901.c14                 as c16
    , D901.c17                 as c17
    from
      SAWITH5 D901
  )
select distinct
  D1.c2  as c2
, D1.c3  as c3
, D1.c4  as c4
, D1.c5  as c5
, D1.c6  as c6
, D1.c14 as c14
, D1.c7  as c7
, D1.c8  as c8
, D1.c9  as c9
, D1.c10 as c10
, D1.c15 as c15
, D1.c13 as c13
, D1.c17 as c17
, D1.c12 as c12
, D1.c11 as c11
, D1.c16 as c16
, 0      as c1
from
  SAWITH6 D1
order by
  c2
, c3
, c4
, c5
, c7
, c8
, c9
, c12
, c14
, c15
, c16
, c17