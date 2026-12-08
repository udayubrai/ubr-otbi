-- ============================================================
-- REPORT  : Query (customers)
-- MODULE  : 02_order-to-cash / customers
-- TABLES  : FND_COMPILED_MENU_FUNCTIONS, FND_GRANTS, FND_SESSION_ROLE_SETS, FND_SETID_SETS_VL, FUN_USER_ROLE_DATA_ASGNMNTS, HZ_CUST_ACCT_SITES_ALL, HZ_PARTIES
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/AR User query.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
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
                                    EXISTS
                                    (
                                        SELECT
                                            NULL
                                        FROM
                                            fnd_grants gnt
                                        WHERE exists
                                            (
                                                SELECT
                                                    /*+ index(fnd_session_role_sets FND_SESSION_ROLE_SETS_U1) no_unnest */
                                                    null
                                                FROM
                                                    fnd_session_role_sets
                                                WHERE
                                                    session_role_set_key = fnd_global.session_role_set_key
                                                and role_guid            = gnt.grantee_key
                                                
                                                UNION ALL
                                                
                                                SELECT
                                                    fnd_global.user_guid AS path
                                                FROM
                                                    dual
                                                WHERE
                                                    fnd_global.user_guid = gnt.grantee_key)
                                        AND exists
                                            (
                                                select
                                                    /*+ no_unnest */
                                                    null
                                                from
                                                    fnd_compiled_menu_functions cmf
                                                where
                                                    cmf.function_id = 300000000026254
                                                and cmf.menu_id     = gnt.menu_id)
                                        AND gnt.object_id           = 300000000002455
                                        AND gnt.grant_type          = 'ALLOW'
                                        AND gnt.instance_type       = 'SET'
                                        AND gnt.start_date          <= SYSDATE
                                        and (
                                                gnt.end_date is null
                                            or gnt.end_date >= sysdate)
                                        AND (
                                                (
                                                    gnt.CONTEXT_NAME is NULL)
                                            or (
                                                    gnt.context_name is not null
                                                and gnt.context_value like fnd_global.get_conn_ds_attribute(gnt.context_name)))
                                        AND (
                                                gnt.instance_set_id = 300000000020484
                                            AND CustomerAccountSite.SET_ID IN
                                                (
                                                    SELECT
                                                        SET_ID
                                                    FROM
                                                        FUN_USER_ROLE_DATA_ASGNMNTS
                                                    WHERE
                                                        USER_GUID  = FND_GLOBAL.USER_GUID
                                                    AND ROLE_NAME  = GNT.ROLE_NAME
                                                    AND ACTIVE_FLAG!='N')))))) V131818700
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