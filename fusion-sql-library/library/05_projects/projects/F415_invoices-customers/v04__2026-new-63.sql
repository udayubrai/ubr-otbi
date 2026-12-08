-- ============================================================
-- REPORT  : Invoices Customers (projects)
-- MODULE  : 05_projects / projects
-- TABLES  : HZ_CUST_ACCOUNTS, HZ_PARTIES, INV_HEADERS, OKC_K_HEADERS_ALL_B, PER_PERSON_NAMES_F, PJB_BILLING_EVENTS, PJB_INV_LINE_DISTS, PJB_INVOICE_HEADERS, PJC_EXP_ITEMS_ALL, PJF_EVENT_TYPES_TL, PJF_EXP_TYPES_B, PJF_PROJECTS_ALL_VL
-- PARAMS  : :P_CONTRACT_NAME, :P_CUSTOMER_NAME, :P_FROM_TRX_DATE, :P_PROJECT_NUMBER, :P_TO_TRX_DATE
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/new 63.sql (last saved 2026-11-13)
-- FAMILY  : F415 (variant)
-- TAGS    : invoices, customers
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
/*
*===========================================================================================================*
|                   			Sales Detail at Invoice Line Level Report                        	 		|
|-----------------------------------------------------------------------------------------------------------|
|                           		MODIFICATION LOG                                         		 		|
|-----------------------------------------------------------------------------------------------------------|
|   Date         		|   Author          |   Description                    						 		|
|---------------------  |------------------ |---------------------------------------------------------------|
| 11 Aug 2025    		| Uday Bhasker      | Creation of the report as per the initial discussion			|
| 29 Aug 2025			| Uday Bhasker      | Added logic for conversion event to get the value from DESC   |
*===========================================================================================================*
*/
With Inv_Headers AS
     (
       SELECT
         partypeo.party_name AS Customer_Name
         , contractheaderpeo.contract_number AS Contract_Number
         , invoiceheadereo.Invoice_id AS Invoice_id
         , invoiceheadereo.ra_invoice_number AS invoice_number
         , invoiceheadereo.invoice_date AS invoice_date
       FROM pjb_invoice_headers invoiceheadereo
         , hz_parties partypeo
         , hz_cust_accounts customeraccountpeo
         , okc_k_headers_all_b contractheaderpeo
       WHERE 1 =1
       AND customeraccountpeo.party_id = partypeo.party_id
       AND invoiceheadereo.bill_to_cust_acct_id = customeraccountpeo.cust_account_id
       AND invoiceheadereo.contract_id = contractheaderpeo.id
       AND (
           (
             ContractHeaderPEO.version_type in ('A'
                                                , 'C')
             AND ContractHeaderPEO.sts_code in ('ACTIVE'
                                                , 'EXPIRED'
                                                , 'HOLD'
                                                , 'CLOSED') )
           OR (
             ContractHeaderPEO.version_type ='C'
             and ContractHeaderPEO.sts_code = 'UNDER_AMENDMENT'
             and not exists
             (
               select
                 1
               from okc_k_headers_all_b a
               WHERE a.id =ContractHeaderPEO.ID
               and a.version_type = 'A' ))
           ----
         )
       ----------
     )
SELECT
  *
