-- ============================================================
-- REPORT  : Payments (hcm)
-- MODULE  : 06_people / hcm
-- TABLES  : FND_COMPILED_MENU_FUNCTIONS, FND_GRANTS, FND_SESSION_ROLE_SETS, FUN_BU_PERF_V, FUN_INTERCO_ORGANIZATIONS, FUN_USER_ROLE_DATA_ASGNMNTS, GL_ACCESS_SET_LEDGERS, HR_ALL_ORGANIZATION_UNITS_F, HR_ORGANIZATION_INFORMATION_F, HR_ORGANIZATION_INFORMATION_X, HR_ORGANIZATION_UNITS_F_TL
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 686.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : payments
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
WITH SAWITH0 AS
     (
            select
                   /*+ inline */
                   T289063.C13868219  as c2
                 , T289063.C51067786  as c3
                 , T289063.C379200345 as c4
            from   (
                          SELECT
                                 V164075738.CHECK_NUMBER            AS C13868219
                               , V220364535.NAME                    AS C51067786
                               , V220364535.ORGANIZATION_ID1        AS C379200345
                               , V164075738.CHECK_ID                AS C422122519
                               , V220364535.EFFECTIVE_START_DATE651 AS PKA_BusinessUnitDateFrom0
                               , V220364535.EFFECTIVE_END_DATE8     AS PKA_BusinessUnitDateTo0
                               , V220364535.ORGANIZATION_ID         AS PKA_OrganizationUnitTranslati0
                               , V220364535.EFFECTIVE_START_DATE    AS PKA_OrganizationUnitTranslati1
                               , V220364535.EFFECTIVE_END_DATE      AS PKA_OrganizationUnitTranslati2
                               , V220364535.LANGUAGE                AS PKA_OrganizationUnitTranslati3
                          FROM   (
                                        SELECT
                                               Checks.CHECK_ID
                                             , Checks.CHECK_NUMBER
                                             , Checks.ORG_ID
                                        FROM   AP_CHECKS_ALL Checks
                                             , FUN_BU_PERF_V BusinessUnit
                                        WHERE  (
                                                 Checks.ORG_ID = BusinessUnit.BU_ID)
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
                                                                                      AND    ACTIVE_FLAG!='N')))))) V164075738
                               , (
                                        SELECT
                                               OrganizationUnit.ORGANIZATION_ID      AS ORGANIZATION_ID1
                                             , OrganizationUnit.EFFECTIVE_START_DATE AS EFFECTIVE_START_DATE651
                                             , OrganizationUnit.EFFECTIVE_END_DATE   AS EFFECTIVE_END_DATE8
                                             , OrganizationInformation.ORG_INFORMATION_ID
                                             , OrganizationUnitTranslation.NAME
                                             , OrganizationUnitTranslation.ORGANIZATION_ID
                                             , OrganizationUnitTranslation.EFFECTIVE_START_DATE
                                             , OrganizationUnitTranslation.EFFECTIVE_END_DATE
                                             , OrganizationUnitTranslation.LANGUAGE
                                        FROM   HR_ALL_ORGANIZATION_UNITS_F   OrganizationUnit
                                             , HR_ORGANIZATION_INFORMATION_F OrganizationInformation
                                             , HR_ORGANIZATION_UNITS_F_TL    OrganizationUnitTranslation
                                        WHERE  OrganizationUnit.ORGANIZATION_ID = OrganizationInformation.ORGANIZATION_ID
                                        AND    (
                                                 'FUN_BUSINESS_UNIT')                = OrganizationInformation.ORG_INFORMATION_CONTEXT
                                        AND    OrganizationUnit.ORGANIZATION_ID      = OrganizationUnitTranslation.ORGANIZATION_ID
                                        AND    OrganizationUnit.EFFECTIVE_START_DATE = OrganizationUnitTranslation.EFFECTIVE_START_DATE
                                        AND    OrganizationUnit.EFFECTIVE_END_DATE   = OrganizationUnitTranslation.EFFECTIVE_END_DATE
                                        AND    (
                                                 USERENV('LANG')) = OrganizationUnitTranslation.LANGUAGE
                                        AND    (
                                                 DATE'2026-04-21' BETWEEN OrganizationUnit.EFFECTIVE_START_DATE AND OrganizationUnit.EFFECTIVE_END_DATE)
                                        AND    (
                                                 DATE'2026-04-21' BETWEEN OrganizationInformation.EFFECTIVE_START_DATE AND OrganizationInformation.EFFECTIVE_END_DATE)
                                        AND    (
                                                 DATE'2026-04-21' BETWEEN OrganizationUnitTranslation.EFFECTIVE_START_DATE AND OrganizationUnitTranslation.EFFECTIVE_END_DATE)) V220364535
                          WHERE  (
                                   V164075738.ORG_ID = V220364535.ORGANIZATION_ID1)
                          AND    (
                                   (
                                     (
                                       V164075738.CHECK_NUMBER = 50551 ) ) )) T289063)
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
                                     , c4
                                     , c2 ) D1
where  rownum <= 75001