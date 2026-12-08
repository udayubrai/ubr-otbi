-- ============================================================
-- REPORT  : Employees Projects (hcm)
-- MODULE  : 06_people / hcm
-- TABLES  : FND_COMPILED_MENU_FUNCTIONS, FND_GRANTS, FND_SESSION_ROLE_SETS, FUN_USER_ROLE_DATA_ASGNMNTS, PER_ALL_ASSIGNMENTS_M, PER_ALL_PEOPLE_F, PER_ASSIGNMENT_SUPERVISORS_F, PER_PERIODS_OF_SERVICE, PER_PERSON_NAMES_F_V, PER_PERSONS, PER_ROLES_DN, PJF_PROJ_ELEMENTS_B, PJF_PROJECT_PARTIES, PJF_PROJECTS_ALL_B
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 533.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : employees, projects
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
WITH SAWITH0 AS
  (
    select
      T4510285.C512045679 as c2
    , T4510285.C268685154 as c3
    , T4510285.C28934734  as c5
    , T4510285.C195472121 as c6
    from
      (
        SELECT
          V55152034.FULL_NAME               AS C512045679
        , V55152034.PERSON_NUMBER           AS C268685154
        , V330680765.SEGMENT1               AS C28934734
        , V170614900.EXPENDITURE_ITEM_ID    AS C195472121
        , V55152034.PERSON_ID               AS C111582988
        , V55152034.ASSIGNMENT_ID26         AS C404198014
        , V520340887.ASSIGNMENT_ID          AS C300698071
        , V55152034.PERSON_NAME_ID          AS PKA_PersonNameId0
        , V55152034.EFFECTIVE_START_DATE    AS PKA_EffectiveStartDate0
        , V55152034.EFFECTIVE_END_DATE      AS PKA_EffectiveEndDate0
        , V55152034.PERSON_ID10             AS PKA_PersonDetailsPEOPersonId0
        , V55152034.EFFECTIVE_START_DATE11  AS PKA_PersonDetailsPEOEffective0
        , V55152034.EFFECTIVE_END_DATE12    AS PKA_PersonDetailsPEOEffective1
        , V55152034.EFFECTIVE_START_DATE27  AS PKA_AssignmentPEOEffectiveSta0
        , V55152034.EFFECTIVE_END_DATE28    AS PKA_AssignmentPEOEffectiveEnd0
        , V55152034.EFFECTIVE_LATEST_CHANGE AS PKA_AssignmentPEOEffectiveLat0
        , V55152034.EFFECTIVE_SEQUENCE      AS PKA_AssignmentPEOEffectiveSeq0
        , V330680765.PROJECT_ID3            AS PKA_ProjectBasePEOProjectId0
        FROM
          (
            SELECT
              ExpenditureItemPEO.EXPENDITURE_ITEM_ID
            , ExpenditureItemPEO.INCURRED_BY_PERSON_ID
            , ExpenditureItemPEO.TASK_ID
            FROM
              PJC_EXP_ITEMS_ALL ExpenditureItemPEO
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
                        cmf.function_id = 300000000017888
                        and cmf.menu_id = gnt.menu_id
                    )
                    AND gnt.object_id     = 300000000021477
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
                      gnt.instance_set_id = 300000000021483
                      AND ExpenditureItemPEO.ORG_ID IN
                      (
                        SELECT
                          ORG_ID
                        FROM
                          FUN_USER_ROLE_DATA_ASGNMNTS
                        WHERE
                          USER_GUID       = FND_GLOBAL.USER_GUID
                          AND ROLE_NAME   = GNT.ROLE_NAME
                          AND ACTIVE_FLAG!='N'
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
                        cmf.function_id = 300000000017888
                        and cmf.menu_id = gnt.menu_id
                    )
                    AND gnt.object_id     = 300000000021477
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
                      gnt.instance_set_id = 300000000021484
                      AND ExpenditureItemPEO.PROJECT_ID IN
                      (
                        select
                          a.project_id
                        from
                          pjf_projects_all_b          a
                        , FUN_USER_ROLE_DATA_ASGNMNTS B
                        where
                          A.ORG_ID                    = B.ORG_ID
                          and B.USER_GUID             = FND_GLOBAL.USER_GUID
                          AND NVL(B.ACTIVE_FLAG,'N') != 'N'
                          AND B.ROLE_NAME             = GNT.ROLE_NAME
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
                        cmf.function_id = 300000000017888
                        and cmf.menu_id = gnt.menu_id
                    )
                    AND gnt.object_id     = 300000000021477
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
                      gnt.instance_set_id = 300000000021485
                      AND ExpenditureItemPEO.PROJECT_ID IN
                      (
                        select
                          a.project_id
                        from
                          pjf_projects_all_b          a
                        , FUN_USER_ROLE_DATA_ASGNMNTS B
                        where
                          a.CARRYING_OUT_ORGANIZATION_ID = b.PRJ_ORGANIZATION_ID
                          and B.USER_GUID                = FND_GLOBAL.USER_GUID
                          AND NVL(B.ACTIVE_FLAG,'N')    != 'N'
                          AND B.ROLE_NAME                = GNT.ROLE_NAME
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
                        cmf.function_id = 300000000017888
                        and cmf.menu_id = gnt.menu_id
                    )
                    AND gnt.object_id     = 300000000021477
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
                      gnt.instance_set_id = 300000000021486
                      AND ExpenditureItemPEO.PROJECT_ID IN
                      (
                        SELECT
                          PROJECT_ID
                        FROM
                          PJF_PROJECT_PARTIES PPP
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
                              b.ROLE_COMMON_NAME = 'ORA_PJF_PROJECT_MANAGEMENT_DUTY_ABSTRACT'
                          )
                                            PRT
                        , PER_ROLES_DN      PRD
                        , FND_SESSION_ROLES SROLE
                        WHERE
                          PPP.PROJECT_ID          = ExpenditureItemPEO.PROJECT_ID
                          AND PPP.PROJECT_ROLE_ID = PRT.PROJECT_ROLE_ID
                          AND PRT.ROLE_ID         = PRD.ROLE_ID
                          AND SYSDATE BETWEEN PPP.START_DATE_ACTIVE AND NVL(PPP.END_DATE_ACTIVE, SYSDATE+1)
                          AND SROLE.SESSION_ID                   = fnd_global.session_id
                          AND SROLE.ROLE_NAME                    = PRD.ROLE_COMMON_NAME
                          AND SROLE.ROLE_GUID                    = GNT.GRANTEE_KEY
                          AND hrc_session_util.get_user_personid = PPP.RESOURCE_SOURCE_ID
                          AND PPP.PROJECT_PARTY_TYPE             = 'IN'
                      )
                    )
                )
              )
          )
          V170614900
        , (
            SELECT
              PersonNamePEO.PERSON_NAME_ID
            , PersonNamePEO.EFFECTIVE_START_DATE
            , PersonNamePEO.EFFECTIVE_END_DATE
            , PersonNamePEO.FULL_NAME
            , PersonNamePEO.PERSON_ID
            , PersonDetailsPEO.PERSON_NUMBER
            , PersonDetailsPEO.PERSON_ID            AS PERSON_ID10
            , PersonDetailsPEO.EFFECTIVE_START_DATE AS EFFECTIVE_START_DATE11
            , PersonDetailsPEO.EFFECTIVE_END_DATE   AS EFFECTIVE_END_DATE12
            , AssignmentPEO.ASSIGNMENT_ID           AS ASSIGNMENT_ID26
            , AssignmentPEO.EFFECTIVE_START_DATE    AS EFFECTIVE_START_DATE27
            , AssignmentPEO.EFFECTIVE_END_DATE      AS EFFECTIVE_END_DATE28
            , AssignmentPEO.EFFECTIVE_LATEST_CHANGE
            , AssignmentPEO.EFFECTIVE_SEQUENCE
            , AssignmentSupervisorPEO.MANAGER_TYPE AS MANAGER_TYPE32
            FROM
              PER_PERSON_NAMES_F_V         PersonNamePEO
            , PER_ALL_PEOPLE_F             PersonDetailsPEO
            , PER_ALL_ASSIGNMENTS_M        AssignmentPEO
            , PER_ASSIGNMENT_SUPERVISORS_F AssignmentSupervisorPEO
            , PER_PERSONS                  PersonPEO
            WHERE
              (
                PersonNamePEO.PERSON_ID         = PersonDetailsPEO.PERSON_ID
                AND PersonDetailsPEO.PERSON_ID  = AssignmentPEO.PERSON_ID
                AND AssignmentPEO.ASSIGNMENT_ID = AssignmentSupervisorPEO.ASSIGNMENT_ID(+)
                AND
                (
                  'LINE_MANAGER'
                )
                                            = AssignmentSupervisorPEO.MANAGER_TYPE(+)
                AND PersonNamePEO.PERSON_ID = PersonPEO.PERSON_ID
                AND
                (
                  DATE'2022-08-08' BETWEEN PersonNamePEO.EFFECTIVE_START_DATE AND PersonNamePEO.EFFECTIVE_END_DATE
                )
                AND
                (
                  DATE'2022-08-08' BETWEEN PersonDetailsPEO.EFFECTIVE_START_DATE AND PersonDetailsPEO.EFFECTIVE_END_DATE
                )
                AND
                (
                  DATE'2022-08-08' BETWEEN AssignmentPEO.EFFECTIVE_START_DATE AND AssignmentPEO.EFFECTIVE_END_DATE
                )
                AND
                (
                  DATE'2022-08-08' BETWEEN AssignmentSupervisorPEO.EFFECTIVE_START_DATE(+) AND AssignmentSupervisorPEO.EFFECTIVE_END_DATE(+)
                )
              )
              AND
              (
                (
                  (
                    (
                      AssignmentPEO.EFFECTIVE_LATEST_CHANGE = 'Y'
                    )
                  )
                  AND
                  (
                    (
                      (
                        (
                          AssignmentPEO.ASSIGNMENT_TYPE = 'E'
                        )
                      )
                      OR
                      (
                        (
                          AssignmentPEO.ASSIGNMENT_TYPE = 'C'
                        )
                      )
                      OR
                      (
                        (
                          AssignmentPEO.ASSIGNMENT_TYPE = 'N'
                        )
                      )
                      OR
                      (
                        (
                          AssignmentPEO.ASSIGNMENT_TYPE = 'P'
                        )
                      )
                    )
                  )
                  AND
                  (
                    (
                      (
                        (
                          AssignmentSupervisorPEO.MANAGER_TYPE = 'LINE_MANAGER'
                        )
                      )
                      OR
                      (
                        (
                          AssignmentSupervisorPEO.MANAGER_TYPE IS NULL
                        )
                      )
                    )
                  )
                )
                AND
                (
                  (
                    1=1
                  )
                )
              )
          )
          V55152034
        , (
            SELECT *
            FROM
              (
                SELECT
                  PersonNamePEO.PERSON_NAME_ID
                , PersonNamePEO.EFFECTIVE_START_DATE
                , PersonNamePEO.EFFECTIVE_END_DATE
                , PersonNamePEO.DISPLAY_NAME
                , PersonNamePEO.FIRST_NAME
                , PersonNamePEO.FULL_NAME
                , PersonNamePEO.HONORS
                , PersonNamePEO.LAST_NAME
                , PersonNamePEO.MIDDLE_NAMES
                , PersonNamePEO.PREVIOUS_LAST_NAME
                , PersonNamePEO.TITLE
                , PersonDetailsPEO.PERSON_ID
                , PersonDetailsPEO.EFFECTIVE_START_DATE AS DETAILS_EFFECTIVE_START_DATE
                , PersonDetailsPEO.EFFECTIVE_END_DATE   AS DETAILS_EFFECTIVE_END_DATE
                , PersonDetailsPEO.PRIMARY_EMAIL_ID
                , PersonDetailsPEO.PRIMARY_PHONE_ID
                , AssignmentPEO.ASSIGNMENT_ID
                , AssignmentPEO.EFFECTIVE_START_DATE AS ASG_EFFECTIVE_START_DATE
                , AssignmentPEO.EFFECTIVE_END_DATE   AS ASG_EFFECTIVE_END_DATE
                , AssignmentPEO.EFFECTIVE_LATEST_CHANGE
                , AssignmentPEO.EFFECTIVE_SEQUENCE
                , AssignmentPEO.ASSIGNMENT_STATUS_TYPE
                , AssignmentPEO.ORGANIZATION_ID
                , AssignmentSupervisorPEO.MANAGER_ID
                , AssignmentSupervisorPEO.MANAGER_ASSIGNMENT_ID
                FROM
                  PER_PERSON_NAMES_F_V         PersonNamePEO
                , PER_ALL_PEOPLE_F             PersonDetailsPEO
                , PER_ALL_ASSIGNMENTS_M        AssignmentPEO
                , PER_PERIODS_OF_SERVICE       PeriodOfServicePEO
                , PER_ASSIGNMENT_SUPERVISORS_F AssignmentSupervisorPEO
                WHERE
                  PersonNamePEO.PERSON_ID                                                                = PersonDetailsPEO.PERSON_ID
                  AND PersonDetailsPEO.PERSON_ID                                                         = AssignmentPEO.PERSON_ID
                  AND AssignmentPEO.PERIOD_OF_SERVICE_ID                                                 = PeriodOfServicePEO.PERIOD_OF_SERVICE_ID
                  AND PeriodOfServicePEO.PRIMARY_FLAG                                                    = 'Y'
                  AND NVL(PeriodOfServicePEO.ACTUAL_TERMINATION_DATE,TO_DATE('31-12-4712','DD-MM-YYYY')) =
                  (
                    SELECT
                      MAX(NVL(PersonWR1.ACTUAL_TERMINATION_DATE,TO_DATE('31-12-4712','DD-MM-YYYY')))
                    FROM
                      PER_PERIODS_OF_SERVICE PersonWR1
                    WHERE
                      PersonWR1.PERSON_ID        = PeriodOfServicePEO.PERSON_ID
                      AND PersonWR1.PRIMARY_FLAG = 'Y'
                  )
                  AND AssignmentPEO.PERIOD_OF_SERVICE_ID    = PeriodOfServicePEO.PERIOD_OF_SERVICE_ID
                  AND AssignmentPEO.PERSON_ID               = PeriodOfServicePEO.PERSON_ID
                  AND AssignmentPEO.PRIMARY_FLAG            = 'Y'
                  AND AssignmentPEO.EFFECTIVE_LATEST_CHANGE = 'Y'
                  AND AssignmentPEO.ASSIGNMENT_TYPE IN ('E'
                                                      , 'C'
                                                      , 'N'
                                                      , 'P' )
                  AND AssignmentPEO.ASSIGNMENT_ID = AssignmentSupervisorPEO.ASSIGNMENT_ID(+)
                  AND
                  (
                    'LINE_MANAGER'
                  )
                  = AssignmentSupervisorPEO.MANAGER_TYPE(+)
                  AND TRUNC(sysdate) BETWEEN PersonNamePEO.EFFECTIVE_START_DATE AND PersonNamePEO.EFFECTIVE_END_DATE
                  AND TRUNC(sysdate) BETWEEN PersonDetailsPEO.EFFECTIVE_START_DATE AND PersonDetailsPEO.EFFECTIVE_END_DATE
                  AND TRUNC(sysdate) BETWEEN AssignmentPEO.EFFECTIVE_START_DATE AND AssignmentPEO.EFFECTIVE_END_DATE
                  AND TRUNC(sysdate) BETWEEN AssignmentSupervisorPEO.EFFECTIVE_START_DATE(+) AND AssignmentSupervisorPEO.EFFECTIVE_END_DATE(+)
              )
              QRSLT
            WHERE
              (
                1=1
              )
          )
          V520340887
        , (
            SELECT
              TaskStructureBasePEO.PROJ_ELEMENT_ID
            , ProjectBasePEO.SEGMENT1
            , ProjectBasePEO.PROJECT_ID AS PROJECT_ID3
            FROM
              PJF_PROJ_ELEMENTS_B TaskStructureBasePEO
            , PJF_PROJECTS_ALL_B  ProjectBasePEO
            WHERE
              (
                TaskStructureBasePEO.PROJECT_ID = ProjectBasePEO.PROJECT_ID
              )
              AND
              (
                (
                  (
                    (
                      (
                        ProjectBasePEO.PROJECT_CATEGORY = 'FIN_EXEC'
                      )
                    )
                    OR
                    (
                      (
                        ProjectBasePEO.PROJECT_CATEGORY = 'TODO'
                      )
                    )
                  )
                )
              )
          )
          V330680765
        WHERE
          V170614900.INCURRED_BY_PERSON_ID   = V55152034.PERSON_ID(+)
          AND V55152034.PERSON_NAME_ID       = V520340887.PERSON_NAME_ID(+)
          AND V55152034.EFFECTIVE_START_DATE = V520340887.EFFECTIVE_START_DATE(+)
          AND V55152034.EFFECTIVE_END_DATE   = V520340887.EFFECTIVE_END_DATE(+)
          AND V55152034.ASSIGNMENT_ID26      = V520340887.ASSIGNMENT_ID(+)
          AND V170614900.TASK_ID             = V330680765.PROJ_ELEMENT_ID
      )
      T4510285
    where
      (
        cast(T4510285.C195472121 as CHARACTER ( 30 ) ) in ('95355','96223'
,'71016'
,'154859')
        and
        (
          T4510285.C300698071          = T4510285.C404198014
          or T4510285.C404198014 is null
        )
      )
  )
, SAWITH1 AS
  (
    select
      D1.c2                            as c2
    , D1.c3                            as c3
    , cast(D1.c6 as CHARACTER ( 30 ) ) as c4
    , D1.c5                            as c5
    from
      SAWITH0 D1
  )
select
  D1.c1 as c1
, D1.c2 as c2
, D1.c3 as c3
, D1.c4 as c4
, D1.c5 as c5
from
  (
    select distinct
      0     as c1
    , D1.c2 as c2
    , D1.c3 as c3
    , D1.c4 as c4
    , D1.c5 as c5
    from
      SAWITH1 D1
    order by
      c5
    , c4
    , c3
    , c2
  )
  D1
where
  rownum <= 75001