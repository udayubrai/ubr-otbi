-- ============================================================
-- REPORT  : Query (customers)
-- MODULE  : 02_order-to-cash / customers
-- TABLES  : FND_LOOKUP_VALUES_TL, FND_SETID_SETS_VL, HZ_CONTACT_POINTS, HZ_CUST_ACCOUNT_ROLES, HZ_CUST_ACCT_SITES_ALL, HZ_ORG_CONTACTS, HZ_PARTIES, HZ_PARTY_SITES, HZ_RELATIONSHIPS
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 596.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : query
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
WITH SAWITH0 AS
  (
    select
      T2389859.C69081989  as c2
    , T2389859.C318910879 as c3
    , T2389859.C243173818 as c4
    , T2389859.C519010793 as c5
    , T2389859.C359862812 as c6
    , T2389859.C280949079 as c7
    , T2389859.C233128652 as c10
    , T2389859.C151606370 as c11
    , T2389859.C120405007 as c12
    , T2389859.C116357784 as c13
    , T2389859.C471074743 as c16
    , T2389859.C327557604 as c17
    , T2389859.C120635101 as c18
    , T2389859.C275580503 as c19
    , T2389859.C21178059  as c20
    , T2389859.C463487551 as c21
    , T2389859.C152830952 as c22
    from
      (
        SELECT
          V131818700.ACCOUNT_NUMBER             AS C69081989
        , V131818700.PARTY_SITE_NUMBER          AS C318910879
        , V335032463.PERSON_FIRST_NAME          AS C243173818
        , V335032463.PERSON_LAST_NAME           AS C519010793
        , V335032463.CONTACT_NUMBER             AS C359862812
        , V335032463.ORIG_SYSTEM_REFERENCE      AS C280949079
        , V335032463.PRIMARY_PHONE_AREA_CODE    AS C233128652
        , V335032463.PRIMARY_PHONE_COUNTRY_CODE AS C151606370
        , V335032463.PRIMARY_PHONE_EXTENSION    AS C120405007
        , V335032463.PRIMARY_PHONE_NUMBER       AS C116357784
        , V335032463.JOB_TITLE_CODE             AS C471074743
        , V118492636.PRIMARY_RESP               AS C327557604
        , V118492636.RESP_TYPE                  AS C120635101
        , V335032463.PRIMARY_FLAG               AS C275580503
        , V335032463.PERSON_PRE_NAME_ADJUNCT    AS C21178059
        , V441293163.CONTACT_POINT_TYPE         AS C463487551
        , V441293163.PRIMARY_FLAG               AS C152830952
        , V131818700.ACCOUNT_STATUS             AS C123057362
        , V131818700.CUST_ACCT_ID               AS C306970227
        , V131818700.PARTY_SITE_ID              AS PKA_PartySitePartySiteId0
        , V335032463.CUST_ACCOUNT_ROLE_ID       AS PKA_CustAccountRoleId0
        , V335032463.PARTY_ID                   AS PKA_ContactPersonPartyPartyId0
        , V335032463.ORG_CONTACT_ID             AS PKA_OrganizationContactOrgCon0
        , V441293163.CONTACT_POINT_ID           AS PKA_ContactPointId0
        FROM
          (
            SELECT
              CustomerAccount.ACCOUNT_NUMBER
            , CustomerAccount.CUST_ACCOUNT_ID       AS CUST_ACCT_ID
            , CustomerAccount.STATUS                AS ACCOUNT_STATUS
            , CustomerAccountSite.CUST_ACCT_SITE_ID AS ACCT_CUST_ACCT_SITE_ID
            , PartySite.PARTY_SITE_ID
            , PartySite.PARTY_SITE_NUMBER
            , CustomerAccountSite.SET_ID AS CustomerAccountSite_SET_ID
            FROM
              HZ_CUST_ACCOUNTS       CustomerAccount
            , HZ_CUST_ACCT_SITES_ALL CustomerAccountSite
            , FND_SETID_SETS_VL      SetIdSet
            , HZ_PARTY_SITES         PartySite
            WHERE
              (
                (
                  CustomerAccount.CUST_ACCOUNT_ID       = CustomerAccountSite.CUST_ACCOUNT_ID(+)
                  AND CustomerAccountSite.SET_ID        = SetIdSet.SET_ID(+)
                  AND CustomerAccountSite.PARTY_SITE_ID = PartySite.PARTY_SITE_ID(+)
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
                  1=1
                )
              )
          )
          V131818700
        , (
            SELECT
              ContactPersonParty.PARTY_ID
            , ContactPersonParty.PERSON_FIRST_NAME
            , ContactPersonParty.PERSON_LAST_NAME
            , ContactPersonParty.PERSON_PRE_NAME_ADJUNCT
            , ContactPersonParty.PRIMARY_PHONE_AREA_CODE
            , ContactPersonParty.PRIMARY_PHONE_COUNTRY_CODE
            , ContactPersonParty.PRIMARY_PHONE_EXTENSION
            , ContactPersonParty.PRIMARY_PHONE_NUMBER
            , CustomerAccountContact.CONTACT_PERSON_ID
            , CustomerAccountContact.CUST_ACCOUNT_ROLE_ID
            , CustomerAccountContact.CUST_ACCT_SITE_ID
            , CustomerAccountContact.ORIG_SYSTEM_REFERENCE
            , CustomerAccountContact.PRIMARY_FLAG
            , CustomerAccountContact.RELATIONSHIP_ID
            , OrganizationContact.CONTACT_NUMBER
            , OrganizationContact.JOB_TITLE_CODE
            , OrganizationContact.ORG_CONTACT_ID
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
          )
          V335032463
        , (
            SELECT
              ROLE_ID
            , LANG
            , LISTAGG (PRIMERESP, ',') WITHIN GROUP ( ORDER BY RESPTYPE) AS PRIMARY_RESP
            , LISTAGG (RESPTYPE, ',') WITHIN GROUP ( ORDER BY RESPTYPE)  AS RESP_TYPE
            FROM
              (
                SELECT
                  Responsibility.RESPONSIBILITY_ID    RESP_ID
                , Responsibility.CUST_ACCOUNT_ROLE_ID ROLE_ID
                , Responsibility.PRIMARY_FLAG         PRIMERESPFLAG
                , Responsibility.RESPONSIBILITY_TYPE  RESPTYPE
                , Lookup.MEANING                      PRIMERESP
                , Lookup.LANGUAGE                     LANG
                FROM
                  HZ_ROLE_RESPONSIBILITY Responsibility
                , FND_LOOKUP_VALUES_TL   Lookup
                WHERE
                  Lookup.LOOKUP_TYPE              ='YES_NO'
                  AND Lookup.LANGUAGE             =USERENV('LANG')
                  AND Responsibility.PRIMARY_FLAG = Lookup.LOOKUP_CODE(+)
                  AND Lookup.VIEW_APPLICATION_ID  =0
              )
            GROUP BY
              ROLE_ID
            , LANG
          )
          V118492636
        , (
            SELECT
              ContactPoint.CONTACT_POINT_ID
            , ContactPoint.CONTACT_POINT_TYPE
            , ContactPoint.OWNER_TABLE_ID
            , ContactPoint.PRIMARY_FLAG
            , ContactPoint.RELATIONSHIP_ID
            FROM
              HZ_CONTACT_POINTS ContactPoint
            WHERE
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
          V441293163
        WHERE
          (
            V131818700.ACCT_CUST_ACCT_SITE_ID   = V335032463.CUST_ACCT_SITE_ID(+)
            AND V335032463.CUST_ACCOUNT_ROLE_ID = V118492636.ROLE_ID(+)
            AND V335032463.RELATIONSHIP_ID      = V441293163.RELATIONSHIP_ID(+)
            AND V335032463.CONTACT_PERSON_ID    = V441293163.OWNER_TABLE_ID(+)
          )
          AND
          (
            (
              (
                V131818700.PARTY_SITE_NUMBER = '51212'
              )
            )
          )
      )
      T2389859
  )
, SAWITH1 AS
  (
    select
      T2389860.C389230568 as c1
    , T2389860.C164164071 as c2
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
      T2389860
  )
, SAWITH2 AS
  (
    select
      T2389861.C389230568 as c1
    , T2389861.C164164071 as c2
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
                V72673585.LOOKUP_TYPE = 'CONTACT_TITLE'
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
      T2389861
  )
, SAWITH3 AS
  (
    select
      T2389862.C389230568 as c1
    , T2389862.C164164071 as c2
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
      T2389862
  )
, SAWITH4 AS
  (
    select
      T2389863.C389230568 as c1
    , T2389863.C164164071 as c2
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
      T2389863
  )
, SAWITH5 AS
  (
    select
      D1.c2  as c2
    , D1.c3  as c3
    , D1.c4  as c4
    , D1.c5  as c5
    , D1.c6  as c6
    , D1.c7  as c7
    , D2.c1  as c8
    , D1.c19 as c9
    , D3.c1  as c10
    , D1.c20 as c11
    , D1.c10 as c12
    , D1.c11 as c13
    , D1.c12 as c14
    , D1.c13 as c15
    , D4.c1  as c16
    , D1.c21 as c17
    , D5.c1  as c18
    , D1.c22 as c19
    , D1.c16 as c20
    , D1.c17 as c21
    , D1.c18 as c22
    from
      ( ( ( SAWITH0 D1
      left outer join
        SAWITH1 D2
        On
          D1.c19 = D2.c2)
      left outer join
        SAWITH2 D3
        On
          D1.c20 = D3.c2)
      left outer join
        SAWITH3 D4
        On
          D1.c21 = D4.c2)
      left outer join
        SAWITH4 D5
        On
          D1.c22 = D5.c2
  )
, SAWITH6 AS
  (
    select
      D901.c2                  as c2
    , D901.c3                  as c3
    , D901.c4                  as c4
    , D901.c5                  as c5
    , D901.c6                  as c6
    , D901.c7                  as c7
    , nvl(D901.c8 , D901.c9)   as c8
    , nvl(D901.c10 , D901.c11) as c9
    , D901.c12                 as c10
    , D901.c13                 as c11
    , D901.c14                 as c12
    , D901.c15                 as c13
    , nvl(D901.c16 , D901.c17) as c14
    , nvl(D901.c18 , D901.c19) as c15
    , D901.c20                 as c16
    , D901.c21                 as c17
    , D901.c22                 as c18
    , D901.c9                  as c19
    , D901.c11                 as c20
    , D901.c17                 as c21
    , D901.c19                 as c22
    from
      SAWITH5 D901
  )
select distinct
  D1.c2  as c2
, D1.c3  as c3
, D1.c4  as c4
, D1.c5  as c5
, D1.c6  as c6
, D1.c7  as c7
, D1.c13 as c13
, D1.c12 as c12
, D1.c9  as c9
, D1.c20 as c20
, D1.c8  as c8
, D1.c19 as c19
, D1.c15 as c15
, D1.c22 as c22
, D1.c14 as c14
, D1.c21 as c21
, D1.c16 as c16
, D1.c17 as c17
, D1.c18 as c18
, D1.c10 as c10
, D1.c11 as c11
, 0      as c1
from
  SAWITH6 D1
order by
  c2
, c3
, c4
, c5
, c6
, c7
, c10
, c11
, c12
, c13
, c16
, c17
, c18
, c19
, c20
, c21
, c22