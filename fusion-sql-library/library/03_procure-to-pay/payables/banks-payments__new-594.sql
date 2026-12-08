-- ============================================================
-- REPORT  : Banks Payments (payables)
-- MODULE  : 03_procure-to-pay / payables
-- TABLES  : FND_SETID_SETS_VL, HZ_CONTACT_POINTS, HZ_CUST_ACCT_SITES_ALL, HZ_CUST_SITE_USES_ALL, HZ_ORGANIZATION_PROFILES, HZ_PARTIES, HZ_PARTY_SITES, IBY_EXT_BANK_ACCOUNTS, IBY_EXTERNAL_PAYERS_ALL, IBY_PMT_INSTR_USES_ALL
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 594.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : banks, payments
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
WITH SAWITH0 AS
  (
    select
      T2398275.C128642526 as c2
    , T2398275.C69081989  as c3
    , T2398275.C141980689 as c4
    , T2398275.C148867288 as c5
    , T2398275.C268922336 as c6
    , T2398275.C352088551 as c7
    , T2398275.C426992922 as c8
    , T2398275.C94650857  as c9
    , T2398275.C160744894 as c11
    , T2398275.C527173733 as c13
    , T2398275.C318910879 as c14
    , T2398275.C486150724 as c15
    , T2398275.C266185075 as c16
    from
      (
        SELECT
          V191611106.EFT_USER_NUMBER           AS C128642526
        , V131818700.ACCOUNT_NUMBER            AS C69081989
        , V163247373.BANK_ACCOUNT_NAME         AS C141980689
        , V163247373.BANK_OR_BRANCH_NUMBER1    AS C148867288
        , V163247373.ORGANIZATION_NAME1        AS C268922336
        , V163247373.ORGANIZATION_NAME         AS C352088551
        , V163247373.BANK_OR_BRANCH_NUMBER     AS C426992922
        , V163247373.MASKED_BANK_ACCOUNT_NUM   AS C94650857
        , V390585951.PARTY_NUMBER              AS C160744894
        , V131818700.SITE_USE_ORIG_SYS_REF     AS C527173733
        , V131818700.PARTY_SITE_NUMBER         AS C318910879
        , V163247373.PRIMARY_FLAG              AS C486150724
        , V131818700.PRIMARY_FLAG              AS C266185075
        , V131818700.ACCOUNT_STATUS            AS C123057362
        , V131818700.CUST_ACCT_ID              AS C306970227
        , V131818700.PARTY_SITE_ID             AS PKA_PartySitePartySiteId0
        , V131818700.SITE_USE_ID               AS PKA_CustomerAccountSiteUseSit0
        , V163247373.INSTRUMENT_PAYMENT_USE_ID AS PKA_InstrumentPaymentUseId0
        , V163247373.EXT_BANK_ACCOUNT_ID       AS PKA_BankAccountExtBankAccount0
        , V163247373.ORGANIZATION_PROFILE_ID1  AS PKA_BankBranchOrganizationPro0
        , V163247373.EFFECTIVE_START_DATE1     AS PKA_BankBranchEffectiveStartD0
        , V163247373.EFFECTIVE_END_DATE1       AS PKA_BankBranchEffectiveEndDat0
        , V163247373.ORGANIZATION_PROFILE_ID   AS PKA_BankOrganizationProfileId0
        , V163247373.EFFECTIVE_START_DATE      AS PKA_BankEffectiveStartDate0
        , V163247373.EFFECTIVE_END_DATE        AS PKA_BankEffectiveEndDate0
        , V191611106.CONTACT_POINT_ID          AS PKA_BankBranchContactContactP0
        , V390585951.PARTY_ID                  AS PKA_PartyId0
        FROM
          (
            SELECT
              CustomerAccount.ACCOUNT_NUMBER
            , CustomerAccount.CUST_ACCOUNT_ID AS CUST_ACCT_ID
            , CustomerAccount.PARTY_ID        AS ACCOUNT_PARTY_ID
            , CustomerAccount.STATUS          AS ACCOUNT_STATUS
            , PartySite.PARTY_SITE_ID
            , PartySite.PARTY_SITE_NUMBER
            , CustomerAccountSiteUse.ORIG_SYSTEM_REFERENCE AS SITE_USE_ORIG_SYS_REF
            , CustomerAccountSiteUse.PRIMARY_FLAG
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
            , Bank.BANK_OR_BRANCH_NUMBER
            , Bank.EFFECTIVE_END_DATE
            , Bank.EFFECTIVE_START_DATE
            , Bank.ORGANIZATION_NAME
            , Bank.ORGANIZATION_PROFILE_ID
            , BankBranch.ORGANIZATION_PROFILE_ID AS ORGANIZATION_PROFILE_ID1
            , BankBranch.BANK_OR_BRANCH_NUMBER   AS BANK_OR_BRANCH_NUMBER1
            , BankBranch.EFFECTIVE_END_DATE      AS EFFECTIVE_END_DATE1
            , BankBranch.EFFECTIVE_START_DATE    AS EFFECTIVE_START_DATE1
            , BankBranch.ORGANIZATION_NAME       AS ORGANIZATION_NAME1
            FROM
              IBY_PMT_INSTR_USES_ALL   Use
            , IBY_EXTERNAL_PAYERS_ALL  Payers
            , IBY_EXT_BANK_ACCOUNTS    BankAccount
            , HZ_ORGANIZATION_PROFILES BankBranch
            , HZ_ORGANIZATION_PROFILES Bank
            WHERE
              (
                Use.EXT_PMT_PARTY_ID      = Payers.EXT_PAYER_ID(+)
                AND Use.INSTRUMENT_ID     = BankAccount.EXT_BANK_ACCOUNT_ID(+)
                AND BankAccount.BRANCH_ID = BankBranch.PARTY_ID(+)
                AND BankAccount.BANK_ID   = Bank.PARTY_ID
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
              Use.INSTRUMENT_PAYMENT_USE_ID
            , Payers.CUST_ACCOUNT_ID
            , BankBranchContact.CONTACT_POINT_ID
            , BankBranchContact.EFT_USER_NUMBER
            FROM
              IBY_PMT_INSTR_USES_ALL  Use
            , IBY_EXTERNAL_PAYERS_ALL Payers
            , IBY_EXT_BANK_ACCOUNTS   BankAccount
            , HZ_PARTIES              BankName
            , HZ_CONTACT_POINTS       BankBranchContact
            WHERE
              (
                (
                  Use.EXT_PMT_PARTY_ID    = Payers.EXT_PAYER_ID(+)
                  AND Use.INSTRUMENT_ID   = BankAccount.EXT_BANK_ACCOUNT_ID(+)
                  AND BankAccount.BANK_ID = BankName.PARTY_ID(+)
                  AND BankName.PARTY_ID   = BankBranchContact.OWNER_TABLE_ID(+)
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
                    Use.INSTRUMENT_TYPE = 'BANKACCOUNT'
                  )
                  AND
                  (
                    Use.PAYMENT_FLOW = 'FUNDS_CAPTURE'
                  )
                  AND
                  (
                    Payers.ACCT_SITE_USE_ID IS NULL
                  )
                )
              )
          )
          V191611106
        , (
            SELECT
              /*+ qb_name(CustomerPVO) */
              CustomerPartyPEO.PARTY_ID
            , CustomerPartyPEO.PARTY_NUMBER
            FROM
              HZ_PARTIES CustomerPartyPEO
          )
          V390585951
        WHERE
          (
            V131818700.SITE_USE_ID          = V163247373.ACCT_SITE_USE_ID(+)
            AND V131818700.CUST_ACCT_ID     = V191611106.CUST_ACCOUNT_ID(+)
            AND V131818700.ACCOUNT_PARTY_ID = V390585951.PARTY_ID(+)
          )
          AND
          (
            (
              (
                V131818700.ACCOUNT_NUMBER = '<ACCOUNT_NUMBER>'
              )
            )
            AND
            (
              (
                V131818700.PARTY_SITE_NUMBER = '51212'
              )
            )
            AND
            (
              (
                V390585951.PARTY_NUMBER = '150002'
              )
            )
          )
      )
      T2398275
  )
