-- ============================================================
-- REPORT  : Accounting (suppliers)
-- MODULE  : 03_procure-to-pay / suppliers
-- TABLES  : FND_TERRITORIES_VL, HZ_PARTIES, HZ_PARTY_SITES, PO_AGENT_ACCESSES, POZ_SUPPLIER_ADDRESS_V, POZ_SUPPLIER_SITES_ALL_M, POZ_SUPPLIERS
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 392.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : accounting
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
WITH SAWITH0 AS
  (
    select
      /*+ inline */
      T5696733.C215169613   as c2
      , T5696733.C527080269 as c3
      , T5696733.C15026289  as c4
      , T5696733.C203825585 as c5
      , T5696733.C323161287 as c6
      , T5696733.C459240252 as c7
    from
      (
        SELECT
          V368774317.ADDRESS1                     AS C215169613
          , V368774317.POSTAL_CODE                AS C527080269
          , V235296402.TERRITORY_SHORT_NAME       AS C15026289
          , V448314251.PARTY_NAME1                AS C203825585
          , V448314251.SEGMENT1                   AS C323161287
          , V243405765.PARTY_SITE_NAME            AS C459240252
          , V368774317.PARTY_SITE_ID              AS C235363076
          , V42215890.SUPP_PARTY_ID               AS C271792894
          , V42215890.VENDOR_ID                   AS C117622387
          , V42215890.VENDOR_SITE_ID              AS C411544560
          , V42215890.PERSON_PARTY_ID             AS C52941634
          , V42215890.PRC_BU_ID                   AS C273469138
          , V42215890.PARTY_SITE_ID               AS C90956994
          , V243405765.SITE_AGENT_ACCESSIBLE_FLAG AS C240317263
          , V235296402.TERRITORY_CODE             AS PKA_TerritoryTerritoryCode0
          , V448314251.VENDOR_ID557               AS PKA_VendorId0
          , V448314251.PARTY_ID824                AS PKA_PartyPartyId0
          , V243405765.VENDOR_SITE_ID             AS PKA_VendorSiteId0
          , V243405765.PARTY_SITE_ID965           AS PKA_PartySitePartySiteId0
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
              POZ_SUPP_SITES_CONTACTS_V SupplierFactLessFact) V42215890
          , (
            SELECT
              SupplierAddress.PARTY_SITE_ID
              , SupplierAddress.PARTY_ID
              , Territory.TERRITORY_CODE
              , Territory.TERRITORY_SHORT_NAME
            FROM
              POZ_SUPPLIER_ADDRESS_V SupplierAddress
              , FND_TERRITORIES_VL Territory
            WHERE
              SupplierAddress.COUNTRY = Territory.TERRITORY_CODE(+)) V235296402
          , (
            SELECT
              Supplier.SEGMENT1
              , Supplier.VENDOR_ID AS VENDOR_ID557
              , Party.PARTY_ID     AS PARTY_ID824
              , Party.PARTY_NAME   AS PARTY_NAME1
            FROM
              POZ_SUPPLIERS Supplier
              , HZ_PARTIES Party
            WHERE
              (
                Supplier.PARTY_ID = Party.PARTY_ID)
            AND (
                (
                  1=1))) V448314251
          , (
            SELECT
              SupplierSite.PRC_BU_ID
              , SupplierSite.VENDOR_SITE_ID
              , PartySite.PARTY_SITE_ID AS PARTY_SITE_ID965
              , PartySite.PARTY_SITE_NAME
              , (
                case
                when
                  fnd_profile.value('POZ_AGENT_SECURITY_OTBI_ENABLED') = 'Y'
                then
                  (
                    CASE
                    WHEN
                      exists
                      (
                        select
                          1
                        from
                          PO_AGENT_ACCESSES PoAgentAccess
                        where
                          PoAgentAccess.agent_id             = HRC_SESSION_UTIL.get_user_personid
                        and PoAgentAccess.prc_bu_id          = SupplierSite.prc_bu_id
                        and PoAgentAccess.access_action_code = 'MANAGE_SUPPLIERS'
                        and PoAgentAccess.active_flag        = 'Y'
                        and PoAgentAccess.allowed_flag       = 'Y')
                    THEN
                      'Y'
                    ELSE
                      'N'
                    END )
                else
                  'Y'
                end) AS SITE_AGENT_ACCESSIBLE_FLAG
            FROM
              POZ_SUPPLIER_SITES_ALL_M SupplierSite
              , HZ_PARTY_SITES PartySite
            WHERE
              SupplierSite.PARTY_SITE_ID = PartySite.PARTY_SITE_ID(+)) V243405765
          , (
            SELECT
              SupplierAddress.PARTY_SITE_ID
              , SupplierAddress.ADDRESS1
              , SupplierAddress.POSTAL_CODE
            FROM
              POZ_SUPPLIER_ADDRESS_V SupplierAddress) V368774317
        WHERE
          (
            V42215890.SUPP_PARTY_ID    = V235296402.PARTY_ID(+)
          AND V42215890.VENDOR_ID      = V448314251.VENDOR_ID557
          AND V42215890.VENDOR_SITE_ID = V243405765.VENDOR_SITE_ID(+)
          AND V42215890.PARTY_SITE_ID  = V368774317.PARTY_SITE_ID( +))
        AND (
            (
              (
                V243405765.SITE_AGENT_ACCESSIBLE_FLAG = 'Y' ) )
          OR (
              (
                V243405765.SITE_AGENT_ACCESSIBLE_FLAG IS NULL ) ) )) T5696733)
select
  D1.c1   as c1
  , D1.c2 as c2
  , D1.c3 as c3
  , D1.c4 as c4
  , D1.c5 as c5
  , D1.c6 as c6
  , D1.c7 as c7
from
  (
    select distinct
      0       as c1
      , D1.c2 as c2
      , D1.c3 as c3
      , D1.c4 as c4
      , D1.c5 as c5
      , D1.c6 as c6
      , D1.c7 as c7
    from
      SAWITH0 D1
    order by
      c7
      , c5
      , c6
      , c2
      , c3
      , c4 ) D1
where
  rownum <= 75001