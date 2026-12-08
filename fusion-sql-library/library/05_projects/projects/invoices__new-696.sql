-- ============================================================
-- REPORT  : Invoices (projects)
-- MODULE  : 05_projects / projects
-- TABLES  : FND_COMPILED_MENU_FUNCTIONS, FND_GRANTS, FND_SESSION_ROLE_SETS, FUN_USER_ROLE_DATA_ASGNMNTS, HR_ALL_ORGANIZATION_UNITS_F, HR_ORG_UNIT_CLASSIFICATIONS_F, HR_ORGANIZATION_UNITS_F_TL, OKC_K_HEADERS_ALL_B, OKC_K_HEADERS_VL, OKC_K_LINES_B, PER_ROLES_DN, PJB_BILLING_EVENTS, PJB_INV_LINE_DISTS, PJF_PROJECT_PARTIES, PJF_PROJECTS_ALL_B
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 696.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : invoices
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
WITH SAWITH0 AS
  (
    select
      T1314397.C421033185 as c2
    , T1314397.C413794740 as c3
    , T1314397.C120411282 as c4
    from
      (
        SELECT
          V106072090.NAME                           AS C421033185
        , V429468118.CONTRACT_NUMBER                AS C413794740
        , V305625050.ConLine_CUST_PO_NUMBER         AS C120411282
        , V429468118.INVOICE_CURR_BILLED_AMT        AS C393488440
        , V106072090.UNIT_EO_ORGANIZATION_ID        AS C59672497
        , V305625050.LinePEOVERSION_TYPE            AS C79176076
        , V305625050.HdrPEOVERSION_TYPE             AS C140852035
        , V429468118.INVOICE_DIST_ID                AS PKA_InvoiceDistId0
        , V429468118.ID1                            AS PKA_ContractHeaderPEOId0
        , V429468118.MAJOR_VERSION1                 AS PKA_ContractHeaderPEOMajorVer0
        , V305625050.LinePEOID                      AS PKA_ContractLineBasePEOId0
        , V305625050.LinePEOMAJOR_VERSION           AS PKA_ContractLineBasePEOMajorV0
        , V305625050.HdrPEOID                       AS PKA_ContractHeaderBasePEOId0
        , V305625050.HdrPEOMAJOR_VERSION            AS PKA_ContractHeaderBasePEOMajo0
        , V106072090.UNIT_EO_EFFECTIVE_START_DATE   AS PKA_OrganizationUnitPEOEffect0
        , V106072090.UNIT_EO_EFFECTIVE_END_DATE     AS PKA_OrganizationUnitPEOEffect1
        , V106072090.UNIT_TLEO_ORGANIZATION_ID      AS PKA_OrganizationUnitTranslati0
        , V106072090.UNIT_TLEO_EFFECTIVE_START_DATE AS PKA_OrganizationUnitTranslati1
        , V106072090.UNIT_TLEO_EFFECTIVE_END_DATE   AS PKA_OrganizationUnitTranslati2
        , V106072090.LANGUAGE                       AS PKA_OrganizationUnitTranslati3
        FROM
          (
            SELECT
              InvoiceDistributionPEO.INVOICE_DIST_ID
            , InvoiceDistributionPEO.BILL_TRANSACTION_TYPE_CODE
            , InvoiceDistributionPEO.CONTRACT_LINE_ID
            , InvoiceDistributionPEO.INVOICE_CURR_BILLED_AMT
            , InvoiceDistributionPEO.TRANSACTION_ID
            ,
              (
                case
                  when invoicedistributionpeo.bill_transaction_type_code = 'EVT'
                    then transaction_id
                end
              )
              AS EVENT_ID
            , ContractHeaderPEO.CONTRACT_NUMBER
            , ContractHeaderPEO.ID            AS ID1
            , ContractHeaderPEO.MAJOR_VERSION AS MAJOR_VERSION1
            , ContractHeaderPEO.OWNING_ORG_ID
            FROM
              PJB_INV_LINE_DISTS InvoiceDistributionPEO
            , OKC_K_HEADERS_VL   ContractHeaderPEO
            WHERE
              (
                InvoiceDistributionPEO.CONTRACT_ID       = ContractHeaderPEO.ID
                AND InvoiceDistributionPEO.MAJOR_VERSION = ContractHeaderPEO.MAJOR_VERSION
              )
              AND
              (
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
                          cmf.function_id = 300000000017872
                          and cmf.menu_id = gnt.menu_id
                      )
                      AND gnt.object_id     = 300000000021438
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
                        gnt.instance_set_id = 300000000021443
                        AND InvoiceDistributionPEO.ORG_ID IN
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
                          cmf.function_id = 300000000017872
                          and cmf.menu_id = gnt.menu_id
                      )
                      AND gnt.object_id     = 300000000021438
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
                        gnt.instance_set_id = 300000000021444
                        AND InvoiceDistributionPEO.TRANSACTION_PROJECT_ID IN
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
                          cmf.function_id = 300000000017872
                          and cmf.menu_id = gnt.menu_id
                      )
                      AND gnt.object_id     = 300000000021438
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
                        gnt.instance_set_id = 300000000021445
                        AND InvoiceDistributionPEO.TRANSACTION_PROJECT_ID IN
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
                          cmf.function_id = 300000000017872
                          and cmf.menu_id = gnt.menu_id
                      )
                      AND gnt.object_id     = 300000000021438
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
                        gnt.instance_set_id = 300000000021446
                        AND InvoiceDistributionPEO.TRANSACTION_PROJECT_ID IN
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
                            PPP.PROJECT_ID          = InvoiceDistributionPEO.TRANSACTION_PROJECT_ID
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
          )
          V429468118
        , (
            SELECT
              ContractHeaderBasePEO.ID            AS HdrPEOID
            , ContractHeaderBasePEO.MAJOR_VERSION AS HdrPEOMAJOR_VERSION
            , ContractHeaderBasePEO.VERSION_TYPE  AS HdrPEOVERSION_TYPE
            , ContractLineBasePEO.ID              AS LinePEOID
            , ContractLineBasePEO.MAJOR_VERSION   AS LinePEOMAJOR_VERSION
            , ContractLineBasePEO.VERSION_TYPE    AS LinePEOVERSION_TYPE
            , ContractLineBasePEO.CUST_PO_NUMBER  AS ConLine_CUST_PO_NUMBER
            FROM
              OKC_K_LINES_B       ContractLineBasePEO
            , OKC_K_HEADERS_ALL_B ContractHeaderBasePEO
            WHERE
              (
                ContractLineBasePEO.MAJOR_VERSION  = ContractHeaderBasePEO.MAJOR_VERSION
                AND ContractLineBasePEO.DNZ_CHR_ID = ContractHeaderBasePEO.ID
              )
              AND
              (
                (
                  (
                    ContractLineBasePEO.JTOT_OBJECT1_CODE = 'USER_FREE_FORM_PROJECT_BASED'
                  )
                )
                OR
                (
                  (
                    ContractLineBasePEO.JTOT_OBJECT1_CODE = 'USER_ITEM_PROJECT_BASED'
                  )
                )
              )
          )
          V305625050
        , (
            SELECT
              OrgUnitClassificationPEO.ORG_UNIT_CLASSIFICATION_ID
            , OrgUnitClassificationPEO.EFFECTIVE_START_DATE
            , OrgUnitClassificationPEO.EFFECTIVE_END_DATE
            , OrganizationUnitPEO.ORGANIZATION_ID                 AS UNIT_EO_ORGANIZATION_ID
            , OrganizationUnitPEO.EFFECTIVE_START_DATE            AS UNIT_EO_EFFECTIVE_START_DATE
            , OrganizationUnitPEO.EFFECTIVE_END_DATE              AS UNIT_EO_EFFECTIVE_END_DATE
            , OrganizationUnitTranslationPEO.ORGANIZATION_ID      AS UNIT_TLEO_ORGANIZATION_ID
            , OrganizationUnitTranslationPEO.EFFECTIVE_START_DATE AS UNIT_TLEO_EFFECTIVE_START_DATE
            , OrganizationUnitTranslationPEO.EFFECTIVE_END_DATE   AS UNIT_TLEO_EFFECTIVE_END_DATE
            , OrganizationUnitTranslationPEO.LANGUAGE
            , OrganizationUnitTranslationPEO.NAME
            FROM
              HR_ALL_ORGANIZATION_UNITS_F   OrganizationUnitPEO
            , HR_ORG_UNIT_CLASSIFICATIONS_F OrgUnitClassificationPEO
            , HR_ORGANIZATION_UNITS_F_TL    OrganizationUnitTranslationPEO
            WHERE
              (
                OrganizationUnitPEO.ORGANIZATION_ID          = OrgUnitClassificationPEO.ORGANIZATION_ID(+)
                AND OrganizationUnitPEO.ORGANIZATION_ID      = OrganizationUnitTranslationPEO.ORGANIZATION_ID(+)
                AND OrganizationUnitPEO.EFFECTIVE_START_DATE = OrganizationUnitTranslationPEO.EFFECTIVE_START_DATE(+)
                AND OrganizationUnitPEO.EFFECTIVE_END_DATE   = OrganizationUnitTranslationPEO.EFFECTIVE_END_DATE(+)
                AND
                (
                  USERENV('LANG')
                )
                = OrganizationUnitTranslationPEO.LANGUAGE(+)
                AND
                (
                  DATE'2022-09-27' BETWEEN OrganizationUnitPEO.EFFECTIVE_START_DATE AND OrganizationUnitPEO.EFFECTIVE_END_DATE
                )
                AND
                (
                  DATE'2022-09-27' BETWEEN OrgUnitClassificationPEO.EFFECTIVE_START_DATE(+) AND OrgUnitClassificationPEO.EFFECTIVE_END_DATE(+)
                )
                AND
                (
                  DATE'2022-09-27' BETWEEN OrganizationUnitTranslationPEO.EFFECTIVE_START_DATE(+) AND OrganizationUnitTranslationPEO.EFFECTIVE_END_DATE(+)
                )
              )
              AND
              (
                (
                  (
                    OrgUnitClassificationPEO.CLASSIFICATION_CODE = 'PA_PROJECT_ORG'
                  )
                )
              )
          )
          V106072090
        , (
            SELECT
              Events.EVENT_ID
            FROM
              PJB_BILLING_EVENTS Events
          )
          V505586174
        WHERE
          (
            V429468118.CONTRACT_LINE_ID  = V305625050.LinePEOID
            AND V429468118.OWNING_ORG_ID = V106072090.UNIT_EO_ORGANIZATION_ID(+)   	
            AND V429468118.EVENT_ID      = V505586174.EVENT_ID(+)
          )
          AND
          (
            (
              (
                V429468118.CONTRACT_NUMBER = '553002'
              )
            )
            AND
            (
              (
                (
                  V305625050.HdrPEOVERSION_TYPE = 'C'
                )
              )
              OR
              (
                (
                  V305625050.HdrPEOVERSION_TYPE IS NULL
                )
              )
            )
            AND
            (
              (
                (
                  V305625050.LinePEOVERSION_TYPE = 'C'
                )
              )
              OR
              (
                (
                  V305625050.LinePEOVERSION_TYPE IS NULL
                )
              )
            )
          )
      )
      T1314397
  )
select
  D1.c1 as c1
, D1.c2 as c2
, D1.c3 as c3
, D1.c4 as c4
from
  (
    select distinct
      0     as c1
    , D1.c2 as c2
    , D1.c3 as c3
    , D1.c4 as c4
    from
      SAWITH0 D1
    order by
      c3
    , c4
    , c2
  )
  D1
where
  rownum <= 75001