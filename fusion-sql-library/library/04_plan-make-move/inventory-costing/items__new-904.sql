-- ============================================================
-- REPORT  : Items (inventory-costing)
-- MODULE  : 04_plan-make-move / inventory-costing
-- TABLES  : EGP_SYSTEM_ITEMS_B_V, FND_COMPILED_MENU_FUNCTIONS, FND_GRANTS, FND_SESSION_ROLE_SETS, FUN_USER_ROLE_DATA_ASGNMNTS, INV_ITEM_SUB_INVENTORIES, INV_LOT_NUMBERS, INV_ORG_PARAMETERS, INV_SECONDARY_INVENTORIES, INV_TRANSACTION_LOT_NUMBERS
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 904.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : items
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
WITH SAWITH0 AS
  (
    select
      T4529278.C532986276 as c3
    , T4529278.C197543648 as c5
    , T4529278.C329208277 as c10
    , T4529278.C393481493 as c11
    , T4529278.C218999566 as c12
    , T4529278.C477808787 as c13
    , T4529278.C166020473 as c14
    , T4529278.C129201822 as c15
    , T4529278.C309908348 as c16
    from
      (
        SELECT
          V196696337.ITEM_NUMBER              AS C532986276
        , V235571096.SECONDARY_INVENTORY      AS C197543648
        , V196696337.BOM_ITEM_TYPE            AS C329208277
        , V196696337.INVENTORY_ITEM_ID        AS C393481493
        , V196696337.ITEM_TYPE                AS C218999566
        , V71049687.STATUS_ID                 AS C477808787
        , V364344387.INVENTORY_ATP_CODE       AS C166020473
        , V364344387.AVAILABILITY_TYPE        AS C129201822
        , V364344387.RESERVABLE_TYPE          AS C309908348
        , V500774465.TRANSACTION_QUANTITY     AS C19195764
        , V500774465.TRANSACTION_ID           AS PKA_TransactionId0
        , V235571096.INVENTORY_ITEM_ID        AS PKA_InventoryItemId0
        , V235571096.ORGANIZATION_ID          AS PKA_OrganizationId0
        , V196696337.ORGANIZATION_ID1596      AS PKA_OrganizationId1
        , V364344387.SECONDARY_INVENTORY_NAMESECONDARY_INVENTORY_NAME AS PKA_SecondaryInventoryName0
        , V364344387.ORGANIZATION_ID          AS PKA_OrganizationId2
        , V71049687.INVENTORY_ITEM_ID         AS PKA_InventoryItemId1
        , V71049687.ORGANIZATION_ID           AS PKA_OrganizationId3
        , V71049687.LOT_NUMBER                AS PKA_LotNumber0
        FROM
          (
            SELECT
              InventoryTransactionPEO.TRANSACTION_ID
            , InventoryTransactionPEO.INVENTORY_ITEM_ID
            , InventoryTransactionPEO.ORGANIZATION_ID AS ORGANIZATION_ID604
            , InventoryTransactionPEO.SUBINVENTORY_CODE
            , InventoryTransactionPEO.TRANSACTION_QUANTITY
            , InventoryTranLotDetailPEO.INVENTORY_ITEM_ID AS LDPEO_INVENTORY_ITEM_ID1
            , InventoryTranLotDetailPEO.LOT_NUMBER        AS LDPEO_LOT_NUMBER
            , InventoryTranLotDetailPEO.ORGANIZATION_ID   AS LDPEO_ORGANIZATION_ID1
            FROM
              INV_MATERIAL_TXNS           InventoryTransactionPEO
            , INV_ORG_PARAMETERS          ItemOrganizationParameterPEO
            , INV_TRANSACTION_LOT_NUMBERS InventoryTranLotDetailPEO
            WHERE
              (
                InventoryTransactionPEO.ORGANIZATION_ID    = ItemOrganizationParameterPEO.ORGANIZATION_ID(+)
                AND InventoryTransactionPEO.TRANSACTION_ID = InventoryTranLotDetailPEO.TRANSACTION_ID(+)
              )
              AND
              (
                (
                  (
                    EXISTS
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
                            cmf.function_id = 300000000026458
                            and cmf.menu_id = gnt.menu_id
                        )
                        AND gnt.object_id     = 300000000018680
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
                          gnt.instance_set_id = 300000000018683
                          AND InventoryTransactionPEO.ORGANIZATION_ID IN
                          (
                            SELECT
                              INV_ORGANIZATION_ID
                            FROM
                              FUN_USER_ROLE_DATA_ASGNMNTS
                            WHERE
                              USER_GUID        = FND_GLOBAL.USER_GUID
                              AND ROLE_NAME    = GNT.ROLE_NAME
                              AND ACTIVE_FLAG <> 'N'
                          )
                        )
                    )
                  )
                )
              )
          )
          V500774465
        , (
            SELECT
              MtlItemSubInventories.INVENTORY_ITEM_ID
            , MtlItemSubInventories.ORGANIZATION_ID
            , MtlItemSubInventories.SECONDARY_INVENTORY
            FROM
              INV_ITEM_SUB_INVENTORIES MtlItemSubInventories
          )
          V235571096
        , (
            SELECT
              ItemBasePEO.BOM_ITEM_TYPE
            , ItemBasePEO.INVENTORY_ITEM_ID
            , ItemBasePEO.ITEM_NUMBER
            , ItemBasePEO.ITEM_TYPE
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
              InvSubinvPEO.AVAILABILITY_TYPE
            , InvSubinvPEO.INVENTORY_ATP_CODE
            , InvSubinvPEO.ORGANIZATION_ID
            , InvSubinvPEO.RESERVABLE_TYPE
            , InvSubinvPEO.SECONDARY_INVENTORY_NAME
            FROM
              INV_SECONDARY_INVENTORIES InvSubinvPEO
          )
          V364344387
        , (
            SELECT
              InvLotPEO.ORGANIZATION_ID
            , InvLotPEO.INVENTORY_ITEM_ID
            , InvLotPEO.LOT_NUMBER
            , InvLotPEO.STATUS_ID
            FROM
              INV_LOT_NUMBERS InvLotPEO
            WHERE
              (
                EXISTS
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
                        cmf.function_id = 300000000026461
                        and cmf.menu_id = gnt.menu_id
                    )
                    AND gnt.object_id     = 300000000018680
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
                      gnt.instance_set_id = 300000000018683
                      AND InvLotPEO.ORGANIZATION_ID IN
                      (
                        SELECT
                          INV_ORGANIZATION_ID
                        FROM
                          FUN_USER_ROLE_DATA_ASGNMNTS
                        WHERE
                          USER_GUID        = FND_GLOBAL.USER_GUID
                          AND ROLE_NAME    = GNT.ROLE_NAME
                          AND ACTIVE_FLAG <> 'N'
                      )
                    )
                )
              )
          )
          V71049687
        WHERE
          V500774465.INVENTORY_ITEM_ID            = V235571096.INVENTORY_ITEM_ID(+)
          AND V500774465.ORGANIZATION_ID604       = V235571096.ORGANIZATION_ID(+)
          AND V500774465.SUBINVENTORY_CODE        = V235571096.SECONDARY_INVENTORY(+)
          AND V500774465.ORGANIZATION_ID604       = V196696337.ORGANIZATION_ID1596
          AND V500774465.INVENTORY_ITEM_ID        = V196696337.INVENTORY_ITEM_ID
          AND V500774465.ORGANIZATION_ID604       = V364344387.ORGANIZATION_ID
          AND V500774465.SUBINVENTORY_CODE        = V364344387.SECONDARY_INVENTORY_NAME
          AND V500774465.LDPEO_ORGANIZATION_ID1   = V71049687.ORGANIZATION_ID(+)
          AND V500774465.LDPEO_INVENTORY_ITEM_ID1 = V71049687.INVENTORY_ITEM_ID(+)
          AND V500774465.LDPEO_LOT_NUMBER         = V71049687.LOT_NUMBER(+)
      )
      T4529278
  )
