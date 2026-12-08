-- ============================================================
-- REPORT  : Shipments Purchase Orders (projects)
-- MODULE  : 05_projects / projects
-- TABLES  : EGP_CATEGORIES_VL, EGP_SYSTEM_ITEMS_B_V, FND_CAL_DAY, FND_CAL_MONTH, FND_CURRENCIES_B, FUN_ALL_BUSINESS_UNITS_V, GL_CODE, GL_CODE_COMBINATIONS, HR_ALL_ORGANIZATION_UNITS_F, HR_ORG_UNIT_CLASSIFICATIONS_F, HR_ORGANIZATION_UNITS_F_TL, HZ_PARTIES, INV_UNITS_OF_MEASURE_VL, PER_ALL_ASSIGNMENTS_M, PER_ALL_PEOPLE_F, PER_ASSIGNMENT_SUPERVISORS_F, PER_PERIODS_OF_SERVICE, PJC_EXPENDITURE_TYPE_ID, PJC_ORGANIZATION_ID, PJC_PROJECT_ID, PJC_TASK_ID, PJF_EXP_TYPES_B, PJF_EXP_TYPES_TL, PJF_PROJ_ELEMENTS_VL, PJF_PROJECTS_ALL_VL, PO_BASIS, PO_DISTRIBUTIONS_ALL, PO_HEADERS_ALL, PO_LINE_LOCATIONS_ALL, PO_LINE_TYPES_B, PO_LINES_ALL, PO_LOOKUP_CODES, PO_SYSTEM_PARAMETERS_ALL, POZ_SUPPLIER_SITES_ALL_M, POZ_SUPPLIERS
-- PARAMS  : :P_BU
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 583.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : shipments, purchase-orders
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
With Expenditure AS
  (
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
      AND
      (
        (
          ExpenditureTypeTrans.LANGUAGE = 'US'
        )
        OR
        (
          ExpenditureTypeTrans.LANGUAGE IS NULL
        )
      )
  )
, REPORT_DATE as
  (
    SELECT
      FndCalDayEO.REPORT_DATE
    , FndCalDayEO.LAST_UPDATE_DATE
    , FndCalDayEO.LAST_UPDATED_BY
    , FndCalDayEO.CREATION_DATE
    , FndCalDayEO.CREATED_BY
    , FndCalDayEO.LAST_UPDATE_LOGIN
    , FndCalDayEO.PARENT_MONTH
    , FndCalMonthEO.CAL_MONTH
    , FndCalMonthEO.LAST_UPDATE_DATE
    , FndCalMonthEO.LAST_UPDATED_BY
    , FndCalMonthEO.CREATION_DATE
    , FndCalMonthEO.CREATED_BY
    , FndCalMonthEO.LAST_UPDATE_LOGIN
    , FndCalMonthEO.CAL_MONTH_END_DATE
    FROM
      FND_CAL_DAY   FndCalDayEO
    , FND_CAL_MONTH FndCalMonthEO
    where
      FndCalDayEO.PARENT_MONTH = FndCalMonthEO.CAL_MONTH
  )
