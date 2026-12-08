-- ============================================================
-- REPORT  : Employees Revenue (projects)
-- MODULE  : 05_projects / projects
-- TABLES  : CMR_ALL_TRANSACTIONS_V, CMR_PURCHASE_ORDER_INFO_V, CMR_RCV_DISTRIBUTIONS, CMR_RCV_EVENT_COSTS, CMR_RCV_EVENTS, CST_ALL_TXN_TYPES_V, EGP_SYSTEM_ITEMS_B_V, FND_COMPILED_MENU_FUNCTIONS, FND_CURRENCIES_B, FND_CURRENCIES_TL, FND_GRANTS, FND_SESSION_ROLE_SETS, FUN_USER_ROLE_DATA_ASGNMNTS, GL_CALENDARS, GL_FISCAL_DAY_V, GL_LEDGERS, HR_ALL_ORGANIZATION_UNITS_F, HR_ORG_UNIT_CLASSIFICATIONS_F, HR_ORGANIZATION_INFORMATION_F, HR_ORGANIZATION_UNITS_F_TL, HZ_PARTIES, OKC_K_HEADERS_ALL_B, OKC_K_LINES_B, PER_ALL_ASSIGNMENTS_F, PER_ALL_ASSIGNMENTS_M, PER_ALL_PEOPLE_F, PER_ASSIGNMENT_SUPERVISORS_F, PER_DEPARTMENTS, PER_EMAIL_ADDRESSES_V, PER_JOBS_F_VL, PER_PERIODS_OF_SERVICE, PER_PERSON_NAMES_F_V, PER_PERSONS, PER_PHONES_V, PER_ROLES_DN, PJB_BILL_PLANS_B, PJB_BILL_TRXS, PJB_CLIN_INTERNAL_ATTRIBUTES, PJB_CNTRCT_PROJ_LINKS, PJC_COST_DIST_LINES_ALL, PJC_EXP_COMMENTS, PJC_EXP_ITEMS_ALL, PJF_EXP_CATEGORIES_VL, PJF_EXP_TYPES_VL, PJF_PROJ_ELEMENTS_B, PJF_PROJ_ELEMENTS_TL, PJF_PROJ_ROLE_TYPES_VL, PJF_PROJECT_PARTIES, PJF_PROJECTS_ALL_B, PJF_PROJECTS_ALL_TL, PJF_TXN_DOCUMENT_VL, PJF_TXN_SOURCES_VL, PJF_UNITS_OF_MEASURE_V, PO_LINE_LOCATION_ID1, POZ_DF_SCORING_CRITERIA, POZ_SUPPLIERS, XLA_CMR_RCV_EVNT_DSTRBNS_V
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 508.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : employees, revenue
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
WITH SAWITH0 AS
  (
    select
      T5552905.C354599039 as c4
    , T5552905.C449919381 as c5
    , T5552905.C119104262 as c6
    , T5552905.C480055109 as c7
    , T5552905.C268685154 as c8
    , T5552905.C51656038  as c9
    , T5552905.C11183367  as c10
    , T5552905.C282517883 as c11
    , T5552905.C101268894 as c12
    , T5552905.C495594180 as c14
    , T5552905.C415919735 as c15
    , T5552905.C64190816  as c16
    , T5552905.C420517925 as c17
    , T5552905.C85590613  as c18
    , T5552905.C485701040 as c19
    , T5552905.C207302120 as c20
    , T5552905.C464268100 as c21
    , T5552905.C449324447 as c22
    , T5552905.C10378082  as c23
    , T5552905.C25937351  as c24
    , T5552905.C32897820  as c25
    , T5552905.C203825585 as c27
    , T5552905.C323161287 as c28
    , T5552905.C422784439 as c29
    , T5552905.C427102028 as c30
    , T5552905.C429243303 as c31
    , T5552905.C280602837 as c32
    , T5552905.C422453757 as c33
    , T5552905.C355700061 as c34
    , T5552905.C127698147 as c36
    , T5552905.C24381990  as c37
    , T5552905.C219521863 as c38
    , T5552905.C522900647 as c40
    , T5552905.C37181634  as c41
    , T5552905.C197594221 as c42
    , T5552905.C75721789  as c43
    , T5552905.C130160118 as c44
    , T5552905.C105329137 as c45
    , T5552905.C62021962  as c46
    , T5552905.C348140685 as c47
    , T5552905.C421053953 as c48
    , T5552905.C36630205  as c49
    , T5552905.C31674446  as c50
    , T5552905.C190012041 as c51
    from
      (
        SELECT
          V36738276.NAME                            AS C354599039
        , V103611946.NAME                           AS C449919381
        , V283265357.RESOURCE_SOURCE_NAME           AS C119104262
        , V515220161.UNIT_OF_MEASURE1               AS C480055109
        , V55152034.PERSON_NUMBER                   AS C268685154
        , V515220161.EXPENDITURE_COMMENT            AS C51656038
        , V515220161.EXPENDITURE_ITEM_DATE          AS C11183367
        , V515220161.BILL_HOLD_FLAG                 AS C282517883
        , V515220161.INVOICED_FLAG                  AS C101268894
        , V193542730.EXPENDITURE_CATEGORY_NAME      AS C495594180
        , V193542730.EXPENDITURE_TYPE_NAME          AS C415919735
        , V518783208.FISCAL_PERIOD_NAME             AS C64190816
        , V8750051.ITEM_NUMBER                      AS C420517925
        , V515220161.DOCUMENT_NAME                  AS C85590613
        , V515220161.BASE_TXN_TYPE_NAME             AS C485701040
        , V280373598.CONTRACT_NUMBER                AS C207302120
        , V225332622.PROJECT_CURRENCY_CODE          AS C464268100
        , V225332622.NAME                           AS C449324447
        , V225332622.SEGMENT2                       AS C10378082
        , V443674706.SOURCE_DOCUMENT_NUMBER1        AS C25937351
        , V74540862.CURRENCY_CODE                   AS C32897820
        , V448314251.PARTY_NAME1                    AS C203825585
        , V448314251.SEGMENT1                       AS C323161287
        , V330680765.NAME                           AS C422784439
        , V330680765.ELEMENT_NUMBER                 AS C427102028
        , V36738276.ORGANIZATION_ID1                AS C429243303
        , V103611946.UNIT_EO_ORGANIZATION_ID        AS C280602837
        , V515220161.BILLABLE_FLAG                  AS C422453757
        , V330680765.PROJ_ELEMENT_ID                AS C355700061
        , V193542730.EXPENDITURE_TYPE_ID            AS C127698147
        , V8750051.INVENTORY_ITEM_ID                AS C24381990
        , V283265357.RESOURCE_SOURCE_ID             AS C219521863
        , V515220161.ACCT_RAW_COST                  AS C522900647
        , V515220161.EXPENDITURE_ITEM_ID            AS C37181634
        , V518783208.FISCAL_YEAR_NUMBER             AS C197594221
        , V518783208.CALENDAR_ID                    AS C75721789
        , V518783208.FISCAL_QUARTER_NUMBER          AS C130160118
        , V518783208.FISCAL_PERIOD_NUMBER           AS C105329137
        , V515220161.ACCT_BURDENED_COST             AS C62021962
        , V515220161.QUANTITY                       AS C348140685
        , V515220161.TRANSACTION_SOURCE             AS C421053953
        , V515220161.DOCUMENT_CODE                  AS C36630205
        , V515220161.DOC_REF_ID2                    AS C31674446
        , V193542730.EXPENDITURE_CATEGORY_ID1       AS C190012041
        , V327536137.CRITERION_ID                   AS C229190129
        , V251181854.EXPENDITURE_ITEM_ID            AS C522460332
        , V251181854.CONTRACT_ID                    AS C317591023
        , V251181854.CONTRACT_LINE_ID               AS C300594995
        , V251181854.LINK_ID                        AS C400958944
        , V55152034.ASSIGNMENT_ID26                 AS C404198014
        , V520340887.ASSIGNMENT_ID                  AS C300698071
        , V280373598.HDRB_VERSION_TYPE              AS C507199846
        , V515220161.LINE_NUM                       AS PKA_LineNum0
        , V515220161.EXPENDITURE_ITEM_ID1           AS PKA_ExpenditureItemPEOExpendi0
        , V515220161.DOCUMENT_ID1                   AS PKA_TransactionDocumentPEODoc0
        , V515220161.TRANSACTION_SOURCE_ID1         AS PKA_TransactionSourcePEOTrans0
        , V515220161.UOM_CODE                       AS PKA_UnitOfMeasurePEOUomCode0
        , V515220161.EXPENDITURE_ITEM_ID2           AS PKA_ProjectExpenditureComment0
        , V515220161.LINE_NUMBER                    AS PKA_ProjectExpenditureComment1
        , V515220161.BASE_TXN_TYPE_ID               AS PKA_BaseTxnTypeId0
        , V515220161.BASE_TXN_SOURCE_TYPE_ID        AS PKA_BaseTxnSourceTypeId0
        , V448314251.VENDOR_ID557                   AS PKA_VendorId0
        , V448314251.PARTY_ID824                    AS PKA_PartyPartyId0
        , V518783208.REPORT_DATE                    AS PKA_ReportDate0
        , V518783208.FISCAL_PERIOD_SET_NAME         AS PKA_FiscalPeriodSetName0
        , V518783208.FISCAL_PERIOD_TYPE             AS PKA_FiscalPeriodType0
        , V518783208.PERIOD_SET_ID                  AS PKA_GlCalendarsPeriodSetId0
        , V518783208.PERIOD_TYPE_ID                 AS PKA_GlCalendarsPeriodTypeId0
        , V55152034.PERSON_ID10                     AS PKA_PersonDetailsPEOPersonId0
        , V55152034.EFFECTIVE_START_DATE11          AS PKA_PersonDetailsPEOEffective0
        , V55152034.EFFECTIVE_END_DATE12            AS PKA_PersonDetailsPEOEffective1
        , V55152034.EFFECTIVE_START_DATE27          AS PKA_AssignmentPEOEffectiveSta0
        , V55152034.EFFECTIVE_END_DATE28            AS PKA_AssignmentPEOEffectiveEnd0
        , V55152034.EFFECTIVE_LATEST_CHANGE         AS PKA_AssignmentPEOEffectiveLat0
        , V55152034.EFFECTIVE_SEQUENCE              AS PKA_AssignmentPEOEffectiveSeq0
        , V8750051.ORGANIZATION_ID295               AS PKA_ItemBasePEOOrganizationId0
        , V103611946.UNIT_EO_EFFECTIVE_START_DATE   AS PKA_OrganizationUnitPEOEffect0
        , V103611946.UNIT_EO_EFFECTIVE_END_DATE     AS PKA_OrganizationUnitPEOEffect1
        , V103611946.UNIT_TLEO_ORGANIZATION_ID      AS PKA_OrganizationUnitTranslati0
        , V103611946.UNIT_TLEO_EFFECTIVE_START_DATE AS PKA_OrganizationUnitTranslati1
        , V103611946.UNIT_TLEO_EFFECTIVE_END_DATE   AS PKA_OrganizationUnitTranslati2
        , V103611946.LANGUAGE                       AS PKA_OrganizationUnitTranslati3
        , V36738276.EFFECTIVE_START_DATE651         AS PKA_BusinessUnitDateFrom0
        , V36738276.EFFECTIVE_END_DATE8             AS PKA_BusinessUnitDateTo0
        , V36738276.ORGANIZATION_ID                 AS PKA_OrganizationUnitTranslati4
        , V36738276.EFFECTIVE_START_DATE            AS PKA_OrganizationUnitTranslati5
        , V36738276.EFFECTIVE_END_DATE              AS PKA_OrganizationUnitTranslati6
        , V36738276.LANGUAGE                        AS PKA_OrganizationUnitTranslati7
        , V330680765.PROJ_ELEMENT_ID1               AS PKA_TaskStructureTranslationP0
        , V330680765.LANGUAGE                       AS PKA_TaskStructureTranslationP1
        , V225332622.PROJECT_ID                     AS PKA_ProjectId0
        , V225332622.PROJECT_ID3                    AS PKA_ProjectTranslationPEOProj0
        , V225332622.LANGUAGE                       AS PKA_ProjectTranslationPEOLang0
        , V280373598.HDRPEO_ID                      AS PKA_Id0
        , V280373598.HDRB_MAJOR_VERSION             AS PKA_MajorVersion0
        , V443674706.PO_LINE_LOCATION_ID1           AS PKA_PurchaseOrderInfoPEOPoLin0
        FROM
          (
            SELECT
              ProjectCostDistributionPEO.ACCT_BURDENED_COST
            , ProjectCostDistributionPEO.ACCT_CURRENCY_CODE
            , ProjectCostDistributionPEO.ACCT_RAW_COST
            , ProjectCostDistributionPEO.BILLABLE_FLAG
            , ProjectCostDistributionPEO.EXPENDITURE_ITEM_ID
            , ProjectCostDistributionPEO.LINE_NUM
            , ProjectCostDistributionPEO.ORG_ID
            , ProjectCostDistributionPEO.PROJECT_ID
            , ProjectCostDistributionPEO.PRVDR_GL_DATE
            , ProjectCostDistributionPEO.QUANTITY
            , ProjectCostDistributionPEO.TASK_ID
            , ('N')                                  AS ADJUSTMENT_PERIOD_FLAG
            , ExpenditureItemPEO.EXPENDITURE_ITEM_ID AS EXPENDITURE_ITEM_ID1
            , ExpenditureItemPEO.EXPENDITURE_ITEM_DATE
            , ExpenditureItemPEO.BILL_HOLD_FLAG
            , ExpenditureItemPEO.EXPENDITURE_ORGANIZATION_ID
            , ExpenditureItemPEO.INVENTORY_ITEM_ID
            , ExpenditureItemPEO.VENDOR_ID
            , ExpenditureItemPEO.EXPENDITURE_TYPE_ID
            , ExpenditureItemPEO.INVOICED_FLAG
            , ExpenditureItemPEO.INCURRED_BY_PERSON_ID
            , ExpenditureItemPEO.ORIGINAL_DIST_ID
            , TransactionDocumentPEO.DOCUMENT_ID AS DOCUMENT_ID1
            , TransactionDocumentPEO.DOCUMENT_CODE
            , TransactionDocumentPEO.DOCUMENT_NAME
            , TransactionSourcePEO.TRANSACTION_SOURCE_ID AS TRANSACTION_SOURCE_ID1
            , TransactionSourcePEO.TRANSACTION_SOURCE
            , UnitOfMeasurePEO.UOM_CODE
            , UnitOfMeasurePEO.UNIT_OF_MEASURE                  AS UNIT_OF_MEASURE1
            , ExpenditureBUPEO.ORG_INFORMATION3                 AS ORG_INFORMATION31
            , ProjectExpenditureCommentsPEO.EXPENDITURE_ITEM_ID AS EXPENDITURE_ITEM_ID2
            , ProjectExpenditureCommentsPEO.LINE_NUMBER
            , ProjectExpenditureCommentsPEO.EXPENDITURE_COMMENT
            , ExpenditureItemPEO.DOC_REF_ID2
            , CostTransactionTypePEO.BASE_TXN_TYPE_NAME
            , CostTransactionTypePEO.BASE_TXN_TYPE_ID
            , CostTransactionTypePEO.BASE_TXN_SOURCE_TYPE_ID
            FROM
              PJC_COST_DIST_LINES_ALL       ProjectCostDistributionPEO
            , PJC_EXP_ITEMS_ALL             ExpenditureItemPEO
            , PJF_TXN_DOCUMENT_VL           TransactionDocumentPEO
            , PJF_TXN_SOURCES_VL            TransactionSourcePEO
            , PJF_UNITS_OF_MEASURE_V        UnitOfMeasurePEO
            , HR_ORGANIZATION_INFORMATION_F ExpenditureBUPEO
            , PJC_EXP_COMMENTS              ProjectExpenditureCommentsPEO
            , CST_ALL_TXN_TYPES_V           CostTransactionTypePEO
            WHERE
              (
                ProjectCostDistributionPEO.EXPENDITURE_ITEM_ID = ExpenditureItemPEO.EXPENDITURE_ITEM_ID
                AND ExpenditureItemPEO.DOCUMENT_ID             = TransactionDocumentPEO.DOCUMENT_ID
                AND ExpenditureItemPEO.TRANSACTION_SOURCE_ID   = TransactionSourcePEO.TRANSACTION_SOURCE_ID
                AND ExpenditureItemPEO.UNIT_OF_MEASURE         = UnitOfMeasurePEO.UOM_CODE(+)
                AND ProjectCostDistributionPEO.ORG_ID          = ExpenditureBUPEO.ORGANIZATION_ID
                AND
                (
                  'FUN_BUSINESS_UNIT'
                )
                                                                   = ExpenditureBUPEO.ORG_INFORMATION_CONTEXT
                AND ProjectCostDistributionPEO.EXPENDITURE_ITEM_ID = ProjectExpenditureCommentsPEO.EXPENDITURE_ITEM_ID(+)
                AND ExpenditureItemPEO.BASE_TXN_TYPE_ID            = CostTransactionTypePEO.BASE_TXN_TYPE_ID(+)
                AND ExpenditureItemPEO.BASE_TXN_ACTION_ID          = CostTransactionTypePEO.BASE_TXN_ACTION_ID(+)
                AND ExpenditureItemPEO.REFERENCE_ID6               = CostTransactionTypePEO.BASE_TXN_SOURCE_TYPE_ID(+)
                AND
                (
                  DATE'2022-08-01' BETWEEN ExpenditureBUPEO.EFFECTIVE_START_DATE AND ExpenditureBUPEO.EFFECTIVE_END_DATE
                )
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
          )
          V515220161
        , (
            SELECT
              Supplier.SEGMENT1
            , Supplier.VENDOR_ID AS VENDOR_ID557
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
              ExpenditureType.EXPENDITURE_TYPE_ID
            , ExpenditureType.EXPENDITURE_TYPE_NAME
            , ExpenditureCategory.EXPENDITURE_CATEGORY_ID AS EXPENDITURE_CATEGORY_ID1
            , ExpenditureCategory.EXPENDITURE_CATEGORY_NAME
            FROM
              PJF_EXP_TYPES_VL      ExpenditureType
            , PJF_EXP_CATEGORIES_VL ExpenditureCategory
            WHERE
              ExpenditureType.EXPENDITURE_CATEGORY_ID = ExpenditureCategory.EXPENDITURE_CATEGORY_ID
          )
          V193542730
        , (
            SELECT
              /*+ qb_name(FiscalDayPVO) */
              FiscalDay.ADJUSTMENT_PERIOD_FLAG
            , FiscalDay.FISCAL_PERIOD_NAME
            , FiscalDay.FISCAL_PERIOD_NUMBER
            , FiscalDay.FISCAL_PERIOD_SET_NAME
            , FiscalDay.FISCAL_PERIOD_TYPE
            , FiscalDay.FISCAL_QUARTER_NUMBER
            , FiscalDay.FISCAL_YEAR_NUMBER
            , FiscalDay.REPORT_DATE
            , Ledger.LEDGER_ID
            , GlCalendars.CALENDAR_ID
            , GlCalendars.PERIOD_SET_ID
            , GlCalendars.PERIOD_TYPE_ID
            FROM
              GL_FISCAL_DAY_V FiscalDay
            , GL_LEDGERS      Ledger
            , GL_CALENDARS    GlCalendars
            WHERE
              FiscalDay.FISCAL_PERIOD_SET_NAME     = Ledger.PERIOD_SET_NAME
              AND FiscalDay.FISCAL_PERIOD_TYPE     = Ledger.ACCOUNTED_PERIOD_TYPE
              AND FiscalDay.FISCAL_PERIOD_SET_NAME = GlCalendars.PERIOD_SET_NAME
              AND FiscalDay.FISCAL_PERIOD_TYPE     = GlCalendars.PERIOD_TYPE
          )
          V518783208
        , (
            SELECT
              PersonNamePEO.PERSON_NAME_ID
            , PersonNamePEO.EFFECTIVE_START_DATE
            , PersonNamePEO.EFFECTIVE_END_DATE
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
                  DATE'2022-08-01' BETWEEN PersonNamePEO.EFFECTIVE_START_DATE AND PersonNamePEO.EFFECTIVE_END_DATE
                )
                AND
                (
                  DATE'2022-08-01' BETWEEN PersonDetailsPEO.EFFECTIVE_START_DATE AND PersonDetailsPEO.EFFECTIVE_END_DATE
                )
                AND
                (
                  DATE'2022-08-01' BETWEEN AssignmentPEO.EFFECTIVE_START_DATE AND AssignmentPEO.EFFECTIVE_END_DATE
                )
                AND
                (
                  DATE'2022-08-01' BETWEEN AssignmentSupervisorPEO.EFFECTIVE_START_DATE(+) AND AssignmentSupervisorPEO.EFFECTIVE_END_DATE(+)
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
              ItemBasePEO.INVENTORY_ITEM_ID
            , ItemBasePEO.ORGANIZATION_ID AS ORGANIZATION_ID295
            , ItemBasePEO.ITEM_NUMBER
            FROM
              EGP_SYSTEM_ITEMS_B_V ItemBasePEO
            WHERE
              (
                (
                  ItemBasePEO.TEMPLATE_ITEM_FLAG = 'N'
                )
              )
          )
          V8750051
        , (
            SELECT
              CurrenciesBPEO.CURRENCY_CODE
            , CurrenciesBPEO.DIGITAL_CURRENCY_CODE
            FROM
              FND_CURRENCIES_B  CurrenciesBPEO
            , FND_CURRENCIES_TL CurrenciesTLPEO
            WHERE
              (
                CurrenciesBPEO.CURRENCY_CODE = CurrenciesTLPEO.CURRENCY_CODE
              )
              AND
              (
                (
                  (
                    UPPER(CurrenciesTLPEO.NAME) = UPPER('XXXXXXXXXXXXXXXXXXX')
                  )
                )
              )
          )
          V74540862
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
                  DATE'2022-08-01' BETWEEN OrganizationUnitPEO.EFFECTIVE_START_DATE AND OrganizationUnitPEO.EFFECTIVE_END_DATE
                )
                AND
                (
                  DATE'2022-08-01' BETWEEN OrgUnitClassificationPEO.EFFECTIVE_START_DATE(+) AND OrgUnitClassificationPEO.EFFECTIVE_END_DATE(+)
                )
                AND
                (
                  DATE'2022-08-01' BETWEEN OrganizationUnitTranslationPEO.EFFECTIVE_START_DATE(+) AND OrganizationUnitTranslationPEO.EFFECTIVE_END_DATE(+)
                )
              )
              AND
              (
                (
                  (
                    OrgUnitClassificationPEO.CLASSIFICATION_CODE = 'PA_EXPENDITURE_ORG'
                  )
                )
              )
          )
          V103611946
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
            FROM
              HR_ALL_ORGANIZATION_UNITS_F   OrganizationUnit
            , HR_ORGANIZATION_INFORMATION_F OrganizationInformation
            , HR_ORGANIZATION_UNITS_F_TL    OrganizationUnitTranslation
            WHERE
              OrganizationUnit.ORGANIZATION_ID = OrganizationInformation.ORGANIZATION_ID
              AND
              (
                'FUN_BUSINESS_UNIT'
              )
                                                        = OrganizationInformation.ORG_INFORMATION_CONTEXT
              AND OrganizationUnit.ORGANIZATION_ID      = OrganizationUnitTranslation.ORGANIZATION_ID
              AND OrganizationUnit.EFFECTIVE_START_DATE = OrganizationUnitTranslation.EFFECTIVE_START_DATE
              AND OrganizationUnit.EFFECTIVE_END_DATE   = OrganizationUnitTranslation.EFFECTIVE_END_DATE
              AND
              (
                USERENV('LANG')
              )
              = OrganizationUnitTranslation.LANGUAGE
              AND
              (
                DATE'2022-08-01' BETWEEN OrganizationUnit.EFFECTIVE_START_DATE AND OrganizationUnit.EFFECTIVE_END_DATE
              )
              AND
              (
                DATE'2022-08-01' BETWEEN OrganizationInformation.EFFECTIVE_START_DATE AND OrganizationInformation.EFFECTIVE_END_DATE
              )
              AND
              (
                DATE'2022-08-01' BETWEEN OrganizationUnitTranslation.EFFECTIVE_START_DATE AND OrganizationUnitTranslation.EFFECTIVE_END_DATE
              )
          )
          V36738276
        , (
            SELECT
              TaskStructureBasePEO.ELEMENT_NUMBER
            , TaskStructureBasePEO.PROJ_ELEMENT_ID
            , TaskStructureTranslationPEO.NAME
            , TaskStructureTranslationPEO.PROJ_ELEMENT_ID AS PROJ_ELEMENT_ID1
            , TaskStructureTranslationPEO.LANGUAGE
            FROM
              PJF_PROJ_ELEMENTS_B  TaskStructureBasePEO
            , PJF_PROJ_ELEMENTS_TL TaskStructureTranslationPEO
            , PJF_PROJECTS_ALL_B   ProjectBasePEO
            WHERE
              (
                TaskStructureBasePEO.PROJECT_ID          = TaskStructureTranslationPEO.PROJECT_ID
                AND TaskStructureBasePEO.PROJ_ELEMENT_ID = TaskStructureTranslationPEO.PROJ_ELEMENT_ID
                AND
                (
                  USERENV('LANG')
                )
                                                    = TaskStructureTranslationPEO.LANGUAGE
                AND TaskStructureBasePEO.PROJECT_ID = ProjectBasePEO.PROJECT_ID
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
        , (
            SELECT
              ProjectBasePEO.PROJECT_ID
            , ProjectBasePEO.PROJECT_CURRENCY_CODE
            , ProjectBasePEO.SEGMENT1 AS SEGMENT2
            , ProjectTranslationPEO.LANGUAGE
            , ProjectTranslationPEO.NAME
            , ProjectTranslationPEO.PROJECT_ID AS PROJECT_ID3
            FROM
              PJF_PROJECTS_ALL_B  ProjectBasePEO
            , PJF_PROJECTS_ALL_TL ProjectTranslationPEO
            WHERE
              ProjectBasePEO.PROJECT_ID = ProjectTranslationPEO.PROJECT_ID
              AND
              (
                USERENV('LANG')
              )
              = ProjectTranslationPEO.LANGUAGE
          )
          V225332622
        , (
            SELECT
              btrx.transaction_id   expenditure_item_id
            , btrx.contract_id      contract_id
            , btrx.contract_line_id contract_line_id
            , btrx.bill_trx_id
            , btrx.invoice_active_flag
            , btrx.revenue_active_flag
            , btrx.inv_adj_eligibility_flag
            , btrx.last_inv_line_dist_num
            , btrx.contract_project_linkage_id link_id
            , pcl.percent_complete             percent_complete
            , pcl.last_rev_recog_date          last_rev_recog_date
            , pcl.active_flag                  active_flag
            from
              pjb_bill_trxs         btrx
            , pjb_cntrct_proj_links pcl
            WHERE
              btrx.contract_project_linkage_id    = pcl.link_id(+)
              AND btrx.bill_transaction_type_code = 'EI'
              and pcl.version_type(+)             = 'C'
            UNION ALL
            SELECT
              ei.expenditure_item_id
            , pcl.contract_id
            , pcl.contract_line_id
            , NULL bill_trx_id
            , NULL invoice_active_flag
            , NULL revenue_active_flag
            , NULL inv_adj_eligibility_flag
            , NULL last_inv_line_dist_num
            , pcl.link_id
            , pcl.percent_complete
            , pcl.last_rev_recog_date
            , pcl.active_flag
            FROM
              pjc_exp_items_all     ei
            , pjb_cntrct_proj_links pcl
            , pjf_projects_all_b    pa
            , pjf_proj_elements_b   pt
            WHERE
              pa.project_id         = pcl.project_id
              AND pa.project_id     = ei.project_id
              AND ei.task_id        = pt.proj_element_id
              AND pt.project_id     = ei.project_id
              AND pt.leaf_node_flag = 'Y'
              AND
              (
                (
                  pa.clin_linked_code = 'P'
                )
                OR
                (
                  pa.clin_linked_code    = 'T'
                  AND pt.clin_element_id = pcl.proj_element_id
                )
              )
              AND pcl.billing_type_code IN ( 'EX'
                                          ,'IP')
              AND pcl.version_type = 'C'
              and not exists
              (
                select
                  1
                from
                  pjb_bill_trxs btrx
                WHERE
                  BTRX.TRANSACTION_ID                  = EI.EXPENDITURE_ITEM_ID
                  AND BTRX.BILL_TRANSACTION_TYPE_CODE  = 'EI'
                  AND btrx.contract_project_linkage_id = PCL.link_id
              )
            UNION ALL
            select
              ei.expenditure_item_id
            , pcl.contract_id
            , pcl.contract_line_id
            , NULL bill_trx_id
            , NULL invoice_active_flag
            , NULL revenue_active_flag
            , NULL inv_adj_eligibility_flag
            , NULL last_inv_line_dist_num
            , pcl.link_id
            , pcl.percent_complete
            , pcl.last_rev_recog_date
            , pcl.active_flag
            from
              pjc_exp_items_all            ei
            , pjb_cntrct_proj_links        pcl
            , pjf_proj_elements_b          pt
            , pjf_projects_all_b           pa
            , pjb_clin_internal_attributes pcia
            WHERE
              ei.project_id         = pcl.project_id
              AND ei.task_id        = pt.proj_element_id
              AND pt.project_id     = pcl.project_id
              AND pa.project_id     = ei.project_id
              AND pt.leaf_node_flag = 'Y'
              AND
              (
                (
                  pa.ic_clin_linked_code = 'P'
                )
                OR
                (
                  pa.ic_clin_linked_code    = 'T'
                  AND pt.ic_clin_element_id = pcl.proj_element_id
                )
              )
              AND pcl.billing_type_code                     = 'IC'
              AND pcia.provider_business_unit_id            = ei.org_id
              AND NVL(pcia.rcvr_setup_code,'IC_NON_GLOBAL') = 'IC_NON_GLOBAL'
              AND pcia.contract_id                          = pcl.contract_id
              AND pcia.contract_line_id                     = pcl.contract_line_id
              AND pcia.major_version                        = pcl.major_version
              and pcl.version_type                          = 'C'
              AND NOT EXISTS
              (
                SELECT
                  1
                FROM
                  PJB_BILL_TRXS BTRX
                WHERE
                  BTRX.TRANSACTION_ID                  = EI.EXPENDITURE_ITEM_ID
                  AND BTRX.BILL_TRANSACTION_TYPE_CODE  = 'EI'
                  AND btrx.contract_project_linkage_id = PCL.link_id
              )
            UNION ALL
            select
              ei.expenditure_item_id
            , chdr.id  contract_id
            , cline.id contract_line_id
            , NULL     bill_trx_id
            , NULL     invoice_active_flag
            , NULL     revenue_active_flag
            , NULL     inv_adj_eligibility_flag
            , NULL     last_inv_line_dist_num
            , NULL
            , NULL
            , NULL
            , NULL
            from
              pjc_exp_items_all            ei
            , pjf_projects_all_b           pa
            , pjb_clin_internal_attributes pcia
            , okc_k_headers_all_b          chdr
            , okc_k_lines_b                cline
            WHERE
              pa.project_id                      = ei.project_id
              AND pcia.provider_business_unit_id = ei.org_id
              AND pcia.rcvr_setup_code           = 'IC_GLOBAL'
              AND pcia.RCVR_BUSINESS_UNIT_ID     = pa.org_id
              AND pcia.contract_line_id          = cline.id
              and pcia.contract_id               = chdr.id
              AND chdr.version_type              = 'C'
              AND cline.major_version            = chdr.major_Version
              AND pa.legal_entity_id             =
              (
                select
                  bp.bill_to_customer_le_id
                from
                  pjb_bill_plans_b bp
                where
                  bp.bill_plan_id      = cline.bill_plan_id
                  and bp.major_version = cline.major_version
              )
              AND chdr.legal_entity_id = ei.prvdr_legal_entity_id
              AND NOT EXISTS
              (
                SELECT
                  1
                FROM
                  PJB_BILL_TRXS BTRX
                WHERE
                  BTRX.TRANSACTION_ID                 = EI.EXPENDITURE_ITEM_ID
                  AND BTRX.BILL_TRANSACTION_TYPE_CODE = 'EI'
                  AND btrx.contract_id                = chdr.id
                  AND btrx.contract_line_id           = cline.id
              )
          )
          V251181854
        , (
            SELECT
              ContractHeaderBasePEO.ID            AS HDRPEO_ID
            , ContractHeaderBasePEO.MAJOR_VERSION AS HDRB_MAJOR_VERSION
            , ContractHeaderBasePEO.VERSION_TYPE  AS HDRB_VERSION_TYPE
            , ContractHeaderBasePEO.CONTRACT_NUMBER
            FROM
              OKC_K_HEADERS_ALL_B ContractHeaderBasePEO
          )
          V280373598
        , (
            SELECT
              CmrAllTransactionsPEO.SOURCE_TABLE
            , CmrAllTransactionsPEO.TRANSACTION_ID
            , XlaCmrRcvEventDistributionsP1.CMR_SUB_LEDGER_ID
            , PurchaseOrderInfoPEO.PO_LINE_LOCATION_ID    AS PO_LINE_LOCATION_ID1
            , PurchaseOrderInfoPEO.SOURCE_DOCUMENT_NUMBER AS SOURCE_DOCUMENT_NUMBER1
            FROM
              CMR_ALL_TRANSACTIONS_V     CmrAllTransactionsPEO
            , CMR_RCV_EVENTS             ReceivingAccountingEventsPEO
            , CMR_RCV_EVENT_COSTS        CmrRcvEventCostsPEO
            , CMR_RCV_DISTRIBUTIONS      ReceivingDistributionsPEO
            , XLA_CMR_RCV_EVNT_DSTRBNS_V XlaCmrRcvEventDistributionsP1
            , CMR_PURCHASE_ORDER_INFO_V  PurchaseOrderInfoPEO
            WHERE
              ReceivingDistributionsPEO.ACCOUNTING_EVENT_ID        = XlaCmrRcvEventDistributionsP1.ACCOUNTING_EVENT_ID(+)
              AND ReceivingDistributionsPEO.CMR_SUB_LEDGER_ID      = XlaCmrRcvEventDistributionsP1.CMR_SUB_LEDGER_ID(+)
              AND ReceivingAccountingEventsPEO.ACCOUNTING_EVENT_ID = CmrRcvEventCostsPEO.ACCOUNTING_EVENT_ID(+)
              AND CmrRcvEventCostsPEO.ACCOUNTING_EVENT_ID          = ReceivingDistributionsPEO.ACCOUNTING_EVENT_ID(+)
              AND CmrRcvEventCostsPEO.EVENT_COST_ID                = ReceivingDistributionsPEO.EVENT_COST_ID(+)
              AND CmrAllTransactionsPEO.PO_LINE_LOCATION_ID        = PurchaseOrderInfoPEO.PO_LINE_LOCATION_ID(+)
              AND CmrAllTransactionsPEO.SOURCE_TABLE               = ReceivingAccountingEventsPEO.EVENT_TXN_TABLE_NAME(+)
              AND CmrAllTransactionsPEO.TRANSACTION_ID             = ReceivingAccountingEventsPEO.EVENT_TRANSACTION_ID(+)
          )
          V443674706
        , (
            select
              PPP.PROJECT_PARTY_ID      as PROJECT_PARTY_ID
            , PPP.PROJECT_ID            as PROJECT_ID
            , PPP.RESOURCE_SOURCE_ID    as RESOURCE_SOURCE_ID
            , PPN.LIST_NAME             as RESOURCE_SOURCE_NAME
            , PPP.PROJECT_PARTY_TYPE    as PROJECT_PARTY_TYPE
            , PPP.PROJECT_ROLE_ID       as PROJECT_ROLE_ID
            , PRT.PROJECT_ROLE_NAME     as PROJECT_ROLE_NAME
            , PRT.DESCRIPTION           as PROJECT_ROLE_DESCRIPTION
            , PPP.START_DATE_ACTIVE     as START_DATE_ACTIVE
            , PPP.END_DATE_ACTIVE       as END_DATE_ACTIVE
            , PPP.PJS_TRACK_TIME        as PJS_TRACK_TIME
            , PPP.CREATION_DATE         as CREATION_DATE
            , PPP.CREATED_BY            as CREATED_BY
            , PPP.LAST_UPDATE_DATE      as LAST_UPDATE_DATE
            , PPP.LAST_UPDATED_BY       as LAST_UPDATED_BY
            , PPP.LAST_UPDATE_LOGIN     as LAST_UPDATE_LOGIN
            , PPP.OBJECT_VERSION_NUMBER as OBJECT_VERSION_NUMBER
            , HRO.ORGANIZATION_ID       as ORGANIZATION_ID
            , HRO.NAME                  as ORGANIZATION_NAME
            , PPH.PHONE_NUMBER          as PHONE_NUMBER
            , PEA.EMAIL_ADDRESS         as EMAIL_ADDRESS
            , PPJ.NAME                  as JOB_TITLE
            ,
              (
                CASE
                  WHEN trunc(SYSDATE) BETWEEN PPP.START_DATE_ACTIVE AND NVL(PPP.END_DATE_ACTIVE,trunc(SYSDATE))
                    THEN 'Y'
                    ELSE 'N'
                END
              )
              as ACTIVE_FLAG
            from
              PJF_PROJECT_PARTIES PPP
              join
                PER_ALL_PEOPLE_F PAP
                on
                  PPP.RESOURCE_SOURCE_ID = PAP.PERSON_ID
                  and GREATEST(SYSDATE, PPP.START_DATE_ACTIVE) between trunc(PAP.EFFECTIVE_START_DATE) and trunc(PAP.EFFECTIVE_END_DATE)
              join
                PER_PERSON_NAMES_F_V PPN
                on
                  PAP.PERSON_ID = PPN.PERSON_ID
                  and GREATEST(SYSDATE, PPP.START_DATE_ACTIVE) between trunc(PPN.EFFECTIVE_START_DATE) and trunc(PPN.EFFECTIVE_END_DATE)
              join
                PJF_PROJ_ROLE_TYPES_VL PRT
                on
                  PPP.PROJECT_ROLE_ID = PRT.PROJECT_ROLE_ID
              left outer join
                PER_PHONES_V PPH
                on
                  PAP.PRIMARY_PHONE_ID = PPH.PHONE_ID
              left outer join
                PER_EMAIL_ADDRESSES_V PEA
                on
                  PAP.PRIMARY_EMAIL_ID = PEA.EMAIL_ADDRESS_ID
              left outer join
                PER_ALL_ASSIGNMENTS_F PAA
                on
                  PPP.RESOURCE_SOURCE_ID = PAA.PERSON_ID
                  and trunc(PPP.START_DATE_ACTIVE) between trunc(PAA.EFFECTIVE_START_DATE) and trunc(PAA.EFFECTIVE_END_DATE)
                  and
                  (
                    PAA.ASSIGNMENT_STATUS_TYPE   ='ACTIVE'
                    OR PAA.ASSIGNMENT_STATUS_TYPE='SUSPENDED'
                  )
              left outer join
                PER_DEPARTMENTS HRO
                on
                  PAA.ORGANIZATION_ID = HRO.ORGANIZATION_ID
                  and trunc(PPP.START_DATE_ACTIVE) between trunc(HRO.EFFECTIVE_START_DATE) and trunc(HRO.EFFECTIVE_END_DATE)
              left outer join
                PER_JOBS_F_VL PPJ
                on
                  PAA.JOB_ID = PPJ.JOB_ID
                  and trunc(PPP.START_DATE_ACTIVE) between trunc(PPJ.EFFECTIVE_START_DATE) and trunc(PPJ.EFFECTIVE_END_DATE)
            where
              PPP.PROJECT_PARTY_TYPE        = 'IN'
              and NVL(PAA.PRIMARY_FLAG,'Y') = 'Y'
              and NVL(PAA.ASSIGNMENT_TYPE,'E') in ('E'
                                                 , 'C')
          )
          V283265357
        WHERE
          (
            V515220161.VENDOR_ID                       = V448314251.VENDOR_ID557(+)
            AND V448314251.VENDOR_ID557                = V327536137.VENDOR_ID(+)
            AND V515220161.EXPENDITURE_TYPE_ID         = V193542730.EXPENDITURE_TYPE_ID
            AND V515220161.PRVDR_GL_DATE               = V518783208.REPORT_DATE
            AND V515220161.ADJUSTMENT_PERIOD_FLAG      = V518783208.ADJUSTMENT_PERIOD_FLAG
            AND V515220161.ORG_INFORMATION31           = V518783208.LEDGER_ID
            AND V515220161.INCURRED_BY_PERSON_ID       = V55152034.PERSON_ID(+)
            AND V55152034.PERSON_NAME_ID               = V520340887.PERSON_NAME_ID(+)
            AND V55152034.EFFECTIVE_START_DATE         = V520340887.EFFECTIVE_START_DATE(+)
            AND V55152034.EFFECTIVE_END_DATE           = V520340887.EFFECTIVE_END_DATE(+)
            AND V55152034.ASSIGNMENT_ID26              = V520340887.ASSIGNMENT_ID(+)
            AND V515220161.INVENTORY_ITEM_ID           = V8750051.INVENTORY_ITEM_ID(+)
            AND V515220161.ACCT_CURRENCY_CODE          = V74540862.CURRENCY_CODE(+)
            AND V515220161.EXPENDITURE_ORGANIZATION_ID = V103611946.UNIT_EO_ORGANIZATION_ID
            AND V515220161.ORG_ID                      = V36738276.ORGANIZATION_ID1
            AND V515220161.TASK_ID                     = V330680765.PROJ_ELEMENT_ID
            AND V515220161.PROJECT_ID                  = V225332622.PROJECT_ID
            AND V515220161.EXPENDITURE_ITEM_ID         = V251181854.EXPENDITURE_ITEM_ID(+)
            AND V251181854.CONTRACT_ID                 = V280373598.HDRPEO_ID
            AND V515220161.ORIGINAL_DIST_ID            = V443674706.CMR_SUB_LEDGER_ID(+)
            AND V225332622.PROJECT_ID                  = V283265357.PROJECT_ID(+)
          )
          AND
          (
            (
              (
                (
                  V280373598.HDRB_VERSION_TYPE = 'C'
                )
              )
              OR
              (
                (
                  V280373598.HDRB_VERSION_TYPE IS NULL
                )
              )
            )
            AND
            (
              (
                (
                  V36738276.ORGANIZATION_ID1 = 300000002917050.000000
                )
              )
              OR
              (
                (
                  V36738276.ORGANIZATION_ID1 = 300000002932039.000000
                )
              )
            )
          )
      )
      T5552905
    where
      (
        T5552905.C300698071          = T5552905.C404198014
        or T5552905.C404198014 is null
      )
  )
