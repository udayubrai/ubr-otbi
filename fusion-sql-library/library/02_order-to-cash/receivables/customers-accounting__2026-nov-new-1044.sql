-- ============================================================
-- REPORT  : Customers Accounting (receivables)
-- MODULE  : 02_order-to-cash / receivables
-- TABLES  : AR_REF_ACCOUNTS_ALL, FND_SETID_SETS_VL, GL_CODE_COMBINATIONS, HZ_CUST_ACCT_SITES_ALL, HZ_CUST_SITE_USES_ALL, HZ_PARTIES
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 1044.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : customers, accounting
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
WITH SAWITH0 AS
     (
            select
                   T2259630.C310524679 as c2
                 , T2259630.C448407841 as c3
            from   (
                          SELECT
                                 V390585951.PARTY_NAME     AS C310524679
                               , V274506901.VIEW_ATTR1     AS C448407841
                               , V131818700.ACCOUNT_STATUS AS C123057362
                               , V131818700.CUST_ACCT_ID   AS C306970227
                               , V390585951.PARTY_ID       AS PKA_PartyId0
                          FROM   (
                                        SELECT
                                               CustomerAccount.CUST_ACCOUNT_ID AS CUST_ACCT_ID
                                             , CustomerAccount.PARTY_ID        AS ACCOUNT_PARTY_ID
                                             , CustomerAccount.STATUS          AS ACCOUNT_STATUS
                                             , CustomerAccountSiteUse.SITE_USE_ID
                                             , CustomerAccountSite.SET_ID AS CustomerAccountSite_SET_ID
                                        FROM   HZ_CUST_ACCOUNTS           CustomerAccount
                                             , HZ_CUST_ACCT_SITES_ALL     CustomerAccountSite
                                             , FND_SETID_SETS_VL          SetIdSet
                                             , HZ_CUST_SITE_USES_ALL      CustomerAccountSiteUse
                                        WHERE  (
                                                 (
                                                   CustomerAccount.CUST_ACCOUNT_ID           = CustomerAccountSite.CUST_ACCOUNT_ID(     +)
                                                   AND CustomerAccountSite.SET_ID            = SetIdSet.SET_ID(                         +)
                                                   AND CustomerAccountSite.CUST_ACCT_SITE_ID = CustomerAccountSiteUse.CUST_ACCT_SITE_ID(+))
                                                 AND (
                                                   (
                                                     1=1)
                                                   AND (
                                                     1=1)
                                                   AND (
                                                     1=1)))
                                        AND    (
                                                 (
                                                   1=1))) V131818700
                               , (
                                        SELECT
                                               ReferenceAccount.SOURCE_REF_ACCOUNT_ID
                                             , ReferenceAccount.SOURCE_REF_TABLE
                                             , ReferenceAccount.BU_ID                                                                                                                                                                                                                  AS REF_ACCT_BU_ID
                                             , CodeCombinationRec.CODE_COMBINATION_ID                                                                                                                                                                                                  AS CODE_COMBINATION_ID2
                                             , (NVL2(CodeCombinationRec.CODE_COMBINATION_ID,FND_FLEX_XML_PUBLISHER_APIS.PROCESS_KFF_COMBINATION_1('FLEXFIELD','GL','GL#',CodeCombinationRec.CHART_OF_ACCOUNTS_ID,NULL,CodeCombinationRec.CODE_COMBINATION_ID,'ALL','Y','VALUE'),NULL)) AS VIEW_ATTR1
                                        FROM   AR_REF_ACCOUNTS_ALL                                                                                                                                                                                                                     ReferenceAccount
                                             , GL_CODE_COMBINATIONS                                                                                                                                                                                                                    CodeCombinationRec
                                        WHERE  ReferenceAccount.REC_CCID = CodeCombinationRec.CODE_COMBINATION_ID(+)) V274506901
                               , (
                                        SELECT
                                               /*+ qb_name(CustomerPVO) */
                                               CustomerPartyPEO.PARTY_ID
                                             , CustomerPartyPEO.PARTY_NAME
                                        FROM   HZ_PARTIES CustomerPartyPEO) V390585951
                          WHERE  (
                                   V131818700.SITE_USE_ID          = V274506901.SOURCE_REF_ACCOUNT_ID(+)
                                   AND V131818700.ACCOUNT_PARTY_ID = V390585951.PARTY_ID(             +))
                          AND    (
                                   (
                                     (
                                       V390585951.PARTY_NAME = 'American Caribbean Real Estate' ) ) )) T2259630)
select
       D1.c1 as c1
     , D1.c2 as c2
     , D1.c3 as c3
from   (
                       select distinct
                                       0       as c1
                                     , D1.c2   as c2
                                     , D1.c3   as c3
                       from            SAWITH0 D1
                       order by        c2
                                     , c3 ) D1
where  rownum <= 75001