, DESTINATION_TYPE AS
  (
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
, Supplier as
  (
    SELECT
      Supplier.VENDOR_ID AS VENDOR_ID557
    , Party.PARTY_ID     AS PARTY_ID824
    , Party.PARTY_NAME
    FROM
      POZ_SUPPLIERS Supplier
    , HZ_PARTIES    Party
    WHERE
      Supplier.PARTY_ID = Party.PARTY_ID
  )
, GL_CODE AS
  (
    SELECT
      -- qb_name(CodeCombinationPVO)
      CodeCombination.CHART_OF_ACCOUNTS_ID
    , CodeCombination.CODE_COMBINATION_ID
    , (FND_FLEX_XML_PUBLISHER_APIS.PROCESS_KFF_COMBINATION_1('FLEXFIELD','GL','GL#',CodeCombination.CHART_OF_ACCOUNTS_ID,NULL,CodeCombination.CODE_COMBINATION_ID,'ALL','Y','FULL_DESCRIPTION')) AS DESCRIPTION128
    FROM
      GL_CODE_COMBINATIONS CodeCombination
  )
, person as
  (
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
, Supp_site as
  (
    SELECT
      SupplierSite.VENDOR_SITE_CODE
    , SupplierSite.VENDOR_SITE_ID
    FROM
      POZ_SUPPLIER_SITES_ALL_M SupplierSite
  )
, Project AS
  (
    SELECT
      ProjectPEO.PROJECT_ID
    , ProjectPEO.SEGMENT1
    FROM
      PJF_PROJECTS_ALL_VL ProjectPEO
  )
, PO_BASIS AS
  (
    SELECT
      POLineTypeB.LINE_TYPE_ID
    , POLineTypeB.PURCHASE_BASIS
    FROM
      PO_LINE_TYPES_B POLineTypeB
  )
, CURRENCY_CODE AS
  (
    SELECT
      CurrenciesBPEO.CURRENCY_CODE
    , CurrenciesBPEO.DIGITAL_CURRENCY_CODE
    FROM
      FND_CURRENCIES_B CurrenciesBPEO
  )
, ORG_NAME AS
  (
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
          SYSDATE BETWEEN OrganizationUnitPEO.EFFECTIVE_START_DATE AND OrganizationUnitPEO.EFFECTIVE_END_DATE
        )
        AND
        (
          SYSDATE BETWEEN OrgUnitClassificationPEO.EFFECTIVE_START_DATE(+) AND OrgUnitClassificationPEO.EFFECTIVE_END_DATE(+)
        )
        AND
        (
          SYSDATE BETWEEN OrganizationUnitTranslationPEO.EFFECTIVE_START_DATE(+) AND OrganizationUnitTranslationPEO.EFFECTIVE_END_DATE(+)
        )
      )
      AND OrgUnitClassificationPEO.CLASSIFICATION_CODE = 'PA_EXPENDITURE_ORG'
  )
, ELEMENT AS
  (
    SELECT
      TaskStructurePEO.PROJ_ELEMENT_ID
    , TaskStructurePEO.ELEMENT_NUMBER
    FROM
      PJF_PROJ_ELEMENTS_VL TaskStructurePEO
  )
, COA AS
  (
    SELECT
      -- qb_name(CodeCombinationPVO)
      CodeCombination.ACCOUNT_TYPE
    , CodeCombination.CHART_OF_ACCOUNTS_ID
    , CodeCombination.CODE_COMBINATION_ID
    , (FND_FLEX_XML_PUBLISHER_APIS.PROCESS_KFF_COMBINATION_1('FLEXFIELD','GL','GL#',CodeCombination.CHART_OF_ACCOUNTS_ID,NULL,CodeCombination.CODE_COMBINATION_ID,'ALL','Y','VALUE')) AS CONCATENATED_SEG
    FROM
      GL_CODE_COMBINATIONS CodeCombination
  )
, Item AS
  (
    SELECT
      ItemBasePEO.INVENTORY_ITEM_ID
    , ItemBasePEO.ITEM_NUMBER
    , ItemBasePEO.ORGANIZATION_ID AS ORGANIZATION_ID1596
    FROM
      EGP_SYSTEM_ITEMS_B_V ItemBasePEO
    WHERE
      ItemBasePEO.TEMPLATE_ITEM_FLAG = 'N'
  )
select
  (C4/DECODE(PO_LINE_AMOUNT,0,1,PO_LINE_AMOUNT))*100 Billed_per