, SAWITH1 AS
  (
    select
      sum(D1.c40)                       as c1
    , sum(D1.c46)                       as c2
    , sum(D1.c47)                       as c3
    , D1.c4                             as c4
    , D1.c5                             as c5
    , D1.c6                             as c6
    , D1.c7                             as c7
    , D1.c8                             as c8
    , D1.c9                             as c9
    , D1.c10                            as c10
    , D1.c11                            as c11
    , D1.c12                            as c12
    , cast(D1.c41 as CHARACTER ( 30 ) ) as c13
    , D1.c14                            as c14
    , D1.c15                            as c15
    , D1.c16                            as c16
    , D1.c17                            as c17
    , D1.c18                            as c18
    , D1.c19                            as c19
    , D1.c20                            as c20
    , D1.c21                            as c21
    , D1.c22                            as c22
    , D1.c23                            as c23
    , D1.c24                            as c24
    , D1.c25                            as c25
    , case
        when D1.c48  = 'OSCM'
          and D1.c49 = 'SALES_ORDER_ISSUE'
          then D1.c50
          else NULL
      end                                                         as c26
    , D1.c27                                                      as c27
    , D1.c28                                                      as c28
    , D1.c29                                                      as c29
    , D1.c30                                                      as c30
    , D1.c31                                                      as c31
    , D1.c32                                                      as c32
    , D1.c33                                                      as c33
    , D1.c34                                                      as c34
    , D1.c42 * 10000 + D1.c43 * 100000000 + D1.c44 * 100 + D1.c45 as c35
    , D1.c36                                                      as c36
    , D1.c37                                                      as c37
    , D1.c38                                                      as c38
    , cast(D1.c51 as CHARACTER ( 30 ) )                           as c39
    from
      SAWITH0 D1
    group by
      D1.c42 * 10000 + D1.c43 * 100000000 + D1.c44 * 100 + D1.c45
    , D1.c4
    , D1.c5
    , D1.c6
    , D1.c7
    , D1.c8
    , D1.c9
    , D1.c10
    , D1.c11
    , D1.c12
    , D1.c14
    , D1.c15
    , D1.c16
    , D1.c17
    , D1.c18
    , D1.c19
    , D1.c20
    , D1.c21
    , D1.c22
    , D1.c23
    , D1.c24
    , D1.c25
    , D1.c27
    , D1.c28
    , D1.c29
    , D1.c30
    , D1.c31
    , D1.c32
    , D1.c33
    , D1.c34
    , D1.c36
    , D1.c37
    , D1.c38
    , case
        when D1.c48  = 'OSCM'
          and D1.c49 = 'SALES_ORDER_ISSUE'
          then D1.c50
          else NULL
      end
    , cast(D1.c41 as CHARACTER ( 30 ) )
    , cast(D1.c51 as CHARACTER ( 30 ) )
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
, D1.c20 as c20
, D1.c21 as c21
, D1.c22 as c22
, D1.c23 as c23
, D1.c24 as c24
, D1.c25 as c25
, D1.c26 as c26
, D1.c27 as c27
, D1.c28 as c28
, D1.c29 as c29
, D1.c30 as c30
, D1.c31 as c31
, D1.c32 as c32
, D1.c33 as c33
, D1.c34 as c34
, D1.c35 as c35
, D1.c36 as c36
from
  (
    select
      0      as c1
    , D1.c4  as c2
    , D1.c5  as c3
    , D1.c6  as c4
    , D1.c7  as c5
    , D1.c8  as c6
    , D1.c9  as c7
    , D1.c10 as c8
    , D1.c11 as c9
    , D1.c12 as c10
    , D1.c13 as c11
    , D1.c14 as c12
    , D1.c15 as c13
    , D1.c16 as c14
    , D1.c17 as c15
    , D1.c18 as c16
    , D1.c19 as c17
    , D1.c20 as c18
    , D1.c21 as c19
    , D1.c22 as c20
    , D1.c23 as c21
    , D1.c24 as c22
    , D1.c25 as c23
    , D1.c26 as c24
    , D1.c27 as c25
    , D1.c28 as c26
    , D1.c29 as c27
    , D1.c30 as c28
    , D1.c31 as c29
    , D1.c32 as c30
    , D1.c33 as c31
    , D1.c34 as c32
    , D1.c35 as c33
    , D1.c3  as c34
    , D1.c2  as c35
    , D1.c1  as c36
    from
      SAWITH1 D1
    order by
      c11
    , c20
    , c21
    , c27
    , c32
    , c28
    , c18
    , c33
    , c13
    , c3
    , c30
    , c8
    , c17
    , c31
    , c4
    , c6
    , c5
    , c19
    , c10
    , c9
    , c25
    , c26
    , c22
    , c2
    , c29
    , c16
    , c12
    , c23
    , c15
    , c24
    , c7
  )
  D1
where
  rownum <= 75001