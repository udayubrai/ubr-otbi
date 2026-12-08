-- ============================================================
-- REPORT  : Query (customers)
-- MODULE  : 02_order-to-cash / customers
-- TABLES  : FND_SETID_SETS_VL, HZ_CUST_ACCT_SITES_ALL, HZ_PARTIES
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/sudhakar login.sql (last saved 2025-07-28)
-- FAMILY  : F049 (master)
-- TAGS    : query
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
WITH SAWITH0 AS
    (
        select
            T2224764.C69081989    as c2
            , T2224764.C310524679 as c3
        from
            (
                SELECT
                    V131818700.ACCOUNT_NUMBER   AS C69081989
                    , V390585951.PARTY_NAME     AS C310524679
                    , V131818700.ACCOUNT_STATUS AS C123057362
                    , V131818700.CUST_ACCT_ID   AS C306970227
                    , V390585951.PARTY_ID       AS PKA_PartyId0
                FROM
                    (
                        SELECT
                            CustomerAccount.ACCOUNT_NUMBER
                            , CustomerAccount.CUST_ACCOUNT_ID AS CUST_ACCT_ID
                            , CustomerAccount.PARTY_ID        AS ACCOUNT_PARTY_ID
                            , CustomerAccount.STATUS          AS ACCOUNT_STATUS
                            , CustomerAccountSite.SET_ID      AS CustomerAccountSite_SET_ID
                        FROM
                            HZ_CUST_ACCOUNTS CustomerAccount
                            , HZ_CUST_ACCT_SITES_ALL CustomerAccountSite
                            , FND_SETID_SETS_VL SetIdSet
                        WHERE
                            (
                                (
                                    CustomerAccount.CUST_ACCOUNT_ID = CustomerAccountSite.CUST_ACCOUNT_ID(+)
                                AND CustomerAccountSite.SET_ID      = SetIdSet.SET_ID(+))
                            AND (
                                    (
                                        1=1)
                                AND (
                                        1=1)))
                        AND (
                                (
                                    1=1))) V131818700
                    , (
                        SELECT
                            /*+ qb_name(CustomerPVO) */
                            CustomerPartyPEO.PARTY_ID
                            , CustomerPartyPEO.PARTY_NAME
                        FROM
                            HZ_PARTIES CustomerPartyPEO) V390585951
                WHERE
                    V131818700.ACCOUNT_PARTY_ID = V390585951.PARTY_ID(+)) T2224764)
select
    D1.c1   as c1
    , D1.c2 as c2
    , D1.c3 as c3
from
    (
        select distinct
            0       as c1
            , D1.c2 as c2
            , D1.c3 as c3
        from
            SAWITH0 D1
        order by
            c3
            , c2 ) D1
where
    rownum <= 75001