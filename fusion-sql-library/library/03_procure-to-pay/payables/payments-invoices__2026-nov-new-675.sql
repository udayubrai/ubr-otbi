-- ============================================================
-- REPORT  : Payments Invoices (payables)
-- MODULE  : 03_procure-to-pay / payables
-- TABLES  : AP_INVOICES_ALL, FND_COMPILED_MENU_FUNCTIONS, FND_GRANTS, FND_SESSION_ROLE_SETS, FUN_BU_PERF_V, FUN_INTERCO_ORGANIZATIONS, FUN_USER_ROLE_DATA_ASGNMNTS, GL_ACCESS_SET_LEDGERS, HR_ORGANIZATION_INFORMATION_X
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 675.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : payments, invoices
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
WITH SAWITH0 AS
     (
            select
                   /*+ inline */
                   distinct T3676881.C489750488 as c2
                 , T3676881.C377898322          as c4
                 , T3676881.C483515178          as c5
            from   (
                          SELECT
                                 V363447022.INVOICE_NUM       AS C489750488
                               , V335738140.DUE_DATE          AS C377898322
                               , V363447022.WFAPPROVAL_STATUS AS C483515178
                               , V335738140.GROSS_AMOUNT      AS C383443004
                               , V335738140.INVOICE_ID        AS PKA_InvoiceId0
                               , V335738140.PAYMENT_NUM       AS PKA_PaymentNum0
                               , V363447022.INVOICE_ID        AS PKA_InvoiceId1
                          FROM   (
                                        SELECT
                                               PaymentSchedule.DUE_DATE
                                             , PaymentSchedule.GROSS_AMOUNT
                                             , PaymentSchedule.INVOICE_ID
                                             , PaymentSchedule.PAYMENT_NUM
                                        FROM   AP_PAYMENT_SCHEDULES_ALL PaymentSchedule
                                             , FUN_BU_PERF_V            BusinessUnit
                                        WHERE  (
                                                 PaymentSchedule.ORG_ID = BusinessUnit.BU_ID)
                                        AND    (
                                                 (
                                                   (
                                                     bu_id IN
                                                     (
                                                            select
                                                                   POR_GRANTS_UTIL.get_default_financial_bu
                                                            from   dual) )
                                                   OR EXISTS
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
                                                                                    where  cmf.function_id = 300000000033074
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
                                                                               gnt.instance_set_id = 300000000033201
                                                                               AND BusinessUnit.BU_ID IN
                                                                               (
                                                                                      SELECT
                                                                                             org1.pay_bu_id
                                                                                      FROM   fun_interco_organizations   org1
                                                                                           , FUN_USER_ROLE_DATA_ASGNMNTS urd1
                                                                                      WHERE  urd1.USER_GUID               = FND_GLOBAL.USER_GUID
                                                                                      AND    urd1.ROLE_NAME               = GNT.ROLE_NAME
                                                                                      AND    urd1.ACTIVE_FLAG             !='N'
                                                                                      AND    TO_CHAR(org1.interco_org_id) = urd1.INTERCO_ORG_ID
                                                                                      
                                                                                      UNION
                                                                                      
                                                                                      SELECT
                                                                                             org2.rec_bu_id
                                                                                      FROM   fun_interco_organizations   org2
                                                                                           , FUN_USER_ROLE_DATA_ASGNMNTS urd2
                                                                                      WHERE  urd2.USER_GUID               = FND_GLOBAL.USER_GUID
                                                                                      AND    urd2.ROLE_NAME               = GNT.ROLE_NAME
                                                                                      AND    urd2.ACTIVE_FLAG             !='N'
                                                                                      AND    TO_CHAR(org2.interco_org_id) = urd2.INTERCO_ORG_ID ) ))
                                                   OR EXISTS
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
                                                                                    where  cmf.function_id = 300000000033074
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
                                                                               gnt.instance_set_id = 300000000032350
                                                                               AND BusinessUnit.BU_ID IN
                                                                               (
                                                                                      SELECT
                                                                                             HR.ORGANIZATION_ID            BU_ID
                                                                                      FROM   HR_ORGANIZATION_INFORMATION_X HR
                                                                                           , GL_ACCESS_SET_LEDGERS         ASL
                                                                                           , FUN_USER_ROLE_DATA_ASGNMNTS   URDA
                                                                                      WHERE  HR.ORG_INFORMATION_CONTEXT = 'FUN_BUSINESS_UNIT'
                                                                                      AND    HR.ORG_INFORMATION3        = TO_CHAR(ASL.LEDGER_ID)
                                                                                      AND    ASL.ACCESS_SET_ID          = URDA.ACCESS_SET_ID
                                                                                      AND    USER_GUID                  = FND_GLOBAL.USER_GUID
                                                                                      AND    ROLE_NAME                  = GNT.ROLE_NAME
                                                                                      AND    ACTIVE_FLAG                !='N')))
                                                   OR EXISTS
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
                                                                                    where  cmf.function_id = 300000000033074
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
                                                                               AND BusinessUnit.BU_ID IN
                                                                               (
                                                                                      SELECT
                                                                                             ORG_ID
                                                                                      FROM   FUN_USER_ROLE_DATA_ASGNMNTS
                                                                                      WHERE  USER_GUID  = FND_GLOBAL.USER_GUID
                                                                                      AND    ROLE_NAME  = GNT.ROLE_NAME
                                                                                      AND    ACTIVE_FLAG!='N')))))) V335738140
                               , (
                                        SELECT
                                               InvoiceHeader.INVOICE_ID
                                             , InvoiceHeader.INVOICE_NUM
                                             , InvoiceHeader.WFAPPROVAL_STATUS
                                        FROM   AP_INVOICES_ALL InvoiceHeader) V363447022
                          WHERE  V335738140.INVOICE_ID = V363447022.INVOICE_ID) T3676881)
   , SAWITH1 AS
     (
            select
                   /*+ inline */
                   T3676882.C389230568 as c1
                 , T3676882.C164164071 as c2
            from   (
                          SELECT
                                 V72673585.MEANING             AS C389230568
                               , V72673585.LOOKUP_CODE         AS C164164071
                               , V72673585.LANGUAGE            AS C343259318
                               , V72673585.LOOKUP_TYPE         AS C417433804
                               , V72673585.VIEW_APPLICATION_ID AS C456636657
                               , V72673585.SET_ID              AS C497682495
                          FROM   FND_LOOKUP_VALUES_TL          V72673585
                          WHERE  (
                                   (
                                     (
                                       V72673585.LOOKUP_TYPE = 'AP_WFAPPROVAL_STATUS' ) )
                                   AND (
                                     (
                                       V72673585.VIEW_APPLICATION_ID = 200 ) )
                                   AND (
                                     (
                                       V72673585.SET_ID = 0 ) )
                                   AND (
                                     (
                                       V72673585.LANGUAGE = 'US' ) ) )) T3676882)
   , SAWITH2 AS
     (
                     select
                                     /*+ inline */
                                     D1.c2   as c2
                                   , D2.c1   as c3
                                   , D1.c5   as c4
                                   , D1.c4   as c5
                     from            SAWITH0 D1
                     left outer join SAWITH1 D2
                     On              D1.c5 = D2.c2)
   , SAWITH3 AS
     (
            select
                   /*+ inline */
                   D901.c2                as c2
                 , nvl(D901.c3 , D901.c4) as c3
                 , D901.c5                as c4
                 , D901.c4                as c5
            from   SAWITH2                D901)
select distinct
                D1.c2   as c2
              , D1.c4   as c4
              , D1.c3   as c3
              , D1.c5   as c5
              , 0       as c1
from            SAWITH3 D1
order by        c2
              , c4
              , c5