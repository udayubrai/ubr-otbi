-- ============================================================
-- REPORT  : Shipments Suppliers (purchasing)
-- MODULE  : 03_procure-to-pay / purchasing
-- TABLES  : EGP_CATEGORIES_VL, EGP_SYSTEM_ITEMS_B_V, PO_AGENT_ACCESSES, PO_HEADER_AMOUNT, PO_HEADER_ID, PO_HEADER_ID350, PO_HEADER_ID64, PO_HEADERS_ALL, PO_LINE_ID, PO_LINE_ID250, PO_LINE_LOCATIONS_ALL, PO_LINES_ALL, PO_SYSTEM_PARAMETERS_ALL, POZ_SUPPLIER_SITES_ALL_M
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 875.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : shipments, suppliers
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
WITH SAWITH0 AS
  (
    SELECT
      T2901757.C3014413   AS c2
    , T2901757.C175363534 AS c4
    , T2901757.C450834109 AS c5
    , T2901757.C506702744 AS c7
    , T2901757.C374221183 AS c8
    , T2901757.C382218218 AS c9
    , T2901757.C164081306 AS c11
    , T2901757.C355800384 AS c12
    , T2901757.C469448570 AS c13
    , T2901757.C264809027 AS c14
    , T2901757.C296674294 AS c15
    , T2901757.C182098313 AS c17
    FROM
      (
        SELECT
          V206528792.ITEM_DESCRIPTION224   AS C3014413
        , V206528792.LINE_NUM232           AS C175363534
        , V206528792.DISCOUNT              AS C450834109
        , V206528792.SEGMENT1365           AS C506702744
        , V206528792.PO_HEADER_AMOUNT      AS C374221183
        , V250398895.VENDOR_SITE_CODE      AS C382218218
        , V206528792.PO_HEADER_ID64        AS C107465562
        , V213513127.ITEM_NUMBER           AS C164081306
        , V206528792.ITEM_ID225            AS C355800384
        , V206528792.VENDOR_PRODUCT_NUM283 AS C469448570
        , V206528792.VENDOR_ID383          AS C264809027
        , V206528792.C_CATEGORY_NAME       AS C296674294
        , V206528792.LINE_LOCATION_ID      AS C393319661
        , V206528792.SHIPMENT_NUM117       AS C182098313
        , V206528792.PO_LINE_ID250         AS PKA_PurchasingDocumentLinePoL0
        , V206528792.PO_HEADER_ID350       AS PKA_PurchasingDocumentHeaderP0
        , V206528792.C_CATEGORY_ID         AS PKA_CategoryCategoryId0
        , V250398895.VENDOR_SITE_ID        AS PKA_VendorSiteId0
        , V213513127.INVENTORY_ITEM_ID     AS PKA_InventoryItemId0
        , V213513127.ORGANIZATION_ID1596   AS PKA_OrganizationId0
        FROM
          (
            SELECT
              PurchasingDocumentShipment.LINE_LOCATION_ID
            , PurchasingDocumentShipment.PO_HEADER_ID   AS PO_HEADER_ID64
            , PurchasingDocumentShipment.SHIPMENT_NUM   AS SHIPMENT_NUM117
            , PurchasingDocumentLine.ITEM_DESCRIPTION   AS ITEM_DESCRIPTION224
            , PurchasingDocumentLine.ITEM_ID            AS ITEM_ID225
            , PurchasingDocumentLine.LINE_NUM           AS LINE_NUM232
            , PurchasingDocumentLine.PO_LINE_ID         AS PO_LINE_ID250
            , PurchasingDocumentLine.VENDOR_PRODUCT_NUM AS VENDOR_PRODUCT_NUM283
            , PurchasingDocumentHeader.PO_HEADER_ID     AS PO_HEADER_ID350
            , PurchasingDocumentHeader.SEGMENT1         AS SEGMENT1365
            , PurchasingDocumentHeader.VENDOR_ID        AS VENDOR_ID383
            , PurchasingDocumentHeader.VENDOR_SITE_ID   AS VENDOR_SITE_ID385
            , POSystemParameters.INVENTORY_ORGANIZATION_ID
            , Category.CATEGORY_ID                                                                      AS C_CATEGORY_ID
            , Category.CATEGORY_NAME                                                                    AS C_CATEGORY_NAME
            , (PO_CORE_S.GET_ORDER_TOTAL('TXN_HEADER',PurchasingDocumentHeader.PO_HEADER_ID, 'N', 'N')) AS PO_HEADER_AMOUNT
            , PurchasingDocumentLine.DISCOUNT
            FROM
              PO_LINE_LOCATIONS_ALL    PurchasingDocumentShipment
            , PO_LINES_ALL             PurchasingDocumentLine
            , PO_HEADERS_ALL           PurchasingDocumentHeader
            , PO_SYSTEM_PARAMETERS_ALL POSystemParameters
            , EGP_CATEGORIES_VL        Category
            WHERE
              (
                PurchasingDocumentShipment.PO_LINE_ID   = PurchasingDocumentLine.PO_LINE_ID
                AND PurchasingDocumentLine.PO_HEADER_ID = PurchasingDocumentHeader.PO_HEADER_ID
                AND PurchasingDocumentHeader.PRC_BU_ID  = POSystemParameters.PRC_BU_ID
                AND PurchasingDocumentLine.CATEGORY_ID  = Category.CATEGORY_ID(+)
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
          V206528792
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
          V213513127
        WHERE
          (
            V206528792.VENDOR_SITE_ID385             = V250398895.VENDOR_SITE_ID
            AND V206528792.ITEM_ID225                = V213513127.INVENTORY_ITEM_ID(+)
            AND V206528792.INVENTORY_ORGANIZATION_ID = V213513127.ORGANIZATION_ID1596(+)
          )
          AND
          (
            (
              (
                V250398895.VENDOR_SITE_CODE = '12400Collection'
              )
            )
            -- AND
            -- (
              -- (
                -- V206528792.SEGMENT1365 = 'PO11010000193'
              -- )
            -- )
          )
      )
      T2901757
  )
, SAWITH1 AS
  (
    SELECT
      D1.c2 AS c2
    , CASE
        WHEN D1.c12 IS NULL
          THEN
          CASE
            WHEN D1.c13 IS NULL
              THEN concat(concat(concat(D1.c2, '['), D1.c15), ']')
              ELSE concat(concat(concat(CAST(D1.c13 AS VARCHAR ( 4000 ) ), '['), CAST(D1.c14 AS VARCHAR ( 4000 ) )), ']')
          END
          ELSE D1.c11
      END                             AS c3
    , D1.c4                           AS c4
    , D1.c5                           AS c5
    , CAST(D1.c17 AS VARCHAR ( 30 ) ) AS c6
    , D1.c7                           AS c7
    , D1.c8                           AS c8
    , D1.c9                           AS c9
    FROM
      SAWITH0 D1
  )
SELECT
  D1.c1 AS c1
, D1.c2 AS c2
, D1.c3 AS c3
, D1.c4 AS c4
, D1.c5 AS c5
, D1.c6 AS c6
, D1.c7 AS c7
, D1.c8 AS c8
, D1.c9 AS c9
FROM
  (
    SELECT DISTINCT
      0     AS c1
    , D1.c2 AS c2
    , D1.c3 AS c3
    , D1.c4 AS c4
    , D1.c5 AS c5
    , D1.c6 AS c6
    , D1.c7 AS c7
    , D1.c8 AS c8
    , D1.c9 AS c9
    FROM
      SAWITH1 D1
    ORDER BY
      c9
    , c7
    , c6
    , c4
    , c8
    , c3
    , c2
    , c5
  )
  D1
WHERE
  rownum <= 75001