-- ============================================================
-- REPORT  : Items (inventory-costing)
-- MODULE  : 04_plan-make-move / inventory-costing
-- TABLES  : EGP_SYSTEM_ITEMS_B_V, FND_COMPILED_MENU_FUNCTIONS, FND_GRANTS, FND_SESSION_ROLE_SETS, FUN_USER_ROLE_DATA_ASGNMNTS, HR_ORGANIZATION_UNITS_F_TL, INV_ORG_PARAMETERS, INV_ORG_PARAMETERS_V, INV_TRANSFER_ORDER_HEADERS, INV_TRANSFER_ORDER_LINES
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 764.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : items
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
WITH SAWITH0 AS
     (
            select
                   T4393918.C112247209 as c2
                 , T4393918.C532986276 as c3
                 , T4393918.C269112710 as c4
                 , T4393918.C431267701 as c5
                 , T4393918.C277679247 as c6
                 , T4393918.C393481493 as c7
            from   (
                          SELECT
                                 V535636483.NAME4                 AS C112247209
                               , V196696337.ITEM_NUMBER           AS C532986276
                               , V378971821.NAME4                 AS C269112710
                               , V133866649.HEADER_NUMBER         AS C431267701
                               , V133866649.FULFILLMENT_STATUS    AS C277679247
                               , V196696337.INVENTORY_ITEM_ID     AS C393481493
                               , V133866649.REQUESTED_QTY         AS C339331219
                               , V133866649.LINE_ID               AS BDep_TransferOrderLinePEOLine0
                               , V133866649.HEADER_ID             AS PKA_TransferOrderHeaderPEOHea0
                               , V196696337.ORGANIZATION_ID1596   AS PKA_OrganizationId0
                               , V378971821.ORGANIZATION_ID4      AS PKA_InvOrgNamePEOOrganization0
                               , V378971821.EFFECTIVE_START_DATE1 AS PKA_InvOrgNamePEOEffectiveSta0
                               , V378971821.EFFECTIVE_END_DATE1   AS PKA_InvOrgNamePEOEffectiveEnd0
                               , V378971821.LANGUAGE1             AS PKA_InvOrgNamePEOLanguage0
                               , V535636483.ORGANIZATION_ID4      AS PKA_InvOrgNamePEOOrganization1
                               , V535636483.EFFECTIVE_START_DATE1 AS PKA_InvOrgNamePEOEffectiveSta1
                               , V535636483.EFFECTIVE_END_DATE1   AS PKA_InvOrgNamePEOEffectiveEnd1
                               , V535636483.LANGUAGE1             AS PKA_InvOrgNamePEOLanguage1
                          FROM   (
                                        SELECT
                                               TransferOrderHeaderPEO.HEADER_ID
                                             , TransferOrderHeaderPEO.HEADER_NUMBER
                                             , SourceOrgParameterPEO.ORGANIZATION_ID
                                             , DestinationOrgParameterPEO.ORGANIZATION_ID AS ORGANIZATION_ID1
                                             , TransferOrderLinePEO.DESTINATION_ORGANIZATION_ID
                                             , (inv_transaction_inquiry_pub.get_to_fulfillment_status(TransferOrderLinePEO.Line_id)) AS FULFILLMENT_STATUS
                                             , TransferOrderLinePEO.INVENTORY_ITEM_ID
                                             , TransferOrderLinePEO.LINE_ID
                                             , TransferOrderLinePEO.REQUESTED_QTY
                                             , TransferOrderLinePEO.SOURCE_ORGANIZATION_ID
                                        FROM   INV_TRANSFER_ORDER_LINES   TransferOrderLinePEO
                                             , INV_TRANSFER_ORDER_HEADERS TransferOrderHeaderPEO
                                             , INV_ORG_PARAMETERS_V       SourceOrgParameterPEO
                                             , INV_ORG_PARAMETERS_V       DestinationOrgParameterPEO
                                        WHERE  (
                                                 TransferOrderLinePEO.HEADER_ID                       = TransferOrderHeaderPEO.HEADER_ID(+)
                                                 AND TransferOrderLinePEO.SOURCE_ORGANIZATION_ID      = SourceOrgParameterPEO.ORGANIZATION_ID
                                                 AND TransferOrderLinePEO.DESTINATION_ORGANIZATION_ID = DestinationOrgParameterPEO.ORGANIZATION_ID)
                                        AND    (
                                                 (
                                                   (
                                                     EXISTS
                                                     (
                                                                  SELECT
                                                                               NULL
                                                                  FROM         fnd_grants gnt
                                                                  WHERE exists
                                                                               (
                                                                                      SELECT
                                                                                             /*+ index(fnd_session_role_sets FND_SESSION_ROLE_SETS_U1) no_unnest */
                                                                                             null
                                                                                      FROM   fnd_session_role_sets
                                                                                      WHERE  session_role_set_key = fnd_global.session_role_set_key
                                                                                      and    role_guid            = gnt.grantee_key
                                                                                      
                                                                                      UNION ALL
                                                                                      
                                                                                      SELECT
                                                                                             fnd_global.user_guid AS path
                                                                                      FROM   dual
                                                                                      WHERE  fnd_global.user_guid = gnt.grantee_key)
                                                                  AND          exists
                                                                               (
                                                                                      select
                                                                                             /*+ no_unnest */
                                                                                             null
                                                                                      from   fnd_compiled_menu_functions cmf
                                                                                      where  cmf.function_id = 300000000025599
                                                                                      and    cmf.menu_id     = gnt.menu_id)
                                                                  AND          gnt.object_id     = 300000000020343
                                                                  AND          gnt.grant_type    = 'ALLOW'
                                                                  AND          gnt.instance_type = 'SET'
                                                                  AND          gnt.start_date    <= SYSDATE
                                                                  and          (
                                                                                 gnt.end_date is null
                                                                                 or gnt.end_date >= sysdate)
                                                                  AND          (
                                                                                 (
                                                                                   gnt.CONTEXT_NAME is NULL)
                                                                                 or (
                                                                                   gnt.context_name is not null
                                                                                   and gnt.context_value like fnd_global.get_conn_ds_attribute(gnt.context_name)))
                                                                  AND          (
                                                                                 gnt.instance_set_id = 300000000020346
                                                                                 AND SourceOrgParameterPEO.ORGANIZATION_ID IN
                                                                                 (
                                                                                        SELECT
                                                                                               INV_ORGANIZATION_ID
                                                                                        FROM   FUN_USER_ROLE_DATA_ASGNMNTS
                                                                                        WHERE  USER_GUID   = FND_GLOBAL.USER_GUID
                                                                                        AND    ROLE_NAME   = GNT.ROLE_NAME
                                                                                        AND    ACTIVE_FLAG <> 'N')))))
                                                 OR (
                                                   (
                                                     EXISTS
                                                     (
                                                                  SELECT
                                                                               NULL
                                                                  FROM         fnd_grants gnt
                                                                  WHERE exists
                                                                               (
                                                                                      SELECT
                                                                                             /*+ index(fnd_session_role_sets FND_SESSION_ROLE_SETS_U1) no_unnest */
                                                                                             null
                                                                                      FROM   fnd_session_role_sets
                                                                                      WHERE  session_role_set_key = fnd_global.session_role_set_key
                                                                                      and    role_guid            = gnt.grantee_key
                                                                                      
                                                                                      UNION ALL
                                                                                      
                                                                                      SELECT
                                                                                             fnd_global.user_guid AS path
                                                                                      FROM   dual
                                                                                      WHERE  fnd_global.user_guid = gnt.grantee_key)
                                                                  AND          exists
                                                                               (
                                                                                      select
                                                                                             /*+ no_unnest */
                                                                                             null
                                                                                      from   fnd_compiled_menu_functions cmf
                                                                                      where  cmf.function_id = 300000000025599
                                                                                      and    cmf.menu_id     = gnt.menu_id)
                                                                  AND          gnt.object_id     = 300000000020343
                                                                  AND          gnt.grant_type    = 'ALLOW'
                                                                  AND          gnt.instance_type = 'SET'
                                                                  AND          gnt.start_date    <= SYSDATE
                                                                  and          (
                                                                                 gnt.end_date is null
                                                                                 or gnt.end_date >= sysdate)
                                                                  AND          (
                                                                                 (
                                                                                   gnt.CONTEXT_NAME is NULL)
                                                                                 or (
                                                                                   gnt.context_name is not null
                                                                                   and gnt.context_value like fnd_global.get_conn_ds_attribute(gnt.context_name)))
                                                                  AND          (
                                                                                 gnt.instance_set_id = 300000000020346
                                                                                 AND DestinationOrgParameterPEO.ORGANIZATION_ID IN
                                                                                 (
                                                                                        SELECT
                                                                                               INV_ORGANIZATION_ID
                                                                                        FROM   FUN_USER_ROLE_DATA_ASGNMNTS
                                                                                        WHERE  USER_GUID   = FND_GLOBAL.USER_GUID
                                                                                        AND    ROLE_NAME   = GNT.ROLE_NAME
                                                                                        AND    ACTIVE_FLAG <> 'N'))))) )) V133866649
                               , (
                                        SELECT
                                               ItemBasePEO.INVENTORY_ITEM_ID
                                             , ItemBasePEO.ITEM_NUMBER
                                             , ItemBasePEO.ORGANIZATION_ID AS ORGANIZATION_ID1596
                                        FROM   EGP_SYSTEM_ITEMS_B_V        ItemBasePEO
                                        WHERE  (
                                                 (
                                                   ItemBasePEO.TEMPLATE_ITEM_FLAG = 'N' ) ) ) V196696337
                               , (
                                        SELECT
                                               OrganizationParameterPEO.ORGANIZATION_ID
                                             , InvOrgNamePEO.EFFECTIVE_END_DATE   AS EFFECTIVE_END_DATE1
                                             , InvOrgNamePEO.EFFECTIVE_START_DATE AS EFFECTIVE_START_DATE1
                                             , InvOrgNamePEO.LANGUAGE             AS LANGUAGE1
                                             , InvOrgNamePEO.NAME                 AS NAME4
                                             , InvOrgNamePEO.ORGANIZATION_ID      AS ORGANIZATION_ID4
                                        FROM   INV_ORG_PARAMETERS                 OrganizationParameterPEO
                                             , HR_ORGANIZATION_UNITS_F_TL         InvOrgNamePEO
                                        WHERE  OrganizationParameterPEO.ORGANIZATION_ID = InvOrgNamePEO.ORGANIZATION_ID(+)
                                        AND    (
                                                 USERENV('LANG')) = InvOrgNamePEO.LANGUAGE(+)
                                        AND    (
                                                 DATE'2026-05-21' BETWEEN InvOrgNamePEO.EFFECTIVE_START_DATE(+) AND InvOrgNamePEO.EFFECTIVE_END_DATE(+))) V378971821
                               , (
                                        SELECT
                                               OrganizationParameterPEO.ORGANIZATION_ID
                                             , InvOrgNamePEO.EFFECTIVE_END_DATE   AS EFFECTIVE_END_DATE1
                                             , InvOrgNamePEO.EFFECTIVE_START_DATE AS EFFECTIVE_START_DATE1
                                             , InvOrgNamePEO.LANGUAGE             AS LANGUAGE1
                                             , InvOrgNamePEO.NAME                 AS NAME4
                                             , InvOrgNamePEO.ORGANIZATION_ID      AS ORGANIZATION_ID4
                                        FROM   INV_ORG_PARAMETERS                 OrganizationParameterPEO
                                             , HR_ORGANIZATION_UNITS_F_TL         InvOrgNamePEO
                                        WHERE  OrganizationParameterPEO.ORGANIZATION_ID = InvOrgNamePEO.ORGANIZATION_ID(+)
                                        AND    (
                                                 USERENV('LANG')) = InvOrgNamePEO.LANGUAGE(+)
                                        AND    (
                                                 DATE'2026-05-21' BETWEEN InvOrgNamePEO.EFFECTIVE_START_DATE(+) AND InvOrgNamePEO.EFFECTIVE_END_DATE(+))) V535636483
                          WHERE  V133866649.DESTINATION_ORGANIZATION_ID = V196696337.ORGANIZATION_ID1596(+)
                          AND    V133866649.INVENTORY_ITEM_ID           = V196696337.INVENTORY_ITEM_ID(  +)
                          AND    V133866649.SOURCE_ORGANIZATION_ID      = V378971821.ORGANIZATION_ID(    +)
                          AND    V133866649.DESTINATION_ORGANIZATION_ID = V535636483.ORGANIZATION_ID(    +)) T4393918)
select
       D1.c1 as c1
     , D1.c2 as c2
     , D1.c3 as c3
     , D1.c4 as c4
     , D1.c5 as c5
     , D1.c6 as c6
     , D1.c7 as c7
from   (
                       select distinct
                                       0       as c1
                                     , D1.c2   as c2
                                     , D1.c3   as c3
                                     , D1.c4   as c4
                                     , D1.c5   as c5
                                     , D1.c6   as c6
                                     , D1.c7   as c7
                       from            SAWITH0 D1
                       order by        c5
                                     , c4
                                     , c2
                                     , c3
                                     , c7
                                     , c6 ) D1
where  rownum <= 75001