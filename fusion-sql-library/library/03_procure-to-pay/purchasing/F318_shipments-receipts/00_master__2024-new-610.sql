-- ============================================================
-- REPORT  : Shipments Receipts (purchasing)
-- MODULE  : 03_procure-to-pay / purchasing
-- TABLES  : GL_CODE_COMBINATIONS, HZ_PARTIES, PO_DISTRIBUTIONS_ALL, PO_HEADERS_ALL, PO_LINE_LOCATIONS_ALL, PO_LINES_ALL, POZ_SUPPLIER_SITES_ALL_M, POZ_SUPPLIERS, RCV_SHIPMENT_HEADERS, RCV_SHIPMENT_LINES, RCV_TRANSACTIONS
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 610.sql (last saved 2025-07-28)
-- FAMILY  : F318 (master)
-- TAGS    : shipments, receipts
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
/*
**************************************************************************
ReportName/DataModelName: Transportation Invoices PO's Report
DataSetName: Main
Purpose:  Transportation Invoices PO's Report
************************************************************************
Change History:
************************************************************************
** Ver   Date           Author              Description
** --   --------        ------------       -------------------------------
** 1    25/03/2024      K.Shivani           Initial Version
**************************************************************************
*/
WITH SUPPLIER AS
  (
    SELECT
      SITE.VENDOR_SITE_CODE SUP_SITE_CODE
      , SITE.VENDOR_SITE_ID SUP_SITE_ID
      , S.VENDOR_ID SUP_ID
      , S.SEGMENT1 SUP_NO
      , PARTY.PARTY_NAME SUP_NAME
      , S.VENDOR_TYPE_LOOKUP_CODE SUP_TYPE
      --   , S.ENABLED_FLAG            SUP_ENABLED
      , SITE.PRC_BU_ID SITE_BU_ID
    FROM
      POZ_SUPPLIER_SITES_ALL_M SITE
      , POZ_SUPPLIERS S
      , HZ_PARTIES PARTY
    WHERE
      1                = 1
    AND SITE.VENDOR_ID = S.VENDOR_ID(   +)
    AND S.PARTY_ID     = PARTY.PARTY_ID(+))
  ,COA AS
  (
    SELECT
      -- qb_name(CodeCombinationPVO)
      CodeCombination.ACCOUNT_TYPE
      , CodeCombination.CHART_OF_ACCOUNTS_ID
      , CodeCombination.CODE_COMBINATION_ID
      , (FND_FLEX_XML_PUBLISHER_APIS.PROCESS_KFF_COMBINATION_1('FLEXFIELD','GL','GL#',CodeCombination.CHART_OF_ACCOUNTS_ID,NULL,CodeCombination.CODE_COMBINATION_ID,'ALL','Y','VALUE')) AS CONCATENATED_SEG
    FROM
      GL_CODE_COMBINATIONS CodeCombination )
  ,receipt AS
  (
    SELECT
      rt.TRANSACTION_DATE RECEIPT_DATE
      ,rt.PO_LINE_LOCATION_ID
      ,rsh.RECEIPT_NUM
    FROM
      RCV_SHIPMENT_HEADERS rsh
      ,RCV_SHIPMENT_LINES rsl
      ,RCV_TRANSACTIONS rt
    WHERE
      1                        = 1
    AND rsh.shipment_header_id = rsl.shipment_header_id
    AND rsl.shipment_header_id = rt.shipment_header_id
    AND rsl.shipment_line_id   = rt.shipment_line_id
    AND rt.transaction_type    = 'RECEIVE' )
