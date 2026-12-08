-- ============================================================
-- REPORT  : Invoices Payments (payables)
-- MODULE  : 03_procure-to-pay / payables
-- TABLES  : AP_CHECKS_ALL, AP_INVOICE_LINES_ALL, AP_INVOICE_PAYMENTS_ALL, AP_INVOICES_ALL, FND_COMPILED_MENU_FUNCTIONS, FND_GRANTS, FND_SESSION_ROLE_SETS, FUN_BU_PERF_V, FUN_INTERCO_ORGANIZATIONS, FUN_USER_ROLE_DATA_ASGNMNTS, GL_ACCESS_SET_LEDGERS, HR_ORGANIZATION_INFORMATION_X
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 443.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : invoices, payments
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
WITH SAWITH0 AS
  (
    select
      /*+ inline */
      T3785741.C503712989   as c3
      , T3785741.C238764853 as c4
      , T3785741.C198463728 as c5
    from
      (
        SELECT
          V184988491.INVOICE_NUM      AS C503712989
          , V184988491.AMOUNT_PAID    AS C238764853
          , V184988491.INVOICE_AMOUNT AS C198463728
          , V184988491.INVOICE_ID     AS PKA_InvoiceId0
        FROM
          (
            SELECT
              InvoiceHeader.AMOUNT_PAID
              , InvoiceHeader.INVOICE_AMOUNT
              , InvoiceHeader.INVOICE_ID
              , InvoiceHeader.INVOICE_NUM
            FROM
              AP_INVOICES_ALL InvoiceHeader
              , FUN_BU_PERF_V BusinessUnit
            WHERE
              (
                InvoiceHeader.ORG_ID = BusinessUnit.BU_ID)
            
						  ) V184988491) T3785741)
  , SAWITH1 AS
  (
    select
      /*+ inline */
      sum(D1.c4)   as c1
      , sum(D1.c5) as c2
      , D1.c3      as c3
    from
      SAWITH0 D1
    group by
      D1.c3)
  , SAWITH2 AS
  (
    select
      /*+ inline */
      distinct T3785742.C513267272 as c1
      , T3785742.C382478953        as c2
    from
      (
        SELECT
          V427027435.DH_CHECK_NUMBER AS C513267272
          , V427027435.INVOICE_NUM   AS C382478953
          , V427027435.INVOICE_ID2   AS PKA_InvoiceHeaderInvoiceId0
          , V427027435.DH_CHECK_ID   AS PKA_DisbursementHeaderCheckId0
        FROM
          (
            SELECT
              InvoiceDistribution.INVOICE_DISTRIBUTION_ID
              , InvoiceHeader.INVOICE_ID AS INVOICE_ID2
              , InvoiceHeader.INVOICE_NUM
              , DisbursementHeader.CHECK_ID     AS DH_CHECK_ID
              , DisbursementHeader.CHECK_NUMBER AS DH_CHECK_NUMBER
            FROM
              AP_INVOICE_DISTRIBUTIONS_ALL InvoiceDistribution
              , AP_INVOICE_LINES_ALL InvoiceLine
              , AP_INVOICES_ALL InvoiceHeader
              , AP_INVOICE_PAYMENTS_ALL PaidDisbursementSchedule
              , AP_CHECKS_ALL DisbursementHeader
              , FUN_BU_PERF_V BusinessUnit
            WHERE
              (
                InvoiceDistribution.INVOICE_ID               = InvoiceLine.INVOICE_ID
              AND InvoiceDistribution.INVOICE_LINE_NUMBER    = InvoiceLine.LINE_NUMBER
              AND InvoiceLine.INVOICE_ID                     = InvoiceHeader.INVOICE_ID
              AND InvoiceDistribution.AWT_INVOICE_PAYMENT_ID = PaidDisbursementSchedule.INVOICE_PAYMENT_ID(+)
              AND PaidDisbursementSchedule.CHECK_ID          = DisbursementHeader.CHECK_ID(                +)
              AND InvoiceDistribution.ORG_ID                 = BusinessUnit.BU_ID)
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
                          cmf.function_id = 300000000024896
                        and cmf.menu_id   = gnt.menu_id)
                    AND gnt.object_id     = 300000000009264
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
                        gnt.instance_set_id = 300000000030125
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
                          cmf.function_id = 300000000024896
                        and cmf.menu_id   = gnt.menu_id)
                    AND gnt.object_id     = 300000000009264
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
                        gnt.instance_set_id = 300000000030087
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
                          cmf.function_id = 300000000024896
                        and cmf.menu_id   = gnt.menu_id)
                    AND gnt.object_id     = 300000000009264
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
                        gnt.instance_set_id = 300000000009266
                      AND BusinessUnit.BU_ID IN
                        (
                          SELECT
                            ORG_ID
                          FROM
                            FUN_USER_ROLE_DATA_ASGNMNTS
                          WHERE
                            USER_GUID    = FND_GLOBAL.USER_GUID
                          AND ROLE_NAME  = GNT.ROLE_NAME
                          AND ACTIVE_FLAG!='N')))))) V427027435) T3785742)
  , SAWITH3 AS
  (
    select
      /*+ inline */
      distinct D2.c1            as c1
      , D1.c2                   as c2
      , D1.c1                   as c3
      , coalesce( D1.c3, D2.c2) as c6
    from
      SAWITH1 D1
    left outer join
      SAWITH2 D2
    On
      D1.c3 = D2.c2)
select
  0         as c1
  , D901.c6 as c2
  , D901.c1 as c3
  , D901.c2 as c4
  , D901.c3 as c5
from
  SAWITH3 D901
order by
  c3
  , c2