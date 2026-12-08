-- ============================================================
-- REPORT  : Trial Balance Accounting (suppliers)
-- MODULE  : 03_procure-to-pay / suppliers
-- TABLES  : AP_TRIAL_BALANCES, FND_COMPILED_MENU_FUNCTIONS, FND_GRANTS, FND_SESSION_ROLE_SETS, FUN_BU_PERF_V, FUN_INTERCO_ORGANIZATIONS, FUN_USER_ROLE_DATA_ASGNMNTS, GL_ACCESS_SET_LEDGERS, GL_CODE_COMBINATIONS, GL_LEDGERS, HR_ORGANIZATION_INFORMATION_X, HZ_PARTIES, POZ_DF_SCORING_CRITERIA, POZ_SUPPLIERS
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 73.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : trial-balance, accounting
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
WITH SAWITH0 AS
  (
    select
      T5552905.C180575348 as c3
    , T5552905.C10223035  as c4
    , T5552905.C203825585 as c5
    , T5552905.C210356818 as c6
    , T5552905.C15439104  as c7
    , T5552905.C102166101 as c8
    , T5552905.C187529362 as c9
    from
      (
        SELECT
          V208318186.CONCAT_VALUES         AS C180575348
        , V498378102.NAME496               AS C10223035
        , V448314251.PARTY_NAME1           AS C203825585
        , V208318186.s_g_0                 AS C210356818
        , V498378102.LEDGER_ID             AS C15439104
        , V308493381.ACCOUNTED_DR          AS C102166101
        , V308493381.ACCOUNTED_CR          AS C187529362
        , V327536137.CRITERION_ID          AS C229190129
        , V308493381.AE_HEADER_ID          AS PKA_AeHeaderId0
        , V308493381.INVOICE_ID            AS PKA_InvoiceId0
        , V308493381.CODE_COMBINATION_ID   AS PKA_TrialBalanceCodeCombinati0
        , V308493381.ACCOUNTING_CLASS_CODE AS PKA_TrialBalanceAccountingCla0
        , V448314251.PARTY_ID824           AS PKA_PartyPartyId0
        FROM
          (
            SELECT
              TrialBalance.ACCOUNTED_CR
            , TrialBalance.ACCOUNTED_DR
            , TrialBalance.ACCOUNTING_CLASS_CODE
            , TrialBalance.AE_HEADER_ID
            , TrialBalance.CODE_COMBINATION_ID
            , TrialBalance.INVOICE_ID
            , TrialBalance.LEDGER_ID
            , TrialBalance.VENDOR_ID
            , (
                SELECT
                  CHART_OF_ACCOUNTS_ID
                FROM
                  GL_LEDGERS Ledger
                WHERE
                  Ledger.LEDGER_ID = TrialBalance.LEDGER_ID
              )
              AS LEDGER_CHART_OF_ACCOYBTS_ID
            FROM
              AP_TRIAL_BALANCES TrialBalance
            , FUN_BU_PERF_V     BusinessUnit
            WHERE
              (
                TrialBalance.BUSINESS_UNIT_ID = BusinessUnit.BU_ID(+)
              )
              AND
              (
                (
                  (
                    bu_id IN
                    (
                      select
                        POR_GRANTS_UTIL.get_default_financial_bu
                      from
                        dual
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
                          cmf.function_id = 300000000024798
                          and cmf.menu_id = gnt.menu_id
                      )
                      AND gnt.object_id     = 300000000021706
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
                        gnt.instance_set_id = 300000000027349
                        AND BU_ID IN
                        (
                          SELECT
                            org1.pay_bu_id
                          FROM
                            fun_interco_organizations   org1
                          , FUN_USER_ROLE_DATA_ASGNMNTS urd1
                          WHERE
                            urd1.USER_GUID                   = FND_GLOBAL.USER_GUID
                            AND urd1.ROLE_NAME               = GNT.ROLE_NAME
                            AND urd1.ACTIVE_FLAG            !='N'
                            AND TO_CHAR(org1.interco_org_id) = urd1.INTERCO_ORG_ID
                          UNION
                          SELECT
                            org2.rec_bu_id
                          FROM
                            fun_interco_organizations   org2
                          , FUN_USER_ROLE_DATA_ASGNMNTS urd2
                          WHERE
                            urd2.USER_GUID                   = FND_GLOBAL.USER_GUID
                            AND urd2.ROLE_NAME               = GNT.ROLE_NAME
                            AND urd2.ACTIVE_FLAG            !='N'
                            AND TO_CHAR(org2.interco_org_id) = urd2.INTERCO_ORG_ID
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
                          cmf.function_id = 300000000024798
                          and cmf.menu_id = gnt.menu_id
                      )
                      AND gnt.object_id     = 300000000021706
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
                        gnt.instance_set_id = 300000000023234
                        AND BU_ID IN
                        (
                          SELECT
                            HR.ORGANIZATION_ID BU_ID
                          FROM
                            HR_ORGANIZATION_INFORMATION_X HR
                          , GL_ACCESS_SET_LEDGERS         ASL
                          , FUN_USER_ROLE_DATA_ASGNMNTS   URDA
                          WHERE
                            HR.ORG_INFORMATION_CONTEXT = 'FUN_BUSINESS_UNIT'
                            AND HR.ORG_INFORMATION3    = TO_CHAR(ASL.LEDGER_ID)
                            AND ASL.ACCESS_SET_ID      = URDA.ACCESS_SET_ID
                            AND USER_GUID              = FND_GLOBAL.USER_GUID
                            AND ROLE_NAME              = GNT.ROLE_NAME
                            AND ACTIVE_FLAG           !='N'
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
                          cmf.function_id = 300000000024798
                          and cmf.menu_id = gnt.menu_id
                      )
                      AND gnt.object_id     = 300000000021706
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
                        gnt.instance_set_id = 300000000021708
                        AND BU_ID IN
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
                )
              )
          )
          V308493381
        , (
            SELECT
              Supplier.VENDOR_ID AS VENDOR_ID557
            , Party.PARTY_ID     AS PARTY_ID824
            , Party.PARTY_NAME   AS PARTY_NAME1
            FROM
              POZ_SUPPLIERS Supplier
            , HZ_PARTIES    Party
            WHERE
              (
                Supplier.PARTY_ID = Party.PARTY_ID
              )
              AND
              (
                (
                  1=1
                )
              )
          )
          V448314251
        , (
            SELECT
              DataFoxScoringCriteriaPEO.CRITERION_ID
            , DataFoxScoringCriteriaPEO.VENDOR_ID
            FROM
              poz_df_scoring_criteria DataFoxScoringCriteriaPEO
          )
          V327536137
        , (
            SELECT
              /*+ qb_name(LedgerPVO) */
              Ledger.LEDGER_ID
            , Ledger.NAME AS NAME496
            FROM
              GL_LEDGERS Ledger
            WHERE
              (
                (
                  Ledger.OBJECT_TYPE_CODE = 'L'
                )
              )
          )
          V498378102
        , (
            SELECT
              /*+ qb_name(AccountBIVO) */
              BIFlexfieldEO.CODE_COMBINATION_ID  AS s_g_0
            , BIFlexfieldEO.CHART_OF_ACCOUNTS_ID AS s_g_1
            , (decode(BIFlexfieldEO.CHART_OF_ACCOUNTS_ID, 2001, BIFlexfieldEO.SEGMENT1||
                        '.'                                                           ||
                          BIFlexfieldEO.SEGMENT2                                      ||
                        '.'                                                           ||
                          BIFlexfieldEO.SEGMENT3                                      ||
                        '.'                                                           ||
                          BIFlexfieldEO.SEGMENT4                                      ||
                        '.'                                                           ||
                          BIFlexfieldEO.SEGMENT5                                      ||
                        '.'                                                           ||
                          BIFlexfieldEO.SEGMENT6                                      ||
                        '.'                                                           ||
                          BIFlexfieldEO.SEGMENT7
                      , null)) AS CONCAT_VALUES
            , BIFlexfieldEO.SEGMENT1
            , BIFlexfieldEO.SEGMENT2
            , BIFlexfieldEO.SEGMENT3
            , BIFlexfieldEO.SEGMENT4
            , BIFlexfieldEO.SEGMENT5
            , BIFlexfieldEO.SEGMENT6
            , BIFlexfieldEO.SEGMENT7
            FROM
              GL_CODE_COMBINATIONS BIFlexfieldEO
          )
          V208318186
        WHERE
          V308493381.VENDOR_ID                       = V448314251.VENDOR_ID557(+)
          AND V448314251.VENDOR_ID557                = V327536137.VENDOR_ID(+)
          AND V308493381.LEDGER_ID                   = V498378102.LEDGER_ID
          AND V308493381.CODE_COMBINATION_ID         = V208318186.s_g_0(+)
          AND V308493381.LEDGER_CHART_OF_ACCOYBTS_ID = V208318186.s_g_1(+)
      )
      T5552905
  )
, SAWITH1 AS
  (
    select
      sum(D1.c8) as c1
    , sum(D1.c9) as c2
    , D1.c3      as c3
    , D1.c4      as c4
    , D1.c5      as c5
    , D1.c6      as c6
    , D1.c7      as c7
    from
      SAWITH0 D1
    group by
      D1.c3
    , D1.c4
    , D1.c5
    , D1.c6
    , D1.c7
  )
select
  D1.c1 as c1
, D1.c2 as c2
, D1.c3 as c3
, D1.c4 as c4
, D1.c5 as c5
, D1.c6 as c6
from
  (
    select
      0     as c1
    , D1.c3 as c2
    , D1.c4 as c3
    , D1.c5 as c4
    , D1.c2 as c5
    , D1.c1 as c6
    from
      SAWITH1 D1
    order by
      c3
    , c2
    , c4
  )
  D1
where
  rownum <= 75001