SELECT
  PHA.SEGMENT1          AS PO_NUMBER
  ,PLA.LINE_NUM         AS LINE_NUM
  ,PHA.DOCUMENT_STATUS  AS PO_STATUS
  ,PHA.COMMENTS         AS PO_DESCRIPTION
  ,PHA.CREATION_DATE    AS PO_CREATION_DATE
  -- ,PHA.CREATED_BY       AS CREATED_BY
  ,PHA.RATE             AS STANDARD_RATE
  ,S.SUP_NO             AS SUPPLIER_NUMBER
  ,S.SUP_NAME           AS SUPPLIER_NAME
  ,S.SUP_SITE_CODE      AS SUPPLIER_SITE
  ,PLA.ITEM_DESCRIPTION AS DESCRIPTION
  ,PLA.CREATED_BY       AS CREATED_BY
  ,PLA.QUANTITY         AS QUANTITY
  ,PLA.UOM_CODE         AS UOM_CODE
  , PLA.UNIT_PRICE      AS UNIT_PRICE
  ,COA.CONCATENATED_SEG AS PO_CHARGE_ACCOUNT
  ,RCT.RECEIPT_NUM      AS RECEIPT_NUM
  ,RCT.RECEIPT_DATE     AS RECEIPT_DATE
  /* , CASE WHEN PLA.ITEM_DESCRIPTION LIKE 'Shipment ref No:%'
  THEN SUBSTR(PLA.ITEM_DESCRIPTION,INSTR(PLA.ITEM_DESCRIPTION,'"',1)+1,(INSTR(PLA.ITEM_DESCRIPTION,'"',1,2)-(INSTR(PLA.ITEM_DESCRIPTION,'"',1,1)+1)))
  ELSE
  NULL 
  END DELIVERY_ID
  ,CASE WHEN  PLA.ITEM_DESCRIPTION LIKE'"Source:%'
  THEN SUBSTR(PLA.ITEM_DESCRIPTION,INSTR(PLA.ITEM_DESCRIPTION,'"',1,2)+1,(INSTR(PLA.ITEM_DESCRIPTION,',',1)-(INSTR(PLA.ITEM_DESCRIPTION,'"',1,2)+1)) )
  WHEN PLA.ITEM_DESCRIPTION LIKE 'Shipment ref No:%'
  then SUBSTR(PLA.ITEM_DESCRIPTION,INSTR(PLA.ITEM_DESCRIPTION,'"',1,3)+1,((INSTR(PLA.ITEM_DESCRIPTION,',',1,2)-1)-((INSTR(PLA.ITEM_DESCRIPTION,'"',1,3))+1)) )
  ELSE
  NULL
  END CITY */
  ,CASE WHEN  PLA.ITEM_DESCRIPTION LIKE'%Delay charge:%'
  then REGEXP_SUBSTR(PLA.ITEM_DESCRIPTION, 'Delay charge:"([^"]*)"', 1, 1, NULL, 1) 
  else NULL
  end DELAY_CHARGE
  ,CASE WHEN PLA.ITEM_DESCRIPTION LIKE '%Shipment ref No:%'
  THEN REGEXP_SUBSTR(PLA.ITEM_DESCRIPTION, 'Shipment ref No:"([^"]*)"', 1, 1, NULL, 1)
  ELSE NULL
  END DELIVERY_ID
  ,CASE WHEN PLA.ITEM_DESCRIPTION LIKE '%Return charge:%'
  THEN REGEXP_SUBSTR(PLA.ITEM_DESCRIPTION, 'Return charge:"([^"]*)"', 1, 1, NULL, 1)
  ELSE NULL
  END RETURN_CHARGES
  ,CASE WHEN PLA.ITEM_DESCRIPTION LIKE '%Additional Charge:%'
  THEN REGEXP_SUBSTR(PLA.ITEM_DESCRIPTION, 'Additional Charge:"([^"]*)"', 1, 1, NULL, 1)
  ELSE NULL
  END OTHER_CHARGES 
  ,CASE WHEN PLA.ITEM_DESCRIPTION LIKE '%Deducted charge:%'
  THEN REGEXP_SUBSTR(PLA.ITEM_DESCRIPTION,'Deducted charge:"([^"]*)"', 1, 1, NULL, 1)
  ELSE NULL
  END DEDUCTED_CHARGES
FROM
  PO_HEADERS_ALL PHA
  ,PO_LINES_ALL PLA
  ,PO_LINE_LOCATIONS_ALL PLLA
  ,PO_DISTRIBUTIONS_ALL PDA
  ,COA
  , SUPPLIER S
  ,receipt RCT
WHERE
  1                             =1
AND UPPER(PHA.TYPE_LOOKUP_CODE) ='STANDARD'
AND PHA.PO_HEADER_ID            =PLA.PO_HEADER_ID
AND PLA.PO_LINE_ID              =PLLA.PO_LINE_ID
AND PHA.VENDOR_ID               = S.SUP_ID(      +)
AND PHA.VENDOR_SITE_ID          = S.SUP_SITE_ID( +)
AND PLLA.LINE_LOCATION_ID       =PDA.LINE_LOCATION_ID
and PDA.code_combination_id    =COA.code_combination_id(+)
AND rct.PO_LINE_LOCATION_ID( +) = PLLA.line_location_id
AND PHA.COMMENTS                LIKE'Transport%'
-- AND PHA.SEGMENT1                = 'PO-IFI-100128'
ORDER BY 1,2