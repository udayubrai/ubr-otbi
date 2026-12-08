-- ============================================================
-- REPORT  : Query (hcm)
-- MODULE  : 06_people / hcm
-- TABLES  : FND_COMPILED_MENU_FUNCTIONS, FND_GRANTS, FND_SESSION_ROLE_SETS, FUN_USER_ROLE_DATA_ASGNMNTS, HR_ORGANIZATION_UNITS_F_TL, INV_ORG_PARAMETERS, INV_ORG_PARAMETERS_V, INV_ORGANIZATION_DEFINITIONS_V, INV_TRANSFER_ORDER_HEADERS, PER_ADDRESSES_F, PER_LOCATION_DETAILS_F_VL
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 1.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : query
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
WITH SAWITH0 AS
     (
            select distinct
                   T4352075.C483219738 as c2
                 , T4352075.C514647136 as c3
                 , T4352075.C455498057 as c4
                 , T4352075.C269112710 as c5
                 , T4352075.C430053808 as c6
                 , T4352075.C431267701 as c7
                 , T4352075.C460088081 as c8
            from
                   (
                          SELECT
                                 V402512612.TOWN_OR_CITY          AS C483219738
                               , V378971821.ORGANIZATION_CODE     AS C514647136
                               , V402512612.COUNTRY               AS C455498057
                               , V378971821.NAME4                 AS C269112710
                               , V402512612.POSTAL_CODE           AS C430053808
                               , V133866649.HEADER_NUMBER         AS C431267701
                               , V133866649.LINE_NUMBER           AS C460088081
                               , V133866649.REQUESTED_QTY         AS C339331219
                               , V133866649.LINE_ID               AS PKA_TransferOrderLinePEOLineI0
                               , V133866649.HEADER_ID             AS PKA_TransferOrderHeaderPEOHea0
                               , V378971821.ORGANIZATION_ID       AS PKA_OrganizationId0
                               , V378971821.ORGANIZATION_ID4      AS PKA_InvOrgNamePEOOrganization0
                               , V378971821.EFFECTIVE_START_DATE1 AS PKA_InvOrgNamePEOEffectiveSta0
                               , V378971821.EFFECTIVE_END_DATE1   AS PKA_InvOrgNamePEOEffectiveEnd0
                               , V378971821.LANGUAGE1             AS PKA_InvOrgNamePEOLanguage0
                               , V402512612.ADDRESS_ID            AS PKA_AddressesPEOAddressId0
                               , V402512612.EFFECTIVE_START_DATE1 AS PKA_AddressesPEOEffectiveStar0
                               , V402512612.EFFECTIVE_END_DATE1   AS PKA_AddressesPEOEffectiveEndD0
                          FROM
                                 (
                                        SELECT
                                               TransferOrderHeaderPEO.HEADER_ID
                                             , TransferOrderHeaderPEO.HEADER_NUMBER
                                             , SourceOrgParameterPEO.ORGANIZATION_ID
                                             , DestinationOrgParameterPEO.ORGANIZATION_ID AS ORGANIZATION_ID1
                                             , TransferOrderLinePEO.LINE_ID
                                             , TransferOrderLinePEO.LINE_NUMBER
                                             , TransferOrderLinePEO.REQUESTED_QTY
                                             , TransferOrderLinePEO.SOURCE_ORGANIZATION_ID
                                        FROM
                                               INV_TRANSFER_ORDER_LINES   TransferOrderLinePEO
                                             , INV_TRANSFER_ORDER_HEADERS TransferOrderHeaderPEO
                                             , INV_ORG_PARAMETERS_V       SourceOrgParameterPEO
                                             , INV_ORG_PARAMETERS_V       DestinationOrgParameterPEO
                                        WHERE
                                               (
                                                      TransferOrderLinePEO.HEADER_ID                       = TransferOrderHeaderPEO.HEADER_ID(+)
                                                      AND TransferOrderLinePEO.SOURCE_ORGANIZATION_ID      = SourceOrgParameterPEO.ORGANIZATION_ID
                                                      AND TransferOrderLinePEO.DESTINATION_ORGANIZATION_ID = DestinationOrgParameterPEO.ORGANIZATION_ID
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
                                                                                                cmf.function_id = 300000000026459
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
                                                                                         AND SourceOrgParameterPEO.ORGANIZATION_ID IN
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
                                                      OR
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
                                                                                                cmf.function_id = 300000000026459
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
                                                                                         AND DestinationOrgParameterPEO.ORGANIZATION_ID IN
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
                                 V133866649
                               , (
                                        SELECT
                                               OrganizationParameterPEO.ORGANIZATION_CODE
                                             , OrganizationParameterPEO.ORGANIZATION_ID
                                             , OrgOrganizationDefinitionsP.LOCATION_ID AS LOCATION_ID1
                                             , InvOrgNamePEO.EFFECTIVE_END_DATE        AS EFFECTIVE_END_DATE1
                                             , InvOrgNamePEO.EFFECTIVE_START_DATE      AS EFFECTIVE_START_DATE1
                                             , InvOrgNamePEO.LANGUAGE                  AS LANGUAGE1
                                             , InvOrgNamePEO.NAME                      AS NAME4
                                             , InvOrgNamePEO.ORGANIZATION_ID           AS ORGANIZATION_ID4
                                        FROM
                                               INV_ORG_PARAMETERS             OrganizationParameterPEO
                                             , INV_ORGANIZATION_DEFINITIONS_V OrgOrganizationDefinitionsP
                                             , HR_ORGANIZATION_UNITS_F_TL     InvOrgNamePEO
                                        WHERE
                                               OrganizationParameterPEO.ORGANIZATION_ID     = OrgOrganizationDefinitionsP.ORGANIZATION_ID
                                               AND OrganizationParameterPEO.ORGANIZATION_ID = InvOrgNamePEO.ORGANIZATION_ID(+)
                                               AND
                                               (
                                                      USERENV('LANG')
                                               )
                                               = InvOrgNamePEO.LANGUAGE(+)
                                               AND
                                               (
                                                      DATE'2023-02-07' BETWEEN InvOrgNamePEO.EFFECTIVE_START_DATE(+) AND InvOrgNamePEO.EFFECTIVE_END_DATE(+)
                                               )
                                 )
                                 V378971821
                               , (
                                        SELECT
                                               LocationDetailsPEO.LOCATION_DETAILS_ID  AS LOCATION_DETAILS_ID178
                                             , LocationDetailsPEO.EFFECTIVE_START_DATE AS EFFECTIVE_START_DATE188
                                             , LocationDetailsPEO.EFFECTIVE_END_DATE   AS EFFECTIVE_END_DATE198
                                             , LocationDetailsPEO.LOCATION_ID
                                             , AddressesPEO.ADDRESS_ID
                                             , AddressesPEO.EFFECTIVE_START_DATE AS EFFECTIVE_START_DATE1
                                             , AddressesPEO.EFFECTIVE_END_DATE   AS EFFECTIVE_END_DATE1
                                             , AddressesPEO.TOWN_OR_CITY
                                             , AddressesPEO.COUNTRY
                                             , AddressesPEO.POSTAL_CODE
                                        FROM
                                               PER_LOCATION_DETAILS_F_VL LocationDetailsPEO
                                             , PER_ADDRESSES_F           AddressesPEO
                                        WHERE
                                               LocationDetailsPEO.EFFECTIVE_START_DATE   = AddressesPEO.EFFECTIVE_START_DATE
                                               AND LocationDetailsPEO.EFFECTIVE_END_DATE = AddressesPEO.EFFECTIVE_END_DATE
                                               AND LocationDetailsPEO.MAIN_ADDRESS_ID    = AddressesPEO.ADDRESS_ID
                                               AND
                                               (
                                                      DATE'2023-02-07' BETWEEN LocationDetailsPEO.EFFECTIVE_START_DATE AND LocationDetailsPEO.EFFECTIVE_END_DATE
                                               )
                                               AND
                                               (
                                                      DATE'2023-02-07' BETWEEN AddressesPEO.EFFECTIVE_START_DATE AND AddressesPEO.EFFECTIVE_END_DATE
                                               )
                                 )
                                 V402512612
                          WHERE
                                 V133866649.SOURCE_ORGANIZATION_ID = V378971821.ORGANIZATION_ID(+)
                                 AND V378971821.LOCATION_ID1       = V402512612.LOCATION_ID(+)
                   )
                   T4352075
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
from
       (
                select
                         0     as c1
                       , D1.c2 as c2
                       , D1.c3 as c3
                       , D1.c4 as c4
                       , D1.c5 as c5
                       , D1.c6 as c6
                       , D1.c7 as c7
                       , D1.c8 as c8
                from
                         SAWITH0 D1
                order by
                         c4
                       , c3
                       , c2
                       , c5
                       , c6
                       , c7
                       , c8
       )
       D1
where
       rownum <= 75001