-- ============================================================
-- REPORT  : Payments (payables)
-- MODULE  : 03_procure-to-pay / payables
-- TABLES  : FND_COMPILED_MENU_FUNCTIONS, FND_GRANTS, FND_SESSION_ROLE_SETS, FUN_BU_PERF_V, FUN_INTERCO_ORGANIZATIONS, FUN_USER_ROLE_DATA_ASGNMNTS, GL_ACCESS_SET_LEDGERS, HR_ORGANIZATION_INFORMATION_X, IBY_ACCT_PMT_PROFILES_TL
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 919.sql (last saved 2025-07-28)
-- FAMILY  : F264 (variant)
-- TAGS    : payments
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
WITH SAWITH0 AS
  (
    select
      /*+ inline */
      T289026.C374638112  as c1
      , T289026.C47550405 as c2
    from
      (
        SELECT
          V296094479.CHECKRUN_NAME          AS C374638112
          , V296094479.PAYMENT_PROFILE_NAME AS C47550405
          , V296094479.CHECK_ID             AS PKA_CheckId0
          , V296094479.PAYMENT_PROFILE_ID1  AS PKA_PayProfiPaymentProfileId0
          , V296094479.LANGUAGE             AS PKA_PayProfiLanguage0
        FROM
          (
            SELECT
              Checks.CHECK_ID
              , Checks.CHECKRUN_NAME
              , PayProfi.PAYMENT_PROFILE_NAME
              , PayProfi.PAYMENT_PROFILE_ID AS PAYMENT_PROFILE_ID1
              , PayProfi.LANGUAGE
            FROM
              AP_CHECKS_ALL Checks
              , FUN_BU_PERF_V BusinessUnit
              , IBY_ACCT_PMT_PROFILES_TL PayProfi
            WHERE
              (
                Checks.ORG_ID               = BusinessUnit.BU_ID
              AND Checks.PAYMENT_PROFILE_ID = PayProfi.PAYMENT_PROFILE_ID(+)
              AND (
                  userenv('LANG')) = PayProfi.LANGUAGE(+))
            AND (
                (
                  (
                    bu_id IN
                    (
                      select
                        POR_GRANTS_UTIL.get_default_financial_bu
                      from
                        dual) )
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
                          cmf.function_id = 300000000015695
                        and cmf.menu_id   = gnt.menu_id)
                    AND gnt.object_id     = 300000000011547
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
                        gnt.instance_set_id = 300000000016410
                      AND BusinessUnit.BU_ID IN
                        (
                          SELECT
                            org1.pay_bu_id
                          FROM
                            fun_interco_organizations org1
                            , FUN_USER_ROLE_DATA_ASGNMNTS urd1
                          WHERE
                            urd1.USER_GUID                 = FND_GLOBAL.USER_GUID
                          AND urd1.ROLE_NAME               = GNT.ROLE_NAME
                          AND urd1.ACTIVE_FLAG             !='N'
                          AND TO_CHAR(org1.interco_org_id) = urd1.INTERCO_ORG_ID
                          
                          UNION
                          
                          SELECT
                            org2.rec_bu_id
                          FROM
                            fun_interco_organizations org2
                            , FUN_USER_ROLE_DATA_ASGNMNTS urd2
                          WHERE
                            urd2.USER_GUID                 = FND_GLOBAL.USER_GUID
                          AND urd2.ROLE_NAME               = GNT.ROLE_NAME
                          AND urd2.ACTIVE_FLAG             !='N'
                          AND TO_CHAR(org2.interco_org_id) = urd2.INTERCO_ORG_ID ) ))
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
                          cmf.function_id = 300000000015695
                        and cmf.menu_id   = gnt.menu_id)
                    AND gnt.object_id     = 300000000011547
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
                        gnt.instance_set_id = 300000000015713
                      AND BusinessUnit.BU_ID IN
                        (
                          SELECT
                            HR.ORGANIZATION_ID BU_ID
                          FROM
                            HR_ORGANIZATION_INFORMATION_X HR
                            , GL_ACCESS_SET_LEDGERS ASL
                            , FUN_USER_ROLE_DATA_ASGNMNTS URDA
                          WHERE
                            HR.ORG_INFORMATION_CONTEXT = 'FUN_BUSINESS_UNIT'
                          AND HR.ORG_INFORMATION3      = TO_CHAR(ASL.LEDGER_ID)
                          AND ASL.ACCESS_SET_ID        = URDA.ACCESS_SET_ID
                          AND USER_GUID                = FND_GLOBAL.USER_GUID
                          AND ROLE_NAME                = GNT.ROLE_NAME
                          AND ACTIVE_FLAG              !='N')))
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
                          cmf.function_id = 300000000015695
                        and cmf.menu_id   = gnt.menu_id)
                    AND gnt.object_id     = 300000000011547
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
                        gnt.instance_set_id = 300000000011549
                      AND BusinessUnit.BU_ID IN
                        (
                          SELECT
                            ORG_ID
                          FROM
                            FUN_USER_ROLE_DATA_ASGNMNTS
                          WHERE
                            USER_GUID    = FND_GLOBAL.USER_GUID
                          AND ROLE_NAME  = GNT.ROLE_NAME
                          AND ACTIVE_FLAG!='N')))))) V296094479) T289026)
select
  D1.c1   as c1
  , D1.c2 as c2
  , D1.c3 as c3
from
  (
    select distinct
      0       as c1
      , D1.c1 as c2
      , D1.c2 as c3
    from
      SAWITH0 D1
    order by
      c2
      , c3 ) D1
where
  rownum <= 75001