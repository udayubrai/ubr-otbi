-- ============================================================
-- REPORT  : Customers Accounting (receivables)
-- MODULE  : 02_order-to-cash / receivables
-- TABLES  : AR_REF_ACCOUNTS_ALL, FND_SETID_SETS_VL, GL_CODE_COMBINATIONS, HZ_CUST_ACCT_SITES_ALL, HZ_CUST_SITE_USES_ALL
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 866.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : customers, accounting
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
WITH SAWITH0 AS
  (
    select
      /*+ inline */
      T2259630.C69081989    as c2
      , T2259630.C445164055 as c3
    from
      (
        SELECT
          V131818700.ACCOUNT_NUMBER   AS C69081989
          , V274506901.VIEW_ATTR      AS C445164055
          , V131818700.ACCOUNT_STATUS AS C123057362
          , V131818700.CUST_ACCT_ID   AS C306970227
        FROM
          (
            SELECT
              CustomerAccount.ACCOUNT_NUMBER
              , CustomerAccount.CUST_ACCOUNT_ID AS CUST_ACCT_ID
              , CustomerAccount.STATUS          AS ACCOUNT_STATUS
              , CustomerAccountSiteUse.SITE_USE_ID
              , CustomerAccountSite.SET_ID AS CustomerAccountSite_SET_ID
            FROM
              HZ_CUST_ACCOUNTS CustomerAccount
              , HZ_CUST_ACCT_SITES_ALL CustomerAccountSite
              , FND_SETID_SETS_VL SetIdSet
              , HZ_CUST_SITE_USES_ALL CustomerAccountSiteUse
            WHERE
              (
                (
                  CustomerAccount.CUST_ACCOUNT_ID         = CustomerAccountSite.CUST_ACCOUNT_ID(     +)
                AND CustomerAccountSite.SET_ID            = SetIdSet.SET_ID(                         +)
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
          , (
            SELECT
              ReferenceAccount.SOURCE_REF_ACCOUNT_ID
              , ReferenceAccount.SOURCE_REF_TABLE
              , ReferenceAccount.BU_ID                                                                                                                                                                                                                  AS REF_ACCT_BU_ID
              , CodeCombinationRev.CODE_COMBINATION_ID                                                                                                                                                                                                  AS CODE_COMBINATION_ID1
              , (NVL2(CodeCombinationRev.CODE_COMBINATION_ID,FND_FLEX_XML_PUBLISHER_APIS.PROCESS_KFF_COMBINATION_1('FLEXFIELD','GL','GL#',CodeCombinationRev.CHART_OF_ACCOUNTS_ID,NULL,CodeCombinationRev.CODE_COMBINATION_ID,'ALL','Y','VALUE'),NULL)) AS VIEW_ATTR
            FROM
              AR_REF_ACCOUNTS_ALL ReferenceAccount
              , GL_CODE_COMBINATIONS CodeCombinationRev
            WHERE
              ReferenceAccount.REV_CCID = CodeCombinationRev.CODE_COMBINATION_ID(+)) V274506901
        WHERE
          V131818700.SITE_USE_ID = V274506901.SOURCE_REF_ACCOUNT_ID(+)) T2259630)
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
  rownum <= 250001