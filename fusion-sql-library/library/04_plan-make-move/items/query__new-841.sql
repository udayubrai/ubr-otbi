-- ============================================================
-- REPORT  : Query (items)
-- MODULE  : 04_plan-make-move / items
-- TABLES  : EGO_CHANGE_LINES_TL, EGO_CHANGE_STATUSES_B, EGO_CHANGE_STATUSES_TL, EGO_CHANGE_TYPES_B, EGO_CHANGE_TYPES_TL, EGO_ENGINEERING_CHANGES_B, EGO_ENGINEERING_CHANGES_TL, FND_GRANTS, FND_OBJECTS, PER_USERS
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 841.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : query
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
WITH SAWITH0 AS
  (
    select
      T4868039.C21291865  as c1
    , T4868039.C64711786  as c2
    , T4868039.C469719388 as c3
    , T4868039.C242929620 as c4
    , T4868039.C271294737 as c5
    , T4868039.C397075486 as c6
    , T4868039.C381385838 as c9
    , T4868039.C412629558 as c10
    , T4868039.C440131471 as c11
    , T4868039.C157950966 as c12
    , T4868039.C439760485 as c13
    , T4868039.C333688857 as c15
    , T4868039.C512789226 as c16
    , T4868039.C474273130 as c17
    , T4868039.C515407795 as c20
    , T4868039.C369908421 as c22
    from
      (
        SELECT
          V146645925.COTL_DESCRIPTION              AS C21291865
        , V146645925.CHANGE_ID1                    AS C64711786
        , V146645925.COTL_CHANGE_NAME              AS C469719388
        , V146645925.CHANGE_NOTICE                 AS C242929620
        , V146645925.CHANGE_LINE_ID                AS C271294737
        , V506707589.STATUS_NAME                   AS C397075486
        , V146645925.SEQUENCE_NUMBER               AS C381385838
        , V146645925.ASSIGNED_DATE                 AS C412629558
        , V135798683.USERNAME                      AS C440131471
        , V146645925.DESCRIPTION                   AS C157950966
        , V146645925.NEED_BY_DATE178               AS C439760485
        , V380792864.TYPE_NAME                     AS C333688857
        , V146645925.COMPLETE_BEFORE_STATUS_CODE   AS C512789226
        , V146645925.REQUIRED_FLAG                 AS C474273130
        , V146645925.SUBJECT_INTERNAL_NAME         AS C515407795
        , V146645925.STATUS_CODE                   AS C369908421
        , V146645925.BASE_CHANGE_MGMT_TYPE_CODE    AS C115676370
        , V380792864.BASE_CHANGE_MGMT_TYPE_CODE    AS C443253361
        , V380792864.LANGUAGE                      AS C48531806
        , V146645925.CHANGE_LINE_ID1               AS PKA_ChangeLineTLPEOChangeLine0
        , V146645925.LANGUAGE                      AS PKA_ChangeLineTLPEOLanguage0
        , V146645925.COTL_CHANGE_ID                AS PKA_ChangeObjectTLPEOChangeId0
        , V146645925.COTL_LANGUAGE                 AS PKA_ChangeObjectTLPEOLanguage0
        , V380792864.CHANGE_TYPE_ID                AS PKA_ChangeTypeId0
        , V380792864.ChangeTypesTLPEOChangeTypeId  AS PKA_EgoChangeTypesTLPEOChange0
        , V506707589.ChangeStatusesTLPEOStatusCode AS PKA_EgoChangeStatusesTLPEOSta0
        , V506707589.LANGUAGE                      AS PKA_EgoChangeStatusesTLPEOLan0
        , V135798683.USER_ID                       AS PKA_UserPEOUserId0
        FROM
          (
            SELECT
              ChangeLineBasePEO.ASSIGNEE_ID
            , ChangeLineBasePEO.CHANGE_LINE_ID
            , ChangeLineBasePEO.COMPLETE_BEFORE_STATUS_CODE
            , ChangeLineBasePEO.NEED_BY_DATE AS NEED_BY_DATE178
            , ChangeLineBasePEO.REQUIRED_FLAG
            , ChangeLineBasePEO.SEQUENCE_NUMBER
            , ChangeLineBasePEO.STATUS_CODE
            , ChangeLineBasePEO.SUBJECT_INTERNAL_NAME
            , ChangeLineTLPEO.CHANGE_LINE_ID AS CHANGE_LINE_ID1
            , ChangeLineTLPEO.DESCRIPTION
            , ChangeLineTLPEO.LANGUAGE
            , ChangeObjectBasePEO.BASE_CHANGE_MGMT_TYPE_CODE
            , ChangeObjectBasePEO.CHANGE_ID AS CHANGE_ID1
            , ChangeObjectBasePEO.CHANGE_NOTICE
            , ChangeObjectBasePEO.CHANGE_TYPE_ID
            , ChangeObjectBasePEO.STATUS_CODE AS STATUS_CODE1
            , ChangeObjectTLPEO.CHANGE_ID     AS COTL_CHANGE_ID
            , ChangeObjectTLPEO.LANGUAGE      AS COTL_LANGUAGE
            , ChangeObjectTLPEO.CHANGE_NAME   AS COTL_CHANGE_NAME
            , ChangeObjectTLPEO.DESCRIPTION   AS COTL_DESCRIPTION
            , ChangeLineBasePEO.ASSIGNED_DATE
            FROM
              EGO_CHANGE_LINES_B         ChangeLineBasePEO
            , EGO_CHANGE_LINES_TL        ChangeLineTLPEO
            , EGO_ENGINEERING_CHANGES_B  ChangeObjectBasePEO
            , EGO_ENGINEERING_CHANGES_TL ChangeObjectTLPEO
            WHERE
              (
                ChangeLineBasePEO.CHANGE_LINE_ID = ChangeLineTLPEO.CHANGE_LINE_ID
                AND
                (
                  USERENV('LANG')
                )
                                                  = ChangeLineTLPEO.LANGUAGE
                AND ChangeLineBasePEO.CHANGE_ID   = ChangeObjectBasePEO.CHANGE_ID
                AND ChangeObjectBasePEO.CHANGE_ID = ChangeObjectTLPEO.CHANGE_ID
                AND
                (
                  USERENV('LANG')
                )
                = ChangeObjectTLPEO.LANGUAGE
              )
              AND
              (
                (
                  (
                    NOT EXISTS
                    (
                      select
                        1
                      from
                        FND_GRANTS change_grants
                      where
                        change_grants.object_id =
                        (
                          select
                            object_id
                          from
                            FND_OBJECTS
                          where
                            obj_name='EGO_ENGINEERING_CHANGES_B'
                        )
                        and change_grants.instance_type     ='INSTANCE'
                        and change_grants.INSTANCE_PK1_VALUE=TO_CHAR(ChangeObjectBasePEO.CHANGE_ID)
                    )
                  )
                )
              )
          )
          V146645925
        , (
            SELECT
              EgoChangeTypesBasePEO.BASE_CHANGE_MGMT_TYPE_CODE
            , EgoChangeTypesBasePEO.CHANGE_TYPE_ID
            , EgoChangeTypesTLPEO.CHANGE_TYPE_ID AS ChangeTypesTLPEOChangeTypeId
            , EgoChangeTypesTLPEO.LANGUAGE
            , EgoChangeTypesTLPEO.TYPE_NAME
            FROM
              EGO_CHANGE_TYPES_B  EgoChangeTypesBasePEO
            , EGO_CHANGE_TYPES_TL EgoChangeTypesTLPEO
            WHERE
              EgoChangeTypesBasePEO.CHANGE_TYPE_ID = EgoChangeTypesTLPEO.CHANGE_TYPE_ID
          )
          V380792864
        , (
            SELECT
              EgoChangeStatusesBasePEO.STATUS_CODE
            , EgoChangeStatusesTLPEO.LANGUAGE
            , EgoChangeStatusesTLPEO.STATUS_CODE AS ChangeStatusesTLPEOStatusCode
            , EgoChangeStatusesTLPEO.STATUS_NAME
            FROM
              EGO_CHANGE_STATUSES_B  EgoChangeStatusesBasePEO
            , EGO_CHANGE_STATUSES_TL EgoChangeStatusesTLPEO
            WHERE
              EgoChangeStatusesBasePEO.STATUS_CODE = EgoChangeStatusesTLPEO.STATUS_CODE
              AND
              (
                USERENV('LANG')
              )
              = EgoChangeStatusesTLPEO.LANGUAGE
          )
          V506707589
        , (
            SELECT
              UserPEO.USER_ID
            , UserPEO.USER_GUID
            , UserPEO.USERNAME
            FROM
              PER_USERS UserPEO
          )
          V135798683
        WHERE
          (
            V146645925.CHANGE_TYPE_ID   = V380792864.CHANGE_TYPE_ID
            AND V146645925.STATUS_CODE1 = V506707589.STATUS_CODE
            AND V146645925.ASSIGNEE_ID  = V135798683.USER_GUID(+)
          )
          AND
          (
            (
              (
                V380792864.BASE_CHANGE_MGMT_TYPE_CODE = 'CHANGE_ORDER'
              )
            )
            AND
            (
              (
                V380792864.LANGUAGE = 'US'
              )
            )
            AND
            (
              (
                V146645925.BASE_CHANGE_MGMT_TYPE_CODE = 'CHANGE_ORDER'
              )
            )
            AND
            (
              (
                V146645925.CHANGE_NOTICE = 'CCO4122'
              )
            )
          )
      )
      T4868039
  )
