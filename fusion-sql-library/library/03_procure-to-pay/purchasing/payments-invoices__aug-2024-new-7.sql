-- ============================================================
-- REPORT  : Payments Invoices (purchasing)
-- MODULE  : 03_procure-to-pay / purchasing
-- TABLES  : AP_HOLDS_ALL, AP_INVOICE_LINES_ALL, AP_INVOICES_ALL, AP_PAYMENT_SCHEDULES_ALL, AP_TERMS_VL, EGP_CATEGORIES_VL, EGP_SYSTEM_ITEMS_VL, GL_CODE_COMBINATIONS, HZ_PARTIES, PER_ALL_PEOPLE_F, PER_PERSON_NAMES_F_V, PO_DETAILS, PO_DISTRIBUTIONS_ALL, PO_HEADERS_ALL, PO_LINE_LOCATIONS_ALL, PO_LINES_ALL, POR_REQ_DISTRIBUTIONS_ALL, POR_REQUISITION_HEADERS_ALL, POR_REQUISITION_LINES_ALL, POZ_SUPPLIER_SITES_ALL_M, POZ_SUPPLIERS_V
-- PARAMS  : :P_BU, :P_PO_NUMBER, :P_REQUISITION, :P_VENDOR_NAME, :P_VENDOR_NUMBER
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : Aug 2024/new 7.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : payments, invoices
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
/*
**************************************************************************
ReportName/DataModelName: Unpaid PO's Report
DataSetName: Main
Purpose: Unpaid PO's Report
************************************************************************
Change History:
************************************************************************
** Ver   Date           Author              Description
** --   --------        ------------       -------------------------------
** 1    05/02/2024      K.Shivani           Initial Version
**************************************************************************
*/
WITH COA AS
  (
    SELECT
      -- qb_name(CodeCombinationPVO)
      CodeCombination.ACCOUNT_TYPE
      , CodeCombination.CHART_OF_ACCOUNTS_ID
      , CodeCombination.CODE_COMBINATION_ID
      , (FND_FLEX_XML_PUBLISHER_APIS.PROCESS_KFF_COMBINATION_1('FLEXFIELD','GL','GL#',CodeCombination.CHART_OF_ACCOUNTS_ID,NULL,CodeCombination.CODE_COMBINATION_ID,'ALL','Y','VALUE')) AS CONCATENATED_SEG
    FROM
      GL_CODE_COMBINATIONS CodeCombination )
  ,INVOICE AS
  (
  select
  INVOICE_NUMBER
  ,VOUCHER_NUM
  ,PAYMENT_STATUS
  ,VENDOR_NUMBER
  ,VENDOR_NAME
  ,PO_HEADER_ID
  ,PO_LINE_ID
  ,PO_LINE_LOCATION_ID
  ,VENDOR_SITE
  ,EMAIL_ADDRESS
  ,INVOICE_DATE
  ,INVOICE_AMOUNT
  ,Billed_date
  ,DUE_DATE
  ,AMOUNT_PAID
  ,Unpaid_amount
  ,APPROVAL_STATUS
  ,paid_status
  ,Validation_status
  ,Invoice_Line_Amount
  ,VAT_AMOUNT
  ,(Invoice_Line_Amount+VAT_AMOUNT) Total_invoice_line_amount
  from(
    SELECT
      AIA.INVOICE_NUM                     AS INVOICE_NUMBER
      ,AIA.DOC_SEQUENCE_VALUE             AS VOUCHER_NUM
      ,AIA.PAYMENT_STATUS_FLAG            AS PAYMENT_STATUS
      ,PSV.SEGMENT1                       AS VENDOR_NUMBER
      ,NVL(PSV.vendor_name, hp.party_name)AS VENDOR_NAME
      ,AIA.PO_HEADER_ID
      ,AILA.PO_LINE_ID
      ,AILA.PO_LINE_LOCATION_ID
	  ,pssm.vendor_site_code  AS VENDOR_SITE
	  ,pssm.EMAIL_ADDRESS  AS EMAIL_ADDRESS
	  ,AIA.INVOICE_DATE	 
	  ,AIA.INVOICE_AMOUNT
	  ,AIA.CREATION_DATE Billed_date
      ,APSA.DUE_DATE
      ,nvl(aia.AMOUNT_PAID,0) AMOUNT_PAID
	  ,nvl(apsa.AMOUNT_REMAINING,0) Unpaid_amount
	  ,aia.APPROVAL_STATUS
	  , CASE apsa.payment_status_flag
			            WHEN 'Y' THEN 'Fully Paid'
			            WHEN 'P' THEN 'Partially Paid'
			            WHEN 'N' THEN 'Unpaid'
	                    END paid_status
	  ,Decode( ap_invoices_pkg.Get_approval_status(aia.invoice_id, aia.invoice_amount, aia.payment_status_flag, aia.invoice_type_lookup_code)
                                  , 'NEVER APPROVED', 'Never Validated'
          , 'NEEDS REAPPROVAL'    , 'Needs Revalidation'
            , 'FULL'              , 'Fully Applied'
              , 'CANCELLED'       , 'Cancelled'
                , 'UNAPPROVED'    , 'Unvalidated'
                  , 'UNPAID'      , 'Unpaid'
                    , 'AVAILABLE' , 'Available'
                      , 'APPROVED', 'Validated'
                        , ap_invoices_pkg.Get_approval_status(aia.invoice_id, aia.invoice_amount, aia.payment_status_flag, aia.invoice_type_lookup_code)) Validation_status
						,aila.AMOUNT Invoice_Line_Amount
						,nvl(
      (
        SELECT
          sum(AILA1.AMOUNT)
        FROM
          AP_INVOICE_LINES_ALL AILA1
        WHERE
          AILA1.INVOICE_ID              =aia.INVOICE_ID
        AND AILA1.LINE_TYPE_LOOKUP_CODE ='TAX'
        AND AILA1.PREPAY_INVOICE_ID IS NULL ),0)VAT_AMOUNT
						
    FROM
      AP_INVOICES_ALL AIA
      , AP_INVOICE_LINES_ALL AILA
      ,POZ_SUPPLIERS_V PSV
      ,hz_parties hp
	  ,POZ_SUPPLIER_SITES_ALL_M PSSM
	  ,ap_payment_schedules_all APSA
    WHERE
      1                =1
    and AIA.INVOICE_ID = AILA.INVOICE_ID
    AND AIA.VENDOR_ID  = PSV.VENDOR_ID(+)
    AND AIA.party_id   = HP.party_id
	AND PSSM.VENDOR_SITE_ID = AIA.VENDOR_SITE_ID
	AND apsa.invoice_id = aia.invoice_id
	and AILA.LINE_TYPE_LOOKUP_CODE ='ITEM'
    AND NOT EXISTS
      (
        SELECT
          1
        FROM
          AP_HOLDS_ALL AHA
        WHERE
          AHA.INVOICE_ID= AIA.INVOICE_ID ) ))
  ,PO_DETAILS AS
  (
    SELECT
      PHA.SEGMENT1                                                          AS PO_NUMBER
      ,PLA.LINE_NUM                                                          AS PO_Line_NUMBER
      ,PHA.CREATED_BY                                                       AS CREATED_BY
      ,PLA.QUANTITY                                                         AS QUANTITY_ORDERED
      ,PLA.UNIT_PRICE                                                       AS UNIT_PRICE
      ,PLA.UOM_CODE                                                       AS UNIT_OF_MEASURE
      ,COA.CONCATENATED_SEG                                                 AS PO_CHARGE_ACCOUNT
      ,SUM(PDA.RECOVERABLE_TAX     +PDA.NONRECOVERABLE_TAX)                     AS TAX
      ,nvl(SUM((PDA.RECOVERABLE_TAX+PDA.NONRECOVERABLE_TAX)+(PLA.UNIT_PRICE)),0)AS P_TAX
      ,PLLA.NEED_BY_DATE                                                        AS NEED_BY_DATE
      ,PLLA.QUANTITY_CANCELLED                                                  AS QUANTITY_CANCELLED
      ,PLLA.QUANTITY_BILLED                                                     AS QUANTITY_BILLED
      ,PDA.QUANTITY_DELIVERED                                                   AS QUANTITY_DELIVERED
      -- , PDA.RECOVERABLE_TAX    AS RECOVERABLE_TAX
      -- , PDA.NONRECOVERABLE_TAX AS NONRECOVERABLE_TAX
      ,INV.INVOICE_NUMBER
      ,INV.VOUCHER_NUM
      ,INV.PAYMENT_STATUS
      ,INV.VENDOR_NUMBER
      ,INV.VENDOR_NAME
     
      -- ,PDA.PO_DISTRIBUTION_ID
      ,PHA.PO_HEADER_ID
      ,PLA.PO_LINE_ID
      ,PLA.LINE_STATUS CLOSED_CODE
      -- ,PLLA.LINE_LOCATION_ID
      -- ,Case when PLLA.DESTINATION_TYPE_CODE ='EXPENSE' THEN
	  -- NVL(PLLA.AMOUNT,0)
	  -- ELSE
	 -- (nvl(PLA.QUANTITY,0) *PLA.UNIT_PRICE)
      -- END 	  Ordered
	  ,nvl((nvl(PLA.QUANTITY,0) *PLA.UNIT_PRICE),NVL(PLLA.AMOUNT,0))Ordered
      ,(nvl(PLLA.QUANTITY_CANCELLED,0) *PLA.UNIT_PRICE) CANCELLED_VALUE
      ,(nvl(PDA.QUANTITY_DELIVERED,0)  *PLA.UNIT_PRICE) DELIVERED_VALUE
      ,ITEM.ITEM_NUMBER ITEM_NUMBER
      -- ,pla.ITEM_DESCRIPTION DESCRIPTION
	  ,REPLACE(REPLACE(NVL(ITEM.description,pla.item_description),CHR(13),''),CHR(10),'')DESCRIPTION
	  ,INV.VENDOR_SITE
	  ,Category.CATEGORY_NAME CATEGORY_NAME
	  ,INV.INVOICE_DATE	 
	  -- ,INV.INVOICE_AMOUNT
	  ,plla.AMOUNT_BILLED INVOICE_AMOUNT
      ,INV.DUE_DATE
      ,INV.EMAIL_ADDRESS
      ,INV.Billed_date
	  ,PaymentTermsHeader.NAME Payment_term_name
	   ,INV.AMOUNT_PAID
      ,INV.Unpaid_amount
      ,INV.APPROVAL_STATUS
      ,INV.paid_status
      ,INV.Validation_status
	  ,PHA.DOCUMENT_STATUS PO_HEADER_STATUS
	  ,inv.Invoice_Line_Amount
	  ,inv.VAT_AMOUNT
	  ,plla.SHIPMENT_NUM schedule_number
	  ,PHA.ATTRIBUTE8 LEGACY_PO_NUMBER
	  ,inv.Total_invoice_line_amount
	  ,PDA.REQ_DISTRIBUTION_ID
    FROM
      PO_HEADERS_ALL PHA
      ,PO_LINES_ALL PLA
      ,PO_LINE_LOCATIONS_ALL PLLA
      ,PO_DISTRIBUTIONS_ALL PDA
      ,COA
      ,INVOICE INV
      ,EGP_SYSTEM_ITEMS_VL ITEM
      -- ,PO_SYSTEM_PARAMETERS_ALL POS
	  ,EGP_CATEGORIES_VL category
	  ,AP_TERMS_VL PaymentTermsHeader
    WHERE
      PHA.PO_HEADER_ID         =PLA.PO_HEADER_ID
    AND PLA.PO_LINE_ID         =PLLA.PO_LINE_ID
    AND PLLA.LINE_LOCATION_ID  =PDA.LINE_LOCATION_ID
    and PDA.code_combination_id=COA.code_combination_id
      -- AND PHA.SEGMENT1           ='PO-IFI-100062'
      -- AND PHA.PO_HEADER_ID=INV.PO_HEADER_ID(+)
    -- AND PLA.PO_LINE_ID            =INV.PO_LINE_ID
	AND PLlA.line_location_id            =INV.PO_LINE_LOCATION_ID
   -- AND UPPER(PLA.LINE_STATUS)    ='CLOSED'
    AND ITEM.INVENTORY_ITEM_ID(+) = PLA.ITEM_ID
    AND ITEM.ORGANIZATION_ID(  +) = PLLA.SHIP_TO_ORGANIZATION_ID
	AND pla.CATEGORY_ID = Category.CATEGORY_ID(+)
	AND PHA.TERMS_ID = PaymentTermsHeader.TERM_ID(+)
	and PHA.prc_bu_id = nvl(:P_BU,PHA.prc_bu_id)
    GROUP BY
      PHA.SEGMENT1
	  ,PLA.LINE_NUM
      ,PHA.CREATED_BY
      ,PLA.QUANTITY
      ,PLA.UNIT_PRICE
	  ,PLA.UOM_CODE 
      ,COA.CONCATENATED_SEG
      ,PLLA.NEED_BY_DATE
      ,PLLA.QUANTITY_CANCELLED
      ,PLLA.QUANTITY_BILLED
      ,PDA.QUANTITY_DELIVERED
      ,INV.INVOICE_NUMBER
      ,INV.VOUCHER_NUM
      ,INV.PAYMENT_STATUS
      ,INV.VENDOR_NUMBER
      ,INV.VENDOR_NAME
      -- ,PDA.PO_DISTRIBUTION_ID
      ,PHA.PO_HEADER_ID
      ,PLA.PO_LINE_ID
      ,PLA.LINE_STATUS
      ,ITEM.ITEM_NUMBER
	  ,REPLACE(REPLACE(NVL(ITEM.description,pla.item_description),CHR(13),''),CHR(10),'')
      -- ,pla.ITEM_DESCRIPTION
	  ,INV.VENDOR_SITE
	  ,Category.CATEGORY_NAME
	  ,INV.INVOICE_DATE	 
	  -- ,INV.INVOICE_AMOUNT
	  ,plla.AMOUNT_BILLED 
      ,INV.DUE_DATE
      ,INV.EMAIL_ADDRESS
      ,INV.Billed_date
	  ,PaymentTermsHeader.NAME
	   ,PLLA.DESTINATION_TYPE_CODE
	   ,PLLA.AMOUNT
	  ,INV.AMOUNT_PAID
      ,INV.Unpaid_amount
      ,INV.APPROVAL_STATUS
      ,INV.paid_status
      ,INV.Validation_status
	  ,PHA.DOCUMENT_STATUS
	   ,inv.Invoice_Line_Amount
	  ,inv.VAT_AMOUNT
	  ,plla.SHIPMENT_NUM 
	  ,PHA.ATTRIBUTE8 
	  ,inv.Total_invoice_line_amount
	  ,PDA.REQ_DISTRIBUTION_ID
    -- ,PLLA.LINE_LOCATION_ID
  )
  -- SELECT * FROM PO_DETAILS WHERE PO_NUMBER='PO-IFI-100098'
  ,REQUISITION AS
  (
    SELECT
      PRHA.REQUISITION_NUMBER AS PR_NUMBER
      ,PRHA.APPROVED_DATE     AS APPROVED_DATE
      ,PRLA.QUANTITY          AS REQUESTION_QUANTITY
      ,PRLA.LINE_NUMBER       AS PR_LINE_NUMBER
      ,ppfv.FULL_NAME         AS PREPARER
      -- ,PRLA.UOM_CODE          AS UNIT_OF_MEASURE
      -- ,ITEM.ITEM_NUMBER       AS ITEM
      -- ,PRLA.ITEM_DESCRIPTION  AS DESCRIPTION
      ,PRLA.PO_HEADER_ID
      ,PRLA.PO_LINE_ID
      ,PRDA.DISTRIBUTION_ID
    FROM
      POR_REQUISITION_HEADERS_ALL PRHA
      ,POR_REQUISITION_LINES_ALL PRLA
      ,POR_REQ_DISTRIBUTIONS_ALL PRDA
      ,PER_PERSON_NAMES_F_V ppfv
      , PER_ALL_PEOPLE_F papf
    WHERE
      1                            =1
    AND PRLA.REQUISITION_HEADER_ID = PRHA.REQUISITION_HEADER_ID
    AND PRLA.REQUISITION_LINE_ID   = PRDA.REQUISITION_LINE_ID
    AND ppfv.PERSON_ID             = papf.PERSON_ID
    AND PRHA.PREPARER_ID           = papf.PERSON_ID(+) )
