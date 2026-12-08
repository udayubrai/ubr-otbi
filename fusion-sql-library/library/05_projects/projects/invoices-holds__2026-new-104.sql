-- ============================================================
-- REPORT  : Invoices Holds (projects)
-- MODULE  : 05_projects / projects
-- TABLES  : OKC_K_HEADERS_ALL_B, OKC_K_LINES_VL, PJB_BILLING_EVENTS, PJB_INV_LINE_DISTS, PJF_EVENT_TYPES_TL, PJF_PROJ_ELEMENTS_TL, PJF_PROJECTS_ALL_TL, PJF_RBS_ELEMENTS_VL
-- PARAMS  : :G_INVOICE_ID
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/new 104.sql (last saved 2026-11-13)
-- FAMILY  : none (single query)
-- TAGS    : invoices, holds
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
/*
*=======================================================================================================================*
|                   			Project Preview Invoice STD Report                        	 							|
|-----------------------------------------------------------------------------------------------------------------------|
|                           		MODIFICATION LOG                                         		 					|
|-----------------------------------------------------------------------------------------------------------------------|
|   Date         		|   Author          |   Description                    						 					|
|---------------------  |------------------ |---------------------------------------------------------------------------|
| 18 Sep 2025    		| Uday Bhasker      | Picking the event desc as it is without any modification as per Mallik 	|
*=======================================================================================================================*
*/
Select
  InvoiceDistributionEO.INVOICE_DIST_ID
  , InvoiceDistributionEO.INVOICE_ID
  , InvoiceDistributionEO.INVOICE_LINE_ID
  , InvoiceDistributionEO.TRANSACTION_ID
  , InvoiceDistributionEO.BILL_TRX_ID
  , InvoiceDistributionEO.INV_LINE_DIST_NUM
  , InvoiceDistributionEO.INV_INCREMENTAL_PERCENTAGE
  , InvoiceDistributionEO.CONTRACT_ID
  , InvoiceDistributionEO.CONTRACT_LINE_ID
  , InvoiceDistributionEO.CONTRACT_CURRENCY_CODE
  , InvoiceDistributionEO.PROJECT_CURRENCY_CODE
  , InvoiceDistributionEO.OUTPUT_TAX_EXEMPT_FLAG
  , InvoiceDistributionEO.OUTPUT_TAX_AMT
  , InvoiceDistributionEO.OBJECT_VERSION_NUMBER
  , InvoiceDistributionEO.CONTRACT_PROJECT_LINKAGE_ID
  , InvoiceDistributionEO.BILL_TRANSACTION_TYPE_CODE
  , TO_CHAR(InvoiceDistributionEO.TRANSACTION_DATE, 'MM-DD-YYYY') as TRANSACTION_DATE
  , InvoiceDistributionEO.TRANSACTION_PROJECT_ID
  , InvoiceDistributionEO.TRANSACTION_TASK_ID
  , InvoiceDistributionEO.TRNS_CURRENCY_CODE
  , InvoiceDistributionEO.CONT_CURR_BILLED_AMT
  , InvoiceDistributionEO.INVOICE_CURR_BILLED_AMT
  , InvoiceDistributionEO.INVOICE_CURR_CREDIT_AMT
  , InvoiceDistributionEO.PROJECT_CURR_BILLED_AMT
  , InvoiceDistributionEO.LEDGER_CURRENCY_CODE
  , InvoiceDistributionEO.LEDGER_CURR_BILLED_AMT
  , InvoiceDistributionEO.TRNS_CURR_BILLED_AMT
  , InvoiceDistributionEO.OUTPUT_TAX_EXMT_CERT_NUMBER
  , InvoiceDistributionEO.INVOICE_CURRENCY_CODE
  , InvoiceDistributionEO.CREDITED_INVOICE_ID
  , InvoiceDistributionEO.CREDITED_INVOICE_LINE_ID
  , InvoiceDistributionEO.INVOICE_DATE
  , InvoiceDistributionEO.CREDITED_DIST_ID
  , InvoiceDistributionEO.CANCELED_FLAG
  , InvoiceDistributionEO.ASSESSABLE_VALUE
  , InvoiceDistributionEO.TRX_BUSINESS_CATEGORY
  , InvoiceDistributionEO.INTENDED_USE
  , InvoiceDistributionEO.PRODUCT_FISC_CLASSIFICATION
  , InvoiceDistributionEO.PRODUCT_CATEGORY
  , InvoiceDistributionEO.PRODUCT_TYPE
  , InvoiceDistributionEO.USER_DEFINED_FISC_CLASS
  , InvoiceDistributionEO.BILLING_TYPE_CODE
  , ContractHeaderPEO.ID AS Cntract_Id
  , ContractHeaderPEO.CONTRACT_NUMBER
  , ContractHeaderPEO.MAJOR_VERSION
  , ContractHeaderPEO.VERSION_TYPE
  , ContractLinePEO.ID AS Cntract_Line_Id
  , ContractLinePEO.LINE_NUMBER
  , TaskStructurePEO.PROJ_ELEMENT_ID
  , TaskStructurePEO.NAME As Evt_Task_Name
  , BillingEventEO.EVENT_ID
  , BillingEventEO.EVENT_NUM
  , BillingEventEO.EVENT_TYPE_ID
  , BillingEventEO.COMPLETION_DATE
  , BillingEventEO.ORGANIZATION_ID
  , BillingEventEO.BILL_HOLD_FLAG
  , BillingEventEO.QUANTITY_BILLED
  , BillingEventEO.UOM_CODE
