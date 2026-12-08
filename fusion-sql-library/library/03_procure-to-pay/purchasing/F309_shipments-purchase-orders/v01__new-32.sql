-- ============================================================
-- REPORT  : Shipments Purchase Orders (purchasing)
-- MODULE  : 03_procure-to-pay / purchasing
-- TABLES  : EGP_SYSTEM_ITEMS_B, EGP_SYSTEM_ITEMS_VL, INV_MATERIAL_TXNS, INV_ORG_PARAMETERS, INV_TRANSACTION_TYPES_TL, INV_TRANSFER_ORDER_HEADERS, INV_TRANSFER_ORDER_LINES, INV_TXN_SOURCE_TYPES_TL, PO_HEADERS_ALL, PO_LINE_LOCATIONS_ALL, PO_LINES_ALL, RCV_SHIPMENT_HEADERS, RCV_SHIPMENT_LINES, RCV_TRANSACTIONS
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 32.sql (last saved 2025-07-28)
-- FAMILY  : F309 (variant)
-- TAGS    : shipments, purchase-orders
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
WITH PO_CONTAINER_NUMBER as
     (
            SELECT
                   LINE_LOCATION_ID
                 , ATTRIBUTE3 CONTAINER_NUMBER
            FROM
                   PO_LINE_LOCATIONS_ALL
            WHERE
                   ATTRIBUTE_CATEGORY='PO MANAGEMENT'
     )
   , TO_CONTAINER_NUMBER as
     (
            SELECT
                   ATTRIBUTE_CHAR1 CONTAINER_NUMBER
                 , HEADER_ID
            FROM
                   INV_TRANSFER_ORDER_HEADERS
            WHERE
                   ATTRIBUTE_CATEGORY='XFER ORDER MANAGEMENT'
     )
SELECT
       DO_IOP.ORGANIZATION_CODE AS ORGANIZATION
     , (
              SELECT
                     EGP.ITEM_NUMBER
              FROM
                     EGP_SYSTEM_ITEMS_B EGP
              WHERE
                     EGP.INVENTORY_ITEM_ID   = RSL.ITEM_ID
                     AND EGP.ORGANIZATION_ID = RSL.FROM_ORGANIZATION_ID
       )
                            AS ITEM
     , RSL.ITEM_DESCRIPTION AS ITEM_DESCRIPTION
     , RT.SUBINVENTORY      AS SUBINVENTORY
     , RT.QUANTITY          AS TRANSACTION_QUANTITY
     , RT.UOM_CODE          AS TRANSACTION_UOM
     , RT.TRANSACTION_DATE  AS TRANSACTION_DATE
     , NULL                 AS TRANSACTION_TYPE
     , DECODE(RT.SOURCE_DOCUMENT_CODE
                   ,'PO', 'PURCHASE ORDER'
                   , RT.SOURCE_DOCUMENT_CODE) AS TRANSACTION_SOURCE_TYPE
     , NULL                                   AS SOURCE_REFERENCE
     , (
              SELECT
                     ITH.HEADER_NUMBER
              FROM
                     INV_TRANSFER_ORDER_HEADERS ITH
              WHERE
                     RT.TRANSFER_ORDER_HEADER_ID = ITH.HEADER_ID
       )
       AS TRANSFER_ORDER
     , (
              SELECT
                     ITL.LINE_NUMBER
              FROM
                     INV_TRANSFER_ORDER_LINES ITL
              WHERE
                     RT.TRANSFER_ORDER_LINE_ID = ITL.LINE_ID
       )
       AS TRANSFER_ORDER_LINE
     , (
              SELECT
                     PHA.SEGMENT1
              FROM
                     PO_HEADERS_ALL PHA
              WHERE
                     PHA.PO_HEADER_ID = RT.PO_HEADER_ID
       )
       AS PURCHASE_ORDER
     , (
              SELECT
                     PLA.LINE_NUM
              FROM
                     PO_LINES_ALL PLA
              WHERE
                     PLA.PO_LINE_ID = RT.PO_LINE_ID
       )
                                AS PURCHASE_ORDER_LINE
     , RSH.RECEIPT_NUM          AS RECEIPT
     , RSL.LINE_NUM             AS RECEIPT_LINE
     , NULL                     AS REFERENCE
     , RSH.CREATED_BY           AS CREATED_BY
     , SO_IOP.ORGANIZATION_CODE AS SOURCE_ORGANIZATION
     , NULL                     AS CONTAINER_NUMBER
     , NULL                     AS PDC_CODE
     , (
              SELECT
                     REQUESTED_QTY
              FROM
                     INV_TRANSFER_ORDER_LINES ITL
              WHERE
                     RT.TRANSFER_ORDER_LINE_ID = ITL.LINE_ID
       )
       AS EXPECTED_QTY
     , (
              SELECT
                     DELIVERED_QTY
              FROM
                     INV_TRANSFER_ORDER_LINES ITL
              WHERE
                     RT.TRANSFER_ORDER_LINE_ID = ITL.LINE_ID
       )
                        AS RECEIVED_QTY
     , NULL             AS SUPPLIER_PACKING_LIST
     , NULL             AS ILPN
     , TRANSACTION_TYPE AS TransactionType
