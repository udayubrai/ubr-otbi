-- ============================================================
-- REPORT  : Employees Projects (purchasing)
-- MODULE  : 03_procure-to-pay / purchasing
-- TABLES  : EGP_CATEGORIES_VL, EGP_SYSTEM_ITEMS_B_V, FND_CAL_DAY, FND_CAL_MONTH, FND_COMPILED_MENU_FUNCTIONS, FND_CURRENCIES_B, FND_GRANTS, FND_SESSION_ROLE_SETS, FUN_USER_ROLE_DATA_ASGNMNTS, GL_CODE_COMBINATIONS, HR_ALL_ORGANIZATION_UNITS_F, HR_ORG_UNIT_CLASSIFICATIONS_F, HR_ORGANIZATION_UNITS_F_TL, HZ_PARTIES, INV_UNITS_OF_MEASURE_VL, PER_ALL_ASSIGNMENTS_M, PER_ALL_PEOPLE_F, PER_ASSIGNMENT_SUPERVISORS_F, PER_PERIODS_OF_SERVICE, PJC_EXPENDITURE_TYPE_ID, PJC_ORGANIZATION_ID, PJC_PROJECT_ID, PJC_TASK_ID, PJF_EXP_TYPES_B, PJF_EXP_TYPES_TL, PJF_PROJ_ELEMENTS_VL, PJF_PROJECTS_ALL_VL, PO_AGENT_ACCESSES, PO_DISTRIBUTION_ID, PO_DISTRIBUTIONS_ALL, PO_GA_ORG_ASSIGNMENTS, PO_HEADER_ID, PO_HEADER_ID673, PO_HEADERS_ALL, PO_LINE_AMOUNT, PO_LINE_ID, PO_LINE_ID573, PO_LINE_LOCATIONS_ALL, PO_LINE_TYPES_B, PO_LINES_ALL, PO_LOOKUP_CODES, PO_SYSTEM_PARAMETERS_ALL, POZ_DF_SCORING_CRITERIA, POZ_SUPPLIER_SITES_ALL_M, POZ_SUPPLIERS
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 638.sql (last saved 2025-07-28)
-- FAMILY  : F291 (variant)
-- TAGS    : employees, projects
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
WITH SAWITH0 AS
  (
    select
      T5552905.C14072138  as c1
    , T5552905.C464829671 as c3
    , T5552905.C453366968 as c4
    , T5552905.C17973297  as c5
    , T5552905.C46489275  as c6
    , T5552905.C464615280 as c7
    , T5552905.C519987009 as c8
    , T5552905.C344518102 as c9
    , T5552905.C13565753  as c10
    , T5552905.C103606859 as c11
    , T5552905.C275594155 as c12
    , T5552905.C371687994 as c13
    , T5552905.C386406440 as c14
    , T5552905.C280602837 as c15
    , T5552905.C449919381 as c16
    , T5552905.C311905569 as c17
    , T5552905.C86697924  as c18
    , T5552905.C190134897 as c19
    , T5552905.C382218218 as c20
    , T5552905.C272251373 as c22
    , T5552905.C373638897 as c23
    , T5552905.C410529684 as c24
    , T5552905.C369031095 as c25
    , T5552905.C213428912 as c26
    , T5552905.C78938410  as c27
    , T5552905.C89994543  as c28
    , T5552905.C22402231  as c29
    , T5552905.C85104327  as c30
    , T5552905.C117152412 as c31
    , T5552905.C187695012 as c32
    , T5552905.C504839979 as c33
    , T5552905.C61417678  as c34
    , T5552905.C247152168 as c35
    , T5552905.C394128458 as c36
    , T5552905.C415058883 as c37
    , T5552905.C174385315 as c39
    , T5552905.C21605245  as c40
    , T5552905.C109961973 as c41
    , T5552905.C210858589 as c42
    , T5552905.C136840961 as c43
    , T5552905.C443041127 as c45
    , T5552905.C85562108  as c46
    , T5552905.C359046800 as c47
    , T5552905.C203825585 as c48
    , T5552905.C449893457 as c49
    , T5552905.C234674988 as c50
    , T5552905.C340812489 as c51
    , T5552905.C392096382 as c52
    , T5552905.C345158646 as c53
    , T5552905.C182301719 as c58
    , T5552905.C88812507  as c59
    , T5552905.C155392013 as c60
    , T5552905.C393667360 as c61
    , T5552905.C158517986 as c62
    from
      (
        SELECT
          V329883714.ITEM_DESCRIPTION547            AS C14072138
        , V329883714.QUANTITY_ORDERED               AS C464829671
        , V329883714.QUANTITY_BILLED88              AS C453366968
        , V329883714.QUANTITY_CANCELLED89           AS C17973297
        , V329883714.RATE96                         AS C46489275
        , V329883714.AMOUNT_BILLED97                AS C464615280
        , V329883714.AMOUNT_ORDERED                 AS C519987009
        , V329883714.AMOUNT_CANCELLED140            AS C344518102
        , V329883714.PRICE_OVERRIDE402              AS C13565753
        , V329883714.UNIT_PRICE603                  AS C103606859
        , V329883714.PD_SHIPPING_UOM_QUANTITY       AS C275594155
        , V360147352.PROJ_ELEMENT_ID                AS C371687994
        , V360147352.ELEMENT_NUMBER                 AS C386406440
        , V103611946.UNIT_EO_ORGANIZATION_ID        AS C280602837
        , V103611946.NAME                           AS C449919381
        , V220341495.CURRENCY_CODE                  AS C311905569
        , V193503690.PURCHASE_BASIS                 AS C86697924
        , V155465014.SEGMENT1                       AS C190134897
        , V250398895.VENDOR_SITE_CODE               AS C382218218
        , V329883714.QUANTITY392                    AS C272251373
        , V329883714.QUANTITY_RECEIVED393           AS C373638897
        , V329883714.QUANTITY_ACCEPTED394           AS C410529684
        , V329883714.QUANTITY_BILLED396             AS C369031095
        , V329883714.INSPECTION_REQUIRED_FLAG428    AS C213428912
        , V329883714.RECEIPT_REQUIRED_FLAG429       AS C78938410
        , V329883714.MATCH_OPTION453                AS C89994543
        , V329883714.AMOUNT468                      AS C22402231
        , V329883714.AMOUNT_RECEIVED469             AS C85104327
        , V329883714.AMOUNT_BILLED470               AS C117152412
        , V329883714.AMOUNT_ACCEPTED473             AS C187695012
        , V329883714.AMOUNT514                      AS C504839979
        , V329883714.CREATION_DATE538               AS C61417678
        , V329883714.LINE_NUM                       AS C247152168
        , V329883714.ORDER_TYPE_LOOKUP_CODE570      AS C394128458
        , V329883714.PO_LINE_ID573                  AS C415058883
        , V329883714.LINE_STATUS                    AS C174385315
        , V329883714.PO_HEADER_ID673                AS C21605245
        , V329883714.SEGMENT1688                    AS C109961973
        , V329883714.UOM_UNIT_OF_MEASURE1           AS C210858589
        , V329883714.PO_LINE_AMOUNT                 AS C136840961
        , V329883714.SHIPPING_UOM_QUANTITY_RECEIVED AS C443041127
        , V23088112.DISPLAY_NAME                    AS C85562108
        , V292640615.DESCRIPTION128                 AS C359046800
        , V448314251.PARTY_NAME1                    AS C203825585
        , V373644138.DISPLAYED_FIELD                AS C449893457
        , V520956620.CAL_MONTH_END_DATE             AS C234674988
        , V149870946.EXPENDITURE_TYPE_NAME          AS C340812489
        , V25564196.ACCOUNT_TYPE                    AS C392096382
        , V25564196.CONCATENATED_SEG                AS C345158646
        , V332093802.ITEM_NUMBER                    AS C182301719
        , V329883714.ITEM_ID548                     AS C88812507
        , V329883714.VENDOR_PRODUCT_NUM             AS C155392013
        , V329883714.VENDOR_ID706                   AS C393667360
        , V329883714.C_CATEGORY_NAME                AS C158517986
        , V280107168.REPORT_DATE                    AS C472606990
        , V327536137.CRITERION_ID                   AS C229190129
        , V149870946.LANGUAGE                       AS C307981506
        , V329883714.PO_DISTRIBUTION_ID             AS PKA_PoDistributionId0
        , V329883714.LINE_LOCATION_ID374            AS PKA_PurchasingDocumentShipmen0
        , V329883714.C_CATEGORY_ID                  AS PKA_CategoryCategoryId0
        , V329883714.UOM_UOM_CODE                   AS PKA_LineUnitOfMeasureUomCode0
        , V149870946.EXPENDITURE_TYPE_ID1           AS PKA_ExpenditureTypeTransExpen0
        , V520956620.CAL_MONTH                      AS PKA_CalMonth0
        , V373644138.LOOKUP_CODE                    AS PKA_LookupCode0
        , V373644138.LOOKUP_TYPE                    AS PKA_LookupType0
        , V448314251.PARTY_ID824                    AS PKA_PartyPartyId0
        , V292640615.CODE_COMBINATION_ID            AS BDep_CodeCombinationId0
        , V250398895.VENDOR_SITE_ID                 AS PKA_VendorSiteId0
        , V155465014.PROJECT_ID                     AS PKA_ProjectId0
        , V193503690.LINE_TYPE_ID116                AS PKA_LineTypeId0
        , V103611946.UNIT_EO_EFFECTIVE_START_DATE   AS PKA_OrganizationUnitPEOEffect0
        , V103611946.UNIT_EO_EFFECTIVE_END_DATE     AS PKA_OrganizationUnitPEOEffect1
        , V103611946.UNIT_TLEO_ORGANIZATION_ID      AS PKA_OrganizationUnitTranslati0
        , V103611946.UNIT_TLEO_EFFECTIVE_START_DATE AS PKA_OrganizationUnitTranslati1
        , V103611946.UNIT_TLEO_EFFECTIVE_END_DATE   AS PKA_OrganizationUnitTranslati2
        , V103611946.LANGUAGE                       AS PKA_OrganizationUnitTranslati3
        , V25564196.CODE_COMBINATION_ID             AS BDep_CodeCombinationId1
        , V332093802.INVENTORY_ITEM_ID              AS PKA_InventoryItemId0
        , V332093802.ORGANIZATION_ID1596            AS PKA_OrganizationId0
        FROM
          (
            SELECT
              PurchaseOrderDistribution.PO_DISTRIBUTION_ID
            , PurchaseOrderDistribution.CODE_COMBINATION_ID AS CODE_COMBINATION_ID82
            , PurchaseOrderDistribution.QUANTITY_ORDERED
            , PurchaseOrderDistribution.QUANTITY_BILLED    AS QUANTITY_BILLED88
            , PurchaseOrderDistribution.QUANTITY_CANCELLED AS QUANTITY_CANCELLED89
            , PurchaseOrderDistribution.DELIVER_TO_PERSON_ID
            , PurchaseOrderDistribution.RATE          AS RATE96
            , PurchaseOrderDistribution.AMOUNT_BILLED AS AMOUNT_BILLED97
            , PurchaseOrderDistribution.AMOUNT_ORDERED
            , PurchaseOrderDistribution.AMOUNT_CANCELLED          AS AMOUNT_CANCELLED140
            , PurchaseOrderDistribution.PJC_EXPENDITURE_TYPE_ID   AS PJC_EXPENDITURE_TYPE_ID156
            , PurchaseOrderDistribution.PJC_PROJECT_ID            AS PJC_PROJECT_ID173
            , PurchaseOrderDistribution.PJC_TASK_ID               AS PJC_TASK_ID174
            , PurchaseOrderDistribution.PJC_ORGANIZATION_ID       AS PJC_ORGANIZATION_ID176
            , PurchaseOrderDistribution.SHIPPING_UOM_QUANTITY     AS PD_SHIPPING_UOM_QUANTITY
            , PurchasingDocumentShipment.LINE_LOCATION_ID         AS LINE_LOCATION_ID374
            , PurchasingDocumentShipment.QUANTITY                 AS QUANTITY392
            , PurchasingDocumentShipment.QUANTITY_RECEIVED        AS QUANTITY_RECEIVED393
            , PurchasingDocumentShipment.QUANTITY_ACCEPTED        AS QUANTITY_ACCEPTED394
            , PurchasingDocumentShipment.QUANTITY_BILLED          AS QUANTITY_BILLED396
            , PurchasingDocumentShipment.NEED_BY_DATE             AS NEED_BY_DATE399
            , PurchasingDocumentShipment.PRICE_OVERRIDE           AS PRICE_OVERRIDE402
            , PurchasingDocumentShipment.INSPECTION_REQUIRED_FLAG AS INSPECTION_REQUIRED_FLAG428
            , PurchasingDocumentShipment.RECEIPT_REQUIRED_FLAG    AS RECEIPT_REQUIRED_FLAG429
            , PurchasingDocumentShipment.MATCH_OPTION             AS MATCH_OPTION453
            , PurchasingDocumentShipment.AMOUNT                   AS AMOUNT468
            , PurchasingDocumentShipment.AMOUNT_RECEIVED          AS AMOUNT_RECEIVED469
            , PurchasingDocumentShipment.AMOUNT_BILLED            AS AMOUNT_BILLED470
            , PurchasingDocumentShipment.AMOUNT_ACCEPTED          AS AMOUNT_ACCEPTED473
            , PurchasingDocumentShipment.SHIPPING_UOM_QUANTITY_RECEIVED
            , PurchasingDocumentShipment.DESTINATION_TYPE_CODE AS DESTINATION_TYPE_CODE511
            , PurchasingDocumentLine.AMOUNT                    AS AMOUNT514
            , PurchasingDocumentLine.CREATION_DATE             AS CREATION_DATE538
            , PurchasingDocumentLine.ITEM_DESCRIPTION          AS ITEM_DESCRIPTION547
            , PurchasingDocumentLine.ITEM_ID                   AS ITEM_ID548
            , PurchasingDocumentLine.LINE_NUM
            , PurchasingDocumentLine.LINE_TYPE_ID           AS LINE_TYPE_ID557
            , PurchasingDocumentLine.ORDER_TYPE_LOOKUP_CODE AS ORDER_TYPE_LOOKUP_CODE570
            , PurchasingDocumentLine.PO_LINE_ID             AS PO_LINE_ID573
            , PurchasingDocumentLine.UNIT_PRICE             AS UNIT_PRICE603
            , PurchasingDocumentLine.VENDOR_PRODUCT_NUM
            , PurchasingDocumentLine.LINE_STATUS
            , PurchasingDocumentHeader.CURRENCY_CODE  AS CURRENCY_CODE642
            , PurchasingDocumentHeader.PO_HEADER_ID   AS PO_HEADER_ID673
            , PurchasingDocumentHeader.SEGMENT1       AS SEGMENT1688
            , PurchasingDocumentHeader.VENDOR_ID      AS VENDOR_ID706
            , PurchasingDocumentHeader.VENDOR_SITE_ID AS VENDOR_SITE_ID708
            , PurchasingSystemParameter.INVENTORY_ORGANIZATION_ID
            , Category.CATEGORY_ID                                                                AS C_CATEGORY_ID
            , Category.CATEGORY_NAME                                                              AS C_CATEGORY_NAME
            , LineUnitOfMeasure.UNIT_OF_MEASURE                                                   AS UOM_UNIT_OF_MEASURE1
            , LineUnitOfMeasure.UOM_CODE                                                          AS UOM_UOM_CODE
            , (PO_CORE_S.GET_ORDER_TOTAL('TXN_LINE',PurchasingDocumentLine.PO_LINE_ID, 'N', 'N')) AS PO_LINE_AMOUNT
            FROM
              PO_DISTRIBUTIONS_ALL     PurchaseOrderDistribution
            , PO_LINE_LOCATIONS_ALL    PurchasingDocumentShipment
            , PO_LINES_ALL             PurchasingDocumentLine
            , PO_HEADERS_ALL           PurchasingDocumentHeader
            , PO_SYSTEM_PARAMETERS_ALL PurchasingSystemParameter
            , EGP_CATEGORIES_VL        Category
            , INV_UNITS_OF_MEASURE_VL  LineUnitOfMeasure
            WHERE
              (
                PurchaseOrderDistribution.LINE_LOCATION_ID = PurchasingDocumentShipment.LINE_LOCATION_ID
                AND PurchasingDocumentShipment.PO_LINE_ID  = PurchasingDocumentLine.PO_LINE_ID
                AND PurchasingDocumentLine.PO_HEADER_ID    = PurchasingDocumentHeader.PO_HEADER_ID
                AND PurchasingDocumentHeader.PRC_BU_ID     = PurchasingSystemParameter.PRC_BU_ID
                AND PurchasingDocumentLine.CATEGORY_ID     = Category.CATEGORY_ID(+)
                AND PurchasingDocumentLine.UOM_CODE        = LineUnitOfMeasure.UOM_CODE(+)
				and PurchasingDocumentHeader.SEGMENT1='SV0007845'
              )
              AND
              (
                (
                  (
                    (
                      PurchasingDocumentHeader.REQ_BU_ID IN
                      (
                        select
                          POR_GRANTS_UTIL.get_default_financial_bu
                        from
                          dual
                      )
                    )
                    OR
                    (
                      EXISTS
                      (
                        SELECT
                          0
                        FROM
                          PO_AGENT_ACCESSES PoAgentAccess
                        WHERE
                          PoAgentAccess.agent_id IN
                          (
                            SELECT
                              HRC_SESSION_UTIL.GET_USER_PERSONID
                            FROM
                              DUAL
                          )
                          AND PoAgentAccess.PRC_BU_ID = PurchasingDocumentHeader.PRC_BU_ID
                          AND
                          (
                            (
                              PurchasingDocumentHeader.type_lookup_code = 'STANDARD'
                              AND PoAgentAccess.access_action_code      = 'MANAGE_PURCHASE_ORDERS'
                            )
                            OR
                            (
                              PurchasingDocumentHeader.type_lookup_code IN ('BLANKET'
                                                                          , 'CONTRACT')
                              AND PoAgentAccess.access_action_code = 'MANAGE_PURCHASE_AGREEMENTS'
                            )
                          )
                          AND PoAgentAccess.active_flag  = 'Y'
                          AND PoAgentAccess.allowed_flag = 'Y'
                          AND
                          (
                            PoAgentAccess.access_others_level_code IN ('VIEW'
                                                                     ,'MODIFY'
                                                                     ,'FULL')
                            OR PurchasingDocumentHeader.agent_id = PoAgentAccess.agent_id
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
                            cmf.function_id = 300000000011217
                            and cmf.menu_id = gnt.menu_id
                        )
                        AND gnt.object_id     = 300000000016683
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
                          gnt.instance_set_id = 300000000016687
                          AND
                          (
                            PurchasingDocumentHeader.type_lookup_code='STANDARD'
                            and PurchasingDocumentHeader.REQ_BU_ID IN
                            (
                              SELECT
                                ORG_ID
                              FROM
                                FUN_USER_ROLE_DATA_ASGNMNTS
                              WHERE
                                USER_GUID      = FND_GLOBAL.USER_GUID
                                AND ROLE_NAME  = GNT.ROLE_NAME
                                AND ACTIVE_FLAG='Y'
                            )
                          )
                          OR
                          (
                            PurchasingDocumentHeader.type_lookup_code IN ('BLANKET'
                                                                        ,'CONTRACT')
                            AND EXISTS
                            (
                              SELECT
                                1
                              FROM
                                FUN_USER_ROLE_DATA_ASGNMNTS FUN
                              , PO_GA_ORG_ASSIGNMENTS       BU
                              WHERE
                                FUN.USER_GUID                             = FND_GLOBAL.USER_GUID
                                AND FUN.ORG_ID                            =BU.REQ_BU_ID
                                AND PurchasingDocumentHeader.PO_HEADER_ID = BU.PO_HEADER_ID
                                AND FUN.ROLE_NAME                         = GNT.ROLE_NAME
                                AND FUN.ACTIVE_FLAG                       ='Y'
                            )
                          )
                        )
                    )
                  )
                )
                AND
                (
                  (
                    (
                      PurchasingDocumentHeader.TYPE_LOOKUP_CODE = 'STANDARD'
                    )
                  )
                )
              )
          )
          V329883714
        , (
            SELECT
              ExpenditureTypeBase.EXPENDITURE_TYPE_ID
            , ExpenditureTypeTrans.EXPENDITURE_TYPE_ID AS EXPENDITURE_TYPE_ID1
            , ExpenditureTypeTrans.EXPENDITURE_TYPE_NAME
            , ExpenditureTypeTrans.LANGUAGE
            FROM
              PJF_EXP_TYPES_B  ExpenditureTypeBase
            , PJF_EXP_TYPES_TL ExpenditureTypeTrans
            WHERE
              ExpenditureTypeBase.EXPENDITURE_TYPE_ID = ExpenditureTypeTrans.EXPENDITURE_TYPE_ID
              AND
              (
                USERENV('LANG')
              )
              = ExpenditureTypeTrans.LANGUAGE
          )
          V149870946
        , (
            SELECT
              FndCalDayEO.REPORT_DATE
            , FndCalDayEO.LAST_UPDATE_DATE
            , FndCalDayEO.LAST_UPDATED_BY
            , FndCalDayEO.CREATION_DATE
            , FndCalDayEO.CREATED_BY
            , FndCalDayEO.LAST_UPDATE_LOGIN
            , FndCalDayEO.PARENT_MONTH
            FROM
              FND_CAL_DAY FndCalDayEO
          )
          V280107168
        , (
            SELECT
              FndCalMonthEO.CAL_MONTH
            , FndCalMonthEO.LAST_UPDATE_DATE
            , FndCalMonthEO.LAST_UPDATED_BY
            , FndCalMonthEO.CREATION_DATE
            , FndCalMonthEO.CREATED_BY
            , FndCalMonthEO.LAST_UPDATE_LOGIN
            , FndCalMonthEO.CAL_MONTH_END_DATE
            FROM
              FND_CAL_MONTH FndCalMonthEO
          )
          V520956620
        , (
            SELECT
              PoLookup.DISPLAYED_FIELD
            , PoLookup.LOOKUP_CODE
            , PoLookup.LOOKUP_TYPE
            FROM
              PO_LOOKUP_CODES PoLookup
            WHERE
              (
                (
                  PoLookup.LOOKUP_TYPE = 'DESTINATION TYPE'
                )
              )
          )
          V373644138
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
              /*+ qb_name(CodeCombinationPVO) */
              CodeCombination.CHART_OF_ACCOUNTS_ID
            , CodeCombination.CODE_COMBINATION_ID
            , (FND_FLEX_XML_PUBLISHER_APIS.PROCESS_KFF_COMBINATION_1('FLEXFIELD','GL','GL#',CodeCombination.CHART_OF_ACCOUNTS_ID,NULL,CodeCombination.CODE_COMBINATION_ID,'ALL','Y','FULL_DESCRIPTION')) AS DESCRIPTION128
            FROM
              GL_CODE_COMBINATIONS CodeCombination
          )
          V292640615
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
                      AND PersonWR1.DATE_START  <= TRUNC(sysdate)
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
          V23088112
        , (
            SELECT
              SupplierSite.VENDOR_SITE_CODE
            , SupplierSite.VENDOR_SITE_ID
            FROM
              POZ_SUPPLIER_SITES_ALL_M SupplierSite
          )
          V250398895
        , (
            SELECT
              ProjectPEO.PROJECT_ID
            , ProjectPEO.SEGMENT1
            FROM
              PJF_PROJECTS_ALL_VL ProjectPEO
          )
          V155465014
        , (
            SELECT
              POLineTypeB.LINE_TYPE_ID AS LINE_TYPE_ID116
            , POLineTypeB.PURCHASE_BASIS
            FROM
              PO_LINE_TYPES_B POLineTypeB
          )
          V193503690
        , (
            SELECT
              CurrenciesBPEO.CURRENCY_CODE
            , CurrenciesBPEO.DIGITAL_CURRENCY_CODE
            FROM
              FND_CURRENCIES_B CurrenciesBPEO
          )
          V220341495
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
                  DATE'2022-09-12' BETWEEN OrganizationUnitPEO.EFFECTIVE_START_DATE AND OrganizationUnitPEO.EFFECTIVE_END_DATE
                )
                AND
                (
                  DATE'2022-09-12' BETWEEN OrgUnitClassificationPEO.EFFECTIVE_START_DATE(+) AND OrgUnitClassificationPEO.EFFECTIVE_END_DATE(+)
                )
                AND
                (
                  DATE'2022-09-12' BETWEEN OrganizationUnitTranslationPEO.EFFECTIVE_START_DATE(+) AND OrganizationUnitTranslationPEO.EFFECTIVE_END_DATE(+)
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
              TaskStructurePEO.PROJ_ELEMENT_ID
            , TaskStructurePEO.ELEMENT_NUMBER
            FROM
              PJF_PROJ_ELEMENTS_VL TaskStructurePEO
          )
          V360147352
        , (
            SELECT
              /*+ qb_name(CodeCombinationPVO) */
              CodeCombination.ACCOUNT_TYPE
            , CodeCombination.CHART_OF_ACCOUNTS_ID
            , CodeCombination.CODE_COMBINATION_ID
            , (FND_FLEX_XML_PUBLISHER_APIS.PROCESS_KFF_COMBINATION_1('FLEXFIELD','GL','GL#',CodeCombination.CHART_OF_ACCOUNTS_ID,NULL,CodeCombination.CODE_COMBINATION_ID,'ALL','Y','VALUE')) AS CONCATENATED_SEG
            FROM
              GL_CODE_COMBINATIONS CodeCombination
          )
          V25564196
        , (
            SELECT
              ItemBasePEO.INVENTORY_ITEM_ID
            , ItemBasePEO.ITEM_NUMBER
            , ItemBasePEO.ORGANIZATION_ID AS ORGANIZATION_ID1596
            FROM
              EGP_SYSTEM_ITEMS_B_V ItemBasePEO
            WHERE
              (
                (
                  ItemBasePEO.TEMPLATE_ITEM_FLAG = 'N'
                )
              )
          )
          V332093802
        WHERE
          (
            V329883714.PJC_EXPENDITURE_TYPE_ID156    = V149870946.EXPENDITURE_TYPE_ID(+)
            AND V329883714.NEED_BY_DATE399           = V280107168.REPORT_DATE(+)
            AND V280107168.PARENT_MONTH              = V520956620.CAL_MONTH(+)
            AND V329883714.DESTINATION_TYPE_CODE511  = V373644138.LOOKUP_CODE(+)
            AND V329883714.VENDOR_ID706              = V448314251.VENDOR_ID557(+)
            AND V448314251.VENDOR_ID557              = V327536137.VENDOR_ID(+)
            AND V329883714.CODE_COMBINATION_ID82     = V292640615.CODE_COMBINATION_ID(+)
            AND V329883714.DELIVER_TO_PERSON_ID      = V23088112.PERSON_ID(+)
            AND V329883714.VENDOR_SITE_ID708         = V250398895.VENDOR_SITE_ID(+)
            AND V329883714.PJC_PROJECT_ID173         = V155465014.PROJECT_ID(+)
            AND V329883714.LINE_TYPE_ID557           = V193503690.LINE_TYPE_ID116(+)
            AND V329883714.CURRENCY_CODE642          = V220341495.CURRENCY_CODE(+)
            AND V329883714.PJC_ORGANIZATION_ID176    = V103611946.UNIT_EO_ORGANIZATION_ID(+)
            AND V329883714.PJC_TASK_ID174            = V360147352.PROJ_ELEMENT_ID(+)
            AND V329883714.CODE_COMBINATION_ID82     = V25564196.CODE_COMBINATION_ID(+)
            AND V329883714.ITEM_ID548                = V332093802.INVENTORY_ITEM_ID(+)
            AND V329883714.INVENTORY_ORGANIZATION_ID = V332093802.ORGANIZATION_ID1596(+)
          )
          AND
          (
            (
              (
                (
                  V149870946.LANGUAGE = 'US'
                )
              )
              OR
              (
                (
                  V149870946.LANGUAGE IS NULL
                )
              )
            )
            AND
            (
              (
                (
                  V329883714.LINE_STATUS = 'CLOSED FOR INVOICING'
                )
              )
              OR
              (
                (
                  V329883714.LINE_STATUS = 'CLOSED FOR RECEIVING'
                )
              )
              OR
              (
                (
                  V329883714.LINE_STATUS = 'NULL'
                )
              )
              OR
              (
                (
                  V329883714.LINE_STATUS = 'OPEN'
                )
              )
            )
          )
      )
      T5552905
  )
