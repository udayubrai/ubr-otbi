-- ============================================================
-- REPORT  : Employees Revenue (projects)
-- MODULE  : 05_projects / projects
-- TABLES  : CMR_ALL_TRANSACTIONS_V, CMR_PURCHASE_ORDER_INFO_V, CMR_RCV_DISTRIBUTIONS, CMR_RCV_EVENT_COSTS, CMR_RCV_EVENTS, CST_ALL_TXN_TYPES_V, EGP_SYSTEM_ITEMS_B_V, EGP_SYSTEM_ITEMS_VL, FND_LOOKUPS, FUN_ALL_BUSINESS_UNITS_V, GL_CALENDARS, GL_FISCAL_DAY_V, GL_LEDGERS, HR_ALL_ORGANIZATION_UNITS_F, HR_ALL_ORGANIZATION_UNITS_X, HR_ORGANIZATION_INFORMATION_F, HR_ORGANIZATION_UNITS_F_TL, HZ_CUST_ACCOUNTS, HZ_PARTIES, INV_ORG_PARAMETERS, OKC_K_HEADERS_ALL_B, OKC_K_HEADERS_TL, OKC_K_LINES_B, PER_ALL_ASSIGNMENTS_M, PER_ALL_PEOPLE_F, PER_ASSIGNMENT_SUPERVISORS_F, PER_PERIODS_OF_SERVICE, PER_PERSON_NAMES_F_V, PJB_BILL_PLANS_B, PJB_BILL_TRXS, PJB_CLIN_INTERNAL_ATTRIBUTES, PJB_CNTRCT_PROJ_LINKS, PJC_COST_DIST_LINES_ALL, PJC_EXP_COMMENTS, PJC_EXP_ITEMS_ALL, PJF_EXP_CATEGORIES_VL, PJF_EXP_TYPES_VL, PJF_PROJ_ELEMENTS_B, PJF_PROJECT_PARTIES, PJF_PROJECTS_ALL_B, PJF_PROJECTS_ALL_TL, PJF_TASKS_V, PJF_TXN_DOCUMENT_VL, PJF_TXN_SOURCES_VL, PJF_UNITS_OF_MEASURE_V, PO_HEADER_ID, PO_HEADERS_ALL, PO_LINE_ID, PO_LINES_ALL, PO_SYSTEM_PARAMETERS_ALL, POZ_SUPPLIERS, XLA_CMR_RCV_EVNT_DSTRBNS_V
-- PARAMS  : :P_BU_NAME, :P_EXPENDITURE_TYPE, :P_FROM_DATE, :P_PERIOD_NAME, :P_PROJECT_NUMBER, :P_TO_DATE
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 67.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : employees, revenue
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
WITH Period AS
  (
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
, Person_Nm AS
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
    , PersonDetailsPEO.PERSON_NUMBER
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
, Supplier AS
  (
    SELECT
      Supplier.SEGMENT1
    , Supplier.VENDOR_ID
    , Party.PARTY_ID
    , Party.PARTY_NAME
    FROM
      POZ_SUPPLIERS Supplier
    , HZ_PARTIES    Party
    WHERE
      (
        Supplier.PARTY_ID = Party.PARTY_ID
      )
  )
, Purchase_order AS
  (
    SELECT
      CMT.SOURCE_TABLE
    , CMT.TRANSACTION_ID
    , CRX.CMR_SUB_LEDGER_ID
    , CRP.PO_LINE_LOCATION_ID         AS PO_LINE_LOCATION_ID1
    , CRP.SOURCE_DOCUMENT_NUMBER      AS SOURCE_DOCUMENT_NUMBER1
    , CRP.SOURCE_DOCUMENT_LINE_NUMBER AS PO_LINE_NUM
    , CRP.ITEM_DESCRIPTION
	, (select distinct Item_number from (
SELECT 
  PurchasingDocumentShipment.LINE_LOCATION_ID
, PurchasingDocumentLine.ITEM_DESCRIPTION AS ITEM_DESCRIPTION224
, PurchasingDocumentLine.ITEM_ID          AS ITEM_ID225
  -- , PurchasingDocumentLine.LINE_NUM           AS LINE_NUM232
, PurchasingDocumentLine.PO_LINE_ID AS PO_LINE_ID250
  -- , PurchasingDocumentLine.VENDOR_PRODUCT_NUM AS VENDOR_PRODUCT_NUM283
, PurchasingDocumentHeader.PO_HEADER_ID AS PO_HEADER_ID350
  -- , PurchasingDocumentHeader.SEGMENT1         AS SEGMENT1365
  -- , PurchasingDocumentHeader.VENDOR_ID        AS VENDOR_ID383
, POSystemParameters.INVENTORY_ORGANIZATION_ID
  -- , Category.CATEGORY_ID   AS C_CATEGORY_ID
  -- , Category.CATEGORY_NAME AS C_CATEGORY_NAME
  , ItemBasePEO.ITEM_NUMBER
  
FROM
  PO_LINE_LOCATIONS_ALL    PurchasingDocumentShipment
, PO_LINES_ALL             PurchasingDocumentLine
, PO_HEADERS_ALL           PurchasingDocumentHeader
, PO_SYSTEM_PARAMETERS_ALL POSystemParameters
, EGP_SYSTEM_ITEMS_VL     ItemBasePEO
WHERE
  (
    PurchasingDocumentShipment.PO_LINE_ID   = PurchasingDocumentLine.PO_LINE_ID
    AND PurchasingDocumentLine.PO_HEADER_ID = PurchasingDocumentHeader.PO_HEADER_ID
    AND PurchasingDocumentHeader.PRC_BU_ID  = POSystemParameters.PRC_BU_ID
  )
  AND PurchasingDocumentHeader.TYPE_LOOKUP_CODE   = 'STANDARD'
  AND PurchasingDocumentLine.ITEM_ID              = ItemBasePEO.INVENTORY_ITEM_ID
  AND POSystemParameters.INVENTORY_ORGANIZATION_ID= ItemBasePEO.ORGANIZATION_ID
  AND PurchasingDocumentShipment.LINE_LOCATION_ID  = CRP.PO_LINE_LOCATION_ID
  )
  ) item_number
    /* , (
        SELECT distinct
          itembasepeo.item_number
        FROM
          egp_system_items_vl         itembasepeo
        , inv_org_parameters          itemorganizationparameterpeo
        , hr_all_organization_units_f organizationunitpeo
        , hr_organization_units_f_tl  organizationunittlpeo
        , hr_organization_units_f_tl  masterorgunittlpeo
          -- , CMR_PURCHASE_ORDER_DTLS  pla
        WHERE
          (
            itembasepeo.organization_id                  = itemorganizationparameterpeo.organization_id
            AND itembasepeo.organization_id              = itemorganizationparameterpeo.master_organization_id
            AND itembasepeo.organization_id              = organizationunitpeo.organization_id
            AND organizationunitpeo.organization_id      = organizationunittlpeo.organization_id
            AND organizationunitpeo.effective_start_date = organizationunittlpeo.effective_start_date
            AND organizationunitpeo.effective_end_date   = organizationunittlpeo.effective_end_date
            AND
            (
              userenv('LANG')
            )
                                                                    = organizationunittlpeo.language
            AND itemorganizationparameterpeo.master_organization_id = masterorgunittlpeo.organization_id
            AND
            (
              userenv('LANG')
            )
            = masterorgunittlpeo.language
            AND
            (
              SYSDATE BETWEEN organizationunitpeo.effective_start_date AND organizationunitpeo.effective_end_date
            )
            AND
            (
              SYSDATE BETWEEN organizationunittlpeo.effective_start_date AND organizationunittlpeo.effective_end_date
            )
            AND
            (
              SYSDATE BETWEEN masterorgunittlpeo.effective_start_date AND masterorgunittlpeo.effective_end_date
            )
          )
          AND
          (
            (
              (
                itembasepeo.template_item_flag = 'N'
              )
            )
          )
          AND ITEMBASEPEO.INVENTORY_ITEM_ID = CRE.INVENTORY_ITEM_ID
		  
      ) */
      
    FROM
      CMR_ALL_TRANSACTIONS_V     CMT
    , CMR_RCV_EVENTS             CRE
    , CMR_RCV_EVENT_COSTS        CREC
    , CMR_RCV_DISTRIBUTIONS      CRD
    , XLA_CMR_RCV_EVNT_DSTRBNS_V CRX
    , CMR_PURCHASE_ORDER_INFO_V  CRP
    WHERE
      CRD.ACCOUNTING_EVENT_ID      = CRX.ACCOUNTING_EVENT_ID(+)
      AND CRD.CMR_SUB_LEDGER_ID    = CRX.CMR_SUB_LEDGER_ID(+)
      AND CRE.ACCOUNTING_EVENT_ID  = CREC.ACCOUNTING_EVENT_ID(+)
      AND CREC.ACCOUNTING_EVENT_ID = CRD.ACCOUNTING_EVENT_ID(+)
      AND CREC.EVENT_COST_ID       = CRD.EVENT_COST_ID(+)
      AND CMT.PO_LINE_LOCATION_ID  = CRP.PO_LINE_LOCATION_ID(+)
      AND CMT.SOURCE_TABLE         = CRE.EVENT_TXN_TABLE_NAME(+)
      AND CMT.TRANSACTION_ID       = CRE.EVENT_TRANSACTION_ID(+)
  )
, Customer_details AS
  (
    SELECT
      PPP.PROJECT_ID
    , PPP.PROJECT_PARTY_ID
    , PPP.RESOURCE_SOURCE_ID
    , HZ.PARTY_NAME
    , HZ.PARTY_ID
    FROM
      PJF_PROJECT_PARTIES PPP
    , HZ_PARTIES          HZ
    WHERE
      PPP.RESOURCE_SOURCE_ID     = HZ.PARTY_ID
      AND PPP.PROJECT_PARTY_TYPE = 'CO'
  )
, ContractID as
  (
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
, HDRPEO as
  (
    SELECT
      ContractHeaderBasePEO.ID            AS HDRPEO_ID
    , ContractHeaderBasePEO.MAJOR_VERSION AS HDRB_MAJOR_VERSION
    , ContractHeaderBasePEO.VERSION_TYPE  AS HDRB_VERSION_TYPE
    , ContractHeaderBasePEO.CONTRACT_NUMBER
    , okht.COGNOMEN
    , CustomerAccountPEO.ACCOUNT_NAME
    FROM
      OKC_K_HEADERS_ALL_B ContractHeaderBasePEO
    , OKC_K_HEADERS_TL    okht
    , HZ_CUST_ACCOUNTS    CustomerAccountPEO
    WHERE
      ContractHeaderBasePEO.id                 =okht.ID
      and ContractHeaderBasePEO.BILL_TO_ACCT_ID=CustomerAccountPEO.CUST_ACCOUNT_ID
      and okht.language                        ='US'
  )
, ContractNumber as
  (
    select  distinct
      PEI.EXPENDITURE_ITEM_ID
      -- , HDRPEO.CONTRACT_NUMBER
    , LISTAGG(distinct HDRPEO.CONTRACT_NUMBER,',') OVER (PARTITION BY PEI.EXPENDITURE_ITEM_ID) CONTRACT_NUMBER
    , LISTAGG(distinct HDRPEO.COGNOMEN,',') OVER (PARTITION BY PEI.EXPENDITURE_ITEM_ID)        CONTRACT_NAME
    , LISTAGG(distinct HDRPEO.ACCOUNT_NAME ,',') OVER (PARTITION BY PEI.EXPENDITURE_ITEM_ID)   ACCOUNT_NAME
    from
      ContractID
    , HDRPEO
    , PJC_EXP_ITEMS_ALL PEI
    where
      PEI.EXPENDITURE_ITEM_ID    = ContractID.EXPENDITURE_ITEM_ID(+)
      AND ContractID.CONTRACT_ID = HDRPEO.HDRPEO_ID
      -- and PEI.EXPENDITURE_ITEM_ID = 13122
      AND
      (
        (
          HDRPEO.HDRB_VERSION_TYPE = 'C'
        )
        OR
        (
          HDRPEO.HDRB_VERSION_TYPE IS NULL
        )
      )
  )
SELECT
  PROJECT_NUMBER
, PROJECT_CURRENCY_CODE Project_Currency
, TRX_NUMBER            Transaction_number
, TASK_NUMBER           Task_Number
, TASK_NAME             Task_Name
, ORG_ID
, EXP_BU_NAME           Expenditure_Business_Unit
, PROJECT_NAME          Project_Name
, EXPENDITURE_ITEM_DATE Expenditure_Item_Date
, EXPENDITURE_TYPE_NAME Expenditure_Type
, EXPENDITURE_ORGANIZATION_ID
, EXPENDITURE_CATEGORY_NAME Expenditure_Category
, EXP_ORG_NAME              Expenditure_Organization
, DOCUMENT_NAME             Document
, EXPENDITURE_COMMENT       Cnt
, UNIT_OF_MEASURE           Unit_of_Measure
, PROJECT_ID
, ORG_INFORMATION3
, FISCAL_PERIOD_NAME         Accounting_Period
, BASE_TXN_TYPE_NAME         Source_Transaction_Type
, PERSON_NAME                Person_Name
, PERSON_NUMBER              Person_Number
, INVOICE_STATUS             Invoice_Status
, HOLD_INVOICE               Hold_Invoice
, supplier_number            Supplier_Number
, supplier_name              Supplier_Name
, SOURCE_DOCUMENT_NUMBER1    Purchase_Order
, ACCT_BURDENED_COST         ACCT_BURDENED_COST
, ACCT_RAW_COST              ACCT_RAW_COST
, Qty                        Quantity
, CONTRACT_NUMBER         AS Contract_Number
, ACCOUNT_NAME            AS Customer_Name
, ACCT_RAW_COST           AS Raw_Cost_in_Project_Currency
, PO_LINE_NUM             AS Purchase_Order_Line
, ACCT_BURDENED_COST      AS Raw_Cost_in_Provider_Ledger_Currency
, ACCT_CURRENCY_CODE      AS Provider_Ledger_Currency
, PROJFUNC_CURRENCY_CODE  AS Receiver_Ledger_Currency
, ACCT_RAW_COST           AS Raw_Cost_in_Receiver_Ledger_Currency
, WORK_ORDER_NUMBER       AS Work_Order_Number
, ITEM_NUMBER             AS Inventory_Item_Part_number
, Sales_order             AS Sales_Order_Number
, TRANSACTION_SOURCE      AS TRANSACTION_SOURCE
, contract_name
, ITEM_DESCRIPTION
, RAW_COST_RATE
, DENOM_CURRENCY_CODE
, DENOM_RAW_COST
FROM
  (
    SELECT
      PPA.SEGMENT1 PROJECT_NUMBER
    , PPA.PROJECT_CURRENCY_CODE
    , PEI.EXPENDITURE_ITEM_ID TRX_NUMBER
    , PT.TASK_NUMBER
    , PT.TASK_NAME
    , PEI.QUANTITY Qty
    , PPA.ORG_ID
    , FAB.BU_NAME EXP_BU_NAME
    , PTL.NAME    PROJECT_NAME
    , PEI.EXPENDITURE_ITEM_DATE
    , PETV.EXPENDITURE_TYPE_NAME
    , PEI.EXPENDITURE_ORGANIZATION_ID
    , PECV.EXPENDITURE_CATEGORY_NAME
    , HOU.NAME EXP_ORG_NAME
    , PTDV.DOCUMENT_NAME
    , REGEXP_REPLACE
      (PEC.EXPENDITURE_COMMENT
      , '[^0-9A-Za-z ]+'
      , ' ') as EXPENDITURE_COMMENT
    , PUOM.UNIT_OF_MEASURE
    , PPA.PROJECT_ID
    , ORG_INFORMATION3
    , PERIOD.FISCAL_PERIOD_NAME
    , CATV.BASE_TXN_TYPE_NAME
    , PN.FULL_NAME PERSON_NAME
    , PN.PERSON_NUMBER
    , (
        SELECT
          MEANING
        FROM
          FND_LOOKUPS FLV
        WHERE
          1                   =1
          AND FLV.LOOKUP_TYPE ='PJB_EVT_INVOICED_FLAG'
          AND FLV.ENABLED_FLAG='Y'
          AND FLV.LOOKUP_CODE = PEI.INVOICED_FLAG
      )
                         INVOICE_STATUS
    , PCDL.BILLABLE_FLAG HOLD_INVOICE
    , sup.segment1       supplier_number
    , sup.party_name     supplier_name
    , PO.SOURCE_DOCUMENT_NUMBER1
    , PO.PO_LINE_NUM
    , PCDL.ACCT_BURDENED_COST
    , PCDL.ACCT_RAW_COST
    , nvl(
           (
             SELECT
               itembasepeo.item_number
             FROM
               egp_system_items_b_v        itembasepeo
             , inv_org_parameters          itemorganizationparameterpeo
             , hr_all_organization_units_f organizationunitpeo
             , hr_organization_units_f_tl  organizationunittlpeo
             , hr_organization_units_f_tl  masterorgunittlpeo
             WHERE
               (
                 itembasepeo.organization_id                  = itemorganizationparameterpeo.organization_id
                 AND itembasepeo.organization_id              = itemorganizationparameterpeo.master_organization_id
                 AND itembasepeo.organization_id              = organizationunitpeo.organization_id
                 AND organizationunitpeo.organization_id      = organizationunittlpeo.organization_id
                 AND organizationunitpeo.effective_start_date = organizationunittlpeo.effective_start_date
                 AND organizationunitpeo.effective_end_date   = organizationunittlpeo.effective_end_date
                 AND
                 (
                   userenv('LANG')
                 )
                                                                         = organizationunittlpeo.language
                 AND itemorganizationparameterpeo.master_organization_id = masterorgunittlpeo.organization_id
                 AND
                 (
                   userenv('LANG')
                 )
                 = masterorgunittlpeo.language
                 AND
                 (
                   SYSDATE BETWEEN organizationunitpeo.effective_start_date AND organizationunitpeo.effective_end_date
                 )
                 AND
                 (
                   SYSDATE BETWEEN organizationunittlpeo.effective_start_date AND organizationunittlpeo.effective_end_date
                 )
                 AND
                 (
                   SYSDATE BETWEEN masterorgunittlpeo.effective_start_date AND masterorgunittlpeo.effective_end_date
                 )
               )
               AND
               (
                 (
                   (
                     itembasepeo.template_item_flag = 'N'
                   )
                 )
               )
               AND itembasepeo.inventory_item_id = PEI.INVENTORY_ITEM_ID
          )
          ,po.item_number) as ITEM_NUMBER
    , NVL(
           (
             SELECT
               itembasepeo.DESCRIPTION
             FROM
               egp_system_items_vl         itembasepeo
             , inv_org_parameters          itemorganizationparameterpeo
             , hr_all_organization_units_f organizationunitpeo
             , hr_organization_units_f_tl  organizationunittlpeo
             , hr_organization_units_f_tl  masterorgunittlpeo
             WHERE
               (
                 itembasepeo.organization_id                  = itemorganizationparameterpeo.organization_id
                 AND itembasepeo.organization_id              = itemorganizationparameterpeo.master_organization_id
                 AND itembasepeo.organization_id              = organizationunitpeo.organization_id
                 AND organizationunitpeo.organization_id      = organizationunittlpeo.organization_id
                 AND organizationunitpeo.effective_start_date = organizationunittlpeo.effective_start_date
                 AND organizationunitpeo.effective_end_date   = organizationunittlpeo.effective_end_date
                 AND
                 (
                   userenv('LANG')
                 )
                                                                         = organizationunittlpeo.language
                 AND itemorganizationparameterpeo.master_organization_id = masterorgunittlpeo.organization_id
                 AND
                 (
                   userenv('LANG')
                 )
                 = masterorgunittlpeo.language
                 AND
                 (
                   SYSDATE BETWEEN organizationunitpeo.effective_start_date AND organizationunitpeo.effective_end_date
                 )
                 AND
                 (
                   SYSDATE BETWEEN organizationunittlpeo.effective_start_date AND organizationunittlpeo.effective_end_date
                 )
                 AND
                 (
                   SYSDATE BETWEEN masterorgunittlpeo.effective_start_date AND masterorgunittlpeo.effective_end_date
                 )
               )
               AND
               (
                 (
                   (
                     itembasepeo.template_item_flag = 'N'
                   )
                 )
               )
               AND itembasepeo.inventory_item_id = PEI.INVENTORY_ITEM_ID
          )
          ,PO.ITEM_DESCRIPTION) as ITEM_DESCRIPTION
    , PEI.DOC_REF_ID2
    , CASE
        WHEN PTDV.DOCUMENT_CODE       = 'SALES_ORDER_ISSUE'
          AND PTSV.TRANSACTION_SOURCE = 'OSCM'
          THEN PEI.DOC_REF_ID2
          ELSE NULL
      END AS SALES_ORDER
    , CASE
        WHEN PTSV.TRANSACTION_SOURCE='OSCM'
          AND (
            PTDV.DOCUMENT_CODE   ='MFG_WORK_ORDER'
            OR PTDV.DOCUMENT_CODE='MNT_WORK_ORDER'
          )
          THEN PEI.DOC_REF_ID2
          ELSE NULL
      END AS WORK_ORDER_NUMBER
    , PCDL.DENOM_RAW_COST         -- The raw cost in transaction currency
    , PCDL.ACCT_CURRENCY_CODE     --Functional Currency Code
    , PCDL.DENOM_CURRENCY_CODE    -- Transaction Currency code of the transaction
    , PCDL.PROJFUNC_CURRENCY_CODE --Project functional currency code.
      -- , CD.PARTY_NAME
    , PTSV.USER_TRANSACTION_SOURCE TRANSACTION_SOURCE
    , cn.CONTRACT_NUMBER
    , cn.contract_name
    , cn.account_name
    , PEI.RAW_COST_RATE
      -- , PPA.PROJECT_ID
    FROM
      pjf_projects_all_B            PPA
    , PJF_PROJECTS_ALL_TL           PTL
    , pjc_exp_items_all             PEI
    , pjf_tasks_v                   PT
    , fun_all_business_units_v      FAB
    , pjc_cost_dist_lines_all       PCDL
    , PJF_EXP_TYPES_VL              PETV
    , PJF_EXP_CATEGORIES_VL         PECV
    , HR_ALL_ORGANIZATION_UNITS_X   HOU
    , PJF_TXN_DOCUMENT_VL           PTDV
    , PJF_TXN_SOURCES_VL            PTSV
    , PJC_EXP_COMMENTS              PEC
    , PJF_UNITS_OF_MEASURE_V        PUOM
    , HR_ORGANIZATION_INFORMATION_F HOIF
    , CST_ALL_TXN_TYPES_V           CATV
    , PERSON_NM                     PN
    , SUPPLIER                      SUP
    , PURCHASE_ORDER                PO
    , PJF_PROJ_ELEMENTS_B           PPEB
      -- , Customer_details              CD
    , ContractNumber CN
    , PERIOD
    WHERE
      1                                   =1
      AND PEI.PROJECT_ID                  = PPA.PROJECT_ID
      AND PPA.PROJECT_ID                  = PTL.PROJECT_ID
      AND PEI.TASK_ID                     = PT.TASK_ID
      AND PPA.ORG_ID                      = FAB.BU_ID
      AND PTL.LANGUAGE                    = 'US'
      AND PCDL.EXPENDITURE_ITEM_ID        = PEI.EXPENDITURE_ITEM_ID
      AND PCDL.PROJECT_ID                 = PPA.PROJECT_ID
      AND PEI.EXPENDITURE_TYPE_ID         = PETV.EXPENDITURE_TYPE_ID
      AND PETV.EXPENDITURE_CATEGORY_ID    = PECV.EXPENDITURE_CATEGORY_ID
      AND PEI.EXPENDITURE_ORGANIZATION_ID = HOU.ORGANIZATION_ID
      AND PEI.DOCUMENT_ID                 = PTDV.DOCUMENT_ID
      AND PCDL.EXPENDITURE_ITEM_ID        = PEC.EXPENDITURE_ITEM_ID (+)
      AND PEI.unit_of_measure             = PUOM.uom_code (+)
      AND PCDL.ORG_ID                     = HOIF.ORGANIZATION_ID
      AND HOIF.ORG_INFORMATION3           = Period.LEDGER_ID
      AND PERIOD.ADJUSTMENT_PERIOD_FLAG   = 'N'
      AND PCDL.PRVDR_GL_DATE              = PERIOD.REPORT_DATE
      AND PEI.BASE_TXN_TYPE_ID            = CATV.BASE_TXN_TYPE_ID(+)
      AND PEI.BASE_TXN_ACTION_ID          = CATV.BASE_TXN_ACTION_ID(+)
      AND PEI.REFERENCE_ID6               = CATV.BASE_TXN_SOURCE_TYPE_ID(+)
      -- AND PPEB.PROJ_ELEMENT_ID            = PN.PROJECT_ID(+)
      AND PPEB.PROJ_ELEMENT_ID      = PEI.TASK_ID
      and PEI.INCURRED_BY_PERSON_ID = pn.person_id(+)
      AND PEI.VENDOR_ID             = sup.vendor_id(+)
      AND PEI.ORIGINAL_DIST_ID      = PO.CMR_SUB_LEDGER_ID(+)
      AND PEI.EXPENDITURE_ITEM_ID   = CN.EXPENDITURE_ITEM_ID(+)
      AND PEI.TRANSACTION_SOURCE_ID = ptsv.TRANSACTION_SOURCE_ID(+)
      and PPEB.PROJECT_ID           = PPA.PROJECT_ID
      -- AND PPA.PROJECT_ID                  = CD.PROJECT_ID(+)
      -- AND ESI.MASTER_ORG_ID               = ESI.INVENTORY_ORGANIZATION_ID
      -- AND PPA.SEGMENT1 IN ('PRJSV100081')
      -- and PEI.EXPENDITURE_ITEM_ID = 13122
      AND
      (
        PPA.SEGMENT1 IN (:P_PROJECT_NUMBER)
        OR COALESCE(:P_PROJECT_NUMBER,NULL)IS NULL
      )
      AND
      (
        FAB.BU_NAME IN (:P_BU_NAME)
        OR COALESCE(:P_BU_NAME,NULL)IS NULL
      )
      AND
      (
        (
          TRUNC( PEI.EXPENDITURE_ITEM_DATE)
        )
        BETWEEN NVL(:P_FROM_DATE, TRUNC( PEI.EXPENDITURE_ITEM_DATE)) AND NVL(:P_TO_DATE, TRUNC( PEI.EXPENDITURE_ITEM_DATE))
      )
      AND
      (
        PETV.EXPENDITURE_TYPE_NAME IN (:P_EXPENDITURE_TYPE)
        OR COALESCE(:P_EXPENDITURE_TYPE,NULL)IS NULL
      )
      AND
      (
        PERIOD.FISCAL_PERIOD_NAME IN(:P_PERIOD_NAME)
        OR COALESCE(:P_PERIOD_NAME,NULL)IS NULL
      )
  )
ORDER BY
  PROJECT_NUMBER
, TRX_NUMBER