, SAWITH1 AS
  (
    select
      T4868040.C285544373 as c1
    , T4868040.C341306473 as c2
    from
      (
        SELECT
          EgoChangeStatusesTLPEO.STATUS_NAME AS C285544373
        , V484961073.STATUS_CODE             AS C341306473
        , EgoChangeStatusesTLPEO.LANGUAGE    AS C6522167
        , EgoChangeStatusesTLPEO.STATUS_CODE AS PKA_EgoChangeStatusesTLPEOSta0
        FROM
          EGO_CHANGE_STATUSES_B  V484961073
        , EGO_CHANGE_STATUSES_TL EgoChangeStatusesTLPEO
        WHERE
          V484961073.STATUS_CODE = EgoChangeStatusesTLPEO.STATUS_CODE
          AND
          (
            USERENV('LANG')
          )
          = EgoChangeStatusesTLPEO.LANGUAGE
          AND
          (
            (
              (
                EgoChangeStatusesTLPEO.LANGUAGE = 'US'
              )
            )
          )
      )
      T4868040
  )
, SAWITH2 AS
  (
    select
      T4868041.C389230568 as c1
    , T4868041.C164164071 as c2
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
                V72673585.LOOKUP_TYPE = 'EGO_YES_NO'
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
      T4868041
  )
