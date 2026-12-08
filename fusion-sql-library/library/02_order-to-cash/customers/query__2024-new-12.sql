-- ============================================================
-- REPORT  : Query (customers)
-- MODULE  : 02_order-to-cash / customers
-- TABLES  : FND_SETID_SETS_VL, HZ_CUST_ACCT_SITES_ALL, HZ_PARTIES, HZ_PARTY_SITES
-- PARAMS  : :P_ACCOUNT_NUMBER
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 12.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : query
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
WITH SAWITH0 AS
     (
            select
                   T2224764.C69081989                       as c2
                 , T2224764.C160744894                      as c3
                 , T2224764.C314522714                      as c4
                 , T2224764.C340864257                      as c5
                 , T2224764.C318910879                      as c6
                 , T2224764.ORIG_SYSTEM_REFERENCE           as c7
                 , T2224764.PartySite_ORIG_SYSTEM_REFERENCE as c8
            from
                   (
                          SELECT
                                 V131818700.ACCOUNT_NUMBER    AS C69081989
                               , V390585951.PARTY_NUMBER      AS C160744894
                               , V131818700.START_DATE_ACTIVE AS C314522714
                               , V131818700.END_DATE_ACTIVE   AS C340864257
                               , V131818700.PARTY_SITE_NUMBER AS C318910879
                               , V131818700.ACCOUNT_STATUS    AS C123057362
                               , V131818700.CUST_ACCT_ID      AS C306970227
                               , V131818700.PARTY_SITE_ID     AS PKA_PartySitePartySiteId0
                               , V390585951.PARTY_ID          AS PKA_PartyId0
                               , V131818700.ORIG_SYSTEM_REFERENCE
                               , V390585951.PartySite_ORIG_SYSTEM_REFERENCE
                          FROM
                                 (
                                        SELECT
                                               CustomerAccount.ACCOUNT_NUMBER
                                             , CustomerAccount.CUST_ACCOUNT_ID AS CUST_ACCT_ID
                                             , CustomerAccount.PARTY_ID        AS ACCOUNT_PARTY_ID
                                             , CustomerAccount.STATUS          AS ACCOUNT_STATUS
                                             , PartySite.PARTY_SITE_ID
                                             , PartySite.END_DATE_ACTIVE
                                             , PartySite.PARTY_SITE_NUMBER
                                             , PartySite.START_DATE_ACTIVE
                                             , CustomerAccountSite.SET_ID AS CustomerAccountSite_SET_ID
                                             , CustomerAccountSite.ORIG_SYSTEM_REFERENCE
                                             -- , PartySite.ORIG_SYSTEM_REFERENCE PartySite_ORIG_SYSTEM_REFERENCE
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
                                                      
                                               )
                                              
                                 )
                                 V131818700
                               , (
                                        SELECT
                                               /*+ qb_name(CustomerPVO) */
                                               CustomerPartyPEO.PARTY_ID
                                             , CustomerPartyPEO.PARTY_NUMBER
                                             , CustomerPartyPEO.ORIG_SYSTEM_REFERENCE PartySite_ORIG_SYSTEM_REFERENCE
                                        FROM
                                               HZ_PARTIES CustomerPartyPEO
                                 )
                                 V390585951
                          WHERE
                                 (
                                        V131818700.ACCOUNT_PARTY_ID = V390585951.PARTY_ID(+)
                                 )
                                 
                   )
                   T2224764
     )
select
       -- D1.c1 as c1
       D1.c2 as ACCOUNT_NUMBER
     , D1.c3 as PARTY_NUMBER
     , D1.c4 as START_DATE_ACTIVE
     , D1.c5 as END_DATE_ACTIVE
     , D1.c6 as PARTY_SITE_NUMBER
     , D1.c7 as Account_Site_Source_System_Reference
     , D1.c8 as Party_Site_Original_System_Reference
from
       (
              select distinct
                     -- 0     as c1
                     D1.c2 as c2
                   , D1.c3 as c3
                   , D1.c4 as c4
                   , D1.c5 as c5
                   , D1.c6 as c6
                   , D1.c7 as c7
                   , D1.c8 as c8
              from
                     SAWITH0 D1
              where 1=1
			   AND
       (
              D1.C2 IN (:P_ACCOUNT_NUMBER )
              OR COALESCE(:P_ACCOUNT_NUMBER, NULL) IS NULL
       )
	   and D1.c2  IN ('1329')
                    
              order by
                     c2
                   , c3
                   , c6
                   , c4
                   , c5
       )
       D1
where 1=1
