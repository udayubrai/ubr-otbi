-- ============================================================
-- REPORT  : Query (inventory-costing)
-- MODULE  : 04_plan-make-move / inventory-costing
-- TABLES  : FND_COMPILED_MENU_FUNCTIONS, FND_GRANTS, FND_LOOKUPS, FND_SESSION_ROLE_SETS, FUN_USER_ROLE_DATA_ASGNMNTS, INV_ORG_PARAMETERS, INV_TXN_SOURCE_TYPES_B, INV_TXN_SOURCE_TYPES_TL
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 946.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : query
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
WITH SAWITH0 AS
     (
            select distinct
                   T289235.C282455851 as c2
                 , T289235.C296561935 as c3
                 , T289235.C335581825 as c4
            from
                   (
                          SELECT
                                 V112292407.LOOKUP_CODE                  AS C282455851
                               , V112292407.MEANING                      AS C296561935
                               , V249648018.TRANSACTION_SOURCE_TYPE_NAME AS C335581825
                               , V500774465.TRANSACTION_QUANTITY         AS C19195764
                               , V500774465.TRANSACTION_ID               AS PKA_TransactionId0
                               , V249648018.TRANSACTION_SOURCE_TYPE_ID1  AS PKA_InvTxnSourceTypesTLPEOTra0
                               , V249648018.LANGUAGE                     AS PKA_InvTxnSourceTypesTLPEOLan0
                               , V112292407.LOOKUP_TYPE                  AS PKA_LookupType0
                          FROM
                                 (
                                        SELECT
                                               InventoryTransactionPEO.TRANSACTION_ID
                                             , InventoryTransactionPEO.TRANSACTION_ACTION_ID
                                             , InventoryTransactionPEO.TRANSACTION_QUANTITY
                                             , InventoryTransactionPEO.TRANSACTION_SOURCE_TYPE_ID
                                        FROM
                                               INV_MATERIAL_TXNS  InventoryTransactionPEO
                                             , INV_ORG_PARAMETERS ItemOrganizationParameterPEO
                                        WHERE
                                               (
                                                      InventoryTransactionPEO.ORGANIZATION_ID = ItemOrganizationParameterPEO.ORGANIZATION_ID(+)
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
                                               InvTxnSourceTypeBPEO.TRANSACTION_SOURCE_TYPE_ID
                                             , InvTxnSourceTypesTLPEO.TRANSACTION_SOURCE_TYPE_ID AS TRANSACTION_SOURCE_TYPE_ID1
                                             , InvTxnSourceTypesTLPEO.LANGUAGE
                                             , InvTxnSourceTypesTLPEO.TRANSACTION_SOURCE_TYPE_NAME
                                        FROM
                                               INV_TXN_SOURCE_TYPES_B  InvTxnSourceTypeBPEO
                                             , INV_TXN_SOURCE_TYPES_TL InvTxnSourceTypesTLPEO
                                        WHERE
                                               InvTxnSourceTypeBPEO.TRANSACTION_SOURCE_TYPE_ID = InvTxnSourceTypesTLPEO.TRANSACTION_SOURCE_TYPE_ID
                                               AND
                                               (
                                                      USERENV('LANG')
                                               )
                                               = InvTxnSourceTypesTLPEO.LANGUAGE
                                 )
                                 V249648018
                               , (
                                        SELECT
                                               InvLookups.LOOKUP_CODE
                                             , InvLookups.LOOKUP_TYPE
                                             , InvLookups.MEANING
                                        FROM
                                               FND_LOOKUPS InvLookups
                                        WHERE
                                               (
                                                      (
                                                             (
                                                                    (
                                                                           InvLookups.LOOKUP_TYPE = 'INV_TRANSACTION_ACTION'
                                                                    )
                                                             )
                                                      )
                                               )
                                 )
                                 V112292407
                          WHERE
                                 V500774465.TRANSACTION_SOURCE_TYPE_ID = V249648018.TRANSACTION_SOURCE_TYPE_ID
                                 AND V500774465.TRANSACTION_ACTION_ID  = V112292407.LOOKUP_CODE
                   )
                   T289235
     )
select
       D1.c1 as c1
     , D1.c2 as c2
     , D1.c3 as c3
     , D1.c4 as c4
from
       (
                select
                         0     as c1
                       , D1.c2 as c2
                       , D1.c3 as c3
                       , D1.c4 as c4
                from
                         SAWITH0 D1
                order by
                         c2
                       , c3
                       , c4
       )
       D1
where
       rownum <= 75001