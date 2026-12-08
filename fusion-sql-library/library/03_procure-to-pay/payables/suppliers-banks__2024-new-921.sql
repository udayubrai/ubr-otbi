-- ============================================================
-- REPORT  : Suppliers Banks (payables)
-- MODULE  : 03_procure-to-pay / payables
-- TABLES  : HZ_PARTIES, IBY_EXT_BANK_ACCOUNTS, IBY_EXTERNAL_PAYEES_ALL, IBY_PMT_INSTR_USES_ALL, PO_AGENT_ACCESSES, POZ_SUPPLIER_ADDRESS_V, POZ_SUPPLIER_SITES_ALL_M, POZ_SUPPLIERS
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 921.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : suppliers, banks
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
WITH SAWITH0 AS
  (
    select
      /*+ inline */
      T5696733.C203825585   as c2
      , T5696733.C411050108 as c3
      , T5696733.C493654051 as c4
    from
      (
        SELECT
          V448314251.PARTY_NAME1                  AS C203825585
          , V31198876.REMIT_ADVICE_EMAIL          AS C411050108
          , V243405765.VENDOR_SITE_CODE           AS C493654051
          , V368774317.PARTY_SITE_ID              AS C235363076
          , V42215890.SUPP_PARTY_ID               AS C271792894
          , V42215890.VENDOR_ID                   AS C117622387
          , V42215890.VENDOR_SITE_ID              AS C411544560
          , V42215890.PERSON_PARTY_ID             AS C52941634
          , V42215890.PRC_BU_ID                   AS C273469138
          , V42215890.PARTY_SITE_ID               AS C90956994
          , V243405765.SITE_AGENT_ACCESSIBLE_FLAG AS C240317263
          , V31198876.EXT_PAYEE_ID                AS PKA_ExtPayeeId0
          , V448314251.PARTY_ID824                AS PKA_PartyPartyId0
          , V243405765.VENDOR_SITE_ID             AS PKA_VendorSiteId0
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
              Payee.EXT_PAYEE_ID
              , Payee.SUPPLIER_SITE_ID
              , Payee.REMIT_ADVICE_EMAIL
              , BankAccount.EXT_BANK_ACCOUNT_ID
            FROM
              IBY_EXTERNAL_PAYEES_ALL Payee
              , IBY_PMT_INSTR_USES_ALL Use
              , IBY_EXT_BANK_ACCOUNTS BankAccount
            WHERE
              (
                Payee.EXT_PAYEE_ID  = Use.EXT_PMT_PARTY_ID(           +)
              AND Use.INSTRUMENT_ID = BankAccount.EXT_BANK_ACCOUNT_ID(+))
            AND (
                (
                  (
                    Payee.SUPPLIER_SITE_ID IS NOT NULL ) ) )) V31198876
          , (
            SELECT
              Supplier.VENDOR_ID AS VENDOR_ID557
              , Party.PARTY_ID   AS PARTY_ID824
              , Party.PARTY_NAME AS PARTY_NAME1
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
              , SupplierSite.VENDOR_SITE_CODE
              , SupplierSite.VENDOR_SITE_ID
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
              POZ_SUPPLIER_SITES_ALL_M SupplierSite) V243405765
          , (
            SELECT
              SupplierAddress.PARTY_SITE_ID
            FROM
              POZ_SUPPLIER_ADDRESS_V SupplierAddress) V368774317
        WHERE
          (
            V42215890.VENDOR_SITE_ID   = V31198876.SUPPLIER_SITE_ID(+)
          AND V42215890.VENDOR_ID      = V448314251.VENDOR_ID557
          AND V42215890.VENDOR_SITE_ID = V243405765.VENDOR_SITE_ID(+)
          AND V42215890.PARTY_SITE_ID  = V368774317.PARTY_SITE_ID( +))
        AND (
            (
              (
                V448314251.PARTY_NAME1 = 'CM LOGISTICS' ) )
          AND (
              (
                (
                  V243405765.SITE_AGENT_ACCESSIBLE_FLAG = 'Y' ) )
            OR (
                (
                  V243405765.SITE_AGENT_ACCESSIBLE_FLAG IS NULL ) ) ) )) T5696733)
select
  D1.c1   as c1
  , D1.c2 as c2
  , D1.c3 as c3
  , D1.c4 as c4
from
  (
    select distinct
      0       as c1
      , D1.c2 as c2
      , D1.c3 as c3
      , D1.c4 as c4
    from
      SAWITH0 D1
    order by
      c2
      , c4
      , c3 ) D1
where
  rownum <= 75001