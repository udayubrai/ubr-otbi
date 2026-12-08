-- ============================================================
-- REPORT  : Query (customers)
-- MODULE  : 02_order-to-cash / customers
-- TABLES  : FND_SETID_SETS_VL, HZ_CUST_ACCOUNT_ROLES, HZ_CUST_ACCT_SITES_ALL, HZ_ORG_CONTACTS, HZ_PARTIES, HZ_PARTY_SITES, HZ_RELATIONSHIPS
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/new 367.sql (last saved 2026-11-13)
-- FAMILY  : F056 (master)
-- TAGS    : query
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
WITH SAWITH0 AS
     (
            select
                   /*+ inline */
                   T2389859.C69081989  as c2
                 , T2389859.C318910879 as c3
                 , T2389859.C243173818 as c4
                 , T2389859.C359862812 as c5
                 , T2389859.C275580503 as c7
            from   (
                          SELECT
                                 V131818700.ACCOUNT_NUMBER       AS C69081989
                               , V131818700.PARTY_SITE_NUMBER    AS C318910879
                               , V335032463.PERSON_FIRST_NAME    AS C243173818
                               , V335032463.CONTACT_NUMBER       AS C359862812
                               , V335032463.PRIMARY_FLAG         AS C275580503
                               , V131818700.ACCOUNT_STATUS       AS C123057362
                               , V131818700.CUST_ACCT_ID         AS C306970227
                               , V131818700.PARTY_SITE_ID        AS PKA_PartySitePartySiteId0
                               , V335032463.CUST_ACCOUNT_ROLE_ID AS PKA_CustAccountRoleId0
                               , V335032463.PARTY_ID             AS PKA_ContactPersonPartyPartyId0
                               , V335032463.ORG_CONTACT_ID       AS PKA_OrganizationContactOrgCon0
                          FROM   (
                                        SELECT
                                               CustomerAccount.ACCOUNT_NUMBER
                                             , CustomerAccount.CUST_ACCOUNT_ID       AS CUST_ACCT_ID
                                             , CustomerAccount.STATUS                AS ACCOUNT_STATUS
                                             , CustomerAccountSite.CUST_ACCT_SITE_ID AS ACCT_CUST_ACCT_SITE_ID
                                             , PartySite.PARTY_SITE_ID
                                             , PartySite.PARTY_SITE_NUMBER
                                             , CustomerAccountSite.SET_ID AS CustomerAccountSite_SET_ID
                                        FROM   HZ_CUST_ACCOUNTS           CustomerAccount
                                             , HZ_CUST_ACCT_SITES_ALL     CustomerAccountSite
                                             , FND_SETID_SETS_VL          SetIdSet
                                             , HZ_PARTY_SITES             PartySite
                                        WHERE  CustomerAccount.CUST_ACCOUNT_ID   = CustomerAccountSite.CUST_ACCOUNT_ID(+)
                                        AND    CustomerAccountSite.SET_ID        = SetIdSet.SET_ID(                    +)
                                        AND    CustomerAccountSite.PARTY_SITE_ID = PartySite.PARTY_SITE_ID(            +) ) V131818700
                               , (
                                        SELECT
                                               ContactPersonParty.PARTY_ID
                                             , ContactPersonParty.PERSON_FIRST_NAME
                                             , CustomerAccountContact.CUST_ACCOUNT_ROLE_ID
                                             , CustomerAccountContact.CUST_ACCT_SITE_ID
                                             , CustomerAccountContact.PRIMARY_FLAG
                                             , OrganizationContact.CONTACT_NUMBER
                                             , OrganizationContact.ORG_CONTACT_ID
                                        FROM   HZ_CUST_ACCOUNT_ROLES CustomerAccountContact
                                             , HZ_PARTIES            ContactPersonParty
                                             , HZ_RELATIONSHIPS      Relationship
                                             , HZ_ORG_CONTACTS       OrganizationContact
                                        WHERE  CustomerAccountContact.CONTACT_PERSON_ID = ContactPersonParty.PARTY_ID
                                        AND    CustomerAccountContact.RELATIONSHIP_ID   = Relationship.RELATIONSHIP_ID(             +)
                                        AND    Relationship.RELATIONSHIP_ID             = OrganizationContact.PARTY_RELATIONSHIP_ID(+)
                                        AND    Relationship.DIRECTION_CODE              = 'P'
                                        AND    Relationship.END_DATE                    >= trunc(sysdate)
                                        AND    Relationship.START_DATE                  <= trunc(sysdate)
                                        AND    CustomerAccountContact.STATUS            = 'A' ) V335032463
                          WHERE  (
                                   V131818700.ACCT_CUST_ACCT_SITE_ID = V335032463.CUST_ACCT_SITE_ID(+))
                          AND    (
                                   (
                                     (
                                       V131818700.ACCOUNT_NUMBER = 'XX_US' ) ) )) T2389859)
   , SAWITH1 AS
     (
            select
                   /*+ inline */
                   T2389860.C389230568 as c1
                 , T2389860.C164164071 as c2
            from   (
                          SELECT
                                 V72673585.MEANING             AS C389230568
                               , V72673585.LOOKUP_CODE         AS C164164071
                               , V72673585.LANGUAGE            AS C343259318
                               , V72673585.LOOKUP_TYPE         AS C417433804
                               , V72673585.VIEW_APPLICATION_ID AS C456636657
                               , V72673585.SET_ID              AS C497682495
                          FROM   FND_LOOKUP_VALUES_TL          V72673585
                          WHERE  (
                                   (
                                     (
                                       V72673585.LOOKUP_TYPE = 'YES_NO' ) )
                                   AND (
                                     (
                                       V72673585.VIEW_APPLICATION_ID = 0 ) )
                                   AND (
                                     (
                                       V72673585.SET_ID = 0 ) )
                                   AND (
                                     (
                                       V72673585.LANGUAGE = 'US' ) ) )) T2389860)
   , SAWITH2 AS
     (
                     select
                                     /*+ inline */
                                     D1.c2   as c2
                                   , D1.c3   as c3
                                   , D1.c4   as c4
                                   , D1.c5   as c5
                                   , D2.c1   as c6
                                   , D1.c7   as c7
                     from            SAWITH0 D1
                     left outer join SAWITH1 D2
                     On              D1.c7 = D2.c2)
   , SAWITH3 AS
     (
            select
                   D1.c2 as c2
                 , D1.c3 as c3
                 , D1.c4 as c4
                 , D1.c5 as c5
                 , D1.c6 as c6
                 , D1.c7 as c7
            from   (
                          select
                                 D901.c2                as c2
                               , D901.c3                as c3
                               , D901.c4                as c4
                               , D901.c5                as c5
                               , nvl(D901.c6 , D901.c7) as c6
                               , D901.c7                as c7
                               , ROW_NUMBER() OVER
                                                   (
                                                     PARTITION BY D901.c2
                                                     , D901.c3
                                                     , D901.c4
                                                     , D901.c5
                                                     , D901.c7
                                                     ORDER BY D901.c2 ASC
                                                     , D901.c3 ASC
                                                     , D901.c4 ASC
                                                     , D901.c5 ASC
                                                     , D901.c7 ASC
                                                   )
                                         as c8
                          from   SAWITH2 D901 ) D1
            where  (
                     D1.c8 = 1 ) )
select
       D1.c1 as c1
     , D1.c2 as c2
     , D1.c3 as c3
     , D1.c4 as c4
     , D1.c5 as c5
     , D1.c6 as c6
     , D1.c7 as c7
from   (
                select
                         0       as c1
                       , D1.c2   as c2
                       , D1.c3   as c3
                       , D1.c4   as c4
                       , D1.c5   as c5
                       , D1.c6   as c6
                       , D1.c7   as c7
                from     SAWITH3 D1
                order by c5
                       , c2
                       , c4
                       , c3
                       , c6 ) D1
where  rownum <= 75001