, SAWITH3 AS
  (
    select
      T4868042.C389230568 as c1
    , T4868042.C164164071 as c2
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
                V72673585.LOOKUP_TYPE = 'EGO_CHANGE_LINE_STATUSES'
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
      T4868042
  )
, SAWITH4 AS
  (
    select
      D1.c1             as c1
    , D1.c2             as c2
    , D1.c3             as c3
    , D1.c4             as c4
    , D1.c5             as c5
    , D1.c6             as c6
    , nvl(D2.c1 , NULL) as c7
    , D3.c1             as c8
    , D1.c17            as c9
    , D1.c9             as c10
    , D1.c10            as c11
    , D1.c11            as c12
    , D1.c12            as c13
    , D1.c13            as c14
    , D1.c20            as c15
    , D4.c1             as c16
    , D1.c22            as c17
    , D1.c15            as c18
    , D1.c16            as c19
    from
      ( ( SAWITH0 D1
      left outer join
        SAWITH1 D2
        On
          D1.c16 = D2.c2)
      left outer join
        SAWITH2 D3
        On
          D1.c17 = D3.c2)
      left outer join
        SAWITH3 D4
        On
          D1.c22 = D4.c2
  )
, SAWITH5 AS
  (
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
    , D1.c11 as c11
    , D1.c12 as c12
    , D1.c13 as c13
    , D1.c14 as c14
    , D1.c15 as c15
    , D1.c16 as c16
    , D1.c17 as c17
    from
      (
        select
          D901.c1                as c1
        , D901.c2                as c2
        , D901.c3                as c3
        , D901.c4                as c4
        , D901.c5                as c5
        , D901.c6                as c6
        , D901.c7                as c7
        , nvl(D901.c8 , D901.c9) as c8
        , D901.c10               as c9
        , D901.c11               as c10
        , D901.c12               as c11
        , D901.c13               as c12
        , D901.c14               as c13
        , case
            when D901.c15 = 'EGO_CHANGE_TASK'
              then nvl(D901.c16 , D901.c17)
              else NULL
          end      as c14
        , D901.c18 as c15
        , D901.c19 as c16
        , D901.c9  as c17
        , ROW_NUMBER() OVER (PARTITION BY D901.c1, D901.c2, D901.c3, D901.c4, D901.c5, D901.c6, D901.c9, D901.c10, D901.c11, D901.c12, D901.c13, D901.c14, D901.c18, D901.c19, case
                               when D901.c15 = 'EGO_CHANGE_TASK'
                                 then nvl(D901.c16 , D901.c17)
                                 else NULL
                             end ORDER BY
                             D901.c1 ASC, D901.c2 ASC, D901.c3 ASC, D901.c4 ASC, D901.c5 ASC, D901.c6 ASC, D901.c9 ASC, D901.c10 ASC, D901.c11 ASC, D901.c12 ASC, D901.c13 ASC, D901.c14 ASC, D901.c18 ASC, D901.c19 ASC, case
                               when D901.c15 = 'EGO_CHANGE_TASK'
                                 then nvl(D901.c16 , D901.c17)
                                 else NULL
                             end ASC) as c18
        from
          SAWITH4 D901
      )
      D1
    where
      (
        D1.c18 = 1
      )
  )