, SAWITH1 AS
  (
    select
      D1.c1 as c1
    , case
        when D1.c59 is null
          then
          case
            when D1.c60 is null
              then concat(concat(concat(D1.c1, '['), D1.c62), ']')
              else concat(concat(concat(cast(D1.c60 as VARCHAR ( 4000 ) ), '['), cast(D1.c61 as VARCHAR ( 4000 ) )), ']')
          end
          else D1.c58
      end    as c2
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
    , D1.c37 as c37
    , D1.c39 as c39
    , D1.c40 as c40
    , D1.c41 as c41
    , D1.c42 as c42
    , D1.c43 as c43
    , D1.c45 as c45
    , D1.c46 as c46
    , D1.c47 as c47
    , D1.c48 as c48
    , D1.c49 as c49
    , D1.c50 as c50
    , D1.c51 as c51
    , D1.c52 as c52
    , D1.c53 as c53
    from
      SAWITH0 D1
  )
, SAWITH2 AS
  (
    select
      T5552906.C389230568 as c1
    , T5552906.C164164071 as c2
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
                V72673585.LOOKUP_TYPE = 'PURCHASE BASIS'
              )
            )
            AND
            (
              (
                V72673585.VIEW_APPLICATION_ID = 201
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
      T5552906
  )
, SAWITH3 AS
  (
    select
      T5552907.C389230568 as c1
    , T5552907.C164164071 as c2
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
                V72673585.LOOKUP_TYPE = 'ACCOUNT TYPE'
              )
            )
            AND
            (
              (
                V72673585.VIEW_APPLICATION_ID = 101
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
      T5552907
  )
, SAWITH4 AS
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
    , D1.c19 as c19
    , D1.c20 as c20
    , D1.c22 as c21
    , D1.c23 as c22
    , D1.c24 as c23
    , D1.c25 as c24
    , D1.c26 as c25
    , D1.c27 as c26
    , D1.c28 as c27
    , D1.c29 as c28
    , D1.c30 as c29
    , D1.c31 as c30
    , D1.c32 as c31
    , D1.c33 as c32
    , D1.c34 as c33
    , D1.c35 as c34
    , D1.c36 as c35
    , D1.c37 as c36
    , D1.c39 as c37
    , D1.c40 as c38
    , D1.c41 as c39
    , D1.c42 as c40
    , D1.c43 as c41
    , D1.c45 as c43
    , D1.c46 as c44
    , D1.c47 as c45
    , D1.c48 as c46
    , D1.c49 as c47
    , D1.c50 as c48
    , D1.c51 as c49
    , D1.c52 as c50
    , D1.c53 as c51
    , D2.c1  as c52
    , D3.c1  as c53
    from
      ( SAWITH1 D1
      left outer join
        SAWITH2 D2
        On
          D1.c18 = D2.c2)
      left outer join
        SAWITH3 D3
        On
          D1.c52 = D3.c2
  )