FROM (
    SELECT
      INV_HD.Customer_Name AS Customer_Name
      , INV_HD.Contract_Number AS Contract_Number
      , PJF_PROJ.Segment1 AS Project_Number
      , Invdist.Bill_Transaction_Type_Code AS Transaction_Type
      , INV_HD.invoice_Date AS Transaction_Date
      , INV_HD.invoice_number AS Transaction_Number
      , Ppf.Display_Name AS Resource_Name
      , nvl(types_b.ATTRIBUTE7,9999999) AS Item_Project_Role
      , PJF_PROJ.Name AS Project_Name
      , PJF_PROJ.Description AS Project_Desc
      , SUM(INV_BILLED_QUANTITY)*INVDIST.BILL_RATE AS Inv_Amount
      , INVDIST.BILL_RATE AS Rate
      , SUM(INV_BILLED_QUANTITY) AS Inv_Billed_Quantity
      , INVDIST.Invoice_id
      , INVDIST.INV_LINE_DIST_NUM
      , INVDIST.INVOICE_LINE_ID
      , INVDIST.transaction_id
    FROM PJB_INV_LINE_DISTS INVDIST
      -- , pjb_billing_events pjb
      -- , pjf_event_types_tl pje
      , PJF_PROJECTS_ALL_VL PJF_PROJ
      , PJC_EXP_ITEMS_ALL EXPITEM
      , PJF_EXP_TYPES_B types_b
      , PER_PERSON_NAMES_F PPF
      , INV_HEADERS INV_HD
    WHERE 1 = 1
    AND INVDIST.Transaction_Project_Id = Pjf_Proj.Project_Id
    AND PPF.Name_Type = 'GLOBAL'
    AND EXPITEM.INCURRED_BY_PERSON_ID = Ppf.Person_Id
    AND INVDIST.transaction_id = EXPITEM.expenditure_item_id
      -- AND INVDIST.transaction_id = pjb.event_id (+)
      -- AND pjb.event_type_id = pje.event_type_id (+)
      -- AND pje.language(+) = 'US'
    AND INVDIST.Invoice_id = INV_HD.Invoice_id
    AND INVDIST.transaction_type_id = types_b.expenditure_type_id
    AND UPPER(INV_DISTRIBUTION_TYPE_CODE) = 'STANDARD'
      -- AND Invdist.Transaction_Id            = '64880'
    AND (
        INV_HD.Customer_Name IN (:P_Customer_Name )
        OR COALESCE(:P_Customer_Name, NULL) IS NULL )
    AND (
        INV_HD.Contract_Number IN (:P_Contract_Name )
        OR COALESCE(:P_Contract_Name, NULL) IS NULL )
    AND (
        PJF_PROJ.Segment1 IN (:P_Project_Number )
        OR COALESCE(:P_Project_Number, NULL) IS NULL )
    AND trunc(Invdist.Transaction_Date ) between nvl(:P_from_trx_date,trunc(Invdist.Transaction_Date )) and nvl(:P_to_trx_date,trunc(Invdist.Transaction_Date ))
      -- AND PJF_PROJ.Segment1=''
      -- AND INV_HD.Contract_Number='Good Food AMS Sup'
      -- AND INVDIST.INVOICE_LINE_ID=100000009999788
    GROUP BY INV_HD.Customer_Name
      , INV_HD.Contract_Number
      , PJF_PROJ.Segment1
      , Invdist.Bill_Transaction_Type_Code
      , INV_HD.invoice_Date
      , INV_HD.invoice_number
      , Ppf.Display_Name
      , nvl(types_b.ATTRIBUTE7,9999999)
      , PJF_PROJ.Name
      , PJF_PROJ.Description
      , INVDIST.Invoice_id
      , INVDIST.BILL_RATE
      -- , PJE.EVENT_TYPE_NAME
      -- , PJB.EVENT_DESC
      , INVDIST.INV_LINE_DIST_NUM
      , INVDIST.INVOICE_LINE_ID
      , INVDIST.transaction_id
    
    UNION ALL
    
    SELECT
      INV_HD.Customer_Name AS Customer_Name
      , INV_HD.Contract_Number AS Contract_Number
      , PJF_PROJ.Segment1 AS Project_Number
      , Invdist.Bill_Transaction_Type_Code AS Transaction_Type
      , INV_HD.invoice_Date AS Transaction_Date
      , INV_HD.invoice_number AS Transaction_Number
      , NULL AS Resource_Name
      , nvl(types_b.ATTRIBUTE7,9999999) AS Item_Project_Role
      , PJF_PROJ.Name AS Project_Name
      , PJF_PROJ.Description AS Project_Desc
      , TO_NUMBER(TRIM(regexp_substr(PJB.EVENT_DESC, '[^|]+', 1, 8)))* TO_NUMBER(TRIM(regexp_substr(PJB.EVENT_DESC, '[^|]+', 1, 9))) AS Inv_Amount
      , TO_NUMBER(TRIM(regexp_substr(PJB.EVENT_DESC, '[^|]+', 1, 8))) AS Rate
      , TO_NUMBER(TRIM(regexp_substr(PJB.EVENT_DESC, '[^|]+', 1, 9))) AS Inv_Billed_Quantity
      , INVDIST.Invoice_id
      , INVDIST.INV_LINE_DIST_NUM
      , INVDIST.INVOICE_LINE_ID
      , INVDIST.transaction_id
    FROM PJB_INV_LINE_DISTS INVDIST
      , pjb_billing_events pjb
      , pjf_event_types_tl pje
      , PJF_PROJECTS_ALL_VL PJF_PROJ
      -- , PJC_EXP_ITEMS_ALL EXPITEM
      , PJF_EXP_TYPES_B types_b
      -- , PER_PERSON_NAMES_F PPF
      , INV_HEADERS INV_HD
    WHERE 1 = 1
    AND INVDIST.Transaction_Project_Id = Pjf_Proj.Project_Id
      -- AND PPF.Name_Type (+) = 'GLOBAL'
      -- AND EXPITEM.INCURRED_BY_PERSON_ID = Ppf.Person_Id(+)
      -- AND INVDIST.transaction_id = EXPITEM.expenditure_item_id(+)
    AND INVDIST.transaction_id = pjb.event_id 
    AND pjb.event_type_id = pje.event_type_id 
    AND pje.language = 'US'
    AND INVDIST.Invoice_id = INV_HD.Invoice_id
    AND INVDIST.transaction_type_id = types_b.expenditure_type_id(+)
    AND UPPER(INV_DISTRIBUTION_TYPE_CODE) = 'STANDARD'
    -- AND UPPER(PJE.EVENT_TYPE_NAME) IN ('CONVERSION-REVENUE'
                                       -- , 'CONVERSION-LABOR')
      -- AND Invdist.Transaction_Id            = '64880'
    AND (
        INV_HD.Customer_Name IN (:P_Customer_Name )
        OR COALESCE(:P_Customer_Name, NULL) IS NULL )
    AND (
        INV_HD.Contract_Number IN (:P_Contract_Name )
        OR COALESCE(:P_Contract_Name, NULL) IS NULL )
    AND (
        PJF_PROJ.Segment1 IN (:P_Project_Number )
        OR COALESCE(:P_Project_Number, NULL) IS NULL )
    AND trunc(Invdist.Transaction_Date ) between nvl(:P_from_trx_date,trunc(Invdist.Transaction_Date )) and nvl(:P_to_trx_date,trunc(Invdist.Transaction_Date ))
      -- AND PJF_PROJ.Segment1=''
      AND INV_HD.Contract_Number='Aero P2 Imp '
      -- AND INVDIST.INVOICE_LINE_ID=100000009999788
    GROUP BY INV_HD.Customer_Name
      , INV_HD.Contract_Number
      , PJF_PROJ.Segment1
      , Invdist.Bill_Transaction_Type_Code
      , INV_HD.invoice_Date
      , INV_HD.invoice_number
      -- , Ppf.Display_Name
      , nvl(types_b.ATTRIBUTE7,9999999)
      , PJF_PROJ.Name
      , PJF_PROJ.Description
      , INVDIST.Invoice_id
      , INVDIST.BILL_RATE
      , PJE.EVENT_TYPE_NAME
      , PJB.EVENT_DESC
      , INVDIST.INV_LINE_DIST_NUM
      , INVDIST.INVOICE_LINE_ID
      , INVDIST.transaction_id )
WHERE 1=1
AND Transaction_Number IS NOT NULL
ORDER BY Invoice_id
  , INVOICE_LINE_ID