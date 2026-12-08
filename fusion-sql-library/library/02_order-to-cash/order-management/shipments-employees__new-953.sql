-- ============================================================
-- REPORT  : Shipments Employees (order-management)
-- MODULE  : 02_order-to-cash / order-management
-- TABLES  : DOO_FULFILL_LINES_ALL, HZ_PARTIES, INV_TRANSFER_ORDER_HEADERS, INV_TRANSFER_ORDER_LINES, WSH_DELIVERY_ASSIGNMENTS, WSH_DELIVERY_DETAILS, WSH_NEW_DELIVERIES
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 953.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : shipments, employees
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
WITH SHIP_CAR_TAB AS
                   (
                          SELECT
                                 PARTY.PARTY_NAME
                                 -- , WND.SERVICE_LEVEL
                               , DFLA.SHIP_MODE_OF_TRANSPORT
                               , DFLA.FULFILL_LINE_ID
                               , PARTY.PARTY_NAME||
                                 '-'             ||
                                        DFLA.SHIP_MODE_OF_TRANSPORT METHOD
                          FROM
                                 DOO_FULFILL_LINES_ALL DFLA
                               , HZ_PARTIES            PARTY
                          WHERE
                                 1                   = 1
                                 AND DFLA.CARRIER_ID = PARTY.PARTY_ID
                   )
                 , METHOD_TAB AS
                   (
                          SELECT
                                 UPPER(PARTY.PARTY_NAME       ||
                                 '-'                          ||
                                        WND.MODE_OF_TRANSPORT ||
                                 '-'                          ||
                                        WND.SERVICE_LEVEL) AS SHIPPING_METHOD
                               , WND.DELIVERY_ID
                               , PARTY.PARTY_NAME
                               , WND.SERVICE_LEVEL
                               , WND.MODE_OF_TRANSPORT
                          FROM
                                 WSH_NEW_DELIVERIES WND
                               , HZ_PARTIES         PARTY
                          WHERE
                                 1                  = 1
                                 AND WND.CARRIER_ID = PARTY.PARTY_ID
                   )
                 , SHIPMENT AS
                   (
                          SELECT
                                 WND.DELIVERY_NAME
                               , WDD.SOURCE_LINE_NUMBER
                               , WND.STATUS_CODE
                               , WND.ACTUAL_SHIP_DATE
                               , WDD.INVENTORY_ITEM_ID
                               , WDD.SOURCE_HEADER_NUMBER
                               , WDD.LAST_UPDATE_DATE
                               , WND.VOLUME_UOM_CODE VOLUME_UOM
                               , WND.VOLUME          VOLUME
                               , WND.DELIVERY_ID
                               , WDD.ATTRIBUTE2
                          FROM
                                 WSH_NEW_DELIVERIES       WND
                               , WSH_DELIVERY_ASSIGNMENTS WDA
                               , WSH_DELIVERY_DETAILS     WDD
                          WHERE
                                 1                          =1
                                 AND WND.DELIVERY_ID        = WDA.DELIVERY_ID
                                 AND WDA.DELIVERY_DETAIL_ID = WDD.DELIVERY_DETAIL_ID
                                 AND WDD.SOURCE_LINE_TYPE   = 'TRANSFER_ORDER'
                                 AND WDD.ATTRIBUTE_CATEGORY ='SHIPMENT_LINE_INFORMATION'
                   )
SELECT
       NULL                                                                       AS PACKING_LIST_NUMBER
     , NULL                                                                       AS PACKING_LIST_LINE_NUMBER
     , ITOL.ATTRIBUTE_CHAR1                                                       AS OrderID
     , ITOL.ATTRIBUTE_CHAR2                                                       AS ORDERITEMID
     , ITOL.REQUESTED_QTY                                                         AS QTY
     , ITOL.SHIPPED_QTY                                                           AS SHIPPED_QTY
     , UPPER(INV_TRANSACTION_INQUIRY_PUB.GET_TO_FULFILLMENT_STATUS(ITOL.LINE_ID)) AS LINE_STATUS
     , METHOD_TAB.SHIPPING_METHOD                                                 AS SHIPPING_METHOD
     , TO_CHAR(SH.ACTUAL_SHIP_DATE,'YYYY/MM/DD')                                  AS SHIP_DATE
     , TO_CHAR(NULL,'YYYY/MM/DD')                                                 AS CANCELLATION_DATE
     , TO_CHAR(ITOL.CREATION_DATE,'YYYY/MM/DD')                                   AS CREATION_DATE
     , TO_CHAR(ITOL.LAST_UPDATE_DATE,'YYYY/MM/DD')                                AS LAST_UPDATE_DATE
     , UPPER(INV_TRANSACTION_INQUIRY_PUB.GET_TO_HEADER_STATUS(ITOH.HEADER_ID))    AS HEADER_STATUS
     , NULL                                                                       AS HEADER_CANCEL_REASON
     , NULL                                                                       AS LINE_CANCEL_REASON
     , NULL                                                                       AS SHIPMENT_NUMBER
     , SH.ATTRIBUTE2                                                              AS ACTUAL_SHIPMENT
FROM
       INV_TRANSFER_ORDER_HEADERS ITOH
     , INV_TRANSFER_ORDER_LINES   ITOL
     , SHIPMENT                   SH
     , METHOD_TAB
WHERE
       1                           =1
       AND ITOH.HEADER_ID          = ITOL.HEADER_ID
       AND ITOL.ATTRIBUTE_CATEGORY ='TRADESHOW'
       AND SH.DELIVERY_ID          = METHOD_TAB.DELIVERY_ID(+)
       AND ITOL.LINE_NUMBER        = SH.SOURCE_LINE_NUMBER(+)
       AND ITOH.HEADER_NUMBER      = SH.SOURCE_HEADER_NUMBER(+)
       AND ITOL.INVENTORY_ITEM_ID  = SH.INVENTORY_ITEM_ID(+)