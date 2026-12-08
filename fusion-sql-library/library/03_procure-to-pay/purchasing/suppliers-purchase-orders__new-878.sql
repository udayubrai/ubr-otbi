-- ============================================================
-- REPORT  : Suppliers Purchase Orders (purchasing)
-- MODULE  : 03_procure-to-pay / purchasing
-- TABLES  : EGP_CATEGORIES_VL, EGP_SYSTEM_ITEMS_B_V, FND_LOOKUPS, HZ_PARTIES, PO_AGENT_ACCESSES, PO_HEADER_AMOUNT, PO_HEADER_ID, PO_HEADER_ID1, PO_HEADER_ID124, PO_HEADERS_ALL, PO_LINE_ID, PO_LINES_ALL, PO_SYSTEM_PARAMETERS_ALL, POZ_DF_SCORING_CRITERIA, POZ_SUPPLIER_CONTACTS, POZ_SUPPLIERS, POZ_SUPPLIERS_V
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 878.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : suppliers, purchase-orders
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
WITH SAWITH0 AS
  (
    select
      T5830109.C414716844 as c2
    , T5830109.C324808346 as c4
    , T5830109.C445483104 as c5
    , T5830109.C209990322 as c6
    , T5830109.C201550125 as c7
    , T5830109.C203825585 as c8
    , T5830109.C323161287 as c9
    , T5830109.C482920678 as c11
    , T5830109.C368836560 as c12
    , T5830109.C408177605 as c13
    , T5830109.C44511055  as c14
    , T5830109.C373376482 as c15
    from
      (
        SELECT
          V278099157.ITEM_DESCRIPTION    AS C414716844
        , V278099157.SEGMENT1246         AS C324808346
        , V278099157.PO_HEADER_AMOUNT    AS C445483104
        , V295518188.EMAIL_ADDRESS339    AS C209990322
        , V122537103.ORGANIZATION_TYPE_v AS C201550125
        , V448314251.PARTY_NAME1         AS C203825585
        , V448314251.SEGMENT1            AS C323161287
        , V278099157.PO_HEADER_ID124     AS C363788788
        , V141657202.ITEM_NUMBER         AS C482920678
        , V278099157.ITEM_ID             AS C368836560
        , V278099157.VENDOR_PRODUCT_NUM  AS C408177605
        , V278099157.VENDOR_ID268        AS C44511055
        , V278099157.C_CATEGORY_NAME     AS C373376482
        , V278099157.PO_HEADER_ID1       AS C396518626
        , V327536137.CRITERION_ID        AS C229190129
        , V278099157.PO_LINE_ID          AS PKA_PoLineId0
        , V278099157.C_CATEGORY_ID       AS PKA_CategoryCategoryId0
        , V448314251.VENDOR_ID557        AS PKA_VendorId0
        , V448314251.PARTY_ID824         AS PKA_PartyPartyId0
        , V122537103.s_k_5000            AS PKA_s_k_50000
        , V295518188.PARTY_ID            AS PKA_PartyPartyId1
        , V141657202.INVENTORY_ITEM_ID   AS PKA_InventoryItemId0
        , V141657202.ORGANIZATION_ID1596 AS PKA_OrganizationId0
        FROM
          (
            SELECT
              PurchasingDocumentLine.ITEM_DESCRIPTION
            , PurchasingDocumentLine.ITEM_ID
            , PurchasingDocumentLine.PO_HEADER_ID AS PO_HEADER_ID124
            , PurchasingDocumentLine.PO_LINE_ID
            , PurchasingDocumentLine.VENDOR_PRODUCT_NUM
            , PurchasingDocumentHeader.PO_HEADER_ID      AS PO_HEADER_ID1
            , PurchasingDocumentHeader.SEGMENT1          AS SEGMENT1246
            , PurchasingDocumentHeader.VENDOR_CONTACT_ID AS VENDOR_CONTACT_ID267
            , PurchasingDocumentHeader.VENDOR_ID         AS VENDOR_ID268
            , POSystemParameters.INVENTORY_ORGANIZATION_ID
            , Category.CATEGORY_ID                                                                     AS C_CATEGORY_ID
            , Category.CATEGORY_NAME                                                                   AS C_CATEGORY_NAME
            , (PO_CORE_S.GET_ORDER_TOTAL('TXN_HEADER',PurchasingDocumentHeader.PO_HEADER_ID, 'N','N')) AS PO_HEADER_AMOUNT
            FROM
              PO_LINES_ALL             PurchasingDocumentLine
            , PO_HEADERS_ALL           PurchasingDocumentHeader
            , PO_SYSTEM_PARAMETERS_ALL POSystemParameters
            , EGP_CATEGORIES_VL        Category
            WHERE
              (
                PurchasingDocumentLine.PO_HEADER_ID    = PurchasingDocumentHeader.PO_HEADER_ID
                AND PurchasingDocumentHeader.PRC_BU_ID = POSystemParameters.PRC_BU_ID
                AND PurchasingDocumentLine.CATEGORY_ID = Category.CATEGORY_ID(+)
              )
              AND
              (
                (
                  (
                    (
                      PurchasingDocumentHeader.TYPE_LOOKUP_CODE = 'STANDARD'
                    )
                  )
                )
                AND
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
                              DUAL
                          )
                          AND PoAgentAccess.PRC_BU_ID = PurchasingDocumentHeader.PRC_BU_ID
                          AND
                          (
                            (
                              PurchasingDocumentHeader.type_lookup_code = 'STANDARD'
                              AND PoAgentAccess.access_action_code      = 'MANAGE_PURCHASE_ORDERS'
                            )
                            OR
                            (
                              PurchasingDocumentHeader.type_lookup_code IN ('BLANKET'
                                                                          , 'CONTRACT')
                              AND PoAgentAccess.access_action_code = 'MANAGE_PURCHASE_AGREEMENTS'
                            )
                          )
                          AND PoAgentAccess.active_flag  = 'Y'
                          AND PoAgentAccess.allowed_flag = 'Y'
                          AND
                          (
                            PoAgentAccess.access_others_level_code IN ('VIEW'
                                                                     ,'MODIFY'
                                                                     ,'FULL')
                            OR PurchasingDocumentHeader.agent_id = PoAgentAccess.agent_id
                          )
                      )
                    )
                  )
                )
              )
          )
          V278099157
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
              BIFlexfieldEO.VENDOR_ID AS s_k_5000
            , (
                select
                  MEANING
                from
                  FND_LOOKUPS
                where
                  (
                    LOOKUP_TYPE = 'ORA_JEIL_ORGANIZATION_TYPE'
                  )
                  AND
                  (
                    LOOKUP_CODE=decode(BIFlexfieldEO.GLOBAL_ATTRIBUTE_CATEGORY
                                       ,'JE_IL_WITHHOLDING', BIFlexfieldEO.GLOBAL_ATTRIBUTE15
                                       , null)
                  )
              )
              AS ORGANIZATION_TYPE_v
            , BIFlexfieldEO.GLOBAL_ATTRIBUTE1
            , BIFlexfieldEO.GLOBAL_ATTRIBUTE11
            , BIFlexfieldEO.GLOBAL_ATTRIBUTE13
            , BIFlexfieldEO.GLOBAL_ATTRIBUTE14
            , BIFlexfieldEO.GLOBAL_ATTRIBUTE15
            , BIFlexfieldEO.GLOBAL_ATTRIBUTE16
            , BIFlexfieldEO.GLOBAL_ATTRIBUTE17
            , BIFlexfieldEO.GLOBAL_ATTRIBUTE2
            , BIFlexfieldEO.GLOBAL_ATTRIBUTE3
            , BIFlexfieldEO.GLOBAL_ATTRIBUTE4
            , BIFlexfieldEO.GLOBAL_ATTRIBUTE5
            , BIFlexfieldEO.GLOBAL_ATTRIBUTE6
            , BIFlexfieldEO.GLOBAL_ATTRIBUTE7
            , BIFlexfieldEO.GLOBAL_ATTRIBUTE8
            , BIFlexfieldEO.GLOBAL_ATTRIBUTE9
            , BIFlexfieldEO.GLOBAL_ATTRIBUTE_DATE1
            , BIFlexfieldEO.GLOBAL_ATTRIBUTE_NUMBER1
            , BIFlexfieldEO.GLOBAL_ATTRIBUTE_NUMBER2
            , BIFlexfieldEO.GLOBAL_ATTRIBUTE_NUMBER3
            , BIFlexfieldEO.GLOBAL_ATTRIBUTE_NUMBER4
            FROM
              POZ_SUPPLIERS_V BIFlexfieldEO
          )
          V122537103
        , (
            SELECT
              SupplierContact.VENDOR_CONTACT_ID
            , Party.EMAIL_ADDRESS AS EMAIL_ADDRESS339
            , Party.PARTY_ID
            FROM
              POZ_SUPPLIER_CONTACTS SupplierContact
            , HZ_PARTIES            Party
            WHERE
              (
                SupplierContact.PER_PARTY_ID = Party.PARTY_ID
              )
              AND
              (
                (
                  1=1
                )
              )
          )
          V295518188
        , (
            SELECT
              ItemBasePEO.INVENTORY_ITEM_ID
            , ItemBasePEO.ITEM_NUMBER
            , ItemBasePEO.ORGANIZATION_ID AS ORGANIZATION_ID1596
            FROM
              EGP_SYSTEM_ITEMS_B_V ItemBasePEO
            WHERE
              (
                (
                  ItemBasePEO.TEMPLATE_ITEM_FLAG = 'N'
                )
              )
          )
          V141657202
        WHERE
          V278099157.VENDOR_ID268                  = V448314251.VENDOR_ID557
          AND V448314251.VENDOR_ID557              = V327536137.VENDOR_ID(+)
          AND V448314251.VENDOR_ID557              = V122537103.s_k_5000(+)
          AND V278099157.VENDOR_CONTACT_ID267      = V295518188.VENDOR_CONTACT_ID(+)
          AND V278099157.ITEM_ID                   = V141657202.INVENTORY_ITEM_ID(+)
          AND V278099157.INVENTORY_ORGANIZATION_ID = V141657202.ORGANIZATION_ID1596(+)
      )
      T5830109
  )
, SAWITH1 AS
  (
    select
      D1.c2 as c2
    , case
        when D1.c12 is null
          then
          case
            when D1.c13 is null
              then concat(concat(concat(D1.c2, '['), D1.c15), ']')
              else concat(concat(concat(cast(D1.c13 as VARCHAR ( 4000 ) ), '['), cast(D1.c14 as VARCHAR ( 4000 ) )), ']')
          end
          else D1.c11
      end   as c3
    , D1.c4 as c4
    , D1.c5 as c5
    , D1.c6 as c6
    , D1.c7 as c7
    , D1.c8 as c8
    , D1.c9 as c9
    from
      SAWITH0 D1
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
      SAWITH1 D1
    order by
      c4
    , c3
    , c5
    , c2
    , c6
    , c7
    , c8
    , c9
  )
  D1
where
  rownum <= 75001