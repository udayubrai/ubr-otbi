-- ============================================================
-- REPORT  : Suppliers Purchase Orders (hcm)
-- MODULE  : 06_people / hcm
-- TABLES  : HR_ALL_ORGANIZATION_UNITS_F, HR_ORGANIZATION_INFORMATION_F, HR_ORGANIZATION_UNITS_F_TL, HZ_PARTIES, PER_ALL_PEOPLE_F, PER_LOCATION_DETAILS_F_TL, PER_LOCATION_DETAILS_F_VL, PER_PERSON_NAMES_F_V, PO_AGENT_ACCESSES, PO_AGENTS_V, PO_HEADER_ID, POZ_SUPPLIER_SITES_ALL_M, POZ_SUPPLIERS
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 798.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : suppliers, purchase-orders
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
WITH SAWITH0 AS
  (
    select
      /*+ inline */
      T5263860.C70844917    as c2
      , T5263860.C449443397 as c3
      , T5263860.C515964178 as c4
      , T5263860.C383626871 as c5
      , T5263860.C303828467 as c6
      , T5263860.C505872914 as c7
      , T5263860.C203825585 as c8
      , T5263860.C382218218 as c9
    from
      (
        SELECT
          V357657636.LOCATION_CODE             AS C70844917
          , V173312525.LOCATION_CODE           AS C449443397
          , V223110586.FULL_NAME               AS C515964178
          , V21458579.NAME                     AS C383626871
          , V108805578.SEGMENT1669             AS C303828467
          , V428338139.NAME                    AS C505872914
          , V448314251.PARTY_NAME1             AS C203825585
          , V250398895.VENDOR_SITE_CODE        AS C382218218
          , V108805578.PO_HEADER_ID            AS C246171064
          , V21458579.ORGANIZATION_ID1         AS C267617898
          , V428338139.ORGANIZATION_ID1        AS C403666046
          , V173312525.LANGUAGE                AS C116677302
          , V357657636.LANGUAGE                AS C356662718
          , V448314251.PARTY_ID824             AS PKA_PartyPartyId0
          , V223110586.PERSON_NAME_ID          AS PKA_PersonNamePersonNameId0
          , V223110586.EFFECTIVE_START_DATE1   AS PKA_PersonNameEffectiveStartD0
          , V223110586.EFFECTIVE_END_DATE1     AS PKA_PersonNameEffectiveEndDat0
          , V250398895.VENDOR_SITE_ID          AS PKA_VendorSiteId0
          , V428338139.EFFECTIVE_START_DATE651 AS PKA_BusinessUnitDateFrom0
          , V428338139.EFFECTIVE_END_DATE8     AS PKA_BusinessUnitDateTo0
          , V428338139.ORGANIZATION_ID         AS PKA_OrganizationUnitTranslati0
          , V428338139.EFFECTIVE_START_DATE    AS PKA_OrganizationUnitTranslati1
          , V428338139.EFFECTIVE_END_DATE      AS PKA_OrganizationUnitTranslati2
          , V428338139.LANGUAGE                AS PKA_OrganizationUnitTranslati3
          , V173312525.LOCATION_DETAILS_ID61   AS PKA_LocationDetailsId0
          , V173312525.EFFECTIVE_START_DATE69  AS PKA_EffectiveStartDate0
          , V173312525.EFFECTIVE_END_DATE77    AS PKA_EffectiveEndDate0
          , V357657636.LOCATION_DETAILS_ID61   AS PKA_LocationDetailsId1
          , V357657636.EFFECTIVE_START_DATE69  AS PKA_EffectiveStartDate1
          , V357657636.EFFECTIVE_END_DATE77    AS PKA_EffectiveEndDate1
          , V21458579.EFFECTIVE_START_DATE651  AS PKA_BusinessUnitDateFrom1
          , V21458579.EFFECTIVE_END_DATE8      AS PKA_BusinessUnitDateTo1
          , V21458579.ORGANIZATION_ID          AS PKA_OrganizationUnitTranslati4
          , V21458579.EFFECTIVE_START_DATE     AS PKA_OrganizationUnitTranslati5
          , V21458579.EFFECTIVE_END_DATE       AS PKA_OrganizationUnitTranslati6
          , V21458579.LANGUAGE                 AS PKA_OrganizationUnitTranslati7
        FROM
          (
            SELECT
              PurchasingDocumentHeader.AGENT_ID              AS AGENT_ID80
              , PurchasingDocumentHeader.BILL_TO_LOCATION_ID AS BILL_TO_LOCATION_ID123
              , PurchasingDocumentHeader.PO_HEADER_ID
              , PurchasingDocumentHeader.PRC_BU_ID           AS PRC_BU_ID555
              , PurchasingDocumentHeader.REQ_BU_ID           AS REQ_BU_ID618
              , PurchasingDocumentHeader.SEGMENT1            AS SEGMENT1669
              , PurchasingDocumentHeader.SHIP_TO_LOCATION_ID AS SHIP_TO_LOCATION_ID704
              , PurchasingDocumentHeader.VENDOR_ID           AS VENDOR_ID829
              , PurchasingDocumentHeader.VENDOR_SITE_ID      AS VENDOR_SITE_ID843
            FROM
              PO_HEADERS_ALL PurchasingDocumentHeader
            WHERE
              (
                (
                  (
                    EXISTS
                    (
                      SELECT
                        0
                      FROM
                        PO_AGENT_ACCESSES PoAgentAccess
                      WHERE
                        PoAgentAccess.agent_id IN
                        (
                          SELECT
                            HRC_SESSION_UTIL.GET_USER_PERSONID
                          FROM
                            DUAL)
                      AND PoAgentAccess.PRC_BU_ID = PurchasingDocumentHeader.PRC_BU_ID
                      AND (
                          (
                            PurchasingDocumentHeader.type_lookup_code = 'STANDARD'
                          AND PoAgentAccess.access_action_code        = 'MANAGE_PURCHASE_ORDERS')
                        OR (
                            PurchasingDocumentHeader.type_lookup_code IN ('BLANKET'
                                                                         , 'CONTRACT')
                          AND PoAgentAccess.access_action_code = 'MANAGE_PURCHASE_AGREEMENTS') )
                      AND PoAgentAccess.active_flag            = 'Y'
                      AND PoAgentAccess.allowed_flag           = 'Y'
                      AND (
                          PoAgentAccess.access_others_level_code IN ('VIEW'
                                                                    ,'MODIFY'
                                                                    ,'FULL')
                        OR PurchasingDocumentHeader.agent_id = PoAgentAccess.agent_id) ))))
            AND (
                (
                  (
                    PurchasingDocumentHeader.TYPE_LOOKUP_CODE = 'STANDARD' ) ) ) ) V108805578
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
              Buyer.AGENT_ID
              , PersonName.EFFECTIVE_END_DATE   AS EFFECTIVE_END_DATE1
              , PersonName.EFFECTIVE_START_DATE AS EFFECTIVE_START_DATE1
              , PersonName.FULL_NAME
              , PersonName.PERSON_NAME_ID
            FROM
              PO_AGENTS_V Buyer
              , PER_ALL_PEOPLE_F Person
              , PER_PERSON_NAMES_F_V PersonName
            WHERE
              Buyer.AGENT_ID     = Person.PERSON_ID
            AND Person.PERSON_ID = PersonName.PERSON_ID
            AND (
                DATE'2024-05-10' BETWEEN Person.EFFECTIVE_START_DATE AND Person.EFFECTIVE_END_DATE)
            AND (
                DATE'2024-05-10' BETWEEN PersonName.EFFECTIVE_START_DATE AND PersonName.EFFECTIVE_END_DATE)) V223110586
          , (
            SELECT
              SupplierSite.VENDOR_SITE_CODE
              , SupplierSite.VENDOR_SITE_ID
            FROM
              POZ_SUPPLIER_SITES_ALL_M SupplierSite) V250398895
          , (
            SELECT
              OrganizationUnit.ORGANIZATION_ID        AS ORGANIZATION_ID1
              , OrganizationUnit.EFFECTIVE_START_DATE AS EFFECTIVE_START_DATE651
              , OrganizationUnit.EFFECTIVE_END_DATE   AS EFFECTIVE_END_DATE8
              , OrganizationInformation.ORG_INFORMATION_ID
              , OrganizationUnitTranslation.NAME
              , OrganizationUnitTranslation.ORGANIZATION_ID
              , OrganizationUnitTranslation.EFFECTIVE_START_DATE
              , OrganizationUnitTranslation.EFFECTIVE_END_DATE
              , OrganizationUnitTranslation.LANGUAGE
            FROM
              HR_ALL_ORGANIZATION_UNITS_F OrganizationUnit
              , HR_ORGANIZATION_INFORMATION_F OrganizationInformation
              , HR_ORGANIZATION_UNITS_F_TL OrganizationUnitTranslation
            WHERE
              OrganizationUnit.ORGANIZATION_ID = OrganizationInformation.ORGANIZATION_ID
            AND (
                'FUN_BUSINESS_UNIT')                  = OrganizationInformation.ORG_INFORMATION_CONTEXT
            AND OrganizationUnit.ORGANIZATION_ID      = OrganizationUnitTranslation.ORGANIZATION_ID
            AND OrganizationUnit.EFFECTIVE_START_DATE = OrganizationUnitTranslation.EFFECTIVE_START_DATE
            AND OrganizationUnit.EFFECTIVE_END_DATE   = OrganizationUnitTranslation.EFFECTIVE_END_DATE
            AND (
                USERENV('LANG')) = OrganizationUnitTranslation.LANGUAGE
            AND (
                DATE'2024-05-10' BETWEEN OrganizationUnit.EFFECTIVE_START_DATE AND OrganizationUnit.EFFECTIVE_END_DATE)
            AND (
                DATE'2024-05-10' BETWEEN OrganizationInformation.EFFECTIVE_START_DATE AND OrganizationInformation.EFFECTIVE_END_DATE)
            AND (
                DATE'2024-05-10' BETWEEN OrganizationUnitTranslation.EFFECTIVE_START_DATE AND OrganizationUnitTranslation.EFFECTIVE_END_DATE)) V428338139
          , (
            SELECT
              LocationDetailsTranslationPEO.LOCATION_DETAILS_ID    AS LOCATION_DETAILS_ID61
              , LocationDetailsTranslationPEO.EFFECTIVE_START_DATE AS EFFECTIVE_START_DATE69
              , LocationDetailsTranslationPEO.EFFECTIVE_END_DATE   AS EFFECTIVE_END_DATE77
              , LocationDetailsTranslationPEO.LANGUAGE
              , LocationDetailsTranslationPEO.LOCATION_CODE
              , LocationDetailsPEO.LOCATION_DETAILS_ID  AS LOCATION_DETAILS_ID178
              , LocationDetailsPEO.EFFECTIVE_START_DATE AS EFFECTIVE_START_DATE188
              , LocationDetailsPEO.EFFECTIVE_END_DATE   AS EFFECTIVE_END_DATE198
              , LocationDetailsPEO.LOCATION_ID
            FROM
              PER_LOCATION_DETAILS_F_VL LocationDetailsPEO
              , PER_LOCATION_DETAILS_F_TL LocationDetailsTranslationPEO
            WHERE
              LocationDetailsPEO.LOCATION_DETAILS_ID    = LocationDetailsTranslationPEO.LOCATION_DETAILS_ID
            AND LocationDetailsPEO.EFFECTIVE_START_DATE = LocationDetailsTranslationPEO.EFFECTIVE_START_DATE
            AND LocationDetailsPEO.EFFECTIVE_END_DATE   = LocationDetailsTranslationPEO.EFFECTIVE_END_DATE
            AND (
                DATE'2024-05-10' BETWEEN LocationDetailsPEO.EFFECTIVE_START_DATE AND LocationDetailsPEO.EFFECTIVE_END_DATE)
            AND (
                DATE'2024-05-10' BETWEEN LocationDetailsTranslationPEO.EFFECTIVE_START_DATE AND LocationDetailsTranslationPEO.EFFECTIVE_END_DATE)) V173312525
          , (
            SELECT
              LocationDetailsTranslationPEO.LOCATION_DETAILS_ID    AS LOCATION_DETAILS_ID61
              , LocationDetailsTranslationPEO.EFFECTIVE_START_DATE AS EFFECTIVE_START_DATE69
              , LocationDetailsTranslationPEO.EFFECTIVE_END_DATE   AS EFFECTIVE_END_DATE77
              , LocationDetailsTranslationPEO.LANGUAGE
              , LocationDetailsTranslationPEO.LOCATION_CODE
              , LocationDetailsPEO.LOCATION_DETAILS_ID  AS LOCATION_DETAILS_ID178
              , LocationDetailsPEO.EFFECTIVE_START_DATE AS EFFECTIVE_START_DATE188
              , LocationDetailsPEO.EFFECTIVE_END_DATE   AS EFFECTIVE_END_DATE198
              , LocationDetailsPEO.LOCATION_ID
            FROM
              PER_LOCATION_DETAILS_F_VL LocationDetailsPEO
              , PER_LOCATION_DETAILS_F_TL LocationDetailsTranslationPEO
            WHERE
              LocationDetailsPEO.LOCATION_DETAILS_ID    = LocationDetailsTranslationPEO.LOCATION_DETAILS_ID
            AND LocationDetailsPEO.EFFECTIVE_START_DATE = LocationDetailsTranslationPEO.EFFECTIVE_START_DATE
            AND LocationDetailsPEO.EFFECTIVE_END_DATE   = LocationDetailsTranslationPEO.EFFECTIVE_END_DATE
            AND (
                DATE'2024-05-10' BETWEEN LocationDetailsPEO.EFFECTIVE_START_DATE AND LocationDetailsPEO.EFFECTIVE_END_DATE)
            AND (
                DATE'2024-05-10' BETWEEN LocationDetailsTranslationPEO.EFFECTIVE_START_DATE AND LocationDetailsTranslationPEO.EFFECTIVE_END_DATE)) V357657636
          , (
            SELECT
              OrganizationUnit.ORGANIZATION_ID        AS ORGANIZATION_ID1
              , OrganizationUnit.EFFECTIVE_START_DATE AS EFFECTIVE_START_DATE651
              , OrganizationUnit.EFFECTIVE_END_DATE   AS EFFECTIVE_END_DATE8
              , OrganizationInformation.ORG_INFORMATION_ID
              , OrganizationUnitTranslation.NAME
              , OrganizationUnitTranslation.ORGANIZATION_ID
              , OrganizationUnitTranslation.EFFECTIVE_START_DATE
              , OrganizationUnitTranslation.EFFECTIVE_END_DATE
              , OrganizationUnitTranslation.LANGUAGE
            FROM
              HR_ALL_ORGANIZATION_UNITS_F OrganizationUnit
              , HR_ORGANIZATION_INFORMATION_F OrganizationInformation
              , HR_ORGANIZATION_UNITS_F_TL OrganizationUnitTranslation
            WHERE
              OrganizationUnit.ORGANIZATION_ID = OrganizationInformation.ORGANIZATION_ID
            AND (
                'FUN_BUSINESS_UNIT')                  = OrganizationInformation.ORG_INFORMATION_CONTEXT
            AND OrganizationUnit.ORGANIZATION_ID      = OrganizationUnitTranslation.ORGANIZATION_ID
            AND OrganizationUnit.EFFECTIVE_START_DATE = OrganizationUnitTranslation.EFFECTIVE_START_DATE
            AND OrganizationUnit.EFFECTIVE_END_DATE   = OrganizationUnitTranslation.EFFECTIVE_END_DATE
            AND (
                USERENV('LANG')) = OrganizationUnitTranslation.LANGUAGE
            AND (
                DATE'2024-05-10' BETWEEN OrganizationUnit.EFFECTIVE_START_DATE AND OrganizationUnit.EFFECTIVE_END_DATE)
            AND (
                DATE'2024-05-10' BETWEEN OrganizationInformation.EFFECTIVE_START_DATE AND OrganizationInformation.EFFECTIVE_END_DATE)
            AND (
                DATE'2024-05-10' BETWEEN OrganizationUnitTranslation.EFFECTIVE_START_DATE AND OrganizationUnitTranslation.EFFECTIVE_END_DATE)) V21458579
        WHERE
          (
            V108805578.VENDOR_ID829             = V448314251.VENDOR_ID557
          AND V108805578.AGENT_ID80             = V223110586.AGENT_ID(+)
          AND V108805578.VENDOR_SITE_ID843      = V250398895.VENDOR_SITE_ID
          AND V108805578.REQ_BU_ID618           = V428338139.ORGANIZATION_ID1(+)
          AND V108805578.BILL_TO_LOCATION_ID123 = V173312525.LOCATION_ID(     +)
          AND V108805578.SHIP_TO_LOCATION_ID704 = V357657636.LOCATION_ID(     +)
          AND V108805578.PRC_BU_ID555           = V21458579.ORGANIZATION_ID1)
        AND (
            (
              (
                V108805578.SEGMENT1669 = 'PO-IFI-100207' ) )
          AND (
              (
                (
                  V357657636.LANGUAGE = 'US' ) )
            OR (
                (
                  V357657636.LANGUAGE IS NULL ) ) )
          AND (
              (
                (
                  V173312525.LANGUAGE = 'US' ) )
            OR (
                (
                  V173312525.LANGUAGE IS NULL ) ) ) )) T5263860)
select
  D1.c1   as c1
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
      0       as c1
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
      c6
      , c5
      , c7
      , c8
      , c9
      , c4
      , c3
      , c2 ) D1
where
  rownum <= 75001