SELECT
  REQ.PR_NUMBER            AS PR_NUMBER
  ,REQ.APPROVED_DATE       AS APPROVED_DATE
  ,REQ.REQUESTION_QUANTITY AS REQUESTION_QUANTITY
  ,REQ.PR_LINE_NUMBER      AS PR_LINE_NUMBER
  ,PO.UNIT_OF_MEASURE     AS UNIT_OF_MEASURE
  ,PO.PO_NUMBER
  ,PO.CREATED_BY
  ,PO.QUANTITY_ORDERED
  ,PO.UNIT_PRICE
  ,PO.PO_CHARGE_ACCOUNT
  ,PO.TAX
  ,PO.P_TAX
  ,PO.NEED_BY_DATE
  ,PO.QUANTITY_CANCELLED
  ,PO.QUANTITY_BILLED
  ,PO.QUANTITY_DELIVERED
  ,PO.INVOICE_NUMBER
  ,PO.VOUCHER_NUM
  ,PO.PAYMENT_STATUS
  ,PO.VENDOR_NUMBER
  ,PO.VENDOR_NAME
  ,PO.ITEM_NUMBER
  ,PO.DESCRIPTION
  ,REQ.PREPARER        AS PREPARER
  ,PO.CANCELLED_VALUE  AS CANCELLED_VALUE
  ,PO.DELIVERED_VALUE  AS DELIVERED_VALUE
  ,NULL                AS AUTHORIZATION_STATUS
  ,PO.CLOSED_CODE      AS CLOSED_CODE
  ,PO.Ordered          AS Ordered
  ,(PO.Ordered+PO.TAX) AS TOTAL
  ,PO.CATEGORY_NAME
  ,PO.VENDOR_SITE
  ,PO.INVOICE_DATE	 
	  ,PO.INVOICE_AMOUNT 
      ,PO.DUE_DATE
      ,PO.EMAIL_ADDRESS
      ,PO.Payment_term_name
      ,PO.Billed_date
	  ,po.AMOUNT_PAID
	  ,po.Unpaid_amount
	  ,po.APPROVAL_STATUS
	  ,po.paid_status
	  ,po.Validation_status
	  ,po.PO_Line_NUMBER
	  ,po.PO_HEADER_STATUS
	  ,po.Invoice_Line_Amount
	  ,po.VAT_AMOUNT
	  ,po.schedule_number
	  ,po.LEGACY_PO_NUMBER
	  ,po.Total_invoice_line_amount
