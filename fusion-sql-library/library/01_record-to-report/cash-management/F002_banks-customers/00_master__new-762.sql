-- ============================================================
-- REPORT  : Banks Customers (cash-management)
-- MODULE  : 01_record-to-report / cash-management
-- TABLES  : CE_BANK_ACCT_USES_ALL, CE_INTERNAL_BANK_ACCTS_V, FND_COMPILED_MENU_FUNCTIONS, FND_GRANTS, FND_SESSION_ROLE_SETS, FUN_BU_PERF_V, FUN_INTERCO_ORGANIZATIONS, FUN_USER_ROLE_DATA_ASGNMNTS, GL_ACCESS_SET_LEDGERS, HR_ORGANIZATION_INFORMATION_X, HZ_CUST_ACCOUNTS, HZ_PARTIES, PJB_PROCESS_GT
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 762.sql (last saved 2025-07-28)
-- FAMILY  : F002 (master)
-- TAGS    : banks, customers
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
WITH SAWITH0 AS
  (
    select
      T289061.C527751494 as c2
    , T289061.C369898840 as c3
    , T289061.C443136633 as c4
    , T289061.C167968178 as c5
    from
      (
        SELECT
          V405133203.PARTY_NAME      AS C527751494
        , V405133203.PARTY_NUMBER    AS C369898840
        , V53877645.TRX_NUMBER       AS C443136633
        , V157698628.ACCOUNT_NUMBER  AS C167968178
        , V53877645.CUSTOMER_TRX_ID  AS C105514574
        , V405133203.PARTY_ID        AS C183425870
        , V157698628.CUST_ACCOUNT_ID AS PKA_CustAccountId0
        FROM
          (
            SELECT
              TransactionHeader.BILL_TO_CUSTOMER_ID
            , TransactionHeader.CUSTOMER_TRX_ID
            , TransactionHeader.TRX_NUMBER
            , CustAcct.PARTY_ID AS PARTY_ID_586
            FROM
              RA_CUSTOMER_TRX_ALL TransactionHeader
            , HZ_CUST_ACCOUNTS    CustAcct
            , FUN_BU_PERF_V       BusinessUnit
            WHERE
              (
                (
                  TransactionHeader.BILL_TO_CUSTOMER_ID = CustAcct.CUST_ACCOUNT_ID(+)
                  AND TransactionHeader.ORG_ID          = BusinessUnit.BU_ID
                )
                AND
                (
                  (
                    1=1
                  )
                )
              )
              AND
              (
                (
                  (
                    (
                      BusinessUnit.BU_ID IN
                      (
                        select
                          PROJECT_BU_ID
                        from
                          pjb_process_gt
                        where
                          bill_transaction_type_code = 'MOAC_MPI_AR_SEC'
                          and created_by             = fnd_global.who_user_name()
                      )
                    )
                    OR
                    (
                      BU_ID IN
                      (
                        SELECT DISTINCT
                          ORG_ID
                        FROM
                          CE_BANK_ACCT_USES_ALL    BAU
                        , CE_INTERNAL_BANK_ACCTS_V BA
                        WHERE
                          BAU.BANK_ACCOUNT_ID = BA.BANK_ACCOUNT_ID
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
                            cmf.function_id = 300000000030435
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
                          AND BusinessUnit.BU_ID IN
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
                            cmf.function_id = 300000000030435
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
                          gnt.instance_set_id = 300000000021707
                          AND BusinessUnit.BU_ID IN
                          (
                            SELECT
                              HR.ORGANIZATION_ID BU_ID
                            FROM
                              HR_ORGANIZATION_INFORMATION_X HR
                            , FUN_USER_ROLE_DATA_ASGNMNTS   URDA
                            WHERE
                              HR.ORG_INFORMATION_CONTEXT = 'FUN_BUSINESS_UNIT'
                              AND HR.ORG_INFORMATION3    = URDA.LEDGER_ID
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
                            cmf.function_id = 300000000030435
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
                          AND BusinessUnit.BU_ID IN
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
                            cmf.function_id = 300000000030435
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
                          AND BusinessUnit.BU_ID IN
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
                AND
                (
                  (
                    (
                      UPPER(TransactionHeader.TRX_CLASS) <> UPPER('BR')
                    )
                  )
                )
              )
          )
          V53877645
        , (
            SELECT
              /*+ qb_name(CustomerPVO) */
              CustomerPartyPEO.PARTY_ID
            , CustomerPartyPEO.PARTY_NAME
            , CustomerPartyPEO.PARTY_NUMBER
            FROM
              HZ_PARTIES CustomerPartyPEO
          )
          V405133203
        , (
            SELECT
              CustomerAccountPEO.CUST_ACCOUNT_ID
            , CustomerAccountPEO.ACCOUNT_NUMBER
            FROM
              HZ_CUST_ACCOUNTS CustomerAccountPEO
            WHERE
              (
                1=1
              )
          )
          V157698628
        WHERE
          (
            V53877645.PARTY_ID_586            = V405133203.PARTY_ID(+)
            AND V53877645.BILL_TO_CUSTOMER_ID = V157698628.CUST_ACCOUNT_ID(+)
          )
          AND
          (
            (
              (
                V53877645.TRX_NUMBER = '1010065629'
              )
            )
          )
      )
      T289061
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
      SAWITH0 D1
    order by
      c4
    , c5
    , c3
    , c2
  )
  D1
where
  rownum <= 75001