, Tab1.*
from
  (
    SELECT distinct
      PurchaseOrderDistribution.PO_DISTRIBUTION_ID
    , PurchaseOrderDistribution.QUANTITY_ORDERED
    , PurchaseOrderDistribution.DELIVER_TO_PERSON_ID
    , PurchaseOrderDistribution.AMOUNT_ORDERED
    , PurchasingDocumentShipment.SHIPPING_UOM_QUANTITY_RECEIVED
    , PurchaseOrderDistribution.CODE_COMBINATION_ID                                        AS CODE_COMBINATION_ID82
    , PurchaseOrderDistribution.QUANTITY_BILLED                                            AS QUANTITY_BILLED88
    , PurchaseOrderDistribution.QUANTITY_CANCELLED                                         AS QUANTITY_CANCELLED89
    , PurchaseOrderDistribution.RATE                                                       AS RATE96
    , PurchaseOrderDistribution.AMOUNT_BILLED                                              AS AMOUNT_BILLED97
    , PurchaseOrderDistribution.AMOUNT_CANCELLED                                           AS AMOUNT_CANCELLED140
    , PurchaseOrderDistribution.PJC_EXPENDITURE_TYPE_ID                                    AS PJC_EXPENDITURE_TYPE_ID156
    , PurchaseOrderDistribution.PJC_PROJECT_ID                                             AS PJC_PROJECT_ID173
    , PurchaseOrderDistribution.PJC_TASK_ID                                                AS PJC_TASK_ID174
    , PurchaseOrderDistribution.PJC_ORGANIZATION_ID                                        AS PJC_ORGANIZATION_ID176
    , PurchaseOrderDistribution.SHIPPING_UOM_QUANTITY                                      AS PD_SHIPPING_UOM_QUANTITY
    , PurchasingDocumentShipment.LINE_LOCATION_ID                                          AS LINE_LOCATION_ID374
    , PurchasingDocumentShipment.QUANTITY                                                  AS QUANTITY392
    , PurchasingDocumentShipment.QUANTITY_RECEIVED                                         AS QUANTITY_RECEIVED393
    , PurchasingDocumentShipment.QUANTITY_ACCEPTED                                         AS QUANTITY_ACCEPTED394
    , PurchasingDocumentShipment.QUANTITY_BILLED                                           AS QUANTITY_BILLED396
    , PurchasingDocumentShipment.NEED_BY_DATE                                              AS NEED_BY_DATE399
    , PurchasingDocumentShipment.PRICE_OVERRIDE                                            AS PRICE_OVERRIDE402
    , PurchasingDocumentShipment.INSPECTION_REQUIRED_FLAG                                  AS INSPECTION_REQUIRED_FLAG428
    , PurchasingDocumentShipment.RECEIPT_REQUIRED_FLAG                                     AS RECEIPT_REQUIRED_FLAG429
    , PurchasingDocumentShipment.MATCH_OPTION                                              AS MATCH_OPTION453
    , PurchasingDocumentShipment.AMOUNT                                                    AS AMOUNT468
    , PurchasingDocumentShipment.AMOUNT_RECEIVED                                           AS AMOUNT_RECEIVED469
    , PurchasingDocumentShipment.AMOUNT_BILLED                                             AS AMOUNT_BILLED470
    , PurchasingDocumentShipment.AMOUNT_ACCEPTED                                           AS AMOUNT_ACCEPTED473
    , PurchasingDocumentShipment.DESTINATION_TYPE_CODE                                     AS DESTINATION_TYPE_CODE511
    , PurchasingDocumentLine.AMOUNT                                                        AS AMOUNT514
    , PurchasingDocumentLine.CREATION_DATE                                                 AS CREATION_DATE538
    , REPLACE(REPLACE(TO_CHAR(PurchasingDocumentLine.ITEM_DESCRIPTION), CHR(13)), CHR(10)) AS ITEM_DESCRIPTION547
    , PurchasingDocumentLine.ITEM_ID                                                       AS ITEM_ID548
    , PurchasingDocumentLine.LINE_TYPE_ID                                                  AS LINE_TYPE_ID557
    , PurchasingDocumentLine.ORDER_TYPE_LOOKUP_CODE                                        AS ORDER_TYPE_LOOKUP_CODE570
    , PurchasingDocumentLine.PO_LINE_ID                                                    AS PO_LINE_ID573
    , PurchasingDocumentLine.UNIT_PRICE                                                    AS UNIT_PRICE603
    , PurchasingDocumentLine.VENDOR_PRODUCT_NUM
    , PurchasingDocumentLine.LINE_STATUS
    , PurchasingDocumentLine.LINE_NUM
    , PurchasingDocumentHeader.CURRENCY_CODE  AS CURRENCY_CODE642
    , PurchasingDocumentHeader.PO_HEADER_ID   AS PO_HEADER_ID673
    , PurchasingDocumentHeader.SEGMENT1       AS SEGMENT1688
    , PurchasingDocumentHeader.VENDOR_ID      AS VENDOR_ID706
    , PurchasingDocumentHeader.VENDOR_SITE_ID AS VENDOR_SITE_ID708
    , PurchasingDocumentHeader.Creation_date  AS PO_Creation_Date
    , PurchasingSystemParameter.INVENTORY_ORGANIZATION_ID
    , Category.CATEGORY_ID                                                                       AS C_CATEGORY_ID
    , Category.CATEGORY_NAME                                                                     AS C_CATEGORY_NAME
    , LineUnitOfMeasure.UNIT_OF_MEASURE                                                          AS UOM_UNIT_OF_MEASURE1
    , LineUnitOfMeasure.UOM_CODE                                                                 AS UOM_UOM_CODE
    , (PO_CORE_S.GET_ORDER_TOTAL('TXN_LINE',PurchasingDocumentLine.PO_LINE_ID, 'N', 'N')) AS PO_LINE_AMOUNT
    , item.ITEM_NUMBER
    , COA.ACCOUNT_TYPE
    , COA.CONCATENATED_SEG
    , ELEMENT.ELEMENT_NUMBER
    , ORG_NAME.NAME ORG_NAME
    , CC.CURRENCY_CODE
    , PO_BASIS.PURCHASE_BASIS
    , PERSON.DISPLAY_NAME REQUESTOR
    , PROJECT.SEGMENT1    PROJECT_NUMBER
    , Supp_site.VENDOR_SITE_CODE
    , GL_CODE.DESCRIPTION128 CONCATENATED_SEGMENT
    , Supplier.PARTY_NAME    Supplier_Name
    , REPORT_DATE.CAL_MONTH_END_DATE
    , REPORT_DATE.PARENT_MONTH
    , REPORT_DATE.REPORT_DATE
    , Expenditure.EXPENDITURE_TYPE_NAME
    , DESTINATION_TYPE.DISPLAYED_FIELD
    , case
        when PurchasingDocumentShipment.MATCH_OPTION              = 'P'
          and PurchasingDocumentShipment.INSPECTION_REQUIRED_FLAG = 'N'
          and PurchasingDocumentShipment.RECEIPT_REQUIRED_FLAG    = 'N'
          then
          case
            when PurchasingDocumentShipment.QUANTITY is null
              then PurchasingDocumentShipment.AMOUNT - PurchasingDocumentShipment.AMOUNT_BILLED
              else (PurchasingDocumentShipment.QUANTITY - PurchasingDocumentShipment.QUANTITY_BILLED) * PurchasingDocumentLine.UNIT_PRICE
          end
          else
          case
            when PurchasingDocumentShipment.INSPECTION_REQUIRED_FLAG  = 'N'
              and PurchasingDocumentShipment.RECEIPT_REQUIRED_FLAG    = 'Y'
              or PurchasingDocumentShipment.MATCH_OPTION              = 'R'
              and PurchasingDocumentShipment.INSPECTION_REQUIRED_FLAG = 'N'
              and PurchasingDocumentShipment.RECEIPT_REQUIRED_FLAG    = 'N'
              then
              case
                when PurchasingDocumentShipment.QUANTITY is null
                  then PurchasingDocumentShipment.AMOUNT_RECEIVED - PurchasingDocumentShipment.AMOUNT_BILLED
                  else (PurchasingDocumentShipment.QUANTITY_RECEIVED - PurchasingDocumentShipment.QUANTITY_BILLED) * PurchasingDocumentLine.UNIT_PRICE
              end
              else
              case
                when PurchasingDocumentShipment.INSPECTION_REQUIRED_FLAG = 'Y'
                  and PurchasingDocumentShipment.RECEIPT_REQUIRED_FLAG   = 'Y'
                  then
                  case
                    when PurchasingDocumentShipment.QUANTITY is null
                      then PurchasingDocumentShipment.AMOUNT_ACCEPTED - PurchasingDocumentShipment.AMOUNT_BILLED
                      else (PurchasingDocumentShipment.QUANTITY_ACCEPTED- PurchasingDocumentShipment.QUANTITY_BILLED) * PurchasingDocumentLine.UNIT_PRICE
                  end
              end
          end
      end AS Schedule_Unbilled_Amount
    , sum
        (
          case
            when PurchaseOrderDistribution.AMOUNT_BILLED not in (0)
              and not PurchaseOrderDistribution.AMOUNT_BILLED is null
              then PurchaseOrderDistribution.AMOUNT_BILLED
              else nvl(PurchaseOrderDistribution.QUANTITY_BILLED , 0) * nvl(PurchasingDocumentLine.UNIT_PRICE,PurchasingDocumentShipment.PRICE_OVERRIDE)
          end
        )
      Distribution_Billed_Amount
    , sum
        (
          case
            when PurchaseOrderDistribution.AMOUNT_BILLED not in (0)
              and not PurchaseOrderDistribution.AMOUNT_BILLED is null
              then PurchaseOrderDistribution.AMOUNT_BILLED
              else nvl(PurchaseOrderDistribution.QUANTITY_BILLED , 0) * nvl(PurchasingDocumentLine.UNIT_PRICE,PurchasingDocumentShipment.PRICE_OVERRIDE)
          end
        )
                         C4
    , ProcurementBu.BU_NAME
    FROM
      PO_DISTRIBUTIONS_ALL     PurchaseOrderDistribution
    , PO_LINE_LOCATIONS_ALL    PurchasingDocumentShipment
    , PO_LINES_ALL             PurchasingDocumentLine
    , PO_HEADERS_ALL           PurchasingDocumentHeader
    , PO_SYSTEM_PARAMETERS_ALL PurchasingSystemParameter
    , EGP_CATEGORIES_VL        Category
    , INV_UNITS_OF_MEASURE_VL  LineUnitOfMeasure
    , FUN_ALL_BUSINESS_UNITS_V ProcurementBu
    , Expenditure
    , REPORT_DATE
    , DESTINATION_TYPE
    , Supplier
    , GL_CODE
    , person
    , Supp_site
    , Project
    , PO_BASIS
    , CURRENCY_CODE cc
    , ORG_NAME
    , ELEMENT
    , COA
    , Item
    WHERE
      1                                                       = 1
      AND PurchaseOrderDistribution.LINE_LOCATION_ID          = PurchasingDocumentShipment.LINE_LOCATION_ID
      AND PurchasingDocumentShipment.PO_LINE_ID               = PurchasingDocumentLine.PO_LINE_ID
      AND PurchasingDocumentLine.PO_HEADER_ID                 = PurchasingDocumentHeader.PO_HEADER_ID
      AND PurchasingDocumentHeader.PRC_BU_ID                  = PurchasingSystemParameter.PRC_BU_ID
      AND PurchasingDocumentLine.CATEGORY_ID                  = Category.CATEGORY_ID(+)
      AND PurchasingDocumentLine.UOM_CODE                     = LineUnitOfMeasure.UOM_CODE(+)
      AND PurchaseOrderDistribution.PJC_EXPENDITURE_TYPE_ID   = Expenditure.EXPENDITURE_TYPE_ID(+)
      AND PurchasingDocumentShipment.NEED_BY_DATE             = REPORT_DATE.REPORT_DATE(+)
      AND PurchasingDocumentShipment.DESTINATION_TYPE_CODE    = DESTINATION_TYPE.LOOKUP_CODE(+)
      AND PurchasingDocumentHeader.VENDOR_ID                  = Supplier.VENDOR_ID557(+)
      AND PurchaseOrderDistribution.CODE_COMBINATION_ID       = GL_CODE.CODE_COMBINATION_ID(+)
      AND PurchaseOrderDistribution.DELIVER_TO_PERSON_ID      = person.PERSON_ID(+)
      AND PurchasingDocumentHeader.VENDOR_SITE_ID             = Supp_site.VENDOR_SITE_ID(+)
      AND PurchaseOrderDistribution.PJC_PROJECT_ID            = Project.PROJECT_ID(+)
      AND PurchasingDocumentLine.LINE_TYPE_ID                 = PO_BASIS.LINE_TYPE_ID(+)
      AND PurchasingDocumentHeader.CURRENCY_CODE              = CC.CURRENCY_CODE(+)
      AND PurchaseOrderDistribution.PJC_ORGANIZATION_ID       = ORG_NAME.UNIT_EO_ORGANIZATION_ID(+)
      AND PurchaseOrderDistribution.PJC_TASK_ID               = ELEMENT.PROJ_ELEMENT_ID(+)
      AND PurchaseOrderDistribution.CODE_COMBINATION_ID       = COA.CODE_COMBINATION_ID(+)
      AND PurchasingDocumentLine.ITEM_ID                      = Item.INVENTORY_ITEM_ID(+)
      AND PurchasingSystemParameter.INVENTORY_ORGANIZATION_ID = Item.ORGANIZATION_ID1596(+)
      and ProcurementBu.BU_ID                                 = PurchasingDocumentLine.REQ_BU_ID  
      AND PurchasingDocumentLine.LINE_STATUS IN ('CLOSED FOR INVOICING'
                                               ,'CLOSED FOR RECEIVING'
                                               ,'NULL'
                                               ,'OPEN')
      -- AND PurchasingDocumentHeader.SEGMENT1='SV0004434'
      -- and
      -- (
        -- :PO_Creation_Date_From                     IS NULL
        -- OR trunc(PurchasingDocumentHeader.Creation_date) > :PO_Creation_Date_From
      -- )
      -- AND
      -- (
        -- :PO_Creation_Date_To                       IS NULL
        -- OR trunc(PurchasingDocumentHeader.Creation_date) < :PO_Creation_Date_To
      -- )
      AND
      (
        ProcurementBu.BU_NAME IN (:P_BU)
        OR COALESCE(:P_BU, NULL) IS NULL
      )
      -- AND
      -- (
        -- Supplier.PARTY_NAME IN (:P_Supplier_Name)
        -- OR COALESCE(:P_Supplier_Name, NULL) IS NULL
      -- )
      -- AND
      -- (
        -- PROJECT.SEGMENT1 IN (:P_Projects)
        -- OR COALESCE(:P_Projects, NULL) IS NULL
      -- )
      -- AND
      -- (
        -- PurchasingDocumentHeader.SEGMENT1 IN (:P_Purchase_Order)
        -- OR COALESCE(:P_Purchase_Order, NULL) IS NULL
      -- )
    group by
      PurchaseOrderDistribution.PO_DISTRIBUTION_ID
    , PurchaseOrderDistribution.CODE_COMBINATION_ID
    , PurchaseOrderDistribution.QUANTITY_ORDERED
    , PurchaseOrderDistribution.QUANTITY_BILLED
    , PurchaseOrderDistribution.QUANTITY_CANCELLED
    , PurchaseOrderDistribution.DELIVER_TO_PERSON_ID
    , PurchaseOrderDistribution.RATE
    , PurchaseOrderDistribution.AMOUNT_BILLED
    , PurchaseOrderDistribution.AMOUNT_ORDERED
    , PurchaseOrderDistribution.AMOUNT_CANCELLED
    , PurchaseOrderDistribution.PJC_EXPENDITURE_TYPE_ID
    , PurchaseOrderDistribution.PJC_PROJECT_ID
    , PurchaseOrderDistribution.PJC_TASK_ID
    , PurchaseOrderDistribution.PJC_ORGANIZATION_ID
    , PurchaseOrderDistribution.SHIPPING_UOM_QUANTITY
    , PurchasingDocumentShipment.LINE_LOCATION_ID
    , PurchasingDocumentShipment.QUANTITY
    , PurchasingDocumentShipment.QUANTITY_RECEIVED
    , PurchasingDocumentShipment.QUANTITY_ACCEPTED
    , PurchasingDocumentShipment.QUANTITY_BILLED
    , PurchasingDocumentShipment.NEED_BY_DATE
    , PurchasingDocumentShipment.PRICE_OVERRIDE
    , PurchasingDocumentShipment.INSPECTION_REQUIRED_FLAG
    , PurchasingDocumentShipment.RECEIPT_REQUIRED_FLAG
    , PurchasingDocumentShipment.MATCH_OPTION
    , PurchasingDocumentShipment.AMOUNT
    , PurchasingDocumentShipment.AMOUNT_RECEIVED
    , PurchasingDocumentShipment.AMOUNT_BILLED
    , PurchasingDocumentShipment.AMOUNT_ACCEPTED
    , PurchasingDocumentShipment.SHIPPING_UOM_QUANTITY_RECEIVED
    , PurchasingDocumentShipment.DESTINATION_TYPE_CODE
    , PurchasingDocumentLine.AMOUNT
    , PurchasingDocumentLine.CREATION_DATE
    , REPLACE(REPLACE(TO_CHAR(PurchasingDocumentLine.ITEM_DESCRIPTION), CHR(13)), CHR(10))
    , PurchasingDocumentLine.ITEM_ID
    , PurchasingDocumentLine.LINE_NUM
    , PurchasingDocumentLine.LINE_TYPE_ID
    , PurchasingDocumentLine.ORDER_TYPE_LOOKUP_CODE
    , PurchasingDocumentLine.PO_LINE_ID
    , PurchasingDocumentLine.UNIT_PRICE
    , PurchasingDocumentLine.VENDOR_PRODUCT_NUM
    , PurchasingDocumentLine.LINE_STATUS
    , PurchasingDocumentHeader.CURRENCY_CODE
    , PurchasingDocumentHeader.PO_HEADER_ID
    , PurchasingDocumentHeader.SEGMENT1
    , PurchasingDocumentHeader.VENDOR_ID
    , PurchasingDocumentHeader.VENDOR_SITE_ID
    , PurchasingSystemParameter.INVENTORY_ORGANIZATION_ID
    , Category.CATEGORY_ID
    , Category.CATEGORY_NAME
    , LineUnitOfMeasure.UNIT_OF_MEASURE
    , LineUnitOfMeasure.UOM_CODE
    , (PO_CORE_S.GET_ORDER_TOTAL('TXN_LINE',PurchasingDocumentLine.PO_LINE_ID, 'N', 'N'))
    , item.ITEM_NUMBER
    , COA.ACCOUNT_TYPE
    , COA.CONCATENATED_SEG
    , ELEMENT.ELEMENT_NUMBER
    , ORG_NAME.NAME
    , CC.CURRENCY_CODE
    , PO_BASIS.PURCHASE_BASIS
    , PERSON.DISPLAY_NAME
    , PROJECT.SEGMENT1
    , Supp_site.VENDOR_SITE_CODE
    , GL_CODE.DESCRIPTION128
    , Supplier.PARTY_NAME
    , REPORT_DATE.CAL_MONTH_END_DATE
    , REPORT_DATE.PARENT_MONTH
    , REPORT_DATE.REPORT_DATE
    , Expenditure.EXPENDITURE_TYPE_NAME
    , DESTINATION_TYPE.DISPLAYED_FIELD
    , PurchasingDocumentHeader.Creation_date
	, ProcurementBu.BU_NAME
    , case
        when PurchasingDocumentShipment.MATCH_OPTION              = 'P'
          and PurchasingDocumentShipment.INSPECTION_REQUIRED_FLAG = 'N'
          and PurchasingDocumentShipment.RECEIPT_REQUIRED_FLAG    = 'N'
          then
          case
            when PurchasingDocumentShipment.QUANTITY is null
              then PurchasingDocumentShipment.AMOUNT - PurchasingDocumentShipment.AMOUNT_BILLED
              else (PurchasingDocumentShipment.QUANTITY - PurchasingDocumentShipment.QUANTITY_BILLED) * PurchasingDocumentLine.UNIT_PRICE
          end
          else
          case
            when PurchasingDocumentShipment.INSPECTION_REQUIRED_FLAG  = 'N'
              and PurchasingDocumentShipment.RECEIPT_REQUIRED_FLAG    = 'Y'
              or PurchasingDocumentShipment.MATCH_OPTION              = 'R'
              and PurchasingDocumentShipment.INSPECTION_REQUIRED_FLAG = 'N'
              and PurchasingDocumentShipment.RECEIPT_REQUIRED_FLAG    = 'N'
              then
              case
                when PurchasingDocumentShipment.QUANTITY is null
                  then PurchasingDocumentShipment.AMOUNT_RECEIVED - PurchasingDocumentShipment.AMOUNT_BILLED
                  else (PurchasingDocumentShipment.QUANTITY_RECEIVED - PurchasingDocumentShipment.QUANTITY_BILLED) * PurchasingDocumentLine.UNIT_PRICE
              end
              else
              case
                when PurchasingDocumentShipment.INSPECTION_REQUIRED_FLAG = 'Y'
                  and PurchasingDocumentShipment.RECEIPT_REQUIRED_FLAG   = 'Y'
                  then
                  case
                    when PurchasingDocumentShipment.QUANTITY is null
                      then PurchasingDocumentShipment.AMOUNT_ACCEPTED - PurchasingDocumentShipment.AMOUNT_BILLED
                      else (PurchasingDocumentShipment.QUANTITY_ACCEPTED- PurchasingDocumentShipment.QUANTITY_BILLED) * PurchasingDocumentLine.UNIT_PRICE
                  end
              end
          end
      end
  )
  Tab1