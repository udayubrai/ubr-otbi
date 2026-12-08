-- ============================================================
-- REPORT  : Accounting (suppliers)
-- MODULE  : 03_procure-to-pay / suppliers
-- TABLES  : HZ_PARTIES, HZ_PARTY_SITES, PER_PARTY_ID, POZ_ALL_SUPPLIER_CONTACTS_V, POZ_DF_SCORING_CRITERIA, POZ_SUPPLIER_ADDRESS_V, POZ_SUPPLIER_CONTACTS, POZ_SUPPLIER_SITES_ALL_M, POZ_SUPPLIERS
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 856.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : accounting
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
WITH SAWITH0 AS
  (
    select
      T5552905.C360777349 as c2
    , T5552905.C329450134 as c3
    , T5552905.C341483726 as c4
    , T5552905.C400587236 as c5
    , T5552905.C2153169   as c6
    , T5552905.C203825585 as c7
    , T5552905.C323161287 as c8
    , T5552905.C382218218 as c9
    from
      (
        SELECT
          V331195295.PARTY_SITE_NAME   AS C360777349
        , V331195295.EMAIL_ADDRESS     AS C329450134
        , V331195295.PERSON_FIRST_NAME AS C341483726
        , V331195295.PERSON_LAST_NAME  AS C400587236
        , V331195295.PHONE_NUMBER      AS C2153169
        , V448314251.PARTY_NAME1       AS C203825585
        , V448314251.SEGMENT1          AS C323161287
        , V250398895.VENDOR_SITE_CODE  AS C382218218
        , V368774317.PARTY_SITE_ID     AS C235363076
        , V327536137.CRITERION_ID      AS C229190129
        , V42215890.SUPP_PARTY_ID      AS C271792894
        , V42215890.VENDOR_ID          AS C117622387
        , V42215890.VENDOR_SITE_ID     AS C411544560
        , V42215890.PERSON_PARTY_ID    AS C52941634
        , V42215890.PRC_BU_ID          AS C273469138
        , V42215890.PARTY_SITE_ID      AS C90956994
        , V448314251.VENDOR_ID557      AS PKA_VendorId0
        , V448314251.PARTY_ID824       AS PKA_PartyPartyId0
        , V250398895.VENDOR_SITE_ID    AS PKA_VendorSiteId0
        , V331195295.SUP_PARTY_ID      AS PKA_SupPartyId0
        , V331195295.PER_PARTY_ID      AS PKA_PerPartyId0
        , V331195295.PARTY_SITE_ID3    AS PKA_PartySiteId0
        FROM
          (
            SELECT
              SupplierFactLessFact.SUPP_PARTY_ID
            , SupplierFactLessFact.VENDOR_ID
            , SupplierFactLessFact.VENDOR_SITE_ID
            , SupplierFactLessFact.PERSON_PARTY_ID
            , SupplierFactLessFact.PRC_BU_ID
            , SupplierFactLessFact.PARTY_SITE_ID
            , SupplierFactLessFact.CARRIER_ID
            FROM
              POZ_SUPP_SITES_CONTACTS_V SupplierFactLessFact
          )
          V42215890
        , (
            SELECT
              Supplier.SEGMENT1
            , Supplier.VENDOR_ID AS VENDOR_ID557
            , Party.PARTY_ID     AS PARTY_ID824
            , Party.PARTY_NAME   AS PARTY_NAME1
            FROM
              POZ_SUPPLIERS Supplier
            , HZ_PARTIES    Party
            WHERE
              (
                Supplier.PARTY_ID = Party.PARTY_ID
              )
              AND
              (
                (
                  1=1
                )
              )
          )
          V448314251
        , (
            SELECT
              DataFoxScoringCriteriaPEO.CRITERION_ID
            , DataFoxScoringCriteriaPEO.VENDOR_ID
            FROM
              poz_df_scoring_criteria DataFoxScoringCriteriaPEO
          )
          V327536137
        , (
            SELECT
              SupplierSite.VENDOR_SITE_CODE
            , SupplierSite.VENDOR_SITE_ID
            FROM
              POZ_SUPPLIER_SITES_ALL_M SupplierSite
          )
          V250398895
        , (
            SELECT
              AllSupplierContacts.SUP_PARTY_ID
            , AllSupplierContacts.PER_PARTY_ID
            , AllSupplierContacts.PERSON_FIRST_NAME
            , AllSupplierContacts.PERSON_LAST_NAME
            , AllSupplierContacts.PHONE_NUMBER
            , AllSupplierContacts.EMAIL_ADDRESS
            , SuppAddrContacts.INACTIVE_DATE AS INACTIVE_DATE2
            , PartySite.PARTY_SITE_ID        AS PARTY_SITE_ID3
            , PartySite.PARTY_SITE_NAME
            FROM
              POZ_ALL_SUPPLIER_CONTACTS_V AllSupplierContacts
            , POZ_SUPPLIER_CONTACTS       SuppAddrContacts
            , HZ_PARTY_SITES              PartySite
            WHERE
              (
                AllSupplierContacts.PER_PARTY_ID       = SuppAddrContacts.PER_PARTY_ID(+)
                AND SuppAddrContacts.ORG_PARTY_SITE_ID = PartySite.PARTY_SITE_ID(+)
              )
              AND
              (
                (
                  (
                    SuppAddrContacts.INACTIVE_DATE IS NULL
                  )
                )
              )
          )
          V331195295
        , (
            SELECT
              SupplierAddress.PARTY_SITE_ID
            FROM
              POZ_SUPPLIER_ADDRESS_V SupplierAddress
          )
          V368774317
        WHERE
          (
            V42215890.VENDOR_ID           = V448314251.VENDOR_ID557
            AND V448314251.VENDOR_ID557   = V327536137.VENDOR_ID(+)
            AND V42215890.VENDOR_SITE_ID  = V250398895.VENDOR_SITE_ID(+)
            AND V42215890.SUPP_PARTY_ID   = V331195295.SUP_PARTY_ID(+)
            AND V42215890.PERSON_PARTY_ID = V331195295.PER_PARTY_ID(+)
            AND V42215890.PARTY_SITE_ID   = V368774317.PARTY_SITE_ID(+)
          )
          AND
          (
            (
              (
                V448314251.PARTY_NAME1 = 'Carpenters Manufactory Limited'
              )
            )
          )
      )
      T5552905
  )
select
  D1.c1 as c1
, D1.c2 as c2
, D1.c3 as c3
, D1.c4 as c4
, D1.c5 as c5
, D1.c6 as c6
, D1.c7 as c7
, D1.c8 as c8
, D1.c9 as c9
from
  (
    select distinct
      0     as c1
    , D1.c2 as c2
    , D1.c3 as c3
    , D1.c4 as c4
    , D1.c5 as c5
    , D1.c6 as c6
    , D1.c7 as c7
    , D1.c8 as c8
    , D1.c9 as c9
    from
      SAWITH0 D1
    order by
      c7
    , c8
    , c2
    , c6
    , c3
    , c9
    , c4
    , c5
  )
  D1
where
  rownum <= 75001