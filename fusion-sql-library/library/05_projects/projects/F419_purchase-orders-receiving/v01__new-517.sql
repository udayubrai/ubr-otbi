-- ============================================================
-- REPORT  : Purchase Orders Receiving (projects)
-- MODULE  : 05_projects / projects
-- TABLES  : CMR_ALL_TRANSACTIONS_V, CMR_PURCHASE_ORDER_INFO_V, CMR_RCV_DISTRIBUTIONS, CMR_RCV_EVENT_COSTS, CMR_RCV_EVENTS, CST_ALL_TXN_TYPES_V, EGP_SYSTEM_ITEMS_B_V, FND_LOOKUPS, FUN_ALL_BUSINESS_UNITS_V, GL_CALENDARS, GL_FISCAL_DAY_V, GL_LEDGERS, HR_ALL_ORGANIZATION_UNITS_F, HR_ALL_ORGANIZATION_UNITS_X, HR_ORGANIZATION_INFORMATION_F, HR_ORGANIZATION_UNITS_F_TL, HZ_PARTIES, INV_ORG_PARAMETERS, PER_ALL_PEOPLE_F, PER_PERSON_NAMES_F_V, PJC_COST_DIST_LINES_ALL, PJC_EXP_COMMENTS, PJC_EXP_ITEMS_ALL, PJF_EXP_CATEGORIES_VL, PJF_EXP_TYPES_VL, PJF_PROJECT_PARTIES, PJF_PROJECTS_ALL_B, PJF_PROJECTS_ALL_TL, PJF_TASKS_V, PJF_TXN_DOCUMENT_VL, PJF_TXN_SOURCES_VL, PJF_UNITS_OF_MEASURE_V, POZ_SUPPLIERS, XLA_CMR_RCV_EVNT_DSTRBNS_V
-- PARAMS  : :P_BU_NAME, :P_EXPENDITURE_TYPE, :P_FROM_DATE, :P_PERIOD_NAME, :P_PROJECT_NUMBER, :P_TO_DATE
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 517.sql (last saved 2025-07-28)
-- FAMILY  : F419 (variant)
-- TAGS    : purchase-orders, receiving
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
/* WITH CONTRACT AS
(
SELECT
OKCH.sts_code Contract_Status
, OKCH.contract_number
, PA.project_id
,
from
pjf_projects_all_b pa
, pjb_cntrct_proj_links LINK
, okc_k_headers_all_b OKCH
where
1                     =1
AND OKCH.id           = LINK.contract_id
AND LINK.version_type= 'C'
AND LINK.project_id= PA.project_id
and PA.SEGMENT1 ='PRJSV100063'
) */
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
      PPP.PROJECT_ID
    , PPN.LIST_NAME
    , PAP.PERSON_NUMBER
    , PAP.PERSON_ID
    FROM
      PJF_PROJECT_PARTIES  PPP
    , PER_ALL_PEOPLE_F     PAP
    , PER_PERSON_NAMES_F_V PPN
    WHERE
      1                          =1
      AND PPP.RESOURCE_SOURCE_ID = PAP.PERSON_ID
      AND PAP.PERSON_ID          = PPN.PERSON_ID
      AND GREATEST(SYSDATE, PPP.START_DATE_ACTIVE) BETWEEN TRUNC(PAP.EFFECTIVE_START_DATE) AND TRUNC(PAP.EFFECTIVE_END_DATE)
      AND GREATEST(SYSDATE, PPP.START_DATE_ACTIVE) BETWEEN TRUNC(PPN.EFFECTIVE_START_DATE) AND TRUNC(PPN.EFFECTIVE_END_DATE)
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
    , CRP.SOURCE_DOCUMENT_LINE_NUMBER    PO_LINE_NUM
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
, NULL                    AS Contract_Number
, PARTY_NAME              AS Customer_Name
, ACCT_RAW_COST           AS Raw_Cost_in_Project_Currency
, PO_LINE_NUM             AS Purchase_Order_Line
, ACCT_BURDENED_COST      AS Raw_Cost_in_Provider_Ledger_Currency
, ACCT_CURRENCY_CODE      AS Provider_Ledger_Currency
, DENOM_CURRENCY_CODE     AS Receiver_Ledger_Currency
, ACCT_RAW_COST           AS Raw_Cost_in_Receiver_Ledger_Currency
, WORK_ORDER_NUMBER       AS Work_Order_Number
, ITEM_NUMBER             AS Inventory_Item_Part_number
, Sales_order             AS Sales_Order_Number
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
    , PN.LIST_NAME PERSON_NAME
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
    , (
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
       as ITEM_NUMBER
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
    , PCDL.DENOM_RAW_COST
    , PCDL.ACCT_CURRENCY_CODE
    , PCDL.DENOM_CURRENCY_CODE
    , CD.PARTY_NAME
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
      -- , EGP_SYSTEM_ITEMS_B            ESI
    , PERSON_NM        PN
    , SUPPLIER         SUP
    , PURCHASE_ORDER   PO
    , Customer_details CD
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
      AND PPA.PROJECT_ID                  = PN.PROJECT_ID(+)
      and PEI.INCURRED_BY_PERSON_ID       = pn.person_id(+)
      AND PEI.VENDOR_ID                   = sup.vendor_id(+)
      AND PEI.ORIGINAL_DIST_ID            = PO.CMR_SUB_LEDGER_ID(+)
      -- AND PEI.INVENTORY_ITEM_ID           = ESI.INVENTORY_ITEM_ID(+)
      AND PEI.TRANSACTION_SOURCE_ID = ptsv.TRANSACTION_SOURCE_ID(+)
      AND PPA.PROJECT_ID            = CD.PROJECT_ID(+)
      -- AND ESI.MASTER_ORG_ID               = ESI.INVENTORY_ORGANIZATION_ID
      -- AND PPA.SEGMENT1 IN ('PRJSV100081')
      -- and PEI.EXPENDITURE_ITEM_ID = 10093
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
  /* GROUP BY
  PROJECT_NUMBER
  , PROJECT_CURRENCY_CODE
  , TRX_NUMBER
  , TASK_NUMBER
  , TASK_NAME
  , ORG_ID
  , EXP_BU_NAME
  , PROJECT_NAME
  , EXPENDITURE_ITEM_DATE
  , EXPENDITURE_TYPE_NAME
  , EXPENDITURE_ORGANIZATION_ID
  , EXPENDITURE_CATEGORY_NAME
  , EXP_ORG_NAME
  , DOCUMENT_NAME
  , EXPENDITURE_COMMENT
  , UNIT_OF_MEASURE
  , PROJECT_ID
  , ORG_INFORMATION3
  , FISCAL_PERIOD_NAME
  , BASE_TXN_TYPE_NAME
  , PERSON_NAME
  , PERSON_NUMBER
  , INVOICE_STATUS
  , HOLD_INVOICE
  , supplier_number
  , supplier_name
  , SOURCE_DOCUMENT_NUMBER1
  , Qty
  , ITEM_NUMBER
  , Sales_order
  , PO_LINE_NUM
  , DENOM_CURRENCY_CODE
  , ACCT_CURRENCY_CODE
  , WORK_ORDER_NUMBER
  , PARTY_NAME */
ORDER BY
  1,3