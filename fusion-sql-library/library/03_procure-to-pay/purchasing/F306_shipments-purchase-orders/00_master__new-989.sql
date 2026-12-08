-- ============================================================
-- REPORT  : Shipments Purchase Orders (purchasing)
-- MODULE  : 03_procure-to-pay / purchasing
-- TABLES  : EGP_SYSTEM_ITEMS_B, INV_ORG_PARAMETERS, INV_TRANSFER_ORDER_HEADERS, INV_TRANSFER_ORDER_LINES, PO_HEADERS_ALL, PO_LINES_ALL, RCV_SHIPMENT_HEADERS, RCV_SHIPMENT_LINES, RCV_TRANSACTIONS
-- PARAMS  : :P_FROM_DATE, :P_TO_DATE
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 989.sql (last saved 2025-07-28)
-- FAMILY  : F306 (master)
-- TAGS    : shipments, purchase-orders
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
select *
from
         (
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
                   , TRANSACTION_TYPE                 AS TRANSACTION_TYPE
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
                   -- , TRANSACTION_TYPE AS TransactionType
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
					 		  AND
         (
                  RT.LAST_UPDATE_DATE BETWEEN :P_FROM_DATE AND :P_TO_DATE
         )
              UNION ALL
              SELECT
                     DO_IOP.ORGANIZATION_CODE AS Organization
                   , (
                            SELECT
                                   EGP.ITEM_NUMBER
                            FROM
                                   EGP_SYSTEM_ITEMS_B EGP
                            WHERE
                                   EGP.INVENTORY_ITEM_ID   = RSL.ITEM_ID
                                   AND EGP.ORGANIZATION_ID = RSL.FROM_ORGANIZATION_ID
                     )
                                          AS Item
                   , RSL.ITEM_DESCRIPTION AS Item_Description
                   , RT_Deliver.SUBINVENTORY      AS Subinventory
                   , RT.QUANTITY          AS Transaction_Quantity
                   , RT.UOM_CODE          AS Transaction_UOM
                   , RT.TRANSACTION_DATE  AS Transaction_Date
                   , RT_Deliver.TRANSACTION_TYPE                 AS Transaction_Type
                   , DECODE(RT.SOURCE_DOCUMENT_CODE
                                 ,'PO', 'PURCHASE ORDER'
                                 , RT.SOURCE_DOCUMENT_CODE) AS Transaction_Source_Type
                   , NULL                                   AS Source_Reference
                   , (
                            SELECT
                                   ITH.HEADER_NUMBER
                            FROM
                                   INV_TRANSFER_ORDER_HEADERS ITH
                            WHERE
                                   RT_Deliver.TRANSFER_ORDER_HEADER_ID = ITH.HEADER_ID
                     )
                     AS Transfer_Order
                   , (
                            SELECT
                                   ITL.LINE_NUMBER
                            FROM
                                   INV_TRANSFER_ORDER_LINES ITL
                            WHERE
                                   RT_Deliver.TRANSFER_ORDER_LINE_ID = ITL.LINE_ID
                     )
                     AS Transfer_Order_Line
                   , (
                            SELECT
                                   PHA.SEGMENT1
                            FROM
                                   PO_HEADERS_ALL PHA
                            WHERE
                                   PHA.PO_HEADER_ID = RT_Deliver.PO_HEADER_ID
                     )
                     AS Purchase_Order
                   , (
                            SELECT
                                   PLA.LINE_NUM
                            FROM
                                   PO_LINES_ALL PLA
                            WHERE
                                   PLA.PO_LINE_ID = RT_Deliver.PO_LINE_ID
                     )
                                              AS Purchase_Order_Line
                   , RSH.RECEIPT_NUM          AS Receipt
                   , RSL.LINE_NUM             AS Receipt_Line
                   , NULL                     AS Reference
                   , RSH.CREATED_BY           AS Created_By
                   , SO_IOP.ORGANIZATION_CODE AS Source_Organization
                   , NULL                     AS Container_Number
                   , NULL                     AS PDC_code
                   , (
                            SELECT
                                   REQUESTED_QTY
                            FROM
                                   INV_TRANSFER_ORDER_LINES ITL
                            WHERE
                                   RT.TRANSFER_ORDER_LINE_ID = ITL.LINE_ID
                     )
                     AS Expected_Qty
                   , (
                            SELECT
                                   DELIVERED_QTY
                            FROM
                                   INV_TRANSFER_ORDER_LINES ITL
                            WHERE
                                   RT.TRANSFER_ORDER_LINE_ID = ITL.LINE_ID
                     )
                                                 AS Received_Qty
                   , NULL                        AS Supplier_Packing_List
                   , NULL                        AS iLpn
                   -- , RT_Deliver.TRANSACTION_TYPE AS TransactionType
              FROM
                     RCV_TRANSACTIONS     RT
                   , RCV_TRANSACTIONS     RT_Deliver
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
                     and rt.TRANSACTION_ID        = rt_deliver.PARENT_TRANSACTION_ID
					  AND
         (
                  RT_Deliver.LAST_UPDATE_DATE BETWEEN :P_FROM_DATE AND :P_TO_DATE
         )
         )
order by
         TRANSACTION_DATE desc