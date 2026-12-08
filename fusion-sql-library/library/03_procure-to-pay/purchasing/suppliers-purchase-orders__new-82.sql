-- ============================================================
-- REPORT  : Suppliers Purchase Orders (purchasing)
-- MODULE  : 03_procure-to-pay / purchasing
-- TABLES  : EGP_CATEGORIES_VL, EGP_SYSTEM_ITEMS_B_V, HZ_PARTIES, PO_AGENT_ACCESSES, PO_HEADER_ID, PO_HEADER_ID1, PO_HEADERS_ALL, PO_LINE_ID, PO_SYSTEM_PARAMETERS_ALL, POZ_DF_SCORING_CRITERIA, POZ_SUPPLIERS
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 82.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : suppliers, purchase-orders
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
WITH SAWITH0 AS
  (
    select
      T5552905.C403221656 as c3
    , T5552905.C171903197 as c4
    , T5552905.C286688626 as c6
    , T5552905.C460297595 as c7
    , T5552905.C203825585 as c8
    , T5552905.C453017474 as c9
    , T5552905.C284554434 as c10
    , T5552905.C523995133 as c11
    , T5552905.C15565991  as c12
    , T5552905.C306253662 as c13
    from
      (
        SELECT
          V380216164.ITEM_DESCRIPTION    AS C403221656
        , V380216164.LINE_NUM            AS C171903197
        , V380216164.SEGMENT1246         AS C286688626
        , V380216164.TYPE_LOOKUP_CODE263 AS C460297595
        , V448314251.PARTY_NAME1         AS C203825585
        , V385839313.ITEM_NUMBER         AS C453017474
        , V380216164.ITEM_ID             AS C284554434
        , V380216164.VENDOR_PRODUCT_NUM  AS C523995133
        , V380216164.VENDOR_ID268        AS C15565991
        , V380216164.C_CATEGORY_NAME     AS C306253662
        , V327536137.CRITERION_ID        AS C229190129
        , V380216164.PO_LINE_ID          AS PKA_PoLineId0
        , V380216164.PO_HEADER_ID1       AS PKA_PurchasingDocumentHeaderP0
        , V380216164.C_CATEGORY_ID       AS PKA_CategoryCategoryId0
        , V448314251.PARTY_ID824         AS PKA_PartyPartyId0
        , V385839313.INVENTORY_ITEM_ID   AS PKA_InventoryItemId0
        , V385839313.ORGANIZATION_ID1596 AS PKA_OrganizationId0
        FROM
          (
            SELECT
              PurchasingDocumentLine.ITEM_DESCRIPTION
            , PurchasingDocumentLine.ITEM_ID
            , PurchasingDocumentLine.LINE_NUM
            , PurchasingDocumentLine.PO_LINE_ID
            , PurchasingDocumentLine.VENDOR_PRODUCT_NUM
            , PurchasingDocumentHeader.PO_HEADER_ID     AS PO_HEADER_ID1
            , PurchasingDocumentHeader.SEGMENT1         AS SEGMENT1246
            , PurchasingDocumentHeader.TYPE_LOOKUP_CODE AS TYPE_LOOKUP_CODE263
            , PurchasingDocumentHeader.VENDOR_ID        AS VENDOR_ID268
            , POSystemParameters.INVENTORY_ORGANIZATION_ID
            , Category.CATEGORY_ID   AS C_CATEGORY_ID
            , Category.CATEGORY_NAME AS C_CATEGORY_NAME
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
                AND
                (
                  (
                    (
                      (
                        (
                          PurchasingDocumentHeader.TYPE_LOOKUP_CODE = 'BLANKET'
                        )
                      )
                      OR
                      (
                        (
                          PurchasingDocumentHeader.TYPE_LOOKUP_CODE = 'CONTRACT'
                        )
                      )
                    )
                  )
                )
              )
          )
          V380216164
        , (
            SELECT
              Supplier.VENDOR_ID AS VENDOR_ID557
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
          V385839313
        WHERE
          (
            V380216164.VENDOR_ID268                  = V448314251.VENDOR_ID557
            AND V448314251.VENDOR_ID557              = V327536137.VENDOR_ID(+)
            AND V380216164.ITEM_ID                   = V385839313.INVENTORY_ITEM_ID(+)
            AND V380216164.INVENTORY_ORGANIZATION_ID = V385839313.ORGANIZATION_ID1596(+)
          )
          AND
          (
            (
              (
                V380216164.TYPE_LOOKUP_CODE263 = 'BLANKET'
              )
            )
          )
      )
      T5552905
  )
, SAWITH1 AS
  (
    select
      case
        when D1.c10 is null
          then
          case
            when D1.c11 is null
              then concat(concat(concat(D1.c3, '['), D1.c13), ']')
              else concat(concat(concat(cast(D1.c11 as VARCHAR ( 4000 ) ), '['), cast(D1.c12 as VARCHAR ( 4000 ) )), ']')
          end
          else D1.c9
      end   as c1
    , D1.c3 as c3
    , D1.c4 as c4
    , D1.c6 as c6
    , D1.c7 as c7
    , D1.c8 as c8
    from
      SAWITH0 D1
  )
, SAWITH2 AS
  (
    select distinct
      D0.c3 as c2
    , D0.c4 as c3
    , D0.c1 as c4
    , case
        when D0.c7 = 'BLANKET'
          then D0.c6
      end   as c5
    , D0.c8 as c6
    from
      SAWITH1 D0
  )
select
  D1.c1 as c1
, D1.c2 as c2
, D1.c3 as c3
, D1.c4 as c4
, D1.c5 as c5
, D1.c6 as c6
from
  (
    select
      0     as c1
    , D1.c2 as c2
    , D1.c3 as c3
    , D1.c4 as c4
    , D1.c5 as c5
    , D1.c6 as c6
    from
      SAWITH2 D1
    order by
      c5 desc
    , c2
    , c3
    , c4
    , c6
  )
  D1
where
  rownum <= 75001