FROM
  REQUISITION REQ
  ,PO_DETAILS PO
WHERE
  1 =1
  -- AND PRHA.REQUISITION_NUMBER          ='PR-IFI-100171'
-- AND REQ.PO_HEADER_ID (+) =PO.PO_HEADER_ID
-- AND REQ.PO_LINE_ID (  +) =PO.PO_LINE_ID
and	REQ.DISTRIBUTION_ID(+)=PO.REQ_DISTRIBUTION_ID
and PO.PAYMENT_STATUS!='Y'
  -- and PO.INVOICE_NUMBER='TEST-100084'
AND (
    REQ.PR_NUMBER IN (:P_Requisition)
  OR COALESCE(:P_Requisition, NULL) IS NULL )
AND (
    PO.PO_NUMBER IN (:P_PO_NUMBER)
  OR COALESCE(:P_PO_NUMBER, NULL) IS NULL )
AND (
    PO.VENDOR_NUMBER IN (:P_VENDOR_NUMBER)
  OR COALESCE(:P_VENDOR_NUMBER, NULL) IS NULL )
AND (
    PO.VENDOR_NAME IN (:P_VENDOR_NAME)
  OR COALESCE(:P_VENDOR_NAME, NULL) IS NULL )
  order by
  REQ.PR_NUMBER  
  ,REQ.PR_LINE_NUMBER 
  ,PO.PO_NUMBER
  ,po.PO_Line_NUMBER
  ,po.schedule_number