FROM
       RCV_TRANSACTIONS     RT
     , RCV_SHIPMENT_LINES   RSL
     , RCV_SHIPMENT_HEADERS RSH
     , INV_ORG_PARAMETERS   SO_IOP
     , INV_ORG_PARAMETERS   DO_IOP
WHERE
       RT.TRANSACTION_TYPE          = 'RECEIVE'
       AND RT.SHIPMENT_LINE_ID      = RSL.SHIPMENT_LINE_ID
       AND RSH.SHIPMENT_HEADER_ID   = RSL.SHIPMENT_HEADER_ID
       AND RSL.FROM_ORGANIZATION_ID = SO_IOP.ORGANIZATION_ID
       AND RSL.TO_ORGANIZATION_ID   = DO_IOP.ORGANIZATION_ID
UNION ALL
SELECT
       NULL                             AS Organization
     , ESV.ITEM_NUMBER                  AS Item
     , ESv.DESCRIPTION                  AS Item_Description
     , TXN.SUBINVENTORY_CODE            AS Subinventory
     , TXN.TRANSACTION_QUANTITY         AS Transaction_Quantity
     , TXN.TRANSACTION_UOM              AS Transaction_UOM
     , TXN.TRANSACTION_DATE             AS Transaction_Date
     , TYP.transaction_type_name        AS Transaction_Type
     , SRC.TRANSACTION_SOURCE_TYPE_NAME AS Transaction_Source_Type
     , NULL                             AS Source_Reference
     , NULL                             AS Transfer_Order
     , NULL                             AS Transfer_Order_Line
     , NULL                             AS Purchase_Order
     , NULL                             AS Purchase_Order_Line
     , NULL                             AS Receipt
     , NULL                             AS Receipt_Line
     , NULL                             AS Reference
     , NULL                             AS Created_By
     , NULL                             AS Source_Organization
     , NULL                             AS Container_Number
     , NULL                             AS PDC_code
     , NULL                             AS Expected_Qty
     , NULL                             AS Received_Qty
     , NULL                             AS Supplier_Packing_List
     , NULL                             AS iLpn
     , NULL                             AS TransactionType
	 
FROM
       INV_MATERIAL_TXNS        TXN
     , INV_TXN_SOURCE_TYPES_TL  SRC
     , INV_TRANSACTION_TYPES_TL TYP
     , EGP_SYSTEM_ITEMS_vl      ESV
where
       1                                  =1
       AND TXN.TRANSACTION_SOURCE_TYPE_ID = SRC.TRANSACTION_SOURCE_TYPE_ID
       AND SRC.LANGUAGE                   = USERENV('LANG')
       AND TXN.TRANSACTION_TYPE_ID        = TYP.TRANSACTION_TYPE_ID
       AND TYP.LANGUAGE                   = USERENV('LANG')
       AND TXN.ORGANIZATION_ID            = ESV.ORGANIZATION_ID
       AND TXN.INVENTORY_ITEM_ID          = ESV.INVENTORY_ITEM_ID