/*   ,
  CASE
  WHEN
    EventTypePEO.EVENT_TYPE_NAME = 'Discount Onshore'
  THEN
    BillingEventEO.EVENT_DESC
  ELSE
    REGEXP_SUBSTR(BillingEventEO.EVENT_DESC, '[^|]+', 1, 6)
  END AS EVENT_DESC
  ,
  --	   REGEXP_SUBSTR(BillingEventEO.EVENT_DESC, '[^|]+', 1, 6) EVENT_DESC, */
  , BillingEventEO.EVENT_DESC
  , ProjectPEO.PROJECT_ID
  , ProjectPEO.NAME            AS Evt_Project_Name
  , EventTypePEO.EVENT_TYPE_ID AS EVENT_TYPE_ID1
  , EventTypePEO.EVENT_TYPE_NAME
  , ResBreakdownStructurePEO.RBS_ELEMENT_ID
  , ResBreakdownStructurePEO.ALIAS AS Evt_Billing_Resource
  , InvoiceDistributionEO.INVOICE_CURR_CREDIT_PCT
  , ContractLinePEO.MAJOR_VERSION AS MAJOR_VERSION1
  , BillingEventEO.INVOICED_FLAG
  , ContractLinePEO.ITEM_DESCRIPTION
  , InvoiceDistributionEO.CONT_CURR_INV_DATE_TYPE
  , InvoiceDistributionEO.CONT_CURR_INV_EXCHG_DATE
  , InvoiceDistributionEO.CONT_CURR_INV_EXCHG_RATE
  , InvoiceDistributionEO.CONT_CURR_INV_RATE_TYPE
  , InvoiceDistributionEO.LEDGER_CURR_INV_DATE_TYPE
  , InvoiceDistributionEO.LEDGER_CURR_INV_EXCHG_DATE
  , InvoiceDistributionEO.LEDGER_CURR_INV_EXCHG_RATE
  , InvoiceDistributionEO.LEDGER_CURR_INV_RATE_TYPE
  , InvoiceDistributionEO.PROJ_CURR_INV_DATE_TYPE
  , InvoiceDistributionEO.PROJECT_CURR_INV_EXCHG_DATE
  , InvoiceDistributionEO.PROJECT_CURR_INV_EXCHG_RATE
  , InvoiceDistributionEO.PROJECT_CURR_INV_RATE_TYPE
  , 'Billing Line'       Item
From PJB_INV_LINE_DISTS  InvoiceDistributionEO
  , OKC_K_HEADERS_ALL_B  ContractHeaderPEO
  , OKC_K_LINES_VL       ContractLinePEO
  , PJF_PROJ_ELEMENTS_TL TaskStructurePEO
  , PJB_BILLING_EVENTS   BillingEventEO
  , PJF_PROJECTS_ALL_TL  ProjectPEO
  , PJF_EVENT_TYPES_TL   EventTypePEO
  , PJF_RBS_ELEMENTS_VL  ResBreakdownStructurePEO
Where (
    InvoiceDistributionEO.CONTRACT_ID = ContractHeaderPEO.ID)
AND (
    InvoiceDistributionEO.CONTRACT_LINE_ID = ContractLinePEO.ID)
AND (
    InvoiceDistributionEO.TRANSACTION_TASK_ID = TaskStructurePEO.PROJ_ELEMENT_ID(+))
AND (
    TaskStructurePEO.LANGUAGE = USERENV('LANG'))
AND (
    InvoiceDistributionEO.TRANSACTION_ID = BillingEventEO.EVENT_ID)
AND (
    InvoiceDistributionEO.TRANSACTION_PROJECT_ID = ProjectPEO.PROJECT_ID(+))
AND (
    ProjectPEO.LANGUAGE = USERENV('LANG'))
AND (
    InvoiceDistributionEO.TRANSACTION_TYPE_ID = EventTypePEO.EVENT_TYPE_ID)
AND (
    EventTypePEO.LANGUAGE = USERENV('LANG'))
AND (
    InvoiceDistributionEO.RBS_ELEMENT_ID = ResBreakdownStructurePEO.RBS_ELEMENT_ID(+))
AND (
    InvoiceDistributionEO.BILL_TRANSACTION_TYPE_CODE = 'EVT')
AND (
    contractheaderpeo.template_yn = 'N')
AND (
    (
      ContractHeaderPEO.version_type in ('A'
                                         , 'C')
      AND ContractHeaderPEO.sts_code in ('ACTIVE'
                                         , 'EXPIRED'
                                         , 'HOLD'
                                         , 'CLOSED'))
    OR (
      ContractHeaderPEO.version_type ='C'
      and ContractHeaderPEO.sts_code = 'UNDER_AMENDMENT'
      and not exists
      (
        select
          1
        from okc_k_headers_all_b a
        WHERE a.id         =InvoiceDistributionEO.CONTRACT_ID
        and a.version_type = 'A')) )
AND ContractLinePEO.MAJOR_VERSION    = ContractHeaderPEO.MAJOR_VERSION
AND InvoiceDistributionEO.invoice_id = :g_invoice_id
ORDER BY TRANSACTION_DATE ASC