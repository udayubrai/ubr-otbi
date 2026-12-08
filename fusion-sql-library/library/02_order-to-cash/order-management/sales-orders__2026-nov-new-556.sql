-- ============================================================
-- REPORT  : Sales Orders (order-management)
-- MODULE  : 02_order-to-cash / order-management
-- TABLES  : DOO_DOCUMENT_REFERENCES, DOO_FULFILL_LINES_ALL, DOO_HEADERS_ALL, DOO_LINES_ALL, FND_COMPILED_MENU_FUNCTIONS, FND_GRANTS, FND_SESSION_ROLE_SETS, FUN_ALL_BUSINESS_UNITS_V, FUN_USER_ROLE_DATA_ASGNMNTS, HZ_PARTIES, HZ_RELATIONSHIPS
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 556.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : sales-orders
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
-- 110073,110127
WITH SAWITH0 AS
     (
            select
                   /*+ inline */
                   T3598643.C220412803 as c2
                 , T3598643.C17963895  as c3
                 , T3598643.C322731922 as c4
            from   (
                          SELECT
                                 V175617573.SP_SUBJECT_PARTY_NAME   AS C220412803
                               , V255632416.ORDER_NUMBER            AS C17963895
                               , V495827632.SP_PRIMARY_PHONE_NUMBER AS C322731922
                               , V255632416.HEADER_ID2              AS C23076535
                               , V255632416.HEADER_ID               AS C270943536
                               , V35130144.LINE_ID                  AS C193632589
                               , V255632416.FULFILL_LINE_ID         AS PKA_FulfillLineId0
                               , V495827632.SP_SUBJECT_PARTY_ID     AS PKA_SubjectPartyPEOSubjectPar0
                               , V35130144.FULFILL_LINE_ID          AS PKA_FulfillLineId1
                               , V175617573.SP_SUBJECT_PARTY_ID     AS PKA_SubjectPartyPEOSubjectPar1
                          FROM   (
                                        SELECT
                                               FulfillLine.FULFILL_LINE_ID
                                             , FulfillLine.HEADER_ID
                                             , Header.HEADER_ID AS HEADER_ID2
                                             , Header.ORDER_NUMBER
                                             , FulfillLine.SHIP_TO_PARTY_CONTACT_ID
                                             , DocumentReferences.DOC_SUBLINE_ID AS DR_DOC_SUBLINE_ID
                                             , ('F')                             AS DIRECTIONAL_FLAG
                                        FROM   DOO_FULFILL_LINES_ALL             FulfillLine
                                             , DOO_LINES_ALL                     Line
                                             , DOO_HEADERS_ALL                   Header
                                             , FUN_ALL_BUSINESS_UNITS_V          BU
                                             , DOO_DOCUMENT_REFERENCES           DocumentReferences
                                        WHERE  (
                                                 FulfillLine.LINE_ID             = Line.LINE_ID
                                                 AND Line.HEADER_ID              = Header.HEADER_ID
                                                 AND FulfillLine.ORG_ID          = BU.BU_ID
                                                 AND FulfillLine.FULFILL_LINE_ID = DocumentReferences.FULFILL_LINE_ID(+))
                                        AND    (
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
                                                                                    where  cmf.function_id = 300000000034048
                                                                                    and    cmf.menu_id     = gnt.menu_id)
                                                                AND          gnt.object_id     = 300000000023346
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
                                                                               gnt.instance_set_id = 300000000023348
                                                                               AND BU.BU_ID IN
                                                                               (
                                                                                      SELECT
                                                                                             ORG_ID
                                                                                      FROM   FUN_USER_ROLE_DATA_ASGNMNTS
                                                                                      WHERE  USER_GUID  = FND_GLOBAL.USER_GUID
                                                                                      AND    ROLE_NAME  = GNT.ROLE_NAME
                                                                                      AND    ACTIVE_FLAG!='N')))))) V255632416
                               , (
                                        SELECT
                                               RelationshipPEO.DIRECTIONAL_FLAG AS RELN_DIRECTIONAL_FLAG
                                             , RelationshipPEO.RELATIONSHIP_ID
                                             , RelationshipPEO.RELATIONSHIP_REC_ID
                                             , SubjectPartyPEO.PARTY_ID             AS SP_SUBJECT_PARTY_ID
                                             , SubjectPartyPEO.PRIMARY_PHONE_NUMBER AS SP_PRIMARY_PHONE_NUMBER
                                        FROM   HZ_RELATIONSHIPS                     RelationshipPEO
                                             , HZ_PARTIES                           SubjectPartyPEO
                                        WHERE  (
                                                 RelationshipPEO.SUBJECT_ID = SubjectPartyPEO.PARTY_ID(+))
                                        AND    (
                                                 (
                                                   1=1)
                                                 AND (
                                                   1=1))) V495827632
                               , (
                                        SELECT
                                               FulfillLine.FULFILL_LINE_ID
                                             , FulfillLine.LINE_ID
                                             , FulfillLine.SHIP_TO_PARTY_CONTACT_ID
                                             , ('F')                    AS DIRECTIONAL_FLAG
                                        FROM   DOO_FULFILL_LINES_ALL    FulfillLine
                                             , FUN_ALL_BUSINESS_UNITS_V BU
                                        WHERE  (
                                                 FulfillLine.ORG_ID = BU.BU_ID)
                                        AND    (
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
                                                                                    where  cmf.function_id = 300000000034048
                                                                                    and    cmf.menu_id     = gnt.menu_id)
                                                                AND          gnt.object_id     = 300000000023346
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
                                                                               gnt.instance_set_id = 300000000023348
                                                                               AND BU.BU_ID IN
                                                                               (
                                                                                      SELECT
                                                                                             ORG_ID
                                                                                      FROM   FUN_USER_ROLE_DATA_ASGNMNTS
                                                                                      WHERE  USER_GUID  = FND_GLOBAL.USER_GUID
                                                                                      AND    ROLE_NAME  = GNT.ROLE_NAME
                                                                                      AND    ACTIVE_FLAG!='N')))))) V35130144
                               , (
                                        SELECT
                                               RelationshipPEO.DIRECTIONAL_FLAG AS RELN_DIRECTIONAL_FLAG
                                             , RelationshipPEO.RELATIONSHIP_ID
                                             , RelationshipPEO.RELATIONSHIP_REC_ID
                                             , SubjectPartyPEO.PARTY_ID   AS SP_SUBJECT_PARTY_ID
                                             , SubjectPartyPEO.PARTY_NAME AS SP_SUBJECT_PARTY_NAME
                                        FROM   HZ_RELATIONSHIPS           RelationshipPEO
                                             , HZ_PARTIES                 SubjectPartyPEO
                                        WHERE  (
                                                 RelationshipPEO.SUBJECT_ID = SubjectPartyPEO.PARTY_ID(+))
                                        AND    (
                                                 (
                                                   1=1)
                                                 AND (
                                                   1=1))) V175617573
                          WHERE  (
                                   V255632416.SHIP_TO_PARTY_CONTACT_ID    = V495827632.RELATIONSHIP_ID(      +)
                                   AND V255632416.DIRECTIONAL_FLAG        = V495827632.RELN_DIRECTIONAL_FLAG(+)
                                   AND V255632416.DR_DOC_SUBLINE_ID       = V35130144.FULFILL_LINE_ID(       +)
                                   AND V35130144.SHIP_TO_PARTY_CONTACT_ID = V175617573.RELATIONSHIP_ID(      +)
                                   AND V35130144.DIRECTIONAL_FLAG         = V175617573.RELN_DIRECTIONAL_FLAG(+))
                          AND    (
                                   (
                                     (
                                       V255632416.ORDER_NUMBER = '110127' ) ) )) T3598643)
select
       D1.c1 as c1
     , D1.c2 as c2
     , D1.c3 as c3
     , D1.c4 as c4
from   (
                       select distinct
                                       0       as c1
                                     , D1.c2   as c2
                                     , D1.c3   as c3
                                     , D1.c4   as c4
                       from            SAWITH0 D1
                       order by        c3
                                     , c2
                                     , c4 ) D1
where  rownum <= 75001