, SAWITH5 AS
  (
    select
      D901.c1                  as c1
    , D901.c2                  as c2
    , D901.c3                  as c3
    , D901.c4                  as c4
    , D901.c5                  as c5
    , D901.c6                  as c6
    , D901.c7                  as c7
    , D901.c8                  as c8
    , D901.c9                  as c9
    , D901.c10                 as c10
    , D901.c11                 as c11
    , D901.c12                 as c12
    , D901.c13                 as c13
    , D901.c14                 as c14
    , D901.c15                 as c15
    , D901.c16                 as c16
    , D901.c17                 as c17
    , D901.c18                 as c18
    , D901.c19                 as c19
    , D901.c20                 as c20
    , D901.c21                 as c22
    , D901.c22                 as c23
    , D901.c23                 as c24
    , D901.c24                 as c25
    , D901.c25                 as c26
    , D901.c26                 as c27
    , D901.c27                 as c28
    , D901.c28                 as c29
    , D901.c29                 as c30
    , D901.c30                 as c31
    , D901.c31                 as c32
    , D901.c32                 as c33
    , D901.c33                 as c34
    , D901.c34                 as c35
    , D901.c35                 as c36
    , D901.c36                 as c37
    , D901.c37                 as c39
    , D901.c38                 as c40
    , D901.c39                 as c41
    , D901.c40                 as c42
    , D901.c41                 as c43
    , D901.c43                 as c45
    , D901.c44                 as c46
    , D901.c45                 as c47
    , D901.c46                 as c48
    , D901.c47                 as c49
    , D901.c48                 as c50
    , D901.c49                 as c51
    , D901.c50                 as c52
    , D901.c51                 as c53
    , nvl(D901.c52 , D901.c18) as c54
    , nvl(D901.c53 , D901.c50) as c55
    from
      SAWITH4 D901
  )
