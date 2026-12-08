-- ============================================================
-- REPORT  : Banks Customers (payables)
-- MODULE  : 03_procure-to-pay / payables
-- TABLES  : FND_SETID_SETS_VL, HZ_CUST_ACCT_SITES_ALL, HZ_ORIG_SYS_REFERENCES, HZ_ORIG_SYSTEMS_VL, HZ_PARTIES, IBY_EXT_BANK_ACCOUNTS, IBY_EXTERNAL_PAYERS_ALL, IBY_PMT_INSTR_USES_ALL
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 618.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : banks, customers
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
WITH SAWITH0 AS
  (
    select
      T2398275.C510271294 as c2
    , T2398275.C69081989  as c3
    , T2398275.C160744894 as c4
    , T2398275.C421708757 as c5
    from
      (
        SELECT
          V191611106.BANK_ACCOUNT_NAME   AS C510271294
        , V131818700.ACCOUNT_NUMBER      AS C69081989
        , V390585951.PARTY_NUMBER        AS C160744894
        , V162538279.ORIG_SYSTEM_NAME    AS C421708757
        , V131818700.ACCOUNT_STATUS      AS C123057362
        , V131818700.CUST_ACCT_ID        AS C306970227
        , V191611106.EXT_BANK_ACCOUNT_ID AS PKA_BankAccountExtBankAccount0
        , V390585951.PARTY_ID            AS PKA_PartyId0
        , V162538279.ORIG_SYSTEM_ID      AS PKA_OrigSystemOrigSystemId0
        FROM
          (
            SELECT
              CustomerAccount.ACCOUNT_NUMBER
            , CustomerAccount.CUST_ACCOUNT_ID AS CUST_ACCT_ID
            , CustomerAccount.PARTY_ID        AS ACCOUNT_PARTY_ID
            , CustomerAccount.STATUS          AS ACCOUNT_STATUS
            , CustomerAccountSite.SET_ID      AS CustomerAccountSite_SET_ID
            FROM
              HZ_CUST_ACCOUNTS       CustomerAccount
            , HZ_CUST_ACCT_SITES_ALL CustomerAccountSite
            , FND_SETID_SETS_VL      SetIdSet
            WHERE
              (
                (
                  CustomerAccount.CUST_ACCOUNT_ID = CustomerAccountSite.CUST_ACCOUNT_ID(+)
                  AND CustomerAccountSite.SET_ID  = SetIdSet.SET_ID(+)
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
              Use.INSTRUMENT_PAYMENT_USE_ID
            , Payers.CUST_ACCOUNT_ID
            , BankAccount.EXT_BANK_ACCOUNT_ID
            , BankAccount.BANK_ACCOUNT_NAME
            FROM
              IBY_PMT_INSTR_USES_ALL  Use
            , IBY_EXTERNAL_PAYERS_ALL Payers
            , IBY_EXT_BANK_ACCOUNTS   BankAccount
            WHERE
              (
                Use.EXT_PMT_PARTY_ID  = Payers.EXT_PAYER_ID(+)
                AND Use.INSTRUMENT_ID = BankAccount.EXT_BANK_ACCOUNT_ID(+)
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
            , ('HZ_PARTIES') AS TABLE_NAME
            FROM
              HZ_PARTIES CustomerPartyPEO
          )
          V390585951
        , (
            SELECT
              OriginalSystemReference.ORIG_SYSTEM_REF_ID
            , OriginalSystemReference.OWNER_TABLE_ID
            , OriginalSystemReference.OWNER_TABLE_NAME
            , OrigSystem.ORIG_SYSTEM_ID
            , OrigSystem.ORIG_SYSTEM_NAME
            FROM
              HZ_ORIG_SYS_REFERENCES OriginalSystemReference
            , HZ_ORIG_SYSTEMS_VL     OrigSystem
            WHERE
              OriginalSystemReference.ORIG_SYSTEM = OrigSystem.ORIG_SYSTEM(+)
          )
          V162538279
        WHERE
          V131818700.CUST_ACCT_ID         = V191611106.CUST_ACCOUNT_ID(+)
          AND V131818700.ACCOUNT_PARTY_ID = V390585951.PARTY_ID(+)
          AND V390585951.PARTY_ID         = V162538279.OWNER_TABLE_ID(+)
          AND V390585951.TABLE_NAME       = V162538279.OWNER_TABLE_NAME(+)
      )
      T2398275
  )
select
  D1.c1 as c1
, D1.c2 as c2
, D1.c3 as c3
, D1.c4 as c4
, D1.c5 as c5
from
  (
    select distinct
      0     as c1
    , D1.c2 as c2
    , D1.c3 as c3
    , D1.c4 as c4
    , D1.c5 as c5
    from
      SAWITH0 D1
    order by
      c5
    , c4
    , c3
    , c2
  )
  D1
where
  rownum <= 75001