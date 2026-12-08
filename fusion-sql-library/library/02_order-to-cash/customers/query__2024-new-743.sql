-- ============================================================
-- REPORT  : Query (customers)
-- MODULE  : 02_order-to-cash / customers
-- TABLES  : FND_SETID_SETS_VL, HZ_CUST_ACCT_SITES_ALL, HZ_CUST_SITE_USES_ALL, HZ_PARTY_SITES
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 743.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : query
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
WITH SAWITH0 AS
  (
    select
      /*+ inline */
      T2223481.C69081989    as c2
      , T2223481.C367043260 as c5
      , T2223481.C42136419  as c6
      , T2223481.C318910879 as c7
      , T2223481.C266185075 as c8
      , T2223481.C355921403 as c9
    from
      (
        SELECT
          V131818700.ACCOUNT_NUMBER      AS C69081989
          , V131818700.SET_ID_SET_NAME   AS C367043260
          , V131818700.PARTY_SITE_NAME   AS C42136419
          , V131818700.PARTY_SITE_NUMBER AS C318910879
          , V131818700.PRIMARY_FLAG      AS C266185075
          , V131818700.SITE_USE_CODE     AS C355921403
          , V131818700.ACCOUNT_STATUS    AS C123057362
          , V131818700.CUST_ACCT_ID      AS C306970227
          , V131818700.SET_ID_SET_ID     AS PKA_SetIdSetSetId0
          , V131818700.PARTY_SITE_ID     AS PKA_PartySitePartySiteId0
          , V131818700.SITE_USE_ID       AS PKA_CustomerAccountSiteUseSit0
        FROM
          (
            SELECT
              CustomerAccount.ACCOUNT_NUMBER
              , CustomerAccount.CUST_ACCOUNT_ID AS CUST_ACCT_ID
              , CustomerAccount.STATUS          AS ACCOUNT_STATUS
              , SetIdSet.SET_ID                 AS SET_ID_SET_ID
              , SetIdSet.SET_NAME               AS SET_ID_SET_NAME
              , PartySite.PARTY_SITE_ID
              , PartySite.PARTY_SITE_NAME
              , PartySite.PARTY_SITE_NUMBER
              , CustomerAccountSiteUse.PRIMARY_FLAG
              , CustomerAccountSiteUse.SITE_USE_CODE
              , CustomerAccountSiteUse.SITE_USE_ID
              , CustomerAccountSite.SET_ID AS CustomerAccountSite_SET_ID
            FROM
              HZ_CUST_ACCOUNTS CustomerAccount
              , HZ_CUST_ACCT_SITES_ALL CustomerAccountSite
              , FND_SETID_SETS_VL SetIdSet
              , HZ_PARTY_SITES PartySite
              , HZ_CUST_SITE_USES_ALL CustomerAccountSiteUse
            WHERE
              (
                (
                  CustomerAccount.CUST_ACCOUNT_ID         = CustomerAccountSite.CUST_ACCOUNT_ID(     +)
                AND CustomerAccountSite.SET_ID            = SetIdSet.SET_ID(                         +)
                AND CustomerAccountSite.PARTY_SITE_ID     = PartySite.PARTY_SITE_ID(                 +)
                AND CustomerAccountSite.CUST_ACCT_SITE_ID = CustomerAccountSiteUse.CUST_ACCT_SITE_ID(+))
              AND (
                  (
                    1=1)
                AND (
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
                V131818700.ACCOUNT_NUMBER = '<ACCOUNT_NUMBER>' ) )
          AND (
              (
                V131818700.SET_ID_SET_NAME = 'IFI KSA Set' ) )
          AND (
              (
                V131818700.PRIMARY_FLAG = 'Y' ) )
          AND (
              (
                V131818700.SITE_USE_CODE = 'BILL_TO' ) ) )) T2223481)
  , SAWITH1 AS
  (
    select
      /*+ inline */
      T2223482.C389230568   as c1
      , T2223482.C164164071 as c2
    from
      (
        SELECT
          V72673585.MEANING               AS C389230568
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
                V72673585.LOOKUP_TYPE = 'YES_NO' ) )
          AND (
              (
                V72673585.VIEW_APPLICATION_ID = 0 ) )
          AND (
              (
                V72673585.SET_ID = 0 ) )
          AND (
              (
                V72673585.LANGUAGE = 'US' ) ) )) T2223482)
  , SAWITH2 AS
  (
    select
      /*+ inline */
      T2223483.C389230568   as c1
      , T2223483.C164164071 as c2
    from
      (
        SELECT
          V72673585.MEANING               AS C389230568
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
                V72673585.LOOKUP_TYPE = 'SITE_USE_CODE' ) )
          AND (
              (
                V72673585.VIEW_APPLICATION_ID = 0 ) )
          AND (
              (
                V72673585.SET_ID = 0 ) )
          AND (
              (
                V72673585.LANGUAGE = 'US' ) ) )) T2223483)
  , SAWITH3 AS
  (
    select
      /*+ inline */
      D1.c2   as c2
      , D2.c1 as c3
      , D1.c8 as c4
      , D3.c1 as c5
      , D1.c9 as c6
      , D1.c5 as c7
      , D1.c6 as c8
      , D1.c7 as c9
    from
      ( SAWITH0 D1 left outer join SAWITH1 D2 On D1.c8 = D2.c2)
    left outer join
      SAWITH2 D3
    On
      D1.c9 = D3.c2)
  , SAWITH4 AS
  (
    select
      /*+ inline */
      D901.c2                  as c2
      , nvl(D901.c3 , D901.c4) as c3
      , nvl(D901.c5 , D901.c6) as c4
      , D901.c7                as c5
      , D901.c8                as c6
      , D901.c9                as c7
      , D901.c4                as c8
      , D901.c6                as c9
    from
      SAWITH3 D901)
select distinct
  D1.c2   as c2
  , D1.c5 as c5
  , D1.c6 as c6
  , D1.c7 as c7
  , D1.c4 as c4
  , D1.c9 as c9
  , D1.c3 as c3
  , D1.c8 as c8
  , 0     as c1
from
  SAWITH4 D1
order by
  c2
  , c5
  , c6
  , c7
  , c8
  , c9