, SAWITH6 AS
  (
    select
      sum
        (
          case
            when D0.c3 is null
              then D0.c8 - D0.c9
              else (D0.c3 - D0.c5) * nvl(D0.c11 , D0.c10)
          end
        )
                  as c1
    , sum(D0.c12) as c2
    , sum(D0.c4)  as c3
    , sum
        (
          case
            when D0.c7 not in (0)
              and not D0.c7 is null
              then D0.c7
              else nvl(D0.c4 , 0) * nvl(D0.c11 , D0.c10)
          end
        )
             as c4
    , D0.c16 as c5
    , D0.c51 as c6
    , D0.c47 as c7
    , D0.c55 as c8
    , D0.c53 as c9
    , D0.c1  as c10
    , D0.c19 as c11
    , case
        when D0.c6 is null
          then 1
          else D0.c6
      end as c12
    , case
        when D0.c30 not in (0)
          and not D0.c30 is null
          then D0.c30
          else D0.c23 * D0.c11
      end as c13
    , case
        when D0.c30 not in (0)
          and not D0.c30 is null
          then D0.c30
          else D0.c23 * D0.c11
      end             / nullif( D0.c43, 0) * 100 as c14
    , D0.c45                                     as c15
    , case
        when D0.c28  = 'P'
          and D0.c26 = 'N'
          and D0.c27 = 'N'
          then
          case
            when D0.c22 is null
              then D0.c29 - D0.c31
              else (D0.c22 - D0.c25) * D0.c11
          end
          else
          case
            when D0.c26  = 'N'
              and D0.c27 = 'Y'
              or D0.c28  = 'R'
              and D0.c26 = 'N'
              and D0.c27 = 'N'
              then
              case
                when D0.c22 is null
                  then D0.c30 - D0.c31
                  else (D0.c23 - D0.c25) * D0.c11
              end
              else
              case
                when D0.c26  = 'Y'
                  and D0.c27 = 'Y'
                  then
                  case
                    when D0.c22 is null
                      then D0.c32 - D0.c31
                      else (D0.c24 - D0.c25) * D0.c11
                  end
              end
          end
      end    as c16
    , D0.c17 as c17
    , D0.c35 as c18
    , D0.c39 as c19
    , case
        when D0.c36 = 'QUANTITY'
          then D0.c11
          else D0.c33
      end                as c20
    , D0.c42             as c21
    , D0.c43             as c22
    , D0.c34             as c23
    , D0.c54             as c24
    , D0.c46             as c25
    , D0.c49             as c26
    , D0.c14             as c27
    , D0.c50             as c28
    , D0.c41             as c29
    , D0.c48             as c30
    , D0.c20             as c31
    , D0.c15             as c32
    , D0.c52             as c33
    , D0.c18             as c34
    , D0.c13             as c35
    , D0.c37             as c36
    , D0.c2              as c37
    , D0.c40             as c38
    , nullif( D0.c43, 0) as c39
    from
      SAWITH5 D0
    group by
      case
        when D0.c30 not in (0)
          and not D0.c30 is null
          then D0.c30
          else D0.c23 * D0.c11
      end             / nullif( D0.c43, 0) * 100
    , D0.c1
    , D0.c2
    , D0.c13
    , D0.c14
    , D0.c15
    , D0.c16
    , D0.c17
    , D0.c18
    , D0.c19
    , D0.c20
    , D0.c34
    , D0.c35
    , D0.c37
    , D0.c39
    , D0.c40
    , D0.c41
    , D0.c42
    , D0.c43
    , D0.c45
    , D0.c46
    , D0.c47
    , D0.c48
    , D0.c49
    , D0.c50
    , D0.c51
    , D0.c52
    , D0.c53
    , D0.c54
    , D0.c55
    , case
        when D0.c30 not in (0)
          and not D0.c30 is null
          then D0.c30
          else D0.c23 * D0.c11
      end
    , case
        when D0.c6 is null
          then 1
          else D0.c6
      end
    , case
        when D0.c36 = 'QUANTITY'
          then D0.c11
          else D0.c33
      end
    , case
        when D0.c28  = 'P'
          and D0.c26 = 'N'
          and D0.c27 = 'N'
          then
          case
            when D0.c22 is null
              then D0.c29 - D0.c31
              else (D0.c22 - D0.c25) * D0.c11
          end
          else
          case
            when D0.c26  = 'N'
              and D0.c27 = 'Y'
              or D0.c28  = 'R'
              and D0.c26 = 'N'
              and D0.c27 = 'N'
              then
              case
                when D0.c22 is null
                  then D0.c30 - D0.c31
                  else (D0.c23 - D0.c25) * D0.c11
              end
              else
              case
                when D0.c26  = 'Y'
                  and D0.c27 = 'Y'
                  then
                  case
                    when D0.c22 is null
                      then D0.c32 - D0.c31
                      else (D0.c24 - D0.c25) * D0.c11
                  end
              end
          end
      end
  )
