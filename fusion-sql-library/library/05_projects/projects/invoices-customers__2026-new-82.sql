-- ============================================================
-- REPORT  : Invoices Customers (projects)
-- MODULE  : 05_projects / projects
-- TABLES  : HZ_CUST_ACCOUNTS, HZ_PARTIES, INV_BILLED_QUANTITY, INV_HEADERS, INV_LINE_DIST_NUM, OKC_K_HEADERS_ALL_B, PER_PERSON_NAMES_F, PJB_INV_LINE_DISTS, PJB_INVOICE_HEADERS, PJC_EXP_ITEMS_ALL, PJF_PROJECTS_ALL_VL
-- PARAMS  : :P_CONTRACT_NAME, :P_CUSTOMER_NAME, :P_PROJECT_NUMBER
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/new 82.sql (last saved 2026-11-13)
-- FAMILY  : none (single query)
-- TAGS    : invoices, customers
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
With Inv_Headers AS
     (
       SELECT
         partypeo.party_name                 AS Customer_Name
         , contractheaderpeo.contract_number AS Contract_Number
         , invoiceheadereo.Invoice_id        AS Invoice_id
         , invoiceheadereo.ra_invoice_number AS invoice_number
         , invoiceheadereo.invoice_date      AS invoice_date
         , invoiceheadereo.INVOICE_NUM       AS INVOICE_NUM
       FROM pjb_invoice_headers              invoiceheadereo
         , hz_parties                        partypeo
         , hz_cust_accounts                  customeraccountpeo
         , okc_k_headers_all_b               contractheaderpeo
       WHERE 1 =1
	   -- AND invoiceheadereo.INVOICE_NUM='5'
       AND invoiceheadereo.ra_invoice_number IS NOT NULL
       AND invoiceheadereo.INVOICE_STATUS_CODE IN ('RELEASED'
                                                   , 'ACCEPTED')
       AND customeraccountpeo.party_id          = partypeo.party_id
       AND invoiceheadereo.bill_to_cust_acct_id = customeraccountpeo.cust_account_id
       AND invoiceheadereo.contract_id          = contractheaderpeo.id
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
               WHERE a.id         =ContractHeaderPEO.ID
               and a.version_type = 'A' ))
           ----
         )
       AND (
           partypeo.party_name IN (:P_Customer_Name )
           OR COALESCE(:P_Customer_Name, NULL) IS NULL )
       AND (
           TRIM(contractheaderpeo.Contract_Number) IN (:P_Contract_Name )
           OR COALESCE(:P_Contract_Name, NULL) IS NULL )
       ----------
     )
SELECT
  *
FROM (
    SELECT
      -- INV_HD.Customer_Name                 AS Customer_Name
      -- , INV_HD.Contract_Number             AS Contract_Number
      PJF_PROJ.Segment1                    AS Project_Number
      , Invdist.Bill_Transaction_Type_Code AS Transaction_Type
      , INV_HD.invoice_Date                AS Transaction_Date
      , INV_HD.invoice_number              AS Transaction_Number
      , INV_HD.INVOICE_NUM              AS INVOICE_NUM
      , Ppf.Display_Name                   AS Resource_Name
      -- , nvl(types_b.ATTRIBUTE7,9999999)    AS Item_Project_Role
      , PJF_PROJ.Name          AS Project_Name
      , PJF_PROJ.Description   AS Project_Desc
      , INVDIST.transaction_id AS EVENT_NUM
      , INVDIST.Invoice_id
      , INVDIST.INV_LINE_DIST_NUM
      , INVDIST.INVOICE_LINE_ID
      , INVDIST.transaction_id
      -- , SUM(INVDIST.INV_BILLED_QUANTITY)*INVDIST.BILL_RATE AS Inv_Amount
      -- , SUM(INVDIST.INV_BILLED_QUANTITY)           AS Inv_Billed_Quantity
      , INVDIST.BILL_RATE                  AS Rate
      , INVDIST.INV_BILLED_QUANTITY                       AS Inv_Billed_Quantity
      , NVL(INVDIST.INV_BILLED_QUANTITY*INVDIST.BILL_RATE,INVOICE_CURR_BILLED_AMT) AS Inv_Amount
      ----
    FROM PJB_INV_LINE_DISTS INVDIST
      , PJF_PROJECTS_ALL_VL PJF_PROJ
      , PJC_EXP_ITEMS_ALL   EXPITEM
      -- , PJF_EXP_TYPES_B     types_b
      , PER_PERSON_NAMES_F  PPF
      , INV_HEADERS         INV_HD
    WHERE 1                            = 1
    AND INVDIST.Transaction_Project_Id = Pjf_Proj.Project_Id
      AND PPF.Name_Type                  = 'GLOBAL'
      AND EXPITEM.INCURRED_BY_PERSON_ID  = Ppf.Person_Id
    AND INVDIST.transaction_id = EXPITEM.expenditure_item_id
      AND INVDIST.Invoice_id             = INV_HD.Invoice_id
      -- AND INVDIST.transaction_type_id    = types_b.expenditure_type_id(+)
      -- AND UPPER(INV_DISTRIBUTION_TYPE_CODE) = 'STANDARD'
    AND (
        PJF_PROJ.Segment1 IN (:P_Project_Number )
        OR COALESCE(:P_Project_Number, NULL) IS NULL )
    -- AND trunc(INV_HD.invoice_Date ) between nvl(:P_from_trx_date,trunc(INV_HD.invoice_Date )) and nvl(:P_to_trx_date,trunc(INV_HD.invoice_Date ))
 )