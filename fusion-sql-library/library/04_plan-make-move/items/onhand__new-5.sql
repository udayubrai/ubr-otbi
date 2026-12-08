-- ============================================================
-- REPORT  : Onhand (items)
-- MODULE  : 04_plan-make-move / items
-- TABLES  : EGP_SYSTEM_ITEMS_B_V, EGP_SYSTEM_ITEMS_TL_V, FND_COMPILED_MENU_FUNCTIONS, FND_GRANTS, FND_SESSION_ROLE_SETS, FUN_USER_ROLE_DATA_ASGNMNTS, INV_ORG_PARAMETERS, INV_SECONDARY_INVENTORIES
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 5.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : onhand
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
WITH SAWITH0 AS
  (
    select
      T289230.C393481493 as c2
    , T289230.C521330286 as c3
    , T289230.C532986276 as c4
    , T289230.C25131450  as c5
    , T289230.C19745191  as c6
    , T289230.C514647136 as c7
    , T289230.C236679292 as c8
    , T289230.C381433143 as c9
    from
      (
        SELECT
          V196696337.INVENTORY_ITEM_ID        AS C393481493
        , V196696337.DESCRIPTION2511          AS C521330286
        , V196696337.ITEM_NUMBER              AS C532986276
        , V196696337.MAX_MINMAX_QUANTITY      AS C25131450
        , V196696337.MIN_MINMAX_QUANTITY      AS C19745191
        , V378971821.ORGANIZATION_CODE        AS C514647136
        , V364344387.SECONDARY_INVENTORY_NAME AS C236679292
        , V277053077.TRANSACTION_QUANTITY     AS C381433143
        , V277053077.ONHAND_QUANTITIES_ID     AS PKA_OnhandQuantitiesId0
        , V196696337.ORGANIZATION_ID1596      AS PKA_OrganizationId0
        , V196696337.INVENTORY_ITEM_ID1       AS PKA_InventoryItemTranslationP0
        , V196696337.ORGANIZATION_ID12573     AS PKA_InventoryItemTranslationP1
        , V196696337.LANGUAGE2554             AS PKA_InventoryItemTranslationP2
        , V364344387.ORGANIZATION_ID          AS PKA_OrganizationId1
        , V378971821.ORGANIZATION_ID          AS PKA_OrganizationId2
        FROM
          (
            SELECT
              InventoryOnhandPEO.ONHAND_QUANTITIES_ID
            , InventoryOnhandPEO.INVENTORY_ITEM_ID
            , InventoryOnhandPEO.ORGANIZATION_ID
            , InventoryOnhandPEO.SUBINVENTORY_CODE
            , InventoryOnhandPEO.TRANSACTION_QUANTITY
            FROM
              INV_ONHAND_QUANTITIES_DETAIL InventoryOnhandPEO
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
                        cmf.function_id = 300000000022959
                        and cmf.menu_id = gnt.menu_id
                    )
                    AND gnt.object_id     = 300000000026161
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
                      gnt.instance_set_id = 300000000026164
                      AND InventoryOnhandPEO.ORGANIZATION_ID IN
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
          V277053077
        , (
            SELECT
              ItemBasePEO.INVENTORY_ITEM_ID
            , ItemBasePEO.ITEM_NUMBER
            , ItemBasePEO.MAX_MINMAX_QUANTITY
            , ItemBasePEO.MIN_MINMAX_QUANTITY
            , ItemBasePEO.ORGANIZATION_ID          AS ORGANIZATION_ID1596
            , ItemTranslationPEO.DESCRIPTION       AS DESCRIPTION2511
            , ItemTranslationPEO.INVENTORY_ITEM_ID AS INVENTORY_ITEM_ID1
            , ItemTranslationPEO.LANGUAGE          AS LANGUAGE2554
            , ItemTranslationPEO.ORGANIZATION_ID   AS ORGANIZATION_ID12573
            FROM
              EGP_SYSTEM_ITEMS_B_V  ItemBasePEO
            , EGP_SYSTEM_ITEMS_TL_V ItemTranslationPEO
            WHERE
              (
                ItemBasePEO.INVENTORY_ITEM_ID   = ItemTranslationPEO.INVENTORY_ITEM_ID
                AND ItemBasePEO.ORGANIZATION_ID = ItemTranslationPEO.ORGANIZATION_ID
                AND
                (
                  USERENV('LANG')
                )
                = ItemTranslationPEO.LANGUAGE
              )
              AND
              (
                (
                  (
                    ItemBasePEO.TEMPLATE_ITEM_FLAG = 'N'
                  )
                )
              )
          )
          V196696337
        , (
            SELECT
              InvSubinvPEO.ORGANIZATION_ID
            , InvSubinvPEO.SECONDARY_INVENTORY_NAME
            FROM
              INV_SECONDARY_INVENTORIES InvSubinvPEO
          )
          V364344387
        , (
            SELECT
              OrganizationParameterPEO.ORGANIZATION_CODE
            , OrganizationParameterPEO.ORGANIZATION_ID
            FROM
              INV_ORG_PARAMETERS OrganizationParameterPEO
          )
          V378971821
        WHERE
          (
            V277053077.ORGANIZATION_ID       = V196696337.ORGANIZATION_ID1596
            AND V277053077.INVENTORY_ITEM_ID = V196696337.INVENTORY_ITEM_ID
            AND V277053077.ORGANIZATION_ID   = V364344387.ORGANIZATION_ID
            AND V277053077.SUBINVENTORY_CODE = V364344387.SECONDARY_INVENTORY_NAME
            AND V277053077.ORGANIZATION_ID   = V378971821.ORGANIZATION_ID
          )
          AND
          (
            (
              (
                V378971821.ORGANIZATION_CODE = 'SVINVIO'
              )
            )
          )
      )
      T289230
  )
, SAWITH1 AS
  (
    select
      sum(D1.c9) as c1
    , D1.c2      as c2
    , D1.c3      as c3
    , D1.c4      as c4
    , D1.c5      as c5
    , D1.c6      as c6
    , D1.c7      as c7
    , D1.c8      as c8
    from
      SAWITH0 D1
    group by
      D1.c2
    , D1.c3
    , D1.c4
    , D1.c5
    , D1.c6
    , D1.c7
    , D1.c8
  )
select
  D1.c1  as c1
, D1.c2  as c2
, D1.c3  as c3
, D1.c4  as c4
, D1.c5  as c5
, D1.c6  as c6
, D1.c7  as c7
, D1.c8  as c8
, D1.c9  as c9
, D1.c10 as c10
from
  (
    select
      0             as c1
    , D1.c2         as c2
    , D1.c3         as c3
    , D1.c4         as c4
    , D1.c5         as c5
    , D1.c6         as c6
    , D1.c7         as c7
    , D1.c8         as c8
    , D1.c6 - D1.c1 as c9
    , D1.c1         as c10
    from
      SAWITH1 D1
    where
      (
        D1.c1 < D1.c6
      )
    order by
      c7
    , c8
    , c2
    , c4
    , c3
    , c6
    , c5
  )
  D1
where
  rownum <= 75001