, SAWITH7 AS
  (
    select distinct
      0                    as c1
    , D1.c5                as c2
    , D1.c6                as c3
    , D1.c7                as c4
    , D1.c8                as c5
    , D1.c9                as c6
    , D1.c10               as c7
    , D1.c11               as c8
    , D1.c12               as c9
    , D1.c13               as c10
    , D1.c14               as c11
    , D1.c15               as c12
    , D1.c16               as c13
    , D1.c17               as c14
    , D1.c18               as c15
    , D1.c19               as c16
    , D1.c20               as c17
    , D1.c21               as c18
    , D1.c22               as c19
    , D1.c23               as c20
    , D1.c24               as c21
    , D1.c25               as c22
    , D1.c26               as c23
    , D1.c27               as c24
    , D1.c28               as c25
    , D1.c29               as c26
    , D1.c30               as c27
    , D1.c31               as c28
    , D1.c32               as c29
    , D1.c33               as c30
    , D1.c34               as c31
    , D1.c35               as c32
    , D1.c4                as c33
    , D1.c4 / D1.c39 * 100 as c34
    , D1.c3                as c35
    , D1.c2                as c36
    , D1.c1                as c37
    , D1.c36               as c38
    , D1.c37               as c39
    , D1.c38               as c40
    from
      SAWITH6 D1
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
, D1.c37 as c37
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
    , D1.c37 as c37
    from
      SAWITH7 D1
    order by
      c26
    , c20
    , c25
    , c23
    , c21
    , c31
    , c14
    , c9
    , c15
    , c16
    , c7
    , c18
    , c17
    , c19
    , c12
    , c10
    , c11
    , c13
    , c5
    , c30
    , c4
    , c6
    , c22
    , c8
    , c24
    , c32
    , c3
    , c2
    , c29
    , c27
    , c28
  )
  D1
where
  rownum <= 75001