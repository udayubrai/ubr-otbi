-- ============================================================
-- REPORT  : Shipments Purchase Orders (purchasing)
-- MODULE  : 03_procure-to-pay / purchasing
-- TABLES  : EGP_CATEGORIES_VL, EGP_SYSTEM_ITEMS_B_V, FND_COMPILED_MENU_FUNCTIONS, FND_GRANTS, FND_SESSION_ROLE_SETS, FUN_USER_ROLE_DATA_ASGNMNTS, PO_AGENT_ACCESSES, PO_GA_ORG_ASSIGNMENTS, PO_HEADER_ID, PO_HEADER_ID350, PO_HEADER_ID64, PO_HEADERS_ALL, PO_LINE_ID, PO_LINE_ID250, PO_LINES_ALL, PO_SYSTEM_PARAMETERS_ALL
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 68.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : shipments, purchase-orders
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
WITH SAWITH0 AS
  (
    select
      T2901757.C175363534 as c3
    , T2901757.C393319661 as c4
    , T2901757.C393481493 as c5
    , T2901757.C506702744 as c6
    , T2901757.C164081306 as c8
    , T2901757.C355800384 as c9
    , T2901757.C469448570 as c10
    , T2901757.C264809027 as c11
    , T2901757.C3014413   as c12
    , T2901757.C296674294 as c13
    from
      (
        SELECT
          V206528792.LINE_NUM232           AS C175363534
        , V206528792.LINE_LOCATION_ID      AS C393319661
        , V196696337.INVENTORY_ITEM_ID     AS C393481493
        , V206528792.SEGMENT1365           AS C506702744
        , V206528792.PO_HEADER_ID64        AS C107465562
        , V213513127.ITEM_NUMBER           AS C164081306
        , V206528792.ITEM_ID225            AS C355800384
        , V206528792.VENDOR_PRODUCT_NUM283 AS C469448570
        , V206528792.VENDOR_ID383          AS C264809027
        , V206528792.ITEM_DESCRIPTION224   AS C3014413
        , V206528792.C_CATEGORY_NAME       AS C296674294
        , V206528792.PO_LINE_ID250         AS PKA_PurchasingDocumentLinePoL0
        , V206528792.PO_HEADER_ID350       AS PKA_PurchasingDocumentHeaderP0
        , V206528792.C_CATEGORY_ID         AS PKA_CategoryCategoryId0
        , V196696337.ORGANIZATION_ID1596   AS PKA_OrganizationId0
        , V213513127.INVENTORY_ITEM_ID     AS PKA_InventoryItemId0
        , V213513127.ORGANIZATION_ID1596   AS PKA_OrganizationId1
        FROM
          (
            SELECT
              PurchasingDocumentShipment.LINE_LOCATION_ID
            , PurchasingDocumentShipment.PO_HEADER_ID   AS PO_HEADER_ID64
            , PurchasingDocumentLine.ITEM_DESCRIPTION   AS ITEM_DESCRIPTION224
            , PurchasingDocumentLine.ITEM_ID            AS ITEM_ID225
            , PurchasingDocumentLine.LINE_NUM           AS LINE_NUM232
            , PurchasingDocumentLine.PO_LINE_ID         AS PO_LINE_ID250
            , PurchasingDocumentLine.VENDOR_PRODUCT_NUM AS VENDOR_PRODUCT_NUM283
            , PurchasingDocumentHeader.PO_HEADER_ID     AS PO_HEADER_ID350
            , PurchasingDocumentHeader.SEGMENT1         AS SEGMENT1365
            , PurchasingDocumentHeader.VENDOR_ID        AS VENDOR_ID383
            , POSystemParameters.INVENTORY_ORGANIZATION_ID
            , Category.CATEGORY_ID   AS C_CATEGORY_ID
            , Category.CATEGORY_NAME AS C_CATEGORY_NAME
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
                      PurchasingDocumentHeader.REQ_BU_ID IN
                      (
                        select
                          POR_GRANTS_UTIL.get_default_financial_bu
                        from
                          dual
                      )
                    )
                    OR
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
                    OR EXISTS
                    (
                      SELECT
                        NULL
                      FROM
                        fnd_grants gnt
                      WHERE
                        exists
                        (
                          SELECT
                            /*+ index(fnd_session_role_sets FND_SESSION_ROLE_SETS_U1) no_unnest */
                            null
                          FROM
                            fnd_session_role_sets
                          WHERE
                            session_role_set_key = fnd_global.session_role_set_key
                            and role_guid        = gnt.grantee_key
                          UNION ALL
                          SELECT
                            fnd_global.user_guid AS path
                          FROM
                            dual
                          WHERE
                            fnd_global.user_guid = gnt.grantee_key
                        )
                        AND exists
                        (
                          select
                            /*+ no_unnest */
                            null
                          from
                            fnd_compiled_menu_functions cmf
                          where
                            cmf.function_id = 300000000011217
                            and cmf.menu_id = gnt.menu_id
                        )
                        AND gnt.object_id     = 300000000016683
                        AND gnt.grant_type    = 'ALLOW'
                        AND gnt.instance_type = 'SET'
                        AND gnt.start_date   <= SYSDATE
                        and
                        (
                          gnt.end_date is null
                          or gnt.end_date   >= sysdate
                        )
                        AND
                        (
                          (
                            gnt.CONTEXT_NAME is NULL
                          )
                          or
                          (
                            gnt.context_name is not null
                            and gnt.context_value   like fnd_global.get_conn_ds_attribute(gnt.context_name)
                          )
                        )
                        AND
                        (
                          gnt.instance_set_id = 300000000016687
                          AND
                          (
                            PurchasingDocumentHeader.type_lookup_code='STANDARD'
                            and PurchasingDocumentHeader.REQ_BU_ID IN
                            (
                              SELECT
                                ORG_ID
                              FROM
                                FUN_USER_ROLE_DATA_ASGNMNTS
                              WHERE
                                USER_GUID      = FND_GLOBAL.USER_GUID
                                AND ROLE_NAME  = GNT.ROLE_NAME
                                AND ACTIVE_FLAG='Y'
                            )
                          )
                          OR
                          (
                            PurchasingDocumentHeader.type_lookup_code IN ('BLANKET'
                                                                        ,'CONTRACT')
                            AND EXISTS
                            (
                              SELECT
                                1
                              FROM
                                FUN_USER_ROLE_DATA_ASGNMNTS FUN
                              , PO_GA_ORG_ASSIGNMENTS       BU
                              WHERE
                                FUN.USER_GUID                             = FND_GLOBAL.USER_GUID
                                AND FUN.ORG_ID                            =BU.REQ_BU_ID
                                AND PurchasingDocumentHeader.PO_HEADER_ID = BU.PO_HEADER_ID
                                AND FUN.ROLE_NAME                         = GNT.ROLE_NAME
                                AND FUN.ACTIVE_FLAG                       ='Y'
                            )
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
              ItemBasePEO.INVENTORY_ITEM_ID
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
          V196696337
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
            V206528792.ITEM_ID225                    = V196696337.INVENTORY_ITEM_ID(+)
            AND V206528792.INVENTORY_ORGANIZATION_ID = V196696337.ORGANIZATION_ID1596(+)
            AND V206528792.ITEM_ID225                = V213513127.INVENTORY_ITEM_ID(+)
            AND V206528792.INVENTORY_ORGANIZATION_ID = V213513127.ORGANIZATION_ID1596(+)
          )
          AND
          (
            (
              (
                V206528792.SEGMENT1365 = 'SVPO000080'
              )
            )
          )
      )
      T2901757
  )
, SAWITH1 AS
  (
    select
      case
        when D1.c9 is null
          then
          case
            when D1.c10 is null
              then concat(concat(concat(D1.c12, '['), D1.c13), ']')
              else concat(concat(concat(cast(D1.c10 as VARCHAR ( 4000 ) ), '['), cast(D1.c11 as VARCHAR ( 4000 ) )), ']')
          end
          else D1.c8
      end   as c2
    , D1.c3 as c3
    , D1.c4 as c4
    , D1.c5 as c5
    , D1.c6 as c6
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
from
  (
    select distinct
      0     as c1
    , D1.c2 as c2
    , D1.c3 as c3
    , D1.c4 as c4
    , D1.c5 as c5
    , D1.c6 as c6
    from
      SAWITH1 D1
    order by
      c6
    , c3
    , c5
    , c2
    , c4
  )
  D1
where
  rownum <= 75001