, SAWITH1 AS
  (
    select
      T4529279.C389230568 as c1
    , T4529279.C164164071 as c2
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
                V72673585.LOOKUP_TYPE = 'EGP_BOM_ITEM_TYPE'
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
      T4529279
  )
, SAWITH2 AS
  (
    select
      T4529280.C389230568 as c1
    , T4529280.C164164071 as c2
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
                V72673585.LOOKUP_TYPE = 'EGP_ITEM_TYPE'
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
      T4529280
  )
, SAWITH3 AS
  (
    select
      T4529281.C374234418 as c1
    , T4529281.C270599576 as c2
    from
      (
        SELECT
          V366773789.STATUS_CODE AS C374234418
        , V366773789.STATUS_ID   AS C270599576
        , V366773789.LANGUAGE    AS C444678477
        FROM
          INV_MATERIAL_STATUSES_TL V366773789
        WHERE
          (
            (
              (
                V366773789.LANGUAGE = 'US'
              )
            )
          )
      )
      T4529281
  )
, SAWITH4 AS
  (
    select
      T4529282.C389230568 as c1
    , T4529282.C164164071 as c2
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
                V72673585.LOOKUP_TYPE = 'INV_YES_NO_NUMERIC'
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
      T4529282
  )
, SAWITH5 AS
  (
    select
      T4529283.C389230568 as c1
    , T4529283.C164164071 as c2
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
                V72673585.LOOKUP_TYPE = 'INV_YES_NO_NUMERIC'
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
      T4529283
  )
