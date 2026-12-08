-- ============================================================
-- REPORT  : Shipments Receiving (purchasing)
-- MODULE  : 03_procure-to-pay / purchasing
-- TABLES  : INV_ORG_PARAMETERS, RCV_SHIPMENT_HEADERS, RCV_SHIPMENT_LINES, RCV_TRANSACTIONS
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/new 188.sql (last saved 2026-11-13)
-- FAMILY  : none (single query)
-- TAGS    : shipments, receiving
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
         RT.TRANSACTION_DATE RECEIPT_DATE
         , RT.PO_LINE_LOCATION_ID
         , RSH.RECEIPT_NUM
         , IOP.ORGANIZATION_CODE
         , RSL.QUANTITY_RECEIVED
         , RT.PO_LINE_ID
         , RT.PO_HEADER_ID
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
       AND RT.SOURCE_DOCUMENT_CODE='PO'
	   and RSH.RECEIPT_NUM='1039'
	   
	   
	   AUGS151-157
	   AUGS151-156
	   AUGS151-153