, SAWITH1 AS
  (
    select
      T2398276.C389230568 as c1
    , T2398276.C164164071 as c2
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
      T2398276
  )
, SAWITH2 AS
  (
    select
      T2398277.C389230568 as c1
    , T2398277.C164164071 as c2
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
      T2398277
  )
, SAWITH3 AS
  (
    select
      D1.c2  as c2
    , D1.c3  as c3
    , D1.c4  as c4
    , D1.c5  as c5
    , D1.c6  as c6
    , D1.c7  as c7
    , D1.c8  as c8
    , D1.c9  as c9
    , D2.c1  as c10
    , D1.c15 as c11
    , D1.c11 as c12
    , D3.c1  as c13
    , D1.c16 as c14
    , D1.c13 as c15
    , D1.c14 as c16
    from
      ( SAWITH0 D1
      left outer join
        SAWITH1 D2
        On
          D1.c15 = D2.c2)
      left outer join
        SAWITH2 D3
        On
          D1.c16 = D3.c2
  )
, SAWITH4 AS
  (
    select
      D901.c2                  as c2
    , D901.c3                  as c3
    , D901.c4                  as c4
    , D901.c5                  as c5
    , D901.c6                  as c6
    , D901.c7                  as c7
    , D901.c8                  as c8
    , D901.c9                  as c9
    , nvl(D901.c10 , D901.c11) as c10
    , D901.c12                 as c11
    , nvl(D901.c13 , D901.c14) as c12
    , D901.c15                 as c13
    , D901.c16                 as c14
    , D901.c11                 as c15
    , D901.c14                 as c16
    from
      SAWITH3 D901
  )
select distinct
  D1.c11 as c11
, D1.c3  as c3
, D1.c14 as c14
, D1.c4  as c4
, D1.c6  as c6
, D1.c5  as c5
, D1.c7  as c7
, D1.c8  as c8
, D1.c10 as c10
, D1.c15 as c15
, D1.c9  as c9
, D1.c12 as c12
, D1.c16 as c16
, D1.c13 as c13
, D1.c2  as c2
, 0      as c1
from
  SAWITH4 D1
order by
  c2
, c3
, c4
, c5
, c6
, c7
, c8
, c9
, c11
, c13
, c14
, c15
, c16