-- ============================================================
-- REPORT  : Requisitions Shipments (purchasing)
-- MODULE  : 03_procure-to-pay / purchasing
-- TABLES  : AP_INVOICES_ALL, EGP_SYSTEM_ITEMS_B, GL_CODE_COMBINATIONS, HZ_PARTIES, PER_ALL_PEOPLE_F, PER_PERSON_NAMES_F_V, PO_DETAILS, PO_DISTRIBUTIONS_ALL, PO_HEADERS_ALL, PO_LINE_LOCATIONS_ALL, PO_LINES_ALL, POR_REQ_DISTRIBUTIONS_ALL, POR_REQUISITION_HEADERS_ALL, POR_REQUISITION_LINES_ALL, POZ_SUPPLIERS_V
-- PARAMS  : :P_PO_NUMBER, :P_REQUISITION, :P_VENDOR_NAME, :P_VENDOR_NUMBER
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 477.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : requisitions, shipments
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
    SELECT
      AIA.INVOICE_NUM                     AS INVOICE_NUMBER
      ,AIA.DOC_SEQUENCE_VALUE             AS VOUCHER_NUM
      ,AIA.PAYMENT_STATUS_FLAG            AS PAYMENT_STATUS
      ,PSV.SEGMENT1                       AS VENDOR_NUMBER
      ,NVL(PSV.vendor_name, hp.party_name)AS VENDOR_NAME
      ,AIA.PO_HEADER_ID
    FROM
      AP_INVOICES_ALL AIA
      ,POZ_SUPPLIERS_V PSV
      ,hz_parties hp
    WHERE
      1               =1
    AND AIA.VENDOR_ID = PSV.VENDOR_ID(+)
    AND AIA.party_id  = HP.party_id )
  ,PO_DETAILS AS
  (
    SELECT
      PHA.SEGMENT1                                                          AS PO_NUMBER
      ,PHA.CREATED_BY                                                       AS CREATED_BY
      ,PLA.QUANTITY                                                         AS QUANTITY_ORDERED
      ,PLA.UNIT_PRICE                                                       AS UNIT_PRICE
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
    FROM
      PO_HEADERS_ALL PHA
      ,PO_LINES_ALL PLA
      ,PO_LINE_LOCATIONS_ALL PLLA
      ,PO_DISTRIBUTIONS_ALL PDA
      ,COA
      ,INVOICE INV
    WHERE
      PHA.PO_HEADER_ID         =PLA.PO_HEADER_ID
    AND PLA.PO_LINE_ID         =PLLA.PO_LINE_ID
    AND PLLA.LINE_LOCATION_ID  =PDA.LINE_LOCATION_ID
    and PDA.code_combination_id=COA.code_combination_id
      -- AND PHA.SEGMENT1           ='PO-IFI-100062'
    AND PHA.PO_HEADER_ID=INV.PO_HEADER_ID(+)
	AND UPPER(PLA.LINE_STATUS)='CLOSED'
    GROUP BY
      PHA.SEGMENT1
      ,PHA.CREATED_BY
      ,PLA.QUANTITY
      ,PLA.UNIT_PRICE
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
    -- ,PLLA.LINE_LOCATION_ID
  )
-- SELECT * FROM PO_DETAILS --WHERE PO_NUMBER='PO-IFI-100062'
SELECT
  PRHA.REQUISITION_NUMBER AS PR_NUMBER
  ,PRHA.APPROVED_DATE     AS APPROVED_DATE
  ,PRLA.QUANTITY          AS REQUESTION_QUANTITY
  ,PRLA.LINE_NUMBER       AS PR_LINE_NUMBER
  ,PRLA.UOM_CODE          AS UNIT_OF_MEASURE
  ,ITEM.ITEM_NUMBER       AS ITEM
  ,PRLA.ITEM_DESCRIPTION  AS DESCRIPTION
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
  ,ppfv.FULL_NAME                AS PREPARER
  ,(PO.QUANTITY_ORDERED  *PO.P_TAX)AS ORDERED_VALUE
  ,(PO.QUANTITY_CANCELLED*PO.P_TAX)AS CANCELLED_VALUE
  ,(PO.QUANTITY_DELIVERED*PO.P_TAX)AS DELIVERED_VALUE
  ,NULL                            AS AUTHORIZATION_STATUS
  ,PO.CLOSED_CODE                  AS CLOSED_CODE
  -- ,PRDA.DISTRIBUTION_ID
  -- ,PRLA.PO_HEADER_ID
  -- ,PRLA.PO_LINE_ID
  -- ,PRLA.LINE_LOCATION_ID
FROM
  POR_REQUISITION_HEADERS_ALL PRHA
  , POR_REQUISITION_LINES_ALL PRLA
  , POR_REQ_DISTRIBUTIONS_ALL PRDA
  , EGP_SYSTEM_ITEMS_B ITEM
  , PO_DETAILS PO
  , PER_PERSON_NAMES_F_V ppfv
  , PER_ALL_PEOPLE_F papf
WHERE
  1                                  =1
AND PRLA.REQUISITION_HEADER_ID       = PRHA.REQUISITION_HEADER_ID
AND PRLA.REQUISITION_LINE_ID         = PRDA.REQUISITION_LINE_ID
AND PRLA.ITEM_ID                     = ITEM.INVENTORY_ITEM_ID(+)
AND PRLA.DESTINATION_ORGANIZATION_ID = ITEM.ORGANIZATION_ID(  +)
  -- AND PRHA.REQUISITION_NUMBER          ='PR-IFI-100171'
AND PRLA.PO_HEADER_ID =PO.PO_HEADER_ID
AND PRLA.PO_LINE_ID   =PO.PO_LINE_ID
AND ppfv.PERSON_ID    = papf.PERSON_ID
AND PRHA.PREPARER_ID  = papf.PERSON_ID(+)
AND (
    PRHA.REQUISITION_NUMBER IN (:P_Requisition)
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