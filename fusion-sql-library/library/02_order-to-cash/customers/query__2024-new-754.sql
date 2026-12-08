-- ============================================================
-- REPORT  : Query (customers)
-- MODULE  : 02_order-to-cash / customers
-- TABLES  : FND_SETID_SETS_VL, HZ_CUST_ACCT_SITES_ALL, HZ_LOCATIONS, HZ_PARTY_SITES
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 754.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : query
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
WITH SAWITH0 AS
  (
    select
      /*+ inline */
      T2223481.C69081989    as c2
      , T2223481.C236722888 as c3
      , T2223481.C353717118 as c4
      , T2223481.C318910879 as c5
      , T2223481.C473269206 as c6
    from
      (
        SELECT
          V131818700.ACCOUNT_NUMBER      AS C69081989
          , V131818700.ADDRESS1          AS C236722888
          , V131818700.ADDRESS2          AS C353717118
          , V131818700.PARTY_SITE_NUMBER AS C318910879
          , V131818700.SHORT_DESCRIPTION AS C473269206
          , V131818700.ACCOUNT_STATUS    AS C123057362
          , V131818700.CUST_ACCT_ID      AS C306970227
          , V131818700.PARTY_SITE_ID     AS PKA_PartySitePartySiteId0
          , V131818700.LOCATION_ID       AS PKA_LocationLocationId0
        FROM
          (
            SELECT
              CustomerAccount.ACCOUNT_NUMBER
              , CustomerAccount.CUST_ACCOUNT_ID AS CUST_ACCT_ID
              , CustomerAccount.STATUS          AS ACCOUNT_STATUS
              , PartySite.PARTY_SITE_ID
              , PartySite.PARTY_SITE_NUMBER
              , Location.LOCATION_ID
              , Location.SHORT_DESCRIPTION
              , Location.ADDRESS1
              , Location.ADDRESS2
              , CustomerAccountSite.SET_ID AS CustomerAccountSite_SET_ID
            FROM
              HZ_CUST_ACCOUNTS CustomerAccount
              , HZ_CUST_ACCT_SITES_ALL CustomerAccountSite
              , FND_SETID_SETS_VL SetIdSet
              , HZ_PARTY_SITES PartySite
              , HZ_LOCATIONS Location
            WHERE
              (
                (
                  CustomerAccount.CUST_ACCOUNT_ID     = CustomerAccountSite.CUST_ACCOUNT_ID(+)
                AND CustomerAccountSite.SET_ID        = SetIdSet.SET_ID(                    +)
                AND CustomerAccountSite.PARTY_SITE_ID = PartySite.PARTY_SITE_ID(            +)
                AND PartySite.LOCATION_ID             = Location.LOCATION_ID(               +))
              AND (
                  (
                    1=1)
                AND (
                    1=1)))
            AND (
                (
                  1=1))) V131818700
        WHERE
          (
            (
              (
                V131818700.ACCOUNT_NUMBER = '<ACCOUNT_NUMBER>' ) ) )) T2223481)
select
  D1.c1   as c1
  , D1.c2 as c2
  , D1.c3 as c3
  , D1.c4 as c4
  , D1.c5 as c5
  , D1.c6 as c6
from
  (
    select distinct
      0       as c1
      , D1.c2 as c2
      , D1.c3 as c3
      , D1.c4 as c4
      , D1.c5 as c5
      , D1.c6 as c6
    from
      SAWITH0 D1
    order by
      c2
      , c5
      , c6
      , c3
      , c4 ) D1
where
  rownum <= 75001