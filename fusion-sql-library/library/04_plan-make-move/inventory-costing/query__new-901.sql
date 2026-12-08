-- ============================================================
-- REPORT  : Query (inventory-costing)
-- MODULE  : 04_plan-make-move / inventory-costing
-- TABLES  : FND_COMPILED_MENU_FUNCTIONS, FND_GRANTS, FND_SESSION_ROLE_SETS, FUN_USER_ROLE_DATA_ASGNMNTS, INV_CYCLE_COUNT_ENTRIES, INV_CYCLE_COUNT_HEADERS, INV_ITEM_LOCATIONS, INV_ORG_PARAMETERS, INV_SECONDARY_INVENTORIES
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 901.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : query
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
WITH SAWITH0 AS
     (
            select
                   T289381.C434274385 as c1
                 , T289381.C514647136 as c3
                 , T289381.C79045365  as c4
                 , T289381.C277876645 as c5
            from
                   (
                          SELECT
                                 V14168038.SECONDARY_INVENTORY_NAME    AS C434274385
                               , V378971821.ORGANIZATION_CODE          AS C514647136
                               , V2276541.CYCLE_COUNT_HEADER_ID        AS C79045365
                               , V2276541.ICCH_CYCLE_COUNT_HEADER_NAME AS C277876645
                               , V2276541.CYCLE_COUNT_ENTRY_ID         AS PKA_CycleCountEntryId0
                               , V2276541.ICCH_CYCLE_COUNT_HEADER_ID   AS PKA_ICCHPeoCycleCountHeaderId0
                               , V14168038.ORGANIZATION_ID             AS PKA_OrganizationId0
                               , V378971821.ORGANIZATION_ID            AS PKA_OrganizationId1
                          FROM
                                 (
                                        SELECT
                                               InvCycleCountEntriesPEO.CYCLE_COUNT_ENTRY_ID
                                             , InvCycleCountEntriesPEO.CYCLE_COUNT_HEADER_ID
                                             , InvCycleCountEntriesPEO.ORGANIZATION_ID
                                             , InvCycleCountEntriesPEO.SUBINVENTORY
                                             , ICCH.CYCLE_COUNT_HEADER_ID                   AS ICCH_CYCLE_COUNT_HEADER_ID
                                             , ICCH.CYCLE_COUNT_HEADER_NAME                 AS ICCH_CYCLE_COUNT_HEADER_NAME
                                             , (NVL(InvCycleCountEntriesPEO.LOCATOR_ID, 0)) AS VIEW_ATTR
                                        FROM
                                               INV_CYCLE_COUNT_ENTRIES InvCycleCountEntriesPEO
                                             , INV_CYCLE_COUNT_HEADERS ICCH
                                        WHERE
                                               (
                                                      InvCycleCountEntriesPEO.CYCLE_COUNT_HEADER_ID = ICCH.CYCLE_COUNT_HEADER_ID(+)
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
                                                                                                cmf.function_id = 300000000016549
                                                                                                and cmf.menu_id = gnt.menu_id
                                                                                  )
                                                                                  AND gnt.object_id     = 300000000023572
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
                                                                                         gnt.instance_set_id = 300000000023575
                                                                                         AND InvCycleCountEntriesPEO.ORGANIZATION_ID IN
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
                                 V2276541
                               , (
                                        SELECT
                                               InvSubinvPEO.ORGANIZATION_ID
                                             , InvSubinvPEO.SECONDARY_INVENTORY_NAME
                                             , (0) AS DEFAULT_LOCATOR_ID
                                        FROM
                                               INV_SECONDARY_INVENTORIES InvSubinvPEO
                                 )
                                 V14168038
                               , (
                                        SELECT
                                               OrganizationParameterPEO.ORGANIZATION_CODE
                                             , OrganizationParameterPEO.ORGANIZATION_ID
                                        FROM
                                               INV_ORG_PARAMETERS OrganizationParameterPEO
                                 )
                                 V378971821
                          WHERE
                                 V2276541.ORGANIZATION_ID     = V14168038.ORGANIZATION_ID
                                 AND V2276541.SUBINVENTORY    = V14168038.SECONDARY_INVENTORY_NAME
                                 AND V2276541.VIEW_ATTR       = V14168038.DEFAULT_LOCATOR_ID
                                 AND V2276541.ORGANIZATION_ID = V378971821.ORGANIZATION_ID
                   )
                   T289381
     )
   , SAWITH1 AS
     (
     (
            select
                   T289380.C66196620  as c1
                 , T289380.C86134927  as c2
                 , T289380.C514647136 as c3
                 , T289380.C79045365  as c4
                 , T289380.C277876645 as c5
            from
                   (
                          SELECT
                                 V177136361.SECONDARY_INVENTORY_NAME   AS C66196620
                               , V177136361.LOCATOR_NAME               AS C86134927
                               , V378971821.ORGANIZATION_CODE          AS C514647136
                               , V2276541.CYCLE_COUNT_HEADER_ID        AS C79045365
                               , V2276541.ICCH_CYCLE_COUNT_HEADER_NAME AS C277876645
                               , V2276541.CYCLE_COUNT_ENTRY_ID         AS PKA_CycleCountEntryId0
                               , V2276541.ICCH_CYCLE_COUNT_HEADER_ID   AS PKA_ICCHPeoCycleCountHeaderId0
                               , V177136361.INVENTORY_LOCATION_ID      AS BDep_InventoryLocationId0
                               , V177136361.ORGANIZATION_ID1           AS PKA_InvSubinvPEOOrganizationI0
                               , V378971821.ORGANIZATION_ID            AS PKA_OrganizationId0
                          FROM
                                 (
                                        SELECT
                                               InvCycleCountEntriesPEO.CYCLE_COUNT_ENTRY_ID
                                             , InvCycleCountEntriesPEO.CYCLE_COUNT_HEADER_ID
                                             , InvCycleCountEntriesPEO.ORGANIZATION_ID
                                             , InvCycleCountEntriesPEO.LOCATOR_ID
                                             , ICCH.CYCLE_COUNT_HEADER_ID   AS ICCH_CYCLE_COUNT_HEADER_ID
                                             , ICCH.CYCLE_COUNT_HEADER_NAME AS ICCH_CYCLE_COUNT_HEADER_NAME
                                        FROM
                                               INV_CYCLE_COUNT_ENTRIES InvCycleCountEntriesPEO
                                             , INV_CYCLE_COUNT_HEADERS ICCH
                                        WHERE
                                               (
                                                      InvCycleCountEntriesPEO.CYCLE_COUNT_HEADER_ID = ICCH.CYCLE_COUNT_HEADER_ID(+)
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
                                                                                                cmf.function_id = 300000000016549
                                                                                                and cmf.menu_id = gnt.menu_id
                                                                                  )
                                                                                  AND gnt.object_id     = 300000000023572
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
                                                                                         gnt.instance_set_id = 300000000023575
                                                                                         AND InvCycleCountEntriesPEO.ORGANIZATION_ID IN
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
                                 V2276541
                               , (
                                        SELECT
                                               InvLocatorPEO.INVENTORY_LOCATION_ID
                                             , InvLocatorPEO.STRUCTURE_INSTANCE_NUMBER
                                             , InvLocatorPEO.SUBINVENTORY_ID
                                             , InvSubinvPEO.ORGANIZATION_ID AS ORGANIZATION_ID1
                                             , InvSubinvPEO.SECONDARY_INVENTORY_NAME
                                             , (nvl2(InvLocatorPEO.STRUCTURE_INSTANCE_NUMBER,FND_FLEX_EXT.GET_SEGS('INV','MTLL',InvLocatorPEO.STRUCTURE_INSTANCE_NUMBER,InvLocatorPEO.INVENTORY_LOCATION_ID,InvLocatorPEO.SUBINVENTORY_ID),null)) AS LOCATOR_NAME
                                        FROM
                                               INV_ITEM_LOCATIONS        InvLocatorPEO
                                             , INV_SECONDARY_INVENTORIES InvSubinvPEO
                                        WHERE
                                               InvLocatorPEO.ORGANIZATION_ID(+)       = InvSubinvPEO.ORGANIZATION_ID
                                               AND InvLocatorPEO.SUBINVENTORY_CODE(+) = InvSubinvPEO.SECONDARY_INVENTORY_NAME
                                 )
                                 V177136361
                               , (
                                        SELECT
                                               OrganizationParameterPEO.ORGANIZATION_CODE
                                             , OrganizationParameterPEO.ORGANIZATION_ID
                                        FROM
                                               INV_ORG_PARAMETERS OrganizationParameterPEO
                                 )
                                 V378971821
                          WHERE
                                 V2276541.LOCATOR_ID          = V177136361.INVENTORY_LOCATION_ID
                                 AND V2276541.ORGANIZATION_ID = V378971821.ORGANIZATION_ID
                   )
                   T289380
            union all
            select
                   D1.c1 as c1
                 , ''    as c2
                 , D1.c3 as c3
                 , D1.c4 as c4
                 , D1.c5 as c5
            from
                   SAWITH0 D1
     )
     )
   , SAWITH2 AS
     (
            select distinct
                   D0.c4 as c1
                 , D0.c5 as c2
                 , D0.c3 as c3
                 , D0.c2 as c4
                 , D0.c1 as c5
            from
                   SAWITH1 D0
     )
   , SAWITH3 AS
     (
            select
                   0     as c1
                 , D1.c2 as c2
                 , D1.c3 as c3
                 , D1.c4 as c4
                 , D1.c5 as c5
                 , D1.c1 as c6
            from
                   SAWITH2 D1
     )
select
       D1.c1 as c1
     , D1.c2 as c2
     , D1.c3 as c3
     , D1.c4 as c4
     , D1.c5 as c5
from
       (
                select
                         D1.c1 as c1
                       , D1.c2 as c2
                       , D1.c3 as c3
                       , D1.c4 as c4
                       , D1.c5 as c5
                from
                         SAWITH3 D1
                order by
                         c3
                       , c5
                       , c4
                       , c2
       )
       D1
where
       rownum <= 250001