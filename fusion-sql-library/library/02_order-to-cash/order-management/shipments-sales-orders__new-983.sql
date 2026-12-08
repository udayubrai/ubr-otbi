-- ============================================================
-- REPORT  : Shipments Sales Orders (order-management)
-- MODULE  : 02_order-to-cash / order-management
-- TABLES  : DOO_FULFILL_LINES_ALL, DOO_HEADERS_ALL, DOO_HEADERS_EFF_B, DOO_LINES_ALL, FND_LOOKUP_VALUES_VL, HZ_PARTIES, INV_TRANSFER_ORDER_HEADERS, INV_TRANSFER_ORDER_LINES, WSH_DELIVERY_ASSIGNMENTS, WSH_DELIVERY_DETAILS, WSH_NEW_DELIVERIES
-- PARAMS  : :P_FROM_DATE, :P_TO_DATE
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 983.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : shipments, sales-orders
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
select *
from
         (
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
                               , WDD.SRC_REQUESTED_QUANTITY
                               , WDD.SRC_REQUESTED_QUANTITY-WDD.SHIPPED_QUANTITY CANCELED_QTY
                               , WDD.RELEASED_STATUS
                          FROM
                                 WSH_NEW_DELIVERIES       WND
                               , WSH_DELIVERY_ASSIGNMENTS WDA
                               , WSH_DELIVERY_DETAILS     WDD
                          WHERE
                                 1                          =1
                                 AND WND.DELIVERY_ID        = WDA.DELIVERY_ID
                                 AND WDA.DELIVERY_DETAIL_ID = WDD.DELIVERY_DETAIL_ID
                                 AND WDD.SOURCE_LINE_TYPE   = 'TRANSFER_ORDER'
                                 AND WDD.RELEASED_STATUS IN ('C'
                                                           ,'D')
                                 -- AND WDD.ATTRIBUTE_CATEGORY = 'SHIPMENT_LINE_INFORMATION'
                   )
                 , TRADESHOW AS
                   (
                          SELECT
                                 ITOL.ATTRIBUTE_CHAR1 T_Century_Order_Number
                               , ITOL.ATTRIBUTE_CHAR2 T_Century_Order_Line_Number
                               , ITOL.LINE_ID
                          FROM
                                 INV_TRANSFER_ORDER_LINES ITOL
                          WHERE
                                 1                           =1
                                 AND ITOL.ATTRIBUTE_CATEGORY = 'TRADESHOW'
                   )
                 , INTERORG AS
                   (
                          SELECT
                                 ITOL.ATTRIBUTE_CHAR1 I_Century_Order_Number
                               , ITOL.ATTRIBUTE_CHAR2 I_Century_Order_Line_Number
                               , ITOL.LINE_ID
                          FROM
                                 INV_TRANSFER_ORDER_LINES ITOL
                          WHERE
                                 1                           =1
                                 AND ITOL.ATTRIBUTE_CATEGORY = 'INTER_ORG_TRANSFER'
                   )
                 , ORDER_SHIPMENTS AS
                   (
                          SELECT DISTINCT
                                 WDD.SOURCE_SHIPMENT_ID
                               , WDD.SALES_ORDER_NUMBER
                               , WDD.SALES_ORDER_LINE_NUMBER
                               , wnd.status_code
                                 -- , MMT.PICK_SLIP_NUMBER
                                 -- , MMT.PICK_SLIP_LINE_NUMBER
                               , WDD.SOURCE_LINE_TYPE
                               , WDD.RELEASED_STATUS
                               , wnd.actual_ship_date
                               , wnd.delivery_id
                               , wdd.DATE_SCHEDULED
                          FROM
                                 WSH_DELIVERY_DETAILS     WDD
                               , WSH_DELIVERY_ASSIGNMENTS WDA
                               , WSH_NEW_DELIVERIES       WND
                                 -- , INV_MATERIAL_TXNS        MMT
                          WHERE
                                 1                          =1
                                 AND WDD.DELIVERY_DETAIL_ID = WDA.DELIVERY_DETAIL_ID
                                 AND WDA.DELIVERY_ID        = WND.DELIVERY_ID
                                 AND WDD.RELEASED_STATUS IN ('C'
                                                           ,'D')
                                 -- AND WDD.MOVE_ORDER_LINE_ID = MMT.MOVE_ORDER_LINE_ID
                                 -- AND WDD.SOURCE_LINE_TYPE !='TRANSFER_ORDER'
                   )
              SELECT
                     DHA.ORDER_NUMBER                               AS PACKING_LIST_NUMBER
                   , DLA.LINE_NUMBER                                AS PACKING_LIST_LINE_NUMBER
                   , NULL                                           AS OrderID
                   , DLA.SOURCE_LINE_ID                             AS ORDERITEMID
                   , DFLA.UNIT_QUANTITY                             AS QTY
                   , DFLA.SHIPPED_QTY                               AS SHIPPED_QTY
                   , Fl.meaning                                     AS LINE_STATUS
                   , SHIP.METHOD                                    AS SHIPPING_METHOD
                   , TO_CHAR(OS.ACTUAL_SHIP_DATE,'YYYY/MM/DD')      AS SHIP_DATE
                   , TO_CHAR(DFLA.REQUEST_CANCEL_DATE,'YYYY/MM/DD') AS CANCELLATION_DATE
                   , TO_CHAR(DFLA.CREATION_DATE,'YYYY/MM/DD')       AS CREATION_DATE
                   , TO_CHAR(DFLA.LAST_UPDATE_DATE,'YYYY/MM/DD')    AS LAST_UPDATE_DATE
                   , DHA.STATUS_CODE                                AS HEADER_STATUS
                   , DHA.CANCEL_REASON_CODE                         AS HEADER_CANCEL_REASON
                   , DFLA.CANCEL_REASON_CODE                        AS LINE_CANCEL_REASON
                   , (
                            SELECT
                                   DHE.ATTRIBUTE_CHAR2
                            FROM
                                   DOO_HEADERS_EFF_B DHE
                            WHERE
                                   DHE.CONTEXT_CODE ='ORDER_TYPE_FOR_PASS_THRU'
                                   AND DHE.HEADER_ID=DHA.HEADER_ID
                     )
                     SHIPMENT_NUMBER
                   , (
                            SELECT
                                   WDD.ATTRIBUTE2
                            FROM
                                   WSH_DELIVERY_DETAILS WDD
                            WHERE
                                   WDD.ATTRIBUTE_CATEGORY   ='SHIPMENT_LINE_INFORMATION'
                                   AND DFLA.FULFILL_LINE_ID = WDD.SOURCE_SHIPMENT_ID
                     )
                     ACTUAL_SHIPMENT
                   , (
                            select
                                   DFLA_Cancel.CANCELED_QTY
                            FROM
                                   DOO_FULFILL_LINES_ALL DFLA_CANCEL
                            where
                                   1                       =1
                                   AND DFLA.FULFILL_LINE_ID= DFLA_CANCEL.SPLIT_FROM_FLINE_ID
                     )
                     CANCELED_QTY
                   , RELEASED_STATUS
                     -- , NULL AS TRANSFER_ORDER_NUMBER
                     -- , NULL AS TRANSFER_ORDER_LINE_NUMBER
              FROM
                     DOO_HEADERS_ALL       DHA
                   , DOO_LINES_ALL         DLA
                   , DOO_FULFILL_LINES_ALL DFLA
                     -- , DOO_FULFILL_LINES_ALL DFLA_CANCEL
                   , SHIP_CAR_TAB         SHIP
                   , ORDER_SHIPMENTS      OS
                   , fnd_lookup_values_vl FL
              WHERE
                     DHA.HEADER_ID            =DLA.HEADER_ID
                     AND DLA.LINE_ID          =DFLA.LINE_ID
                     AND DHA.SUBMITTED_FLAG   ='Y'
                     AND DFLA.FULFILL_LINE_ID =SHIP.FULFILL_LINE_ID(+)
                     AND DFLA.FULFILL_LINE_ID = OS.SOURCE_SHIPMENT_ID
                     AND FL.lookup_type(+)    = 'WSH_PICK_STATUS'
                     AND FL.lookup_code(+)    = OS.released_status
              -- AND DFLA.STATUS_CODE    IN 'CANCELED' 'CLOSED'
              -- AND DFLA.FULFILL_LINE_ID= DFLA_CANCEL.SPLIT_FROM_FLINE_ID(+)
              -- AND DHA.order_number    ='311'
              -- ORDER BY
              -- ORDER_NUMBER
              -- , LINE_NUMBER
              -- shipped AND awaiting billing
              -- I90_CHILD
              -- I84_CHILD
              -- OBJECT_TYPE
              UNION ALL
              SELECT
                     ITOH.HEADER_NUMBER                                                 AS PACKING_LIST_NUMBER
                   , ITOL.LINE_NUMBER                                                   AS PACKING_LIST_LINE_NUMBER
                   , NVL(TS.T_Century_Order_Number, IO.I_Century_Order_Number )         AS OrderID
                   , NVL(TS.T_Century_Order_Line_Number,IO.I_Century_Order_Line_Number) AS ORDERITEMID
                   , SH.SRC_REQUESTED_QUANTITY                                          AS QTY
                   , ITOL.SHIPPED_QTY                                                   AS SHIPPED_QTY
                     --, UPPER(INV_TRANSACTION_INQUIRY_PUB.GET_TO_FULFILLMENT_STATUS(ITOL.LINE_ID)) AS LINE_STATUS
                   , Fl.meaning                                                          AS LINE_STATUS
                   , METHOD_TAB.SHIPPING_METHOD                                              AS SHIPPING_METHOD
                   , TO_CHAR(SH.ACTUAL_SHIP_DATE,'YYYY/MM/DD')                               AS SHIP_DATE
                   , TO_CHAR(NULL,'YYYY/MM/DD')                                              AS CANCELLATION_DATE
                   , TO_CHAR(ITOL.CREATION_DATE,'YYYY/MM/DD')                                AS CREATION_DATE
                   , TO_CHAR(ITOL.LAST_UPDATE_DATE,'YYYY/MM/DD')                             AS LAST_UPDATE_DATE
                   , UPPER(INV_TRANSACTION_INQUIRY_PUB.GET_TO_HEADER_STATUS(ITOH.HEADER_ID)) AS HEADER_STATUS
                   , NULL                                                                    AS HEADER_CANCEL_REASON
                   , NULL                                                                    AS LINE_CANCEL_REASON
                   , NULL                                                                    AS SHIPMENT_NUMBER
                   , SH.ATTRIBUTE2                                                           AS ACTUAL_SHIPMENT
                   , SH.CANCELED_QTY                                                         AS CANCELED_QTY
                   , RELEASED_STATUS
                     -- , ITOH.HEADER_NUMBER AS TRANSFER_ORDER_NUMBER
                     -- , ITOL.LINE_NUMBER AS TRANSFER_ORDER_LINE_NUMBER
              FROM
                     INV_TRANSFER_ORDER_HEADERS ITOH
                   , INV_TRANSFER_ORDER_LINES   ITOL
                   , SHIPMENT                   SH
                   , METHOD_TAB
                   , TRADESHOW TS
                   , INTERORG  IO
				    , fnd_lookup_values_vl FL
              WHERE
                     1                  =1
                     AND ITOH.HEADER_ID = ITOL.HEADER_ID
                     and itol.line_id   = TS.line_id(+)
                     and itol.line_id   = IO.line_id(+)
                     -- AND ITOL.ATTRIBUTE_CATEGORY = 'TRADESHOW'
                     AND SH.DELIVERY_ID         = METHOD_TAB.DELIVERY_ID(+)
                     AND ITOL.LINE_NUMBER       = SH.SOURCE_LINE_NUMBER
                     AND ITOH.HEADER_NUMBER     = SH.SOURCE_HEADER_NUMBER
                     AND ITOL.INVENTORY_ITEM_ID = SH.INVENTORY_ITEM_ID
                     AND FL.lookup_type(+)      = 'WSH_PICK_STATUS'
                     AND FL.lookup_code(+)      = SH.released_status
         )
where
         1=1
         AND
         (
                  LAST_UPDATE_DATE BETWEEN :P_FROM_DATE AND :P_TO_DATE
         )
ORDER BY
         PACKING_LIST_NUMBER
       , PACKING_LIST_LINE_NUMBER
       , OrderID
       , ORDERITEMID