, SAWITH6 AS
  (
    select
      0      as c1
    , D1.c1  as c2
    , D1.c2  as c3
    , D1.c3  as c4
    , D1.c4  as c5
    , D1.c5  as c6
    , D1.c6  as c7
    , D1.c7  as c8
    , D1.c8  as c9
    , D1.c9  as c10
    , D1.c10 as c11
    , D1.c11 as c12
    , D1.c12 as c13
    , D1.c13 as c14
    , D1.c14 as c15
    , D1.c15 as c16
    , D1.c16 as c17
    , D1.c17 as c18
    from
      SAWITH5 D1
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
, D1.c11 as c11
, D1.c12 as c12
, D1.c13 as c13
, D1.c14 as c14
, D1.c15 as c15
, D1.c16 as c16
, D1.c17 as c17
, D1.c18 as c18
, D1.c19 as c19
from
  (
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
    , D1.c11 as c11
    , D1.c12 as c12
    , D1.c13 as c13
    , D1.c14 as c14
    , D1.c15 as c15
    , D1.c16 as c16
    , D1.c17 as c17
    , D1.c18 as c18
    , D1.c17 as c19
    from
      SAWITH6 D1
    order by
      c16
    , c5
    , c6
    , c4
    , c2
    , c12
    , c13
    , c9
    , c18
    , c17
    , c15
    , c7
    , c11
    , c14
    , c10
    , c3
  )
  D1
where
  rownum <= 75001