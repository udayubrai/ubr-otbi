-- ============================================================
-- REPORT  : Adjustments Accounting (hcm)
-- MODULE  : 06_people / hcm
-- TABLES  : FND_COMPILED_MENU_FUNCTIONS, FND_GRANTS, FND_KF_STR_INSTANCES_VL, FND_SESSION_ROLE_SETS, FUN_USER_ROLE_DATA_ASGNMNTS, PER_USERS
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 631.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : adjustments, accounting
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
WITH SAWITH0 AS
  (
    select
      /*+ inline */
      T2466573.C512686943   as c9
      , T2466573.C340063633 as c10
      , T2466573.C88648953  as c11
      , T2466573.C103211470 as c12
      , T2466573.C108328340 as c13
      , T2466573.C526928093 as c14
      , T2466573.C377721838 as c15
      , T2466573.C123884263 as c16
      , T2466573.C296060184 as c17
      , T2466573.C59863386  as c18
    from
      (
        SELECT
          V185162792.NAME                       AS C512686943
          , V259235703.CONCAT_VALUES            AS C340063633
          , V510197649.BUDGET_AMOUNT            AS C88648953
          , V510197649.FUNDS_AVAILABLE_AMOUNT   AS C103211470
          , V510197649.OBLIGATION_AMOUNT        AS C108328340
          , V510197649.ACTUAL_AMOUNT            AS C526928093
          , V510197649.COMMITMENT_AMOUNT        AS C377721838
          , V510197649.UNRELEASED_BUDGET_AMOUNT AS C123884263
          , V510197649.BAL_INIT_BUDGET          AS C296060184
          , V510197649.BUDGET_ADJUSTMENT_AMOUNT AS C59863386
          , V510197649.CONTROL_BUDGET_ID        AS PKA_ControlBudgetId0
          , V510197649.BUDGET_CCID              AS PKA_BudgetCcid0
          , V510197649.PERIOD_NAME              AS PKA_PeriodName0
          , V185162792.STRUCTURE_INSTANCE_ID    AS PKA_FlexStructInstancStructur0
          , V259235703.s_g_0                    AS PKA_s_g_00
        FROM
          (
            SELECT
              Balance.ACTUAL_AMOUNT
              , Balance.BUDGET_AMOUNT
              , Balance.BUDGET_CCID
              , Balance.COMMITMENT_AMOUNT
              , Balance.CONTROL_BUDGET_ID
              , Balance.FUNDS_AVAILABLE_AMOUNT
              , Balance.OBLIGATION_AMOUNT
              , Balance.PERIOD_NAME
              , Balance.BUDGET_ADJUSTMENT_AMOUNT
              , Balance.UNRELEASED_BUDGET_AMOUNT
              , (NVL(Balance.BUDGET_AMOUNT,0)-NVL(Balance.BUDGET_ADJUSTMENT_AMOUNT,0)) AS BAL_INIT_BUDGET
              , ControlBudget.BUDGET_CHART_OF_ACCOUNTS_ID
            FROM
              XCC_BALANCES_V Balance
              , XCC_CONTROL_BUDGETS ControlBudget
            WHERE
              (
                (
                  Balance.CONTROL_BUDGET_ID = ControlBudget.CONTROL_BUDGET_ID)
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
                            cmf.function_id = 300000000030101
                          and cmf.menu_id   = gnt.menu_id)
                      AND gnt.object_id     = 300000000022154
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
                          gnt.instance_set_id        = 300000000022155
                        AND ControlBudget.created_by = FND_GLOBAL.user_name
                        OR ControlBudget.CONTROL_BUDGET_ID IN
                          (
                            SELECT
                              CONTROL_BUDGET_ID
                            FROM
                              FUN_USER_ROLE_DATA_ASGNMNTS
                            WHERE
                              USER_GUID    = FND_GLOBAL.USER_GUID
                            AND ROLE_NAME  = GNT.ROLE_NAME
                            AND ACTIVE_FLAG!='N')
                        OR (
                            (
                              select
                                username
                              from
                                per_users
                              where
                                user_id = ControlBudget.budget_manager_id)=FND_GLOBAL.user_name) )))))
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
                          cmf.function_id = 300000000030101
                        and cmf.menu_id   = gnt.menu_id)
                    AND gnt.object_id     = 300000000022154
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
                        gnt.instance_set_id        = 300000000022155
                      AND ControlBudget.created_by = FND_GLOBAL.user_name
                      OR ControlBudget.CONTROL_BUDGET_ID IN
                        (
                          SELECT
                            CONTROL_BUDGET_ID
                          FROM
                            FUN_USER_ROLE_DATA_ASGNMNTS
                          WHERE
                            USER_GUID    = FND_GLOBAL.USER_GUID
                          AND ROLE_NAME  = GNT.ROLE_NAME
                          AND ACTIVE_FLAG!='N')
                      OR (
                          (
                            select
                              username
                            from
                              per_users
                            where
                              user_id = ControlBudget.budget_manager_id)=FND_GLOBAL.user_name) ))))) V510197649
          , (
            SELECT
              BudgetAccount.BUDGET_CODE_COMBINATION_ID
              , FlexStructInstanc.NAME
              , FlexStructInstanc.STRUCTURE_INSTANCE_ID
            FROM
              XCC_BUDGET_ACCOUNTS BudgetAccount
              , FND_KF_STR_INSTANCES_VL FlexStructInstanc
            WHERE
              BudgetAccount.BUDGET_CHART_OF_ACCOUNTS_ID = FlexStructInstanc.STRUCTURE_INSTANCE_NUMBER
            AND (
                10052) = FlexStructInstanc.APPLICATION_ID
            AND (
                'XCC') = FlexStructInstanc.KEY_FLEXFIELD_CODE) V185162792
          , (
            SELECT
              /*+ qb_name(BudgetPKFFBIVO) */
              BIFlexfieldEO.BUDGET_CODE_COMBINATION_ID    AS s_g_0
                         , BIFlexfieldEO.BUDGET_CHART_OF_ACCOUNTS_ID AS s_g_1
                         , (decode(BIFlexfieldEO.BUDGET_CHART_OF_ACCOUNTS_ID
                         ,5002,BIFlexfieldEO.SEGMENT_VALUE1
                  ,5001  ,BIFlexfieldEO.SEGMENT_VALUE1||'-'||BIFlexfieldEO.SEGMENT_VALUE2
                    ,8001,BIFlexfieldEO.SEGMENT_VALUE1||'-'||BIFlexfieldEO.SEGMENT_VALUE2||'-'||BIFlexfieldEO.SEGMENT_VALUE3||'-'||BIFlexfieldEO.SEGMENT_VALUE4||'-'||BIFlexfieldEO.SEGMENT_VALUE5||'-'||BIFlexfieldEO.SEGMENT_VALUE6||'-'||BIFlexfieldEO.SEGMENT_VALUE7||'-'||BIFlexfieldEO.SEGMENT_VALUE8||'-'||BIFlexfieldEO.SEGMENT_VALUE9
                      ,null)) AS CONCAT_VALUES
              , BIFlexfieldEO.SEGMENT_VALUE1
              ,BIFlexfieldEO.SEGMENT_VALUE2
              ,BIFlexfieldEO.SEGMENT_VALUE3
              ,BIFlexfieldEO.SEGMENT_VALUE4
              ,BIFlexfieldEO.SEGMENT_VALUE5
              ,BIFlexfieldEO.SEGMENT_VALUE6
              ,BIFlexfieldEO.SEGMENT_VALUE7
              ,BIFlexfieldEO.SEGMENT_VALUE8
              ,BIFlexfieldEO.SEGMENT_VALUE9
            FROM
              XCC_BUDGET_ACCOUNTS BIFlexfieldEO) V259235703
        WHERE
          (
            V510197649.BUDGET_CCID                   = V185162792.BUDGET_CODE_COMBINATION_ID
          AND V510197649.BUDGET_CCID                 = V259235703.s_g_0(+)
          AND V510197649.BUDGET_CHART_OF_ACCOUNTS_ID = V259235703.s_g_1(+))
        AND (
            (
              (
                V185162792.NAME = 'SFC KSA Budget' ) ) )) T2466573)
  , SAWITH1 AS
  (
    select
      /*+ inline */
      sum(D1.c11)   as c1
      , sum(D1.c12) as c2
      , sum(D1.c13) as c3
      , sum(D1.c14) as c4
      , sum(D1.c15) as c5
      , sum(D1.c16) as c6
      , sum(D1.c17) as c7
      , sum(D1.c18) as c8
      , D1.c9       as c9
      , D1.c10      as c10
    from
      SAWITH0 D1
    group by
      D1.c9
      , D1.c10)
select
  D1.c1    as c1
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
from
  (
    select
      0        as c1
      , D1.c9  as c2
      , D1.c10 as c3
      , D1.c8  as c4
      , D1.c7  as c5
      , D1.c1  as c6
      , D1.c6  as c7
      , D1.c5  as c8
      , D1.c4  as c9
      , D1.c3  as c10
      , D1.c2  as c11
      ,
      case
      when
        D1.c1 not in (0)
        and not D1.c1 is null
      then
        D1.c2 * 100 / nullif( D1.c1, 0)
      else
        NULL
      end as c12
    from
      SAWITH1 D1
    order by
      c2
      , c3 ) D1
where
  rownum <= 75001