, SAWITH6 AS
  (
    select
      T4529284.C389230568 as c1
    , T4529284.C164164071 as c2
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
                V72673585.LOOKUP_TYPE = 'INV_YES_NO_NUMERIC'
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
      T4529284
  )
, SAWITH7 AS
  (
    select
      D2.c1  as c2
    , D1.c10 as c3
    , D1.c3  as c4
    , D3.c1  as c5
    , D1.c12 as c6
    , D1.c5  as c7
    , D4.c1  as c8
    , D1.c13 as c9
    , D5.c1  as c10
    , D1.c14 as c11
    , D6.c1  as c12
    , D1.c15 as c13
    , D7.c1  as c14
    , D1.c16 as c15
    , D1.c11 as c16
    from
      ( ( ( ( ( SAWITH0 D1
      left outer join
        SAWITH1 D2
        On
          D1.c10 = D2.c2)
      left outer join
        SAWITH2 D3
        On
          D1.c12 = D3.c2)
      left outer join
        SAWITH3 D4
        On
          D1.c13 = D4.c2)
      left outer join
        SAWITH4 D5
        On
          D1.c14 = D5.c2)
      left outer join
        SAWITH5 D6
        On
          D1.c15 = D6.c2)
      left outer join
        SAWITH6 D7
        On
          D1.c16 = D7.c2
    where
      (
        nvl(D4.c1 , D1.c13) is not null
      )
  )
, SAWITH8 AS
  (
    select
      nvl(D901.c2 , D901.c3)   as c2
    , D901.c4                  as c3
    , nvl(D901.c5 , D901.c6)   as c4
    , D901.c7                  as c5
    , nvl(D901.c8 , D901.c9)   as c6
    , nvl(D901.c10 , D901.c11) as c7
    , nvl(D901.c12 , D901.c13) as c8
    , nvl(D901.c14 , D901.c15) as c9
    , D901.c3                  as c10
    , D901.c16                 as c11
    , D901.c6                  as c12
    , D901.c9                  as c13
    , D901.c11                 as c14
    , D901.c13                 as c15
    , D901.c15                 as c16
    from
      SAWITH7 D901
  )
select distinct
  D1.c5  as c5
, D1.c8  as c8
, D1.c15 as c15
, D1.c9  as c9
, D1.c16 as c16
, D1.c7  as c7
, D1.c14 as c14
, D1.c3  as c3
, D1.c11 as c11
, D1.c6  as c6
, D1.c13 as c13
, D1.c2  as c2
, D1.c10 as c10
, D1.c4  as c4
, D1.c12 as c12
, 0      as c1
from
  SAWITH8 D1
order by
  c3
, c5
, c10
, c11
, c12
, c13
, c14
, c15
, c16