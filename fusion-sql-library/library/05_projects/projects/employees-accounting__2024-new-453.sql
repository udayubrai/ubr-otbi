-- ============================================================
-- REPORT  : Employees Accounting (projects)
-- MODULE  : 05_projects / projects
-- TABLES  : FND_COMPILED_MENU_FUNCTIONS, FND_GRANTS, FND_SESSION_ROLE_SETS, FUN_USER_ROLE_DATA_ASGNMNTS, PER_ROLES_DN, PJC_TRANSACTION_CONTROLS, PJF_EXP_TYPES_TL, PJF_PROJ_ELEMENTS_B, PJF_PROJ_ELEMENTS_TL, PJF_PROJ_ROLE_TYPES_B, PJF_PROJECTS_ALL_B
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 453.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : employees, accounting
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
WITH SAWITH0 AS
  (
    select
      /*+ inline */
      T5598462.C489481512   as c2
      , T5598462.C10378082  as c3
      , T5598462.C422784439 as c4
      , T5598462.C355700061 as c5
    from
      (
        SELECT
          V387324901.EXPTYPE_EXPENDITURE_TYPE_NAME AS C489481512
          , V225332622.SEGMENT2                    AS C10378082
          , V330680765.NAME                        AS C422784439
          , V330680765.PROJ_ELEMENT_ID             AS C355700061
          , V15265530.PROJECT_PROGRESS_ID          AS C172023887
          , V330680765.ELEMENT_NUMBER              AS C427102028
          , V15265530.OBJECT_TYPE                  AS C195458304
          , V225332622.PROJECT_ID                  AS PKA_ProjectId0
          , V387324901.EXPTYPE_EXPENDITURE_TYPE_ID AS PKA_ExpenditureTypeTranslatio0
          , V387324901.EXPTYPE_LANGUAGE            AS PKA_ExpenditureTypeTranslatio1
          , V330680765.PROJ_ELEMENT_ID1            AS PKA_TaskStructureTranslationP0
          , V330680765.LANGUAGE                    AS PKA_TaskStructureTranslationP1
        FROM
          (
            SELECT
              ProjectProgressPEO.OBJECT_TYPE
              , ProjectProgressPEO.PROJ_ELEMENT_ID
              , ProjectProgressPEO.PROJECT_PROGRESS_ID
              , ProjectBasePEO.PROJECT_ID AS PROJECT_ID1
            FROM
              PJO_PROJECT_PROGRESS ProjectProgressPEO
              , PJF_PROJECTS_ALL_B ProjectBasePEO
            WHERE
              (
                ProjectProgressPEO.PROJECT_ID = ProjectBasePEO.PROJECT_ID)
            AND (
                (
                  EXISTS
                  (
                    SELECT
                      NULL
                    FROM
                      fnd_grants gnt
                    WHERE exists
                      (
                        SELECT
                          /*+ index(fnd_session_role_sets FND_SESSION_ROLE_SETS_U1) 
						  */
                          null
                        FROM
                          fnd_session_role_sets
                        WHERE
                          session_role_set_key = fnd_global.session_role_set_key
                        and role_guid          = gnt.grantee_key
                        
                        UNION ALL
                        
                        SELECT
                          fnd_global.user_guid AS path
                        FROM
                          dual
                        WHERE
                          fnd_global.user_guid = gnt.grantee_key)
                    AND exists
                      (
                        select
                          /*+ no_unnest */
                          null
                        from
                          fnd_compiled_menu_functions cmf
                        where
                          cmf.function_id = 300000000024331
                        and cmf.menu_id   = gnt.menu_id)
                    AND gnt.object_id     = 300000000013425
                    AND gnt.grant_type    = 'ALLOW'
                    AND gnt.instance_type = 'SET'
                    AND gnt.start_date    <= SYSDATE
                    and (
                        gnt.end_date is null
                      or gnt.end_date >= sysdate)
                    AND (
                        (
                          gnt.CONTEXT_NAME is NULL)
                      or (
                          gnt.context_name is not null
                        and gnt.context_value like fnd_global.get_conn_ds_attribute(gnt.context_name)))
                    AND (
                        gnt.instance_set_id = 300000000013426
                      AND ProjectBasePEO.PROJECT_ID IN
                        (
                          SELECT
                            PROJECT_ID
                          FROM
                            (
                              SELECT
                                PROJECT_ID
                                , PROJECT_ROLE_ID
                                , RESOURCE_SOURCE_ID AS PERSON_ID
                              FROM
                                PJF_PROJECT_PARTIES
                              WHERE
                                PROJECT_ID           = ProjectBasePEO.PROJECT_ID
                              AND PROJECT_PARTY_TYPE = 'IN'
                              AND SYSDATE BETWEEN START_DATE_ACTIVE AND NVL(END_DATE_ACTIVE, SYSDATE+1)
                              AND PROJ_RESOURCE_ID IS NULL
                              
                              UNION ALL
                              
                              SELECT
                                prs.PROJECT_ID
                                , prs.PROJECT_ROLE_ID
                                , per.PERSON_ID
                              FROM
                                PJT_PROJECT_RESOURCE prs
                                , PJT_PRJ_ENTERPRISE_RESOURCE_B per
                                , (
                                  SELECT
                                    'Y' AS opt_in
                                  FROM
                                    PJF_PROJECT_PARTIES
                                  WHERE
                                    PROJ_RESOURCE_ID IS NOT NULL
                                  AND PROJECT_ID = ProjectBasePEO.PROJECT_ID
                                  AND ROWNUM     = 1 ) opt_in_check
                              WHERE
                                prs.PROJECT_ID    = ProjectBasePEO.PROJECT_ID
                              AND prs.RESOURCE_ID = per.RESOURCE_ID
                              AND TRUNC(SYSDATE) BETWEEN TRUNC(NVL (PRS.START_DATE_ACTIVE,SYSDATE))
                              AND TRUNC(NVL (PRS.END_DATE_ACTIVE, SYSDATE))
                              AND PRS.ASSIGNMENT_STATUS_CODE != 'CANCELED'
                              AND opt_in_check.opt_in        = 'Y') PPP
                            , (
                              select
                                PROJECT_ROLE_ID
                                , ROLE_ID
                              from
                                PJF_PROJ_ROLE_TYPES_B
                              
                              UNION ALL
                              
                              select
                                1 PROJECT_ROLE_ID
                                , b.ROLE_ID
                              from
                                PER_ROLES_DN b
                              where
                                b.ROLE_COMMON_NAME = 'ORA_PJF_PROJECT_MANAGEMENT_DUTY_ABSTRACT' ) PRT
                            , PER_ROLES_DN PRD
                          WHERE
                            PPP.PROJECT_ID                       = ProjectBasePEO.PROJECT_ID
                          AND PPP.PROJECT_ROLE_ID                = PRT.PROJECT_ROLE_ID
                          AND PRT.ROLE_ID                        = PRD.ROLE_ID
                          AND GNT.ROLE_NAME                      = PRD.ROLE_COMMON_NAME
                          AND hrc_session_util.get_user_personid = PPP.PERSON_ID )))
                OR EXISTS
                  (
                    SELECT
                      NULL
                    FROM
                      fnd_grants gnt
                    WHERE exists
                      (
                        SELECT
                          /*+ index(fnd_session_role_sets FND_SESSION_ROLE_SETS_U1) no_unnest */
                          null
                        FROM
                          fnd_session_role_sets
                        WHERE
                          session_role_set_key = fnd_global.session_role_set_key
                        and role_guid          = gnt.grantee_key
                        
                        UNION ALL
                        
                        SELECT
                          fnd_global.user_guid AS path
                        FROM
                          dual
                        WHERE
                          fnd_global.user_guid = gnt.grantee_key)
                    AND exists
                      (
                        select
                          /*+ no_unnest */
                          null
                        from
                          fnd_compiled_menu_functions cmf
                        where
                          cmf.function_id = 300000000024331
                        and cmf.menu_id   = gnt.menu_id)
                    AND gnt.object_id     = 300000000013425
                    AND gnt.grant_type    = 'ALLOW'
                    AND gnt.instance_type = 'SET'
                    AND gnt.start_date    <= SYSDATE
                    and (
                        gnt.end_date is null
                      or gnt.end_date >= sysdate)
                    AND (
                        (
                          gnt.CONTEXT_NAME is NULL)
                      or (
                          gnt.context_name is not null
                        and gnt.context_value like fnd_global.get_conn_ds_attribute(gnt.context_name)))
                    AND (
                        gnt.instance_set_id = 300000000013439
                      AND ProjectBasePEO.CARRYING_OUT_ORGANIZATION_ID IN
                        (
                          SELECT
                            a.PRJ_ORGANIZATION_ID
                          FROM
                            FUN_USER_ROLE_DATA_ASGNMNTS a
                          WHERE
                            a.USER_GUID              = FND_GLOBAL.USER_GUID
                          AND NVL(a.ACTIVE_FLAG,'N') != 'N'
                          AND a.ROLE_NAME            = GNT.ROLE_NAME )))
                OR EXISTS
                  (
                    SELECT
                      NULL
                    FROM
                      fnd_grants gnt
                    WHERE exists
                      (
                        SELECT
                          /*+ index(fnd_session_role_sets FND_SESSION_ROLE_SETS_U1) no_unnest */
                          null
                        FROM
                          fnd_session_role_sets
                        WHERE
                          session_role_set_key = fnd_global.session_role_set_key
                        and role_guid          = gnt.grantee_key
                        
                        UNION ALL
                        
                        SELECT
                          fnd_global.user_guid AS path
                        FROM
                          dual
                        WHERE
                          fnd_global.user_guid = gnt.grantee_key)
                    AND exists
                      (
                        select
                          /*+ no_unnest */
                          null
                        from
                          fnd_compiled_menu_functions cmf
                        where
                          cmf.function_id = 300000000024331
                        and cmf.menu_id   = gnt.menu_id)
                    AND gnt.object_id     = 300000000013425
                    AND gnt.grant_type    = 'ALLOW'
                    AND gnt.instance_type = 'SET'
                    AND gnt.start_date    <= SYSDATE
                    and (
                        gnt.end_date is null
                      or gnt.end_date >= sysdate)
                    AND (
                        (
                          gnt.CONTEXT_NAME is NULL)
                      or (
                          gnt.context_name is not null
                        and gnt.context_value like fnd_global.get_conn_ds_attribute(gnt.context_name)))
                    AND (
                        gnt.instance_set_id = 300000000013437
                      AND ProjectBasePEO.ORG_ID IN
                        (
                          SELECT
                            ORG_ID
                          FROM
                            FUN_USER_ROLE_DATA_ASGNMNTS
                          WHERE
                            USER_GUID              = FND_GLOBAL.USER_GUID
                          AND NVL(ACTIVE_FLAG,'N') != 'N'
                          AND ROLE_NAME            = GNT.ROLE_NAME )))))) V15265530
          , (
            SELECT
              ProjectBasePEO.PROJECT_ID
              , ProjectBasePEO.SEGMENT1 AS SEGMENT2
            FROM
              PJF_PROJECTS_ALL_B ProjectBasePEO) V225332622
          , (
            SELECT
              ProjectTransactionControlsPEO.PROJECT_ID
              , ProjectTransactionControlsPEO.TXN_CONTROL_ID
              , ExpenditureTypeTranslationPEO.EXPENDITURE_TYPE_NAME AS EXPTYPE_EXPENDITURE_TYPE_NAME
              , ExpenditureTypeTranslationPEO.EXPENDITURE_TYPE_ID   AS EXPTYPE_EXPENDITURE_TYPE_ID
              , ExpenditureTypeTranslationPEO.LANGUAGE              AS EXPTYPE_LANGUAGE
            FROM
              PJC_TRANSACTION_CONTROLS ProjectTransactionControlsPEO
              , PJF_EXP_TYPES_TL ExpenditureTypeTranslationPEO
            WHERE
              (
                ProjectTransactionControlsPEO.EXPENDITURE_TYPE_ID = ExpenditureTypeTranslationPEO.EXPENDITURE_TYPE_ID(+)
              AND (
                  USERENV('LANG')) = ExpenditureTypeTranslationPEO.LANGUAGE(+))
            AND (
                (
                  (
                    ProjectTransactionControlsPEO.TASK_ID IS NULL ) ) )) V387324901
          , (
            SELECT
              TaskStructureBasePEO.ELEMENT_NUMBER
              , TaskStructureBasePEO.PROJ_ELEMENT_ID
              , TaskStructureTranslationPEO.NAME
              , TaskStructureTranslationPEO.PROJ_ELEMENT_ID AS PROJ_ELEMENT_ID1
              , TaskStructureTranslationPEO.LANGUAGE
            FROM
              PJF_PROJ_ELEMENTS_B TaskStructureBasePEO
              , PJF_PROJ_ELEMENTS_TL TaskStructureTranslationPEO
              , PJF_PROJECTS_ALL_B ProjectBasePEO
            WHERE
              (
                TaskStructureBasePEO.PROJECT_ID        = TaskStructureTranslationPEO.PROJECT_ID
              AND TaskStructureBasePEO.PROJ_ELEMENT_ID = TaskStructureTranslationPEO.PROJ_ELEMENT_ID
              AND (
                  USERENV('LANG'))                = TaskStructureTranslationPEO.LANGUAGE
              AND TaskStructureBasePEO.PROJECT_ID = ProjectBasePEO.PROJECT_ID)
            AND (
                (
                  (
                    (
                      (
                        ProjectBasePEO.PROJECT_CATEGORY = 'FIN_EXEC' ) )
                  OR (
                      (
                        ProjectBasePEO.PROJECT_CATEGORY = 'TODO' ) ) )) )) V330680765
        WHERE
          (
            V15265530.PROJECT_ID1       = V225332622.PROJECT_ID
          AND V225332622.PROJECT_ID     = V387324901.PROJECT_ID(+)
          AND V15265530.PROJ_ELEMENT_ID = V330680765.PROJ_ELEMENT_ID)
        AND (
            (
              (
                V15265530.OBJECT_TYPE = 'PJF_STRUCTURES' ) )
          OR (
              (
                V15265530.OBJECT_TYPE = 'PJF_TASKS' ) ) )) T5598462)
select
  D1.c1   as c1
  , D1.c2 as c2
  , D1.c3 as c3
  , D1.c4 as c4
  , D1.c5 as c5
from
  (
    select distinct
      0       as c1
      , D1.c2 as c2
      , D1.c3 as c3
      , D1.c4 as c4
      , D1.c5 as c5