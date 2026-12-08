-- ============================================================
-- REPORT  : Shipments Receipts (purchasing)
-- MODULE  : 03_procure-to-pay / purchasing
-- TABLES  : EGP_SYSTEM_ITEMS_VL, INV_ORG_PARAMETERS, PO_HEADER_ID, PO_HEADERS_ALL, PO_LINE_ID, PO_LINE_LOCATION_ID, PO_LINE_LOCATIONS_ALL, PO_LINES_ALL, PO_SYSTEM_PARAMETERS_ALL, RCV_SHIPMENT_LINES, RCV_TRANSACTIONS
-- PARAMS  : :P_ITEM_NUMBER, :P_PLANT_NAME, :P_PO_NUMBER, :P_PRINT_COPIES, :P_RECEIPT_NUM
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/new 162.sql (last saved 2026-11-13)
-- FAMILY  : F304 (master)
-- TAGS    : shipments, receipts
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
/*
*===========================================================================================================*
|                   			GSI Printed Receiving Label Report		                        	 		|
|-----------------------------------------------------------------------------------------------------------|
|                           		MODIFICATION LOG                                         		 		|
|-----------------------------------------------------------------------------------------------------------|
|   Date         		|   Author          |   Description                    						 		|
|---------------------  |------------------ |---------------------------------------------------------------|
| 8 Oct 2025    		| Uday Bhasker      | Initial Development as per FDD					 			|
*===========================================================================================================*
*/
---With Clause to fetch all the Receipts Details---
SELECT
  '1'               AS "DELIVERY_KEY"
  , 'Print'         AS "TEMPLATE"
  , 'EN-US'         AS "LOCALE"
  , 'PDF'           AS "OUTPUT_FORMAT"
  , 'PRINT'         AS "DEL_CHANNEL"
  , 'Zebra Printer' AS "PARAMETER4"
  , 'true'                          AS "SAVE_OUTPUT"
  , 'GSI Printed Receiving Labels' AS "OUTPUT_NAME"
FROM
(

WITH RECEIPTS AS
     (
       SELECT
         RT.TRANSACTION_DATE RECEIPT_DATE
         , RT.PO_LINE_LOCATION_ID
         , RSH.RECEIPT_NUM
         , IOP.ORGANIZATION_CODE
         , RSL.QUANTITY_RECEIVED
         , RT.PO_LINE_ID
         , RT.PO_HEADER_ID
		 , RT.ATTRIBUTE_NUMBER1 Print_Copies
         , RSH.ORGANIZATION_ID
		 
       FROM RCV_SHIPMENT_HEADERS RSH
         , RCV_SHIPMENT_LINES    RSL
         , RCV_TRANSACTIONS      RT
         , INV_ORG_PARAMETERS    IOP
       WHERE 1                    = 1
       AND RSH.SHIPMENT_HEADER_ID = RSL.SHIPMENT_HEADER_ID
       AND RSL.SHIPMENT_HEADER_ID = RT.SHIPMENT_HEADER_ID
       AND RSL.SHIPMENT_LINE_ID   = RT.SHIPMENT_LINE_ID
       AND RT.TRANSACTION_TYPE    = 'RECEIVE'
       AND RSH.SHIP_TO_ORG_ID     = IOP.ORGANIZATION_ID
       AND RT.SOURCE_DOCUMENT_CODE='PO' )
SELECT
  EGP.ITEM_NUMBER          AS Item_Number
  , EGP.DESCRIPTION        AS Item_Desc
  , PHA.SEGMENT1           AS PO_Number
  , NULL                   AS Location
  , RCPT.QUANTITY_RECEIVED AS Qty_Received
  , RCPT.RECEIPT_DATE      AS Receiving_Date
  , RCPT.ORGANIZATION_CODE AS PLANT_NAME
  , RCPT.RECEIPT_NUM       AS RECEIPT_NUM
  , RCPT.Print_Copies       AS Print_Copies
  
  ----------Table--
FROM PO_HEADERS_ALL          PHA
  , PO_LINES_ALL             PLA
  , PO_LINE_LOCATIONS_ALL    PLLA
  , EGP_SYSTEM_ITEMS_VL      EGP
  , PO_SYSTEM_PARAMETERS_ALL POS
  , RECEIPTS                 RCPT
WHERE 1                           =1
AND PHA.PO_HEADER_ID              = PLA.PO_HEADER_ID
AND PLA.PO_LINE_ID                = PLLA.PO_LINE_ID
AND PLA.ITEM_ID                   = EGP.inventory_item_id
AND POS.INVENTORY_ORGANIZATION_ID = EGP.organization_id
AND PHA.PRC_BU_ID                 = POS.PRC_BU_ID
AND PHA.TYPE_LOOKUP_CODE          = 'STANDARD'
AND PLLA.LINE_LOCATION_ID         = RCPT.PO_LINE_LOCATION_ID
  ---PARAMETERS---
AND (
    RCPT.ORGANIZATION_CODE IN (:P_PLANT_NAME)
    OR coalesce(:P_PLANT_NAME, NULL) IS NULL )
AND (
    PHA.SEGMENT1 IN (:P_PO_NUMBER)
    OR coalesce(:P_PO_NUMBER, NULL) IS NULL )
AND (
    EGP.ITEM_NUMBER IN (:P_ITEM_NUMBER)
    OR coalesce(:P_ITEM_NUMBER, NULL) IS NULL )
AND (
    RCPT.RECEIPT_NUM IN (:P_RECEIPT_NUM)
    OR coalesce(:P_RECEIPT_NUM, NULL) IS NULL )
AND (
    RCPT.Print_Copies  IN (:P_PRINT_COPIES)
    OR coalesce(:P_PRINT_COPIES, NULL) IS NULL )
ORDER by 3
)