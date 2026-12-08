-- ============================================================
-- REPORT  : Employees Projects (purchasing)
-- MODULE  : 03_procure-to-pay / purchasing
-- TABLES  : EGP_CATEGORIES_VL, EGP_SYSTEM_ITEMS_B_V, FND_CURRENCIES_B, GL_CODE_COMBINATIONS, HR_ALL_ORGANIZATION_UNITS_F, HR_ORG_UNIT_CLASSIFICATIONS_F, HR_ORGANIZATION_INFORMATION_F, HR_ORGANIZATION_UNITS_F_TL, HZ_PARTIES, PER_ALL_ASSIGNMENTS_M, PER_ALL_PEOPLE_F, PER_ASSIGNMENT_SUPERVISORS_F, PER_PERIODS_OF_SERVICE, PER_PERSON_NAMES_F_V, PJC_EXPENDITURE_TYPE_ID, PJC_ORGANIZATION_ID, PJC_TASK_ID, PJF_EXP_TYPES_B, PJF_EXP_TYPES_TL, PJF_PROJ_ELEMENTS_VL, PJF_PROJECTS_ALL_B, PO_AGENTS_V, PO_DISTRIBUTIONS_ALL, PO_HEADER_ID, PO_HEADERS_ALL, PO_LINE_ID, PO_LINE_LOCATIONS_ALL, PO_LINE_TYPES_B, PO_LINES_ALL, PO_LOOKUP_CODES, PO_SYSTEM_PARAMETERS_ALL, POZ_SUPPLIER_SITES_ALL_M, POZ_SUPPLIERS
-- PARAMS  : :P_BU, :P_PROJECTS, :P_PURCHASE_ORDER, :P_SUPPLIER_NAME, :PO_CREATION_DATE_FROM, :PO_CREATION_DATE_TO
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 584.sql (last saved 2025-07-28)
-- FAMILY  : F314 (variant)
-- TAGS    : employees, projects
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
                     V329883714.C_CATEGORY_NAME AS "Category Name"
                   ,
                      --  V329883714.ITEM_DESCRIPTION547 AS "Item Description",
                      replace( V329883714.ITEM_DESCRIPTION547,chr(10),' ') AS "Item Description"
                   , V360147352.ELEMENT_NUMBER                             AS "Task Number"
                   , V360147352.SEGMENT1                                   AS "Project Number"
                   , V103611946.NAME                                       AS "Expenditure Organization Name"
                   , V428338139.NAME                                       AS "Business Unit"
                   , V220341495.CURRENCY_CODE                              AS "Currency Code"
                   , V193503690.LINE_TYPE_CODE                             AS "Line Type"
                   , V492164244.SEGMENT1                                   AS "Supplier Number"
                   , V492164244.PARTY_NAME1                                AS Supplier
                   , V250398895.VENDOR_SITE_CODE                           AS Site
                   , V329883714.LINE_NUM                                   AS Line
                   , V329883714.UNIT_PRICE603                              AS Price
                   , V329883714.LINE_STATUS                                AS "Line Status"
                   , V329883714.RATE_TYPE680                               AS "Rate Type"
                   , V329883714.SEGMENT1688                                AS "Purchase Order"
                   , V329883714.PO_LINE_AMOUNT                             AS "Purchase Order Line Amount"
                   , V329883714.PO_DISTRIB_AMOUNT                          AS "Purchase Order Distribution Amount"
                   , V329883714.PL_SHIPPING_UOM_CODE                       AS UOM
                   , V329883714.ORDERED_QUANTITY                           AS ORDERED_QUANTITY
                   , V223110586.FULL_NAME                                  AS "Buyer Name"
                   , V23088112.FULL_NAME                                   AS "Purchase Requestor Name"
                   , V399198317.LOOKUP_CODE                                AS "Destination Type Lookup Code"
                   , V149870946.EXPENDITURE_TYPE_NAME                      AS "Expenditure Type Name"
                   , V25564196.CONCATENATED_SEG                            AS "Concatenated Segments"
                   , V193503690.LINE_TYPE_ID116                            AS Rate
              FROM
                     (
                            SELECT
                                   PurchaseOrderDistribution.PO_DISTRIBUTION_ID
                                 , PurchaseOrderDistribution.CODE_COMBINATION_ID AS CODE_COMBINATION_ID82
                                 , PurchaseOrderDistribution.DELIVER_TO_PERSON_ID
                                 , PurchaseOrderDistribution.DESTINATION_TYPE_CODE   AS DESTINATION_TYPE_CODE107
                                 , PurchaseOrderDistribution.PJC_EXPENDITURE_TYPE_ID AS PJC_EXPENDITURE_TYPE_ID156
                                 , PurchaseOrderDistribution.PJC_TASK_ID             AS PJC_TASK_ID174
                                 , PurchaseOrderDistribution.PJC_ORGANIZATION_ID     AS PJC_ORGANIZATION_ID176
                                 , PurchasingDocumentLine.AMOUNT                     AS AMOUNT514
                                 , PurchasingDocumentLine.ITEM_DESCRIPTION           AS ITEM_DESCRIPTION547
                                 , PurchasingDocumentLine.ITEM_ID                    AS ITEM_ID548
                                 , PurchasingDocumentLine.LINE_NUM
                                 , PurchasingDocumentLine.LINE_TYPE_ID           AS LINE_TYPE_ID557
                                 , PurchasingDocumentLine.ORDER_TYPE_LOOKUP_CODE AS ORDER_TYPE_LOOKUP_CODE570
                                 , PurchasingDocumentLine.PO_LINE_ID             AS PO_LINE_ID573
                                 , PurchasingDocumentLine.REQ_BU_ID              AS REQ_BU_ID589
                                 , PurchasingDocumentLine.UNIT_PRICE             AS UNIT_PRICE603
                                 , PurchasingDocumentLine.VENDOR_PRODUCT_NUM
                                 , PurchasingDocumentLine.LINE_STATUS
                                 , PurchasingDocumentLine.SHIPPING_UOM_CODE AS PL_SHIPPING_UOM_CODE
                                 , PurchasingDocumentLine.QUANTITY AS ORDERED_QUANTITY
								 
                                 , PurchasingDocumentHeader.AGENT_ID        AS AGENT_ID617
                                 , PurchasingDocumentHeader.CURRENCY_CODE   AS CURRENCY_CODE642
                                 , PurchasingDocumentHeader.PO_HEADER_ID    AS PO_HEADER_ID673
                                 , PurchasingDocumentHeader.RATE            AS RATE678
                                 , PurchasingDocumentHeader.RATE_TYPE       AS RATE_TYPE680
                                 , PurchasingDocumentHeader.SEGMENT1        AS SEGMENT1688
                                 , PurchasingDocumentHeader.Creation_date   AS PO_Creation_Date
                                 , PurchasingDocumentHeader.VENDOR_ID       AS VENDOR_ID706
                                 , PurchasingDocumentHeader.VENDOR_SITE_ID  AS VENDOR_SITE_ID708
                                 , PurchasingSystemParameter.INVENTORY_ORGANIZATION_ID
                                 , Category.CATEGORY_ID                                                                                                                                                                                                                                                                                                                                    AS C_CATEGORY_ID
                                 , Category.CATEGORY_NAME                                                                                                                                                                                                                                                                                                                                  AS C_CATEGORY_NAME
                                 , (PO_CORE_S.GET_ORDER_TOTAL('TXN_LINE',PurchasingDocumentLine.PO_LINE_ID, 'N', 'N'))                                                                                                                                                                                                                                                                     AS PO_LINE_AMOUNT
                                 , (decode(nvl(PurchasingDocumentShipment.matching_basis, 'QUANTITY'), 'AMOUNT', nvl(PurchaseOrderDistribution.amount_ordered, 0) - nvl(PurchaseOrderDistribution.amount_cancelled,0), (nvl(PurchaseOrderDistribution.quantity_ordered, 0) - nvl(PurchaseOrderDistribution.quantity_cancelled, 0)) * nvl(PurchasingDocumentShipment.price_override , 0) )) AS PO_DISTRIB_AMOUNT
                            FROM
                                   PO_DISTRIBUTIONS_ALL     PurchaseOrderDistribution
                                 , PO_LINE_LOCATIONS_ALL    PurchasingDocumentShipment
                                 , PO_LINES_ALL             PurchasingDocumentLine
                                 , PO_HEADERS_ALL           PurchasingDocumentHeader
                                 , PO_SYSTEM_PARAMETERS_ALL PurchasingSystemParameter
                                 , EGP_CATEGORIES_VL        Category
                            WHERE
                                   (
                                          PurchaseOrderDistribution.LINE_LOCATION_ID = PurchasingDocumentShipment.LINE_LOCATION_ID
                                          AND PurchasingDocumentShipment.PO_LINE_ID  = PurchasingDocumentLine.PO_LINE_ID
                                          AND PurchasingDocumentLine.PO_HEADER_ID    = PurchasingDocumentHeader.PO_HEADER_ID
                                          AND PurchasingDocumentHeader.PRC_BU_ID     = PurchasingSystemParameter.PRC_BU_ID
                                          AND PurchasingDocumentLine.CATEGORY_ID     = Category.CATEGORY_ID(+)
										  AND  PurchasingDocumentHeader.TYPE_LOOKUP_CODE = 'STANDARD'
                                   )
                /*                    AND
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
                                                                             )
                                                                             OR
                                                                             (
                                                                                    PurchasingDocumentHeader.type_lookup_code IN ('BLANKET'
                                                                                                                                ,'CONTRACT')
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
                                   ) */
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
                                   PoLookup.LOOKUP_CODE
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
                     V399198317
                   , (
                            SELECT *
                            FROM
                                   (
                                          SELECT
                                                 PersonNamePEO.PERSON_NAME_ID
                                               , Trunc(PersonNamePEO.EFFECTIVE_START_DATE) EFFECTIVE_START_DATE
                                               , Trunc(PersonNamePEO.EFFECTIVE_END_DATE)   EFFECTIVE_END_DATE
                                               , PersonNamePEO.DISPLAY_NAME
                                               , PersonNamePEO.FIRST_NAME
                                               , PersonNamePEO.FULL_NAME
                                               , PersonNamePEO.HONORS
                                               , PersonNamePEO.LAST_NAME
                                               , PersonNamePEO.MIDDLE_NAMES
                                               , PersonNamePEO.PREVIOUS_LAST_NAME
                                               , PersonNamePEO.TITLE
                                               , PersonDetailsPEO.PERSON_ID
                                               , Trunc(PersonDetailsPEO.EFFECTIVE_START_DATE) AS DETAILS_EFFECTIVE_START_DATE
                                               , Trunc(PersonDetailsPEO.EFFECTIVE_END_DATE)   AS DETAILS_EFFECTIVE_END_DATE
                                               , PersonDetailsPEO.PRIMARY_EMAIL_ID
                                               , PersonDetailsPEO.PRIMARY_PHONE_ID
                                               , AssignmentPEO.ASSIGNMENT_ID
                                               , Trunc(AssignmentPEO.EFFECTIVE_START_DATE) AS ASG_EFFECTIVE_START_DATE
                                               , Trunc(AssignmentPEO.EFFECTIVE_END_DATE)   AS ASG_EFFECTIVE_END_DATE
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
                     V23088112
                   , (
                            SELECT
                                   Buyer.AGENT_ID
                                 , PersonName.EFFECTIVE_END_DATE   AS EFFECTIVE_END_DATE1
                                 , PersonName.EFFECTIVE_START_DATE AS EFFECTIVE_START_DATE1
                                 , PersonName.FULL_NAME
                                 , PersonName.PERSON_NAME_ID
                            FROM
                                   PO_AGENTS_V          Buyer
                                 , PER_ALL_PEOPLE_F     Person
                                 , PER_PERSON_NAMES_F_V PersonName
                            WHERE
                                   Buyer.AGENT_ID       = Person.PERSON_ID
                                   AND Person.PERSON_ID = PersonName.PERSON_ID
                                   AND
                                   (
                                           TRUNC(SYSDATE)BETWEEN Person.EFFECTIVE_START_DATE AND Person.EFFECTIVE_END_DATE
                                   )
                                   AND
                                   (
                                         TRUNC(SYSDATE) BETWEEN PersonName.EFFECTIVE_START_DATE AND PersonName.EFFECTIVE_END_DATE
                                   )
                     )
                     V223110586
                   , (
                            SELECT
                                   SupplierSite.VENDOR_SITE_CODE
                                 , SupplierSite.VENDOR_SITE_ID
                                 , Supplier.VENDOR_ID AS VENDOR_ID2164
                            FROM
                                   POZ_SUPPLIER_SITES_ALL_M SupplierSite
                                 , POZ_SUPPLIERS            Supplier
                            WHERE
                                   SupplierSite.VENDOR_ID = Supplier.VENDOR_ID(+)
                     )
                     V250398895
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
                     V492164244
                   , (
                            SELECT
                                   POLineTypeB.LINE_TYPE_CODE
                                 , POLineTypeB.LINE_TYPE_ID AS LINE_TYPE_ID116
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
                                         TRUNC(SYSDATE) BETWEEN OrganizationUnit.EFFECTIVE_START_DATE AND OrganizationUnit.EFFECTIVE_END_DATE
                                   )
                                   AND
                                   (
                                          TRUNC(SYSDATE) BETWEEN OrganizationInformation.EFFECTIVE_START_DATE AND OrganizationInformation.EFFECTIVE_END_DATE
                                   )
                                   AND
                                   (
                                         TRUNC(SYSDATE) BETWEEN OrganizationUnitTranslation.EFFECTIVE_START_DATE AND OrganizationUnitTranslation.EFFECTIVE_END_DATE
                                   )
                     )
                     V428338139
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
                                                 TRUNC(SYSDATE) BETWEEN OrganizationUnitPEO.EFFECTIVE_START_DATE AND OrganizationUnitPEO.EFFECTIVE_END_DATE
                                          )
                                          AND
                                          (
                                                 TRUNC(SYSDATE) BETWEEN OrgUnitClassificationPEO.EFFECTIVE_START_DATE(+) AND OrgUnitClassificationPEO.EFFECTIVE_END_DATE(+)
                                          )
                                          AND
                                          (
                                                 TRUNC(SYSDATE) BETWEEN OrganizationUnitTranslationPEO.EFFECTIVE_START_DATE(+) AND OrganizationUnitTranslationPEO.EFFECTIVE_END_DATE(+)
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
                                 , ProjectBasePEO.PROJECT_ID
                                 , ProjectBasePEO.SEGMENT1
                            FROM
                                   PJF_PROJ_ELEMENTS_VL TaskStructurePEO
                                 , PJF_PROJECTS_ALL_B   ProjectBasePEO
                            WHERE
                                   TaskStructurePEO.PROJECT_ID = ProjectBasePEO.PROJECT_ID
                     )
                     V360147352
                   , (
                            SELECT
                                   /*+ qb_name(CodeCombinationPVO) */
                                   CodeCombination.CHART_OF_ACCOUNTS_ID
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
                            AND V329883714.DESTINATION_TYPE_CODE107  = V399198317.LOOKUP_CODE(+)
                            AND V329883714.DELIVER_TO_PERSON_ID      = V23088112.PERSON_ID(+)
                            AND V329883714.AGENT_ID617               = V223110586.AGENT_ID(+)
                            AND V329883714.VENDOR_SITE_ID708         = V250398895.VENDOR_SITE_ID(+)
                            AND V250398895.VENDOR_ID2164             = V492164244.VENDOR_ID557(+)
                            AND V329883714.LINE_TYPE_ID557           = V193503690.LINE_TYPE_ID116(+)
                            AND V329883714.CURRENCY_CODE642          = V220341495.CURRENCY_CODE(+)
                            AND V329883714.REQ_BU_ID589              = V428338139.ORGANIZATION_ID1(+)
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
                     /****YK ****Steve helped with parameters*/
                     and
                     (
                            :PO_Creation_Date_From          IS NULL
                            OR trunc(V329883714.PO_Creation_Date) > :PO_Creation_Date_From
                     )
                     AND
                     (
                            :PO_Creation_Date_To            IS NULL
                            OR trunc(V329883714.PO_Creation_Date) < :PO_Creation_Date_To
                     )
					 AND 
					 (
    V428338139.NAME IN (:P_BU)
    OR COALESCE(:P_BU, NULL) IS NULL
  )   
   AND 
					 (
    V492164244.PARTY_NAME1 IN (:P_Supplier_Name)
    OR COALESCE(:P_Supplier_Name, NULL) IS NULL
  )   
   AND 
					 (
   V360147352.SEGMENT1 IN (:P_Projects)
    OR COALESCE(:P_Projects, NULL) IS NULL
  )   
  AND 
					 (
  V329883714.SEGMENT1688 IN (:P_Purchase_Order)
    OR COALESCE(:P_Purchase_Order, NULL) IS NULL
  )   
       
	   
	   
	   
	   --And V428338139.NAME in (:P_BU) ---AND V329883714.SEGMENT1688='SVPO000124' --AND V329883714.SEGMENT1688 in (:P_Purchase_Order) --AND V329883714.SEGMENT1688=NVL (:P_Purchase_Order,V329883714.SEGMENT1688) --AND V360147352.SEGMENT1=NVL (:P_Projects,V360147352.SEGMENT1) -- AND V428338139.NAME=NVL (:P_BU,V428338139.NAME) --AND V492164244.PARTY_NAME1 in (:P_Supplier_Name,NVL (:P_Supplier_Name,V492164244.PARTY_NAME1)) and (V492164244.PARTY_NAME1 IN (:P_Supplier_Name) OR'All' IN (:P_Supplier_Name ||'All' )) and (V329883714.SEGMENT1688 IN (:P_Purchase_Order) OR'All' IN (:P_Purchase_Order ||'All' )) and (V360147352.SEGMENT1 IN (:P_Projects) OR'All' IN (:P_Projects ||'All' )) and (V428338139.NAME IN (:P_BU) OR'All' IN (:P_BU ||'All' )) )