-- ============================================================
-- REPORT  : Shipments Sales Orders (order-management)
-- MODULE  : 02_order-to-cash / order-management
-- TABLES  : DOO_FULFILL_LINES_ALL, DOO_FULFILL_LINES_EFF_B, DOO_HEADERS_ALL, DOO_HEADERS_EFF_B, DOO_LINES_ALL, FND_LOOKUP_VALUES_VL, HZ_PARTIES, INV_TRANSFER_ORDER_HEADERS, INV_TRANSFER_ORDER_LINES, MSC_SR_LOOKUP_VALUES_VL, WSH_DELIVERY_ASSIGNMENTS, WSH_DELIVERY_DETAILS, WSH_NEW_DELIVERIES
-- PARAMS  : :P_FROM_DATE, :P_TO_DATE
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 20.sql (last saved 2025-07-28)
-- FAMILY  : F101 (variant)
-- TAGS    : shipments, sales-orders
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
select
        *
from
        (
                WITH SHIP_CAR_TAB AS
                        (
                                SELECT
                                        UPPER(PARTY.PARTY_NAME
                                        ||      '-'
                                        ||      WND.MODE_OF_TRANSPORT
                                        ||      '-'
                                        ||      WND.SERVICE_LEVEL) AS SHIPPING_METHOD
                                      , WND.DELIVERY_ID
                                      , PARTY.PARTY_NAME
                                      , WND.SERVICE_LEVEL
                                      , WND.MODE_OF_TRANSPORT
                                FROM
                                        WSH_NEW_DELIVERIES WND
                                      , HZ_PARTIES PARTY
                                WHERE
                                        1              = 1
                                AND     WND.CARRIER_ID = PARTY.PARTY_ID )
                      , METHOD_TAB AS
                        (
                                SELECT
                                        UPPER(PARTY.PARTY_NAME
                                        ||      '-'
                                        ||      WND.MODE_OF_TRANSPORT
                                        ||      '-'
                                        ||      WND.SERVICE_LEVEL) AS SHIPPING_METHOD
                                      , WND.DELIVERY_ID
                                      , PARTY.PARTY_NAME
                                      , WND.SERVICE_LEVEL
                                      , WND.MODE_OF_TRANSPORT
                                FROM
                                        WSH_NEW_DELIVERIES WND
                                      , HZ_PARTIES PARTY
                                WHERE
                                        1              = 1
                                AND     WND.CARRIER_ID = PARTY.PARTY_ID )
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
                                      , WND.VOLUME VOLUME
                                      , WND.DELIVERY_ID
                                      , WDD.ATTRIBUTE2
                                      , WDD.SRC_REQUESTED_QUANTITY
                                      , WDD.SRC_REQUESTED_QUANTITY-WDD.SHIPPED_QUANTITY CANCELED_QTY
                                      , WDD.RELEASED_STATUS
                                      , WDD.TRACKING_NUMBER
                                FROM
                                        WSH_NEW_DELIVERIES WND
                                      , WSH_DELIVERY_ASSIGNMENTS WDA
                                      , WSH_DELIVERY_DETAILS WDD
                                WHERE
                                        1                      =1
                                AND     WND.DELIVERY_ID        = WDA.DELIVERY_ID
                                AND     WDA.DELIVERY_DETAIL_ID = WDD.DELIVERY_DETAIL_ID
                                AND     WDD.SOURCE_LINE_TYPE   = 'TRANSFER_ORDER'
                                AND     WDD.RELEASED_STATUS IN ('C'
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
                                        1                       =1
                                AND     ITOL.ATTRIBUTE_CATEGORY = 'TRADESHOW' )
                      , INTERORG AS
                        (
                                SELECT
                                        ITOL.ATTRIBUTE_CHAR1 I_Century_Order_Number
                                      , ITOL.ATTRIBUTE_CHAR2 I_Century_Order_Line_Number
                                      , ITOL.LINE_ID
                                FROM
                                        INV_TRANSFER_ORDER_LINES ITOL
                                WHERE
                                        1                       =1
                                AND     ITOL.ATTRIBUTE_CATEGORY = 'INTER_ORG_TRANSFER' )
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
                                      ,
                                        CASE
                                        when
                                                WND.CARRIER_ID is not null
                                        then
                                                UPPER(PARTY1.PARTY_NAME
                                                ||      ' '
                                                ||      WND.MODE_OF_TRANSPORT
                                                ||      ' '
                                                ||      WND.SERVICE_LEVEL)
                                        else
                                                UPPER(PARTY.PARTY_NAME
                                                ||      ' '
                                                ||      WDD.MODE_OF_TRANSPORT
                                                ||      ' '
                                                ||      WDD.SERVICE_LEVEL)
                                        END AS SHIPPING_METHOD
                                      ,
                                        CASE
                                        when
                                                UPPER(PARTY1.PARTY_NAME) is not null
                                        then
                                                UPPER(PARTY1.PARTY_NAME)
                                        ELSE
                                                UPPER(PARTY.PARTY_NAME)
                                        END CARRIER_NAME
                                      ,
                                        CASE
                                        when
                                                UPPER(WND.MODE_OF_TRANSPORT) is not null
                                        then
                                                UPPER(WND.MODE_OF_TRANSPORT)
                                        ELSE
                                                UPPER(WDD.MODE_OF_TRANSPORT)
                                        END MODE_OF_TRANSPORT
                                      ,
                                        CASE
                                        when
                                                UPPER(WND.SERVICE_LEVEL) is not null
                                        then
                                                UPPER(WND.SERVICE_LEVEL)
                                        ELSE
                                                UPPER(WDD.SERVICE_LEVEL)
                                        END SERVICE_LEVEL
                                      ,wdd.TRACKING_NUMBER
                                FROM
                                        WSH_DELIVERY_DETAILS WDD
                                      , WSH_DELIVERY_ASSIGNMENTS WDA
                                      , WSH_NEW_DELIVERIES WND
                                      , HZ_PARTIES PARTY
                                      , HZ_PARTIES PARTY1
                                WHERE
                                        1                      =1
                                AND     WDD.DELIVERY_DETAIL_ID = WDA.DELIVERY_DETAIL_ID
                                AND     WDA.DELIVERY_ID        = WND.DELIVERY_ID(+)
                                AND     WDD.RELEASED_STATUS                      IN ('C'
                                                             ,'D')
                                AND     wdd.CARRIER_ID = PARTY.PARTY_ID( +)
                                AND     WND.CARRIER_ID = PARTY1.PARTY_ID(+)
                                and     WDD.SPLIT_FROM_DELIVERY_DETAIL_ID is null )
                      , PASS_THRU AS
                        (
                                SELECT
                                        ATTRIBUTE_NUMBER2 RETAIL_PRICE
                                      , ATTRIBUTE_CHAR3 Generic1_PrepackCode
                                      , ATTRIBUTE_CHAR1 Century_Order_Number
                                      , FULFILL_LINE_ID
                                FROM
                                        DOO_FULFILL_LINES_EFF_B
                                WHERE
                                        CONTEXT_CODE = 'PASS_THRU' )
                SELECT
                        DHA.ORDER_NUMBER        AS PACKING_LIST_NUMBER
                      , DLA.SOURCE_LINE_NUMBER  AS PACKING_LIST_LINE_NUMBER
                      , PT.Century_Order_Number AS OrderID
                      , DLA.SOURCE_LINE_ID      AS ORDERITEMID
                      , DFLA.ORDERED_QTY + NVL(
                        (
                                SELECT
                                        DFLA_CANCEL.CANCELED_QTY
                                FROM
                                        DOO_FULFILL_LINES_ALL DFLA_CANCEL
                                WHERE
                                        1                   =1
                                AND     DFLA.FULFILL_LINE_ID= DFLA_CANCEL.SPLIT_FROM_FLINE_ID
                                AND     DFLA_CANCEL.CANCELED_QTY IS NOT NULL
                                AND     ROWNUM=1 ) ,0)                       AS QTY
                      , DFLA.SHIPPED_QTY                                     AS SHIPPED_QTY
                      , Fl.meaning                                           AS LINE_STATUS
                      , OS.SHIPPING_METHOD                                   AS SHIPPING_METHOD
                      , TO_CHAR(OS.ACTUAL_SHIP_DATE,'YYYY-MM-DD hh24:mi:ss') AS SHIP_DATE
                      ,
                        CASE
                        WHEN
                                TO_CHAR(DFLA.REQUEST_CANCEL_DATE,'YYYY-MM-DD hh24:mi:ss') IS not NULL
                        THEN
                                TO_CHAR(DFLA.REQUEST_CANCEL_DATE,'YYYY-MM-DD hh24:mi:ss')
                        ELSE
                                (
                                        SELECT
                                                TO_CHAR(DFLA_CANCEL.REQUEST_CANCEL_DATE,'YYYY-MM-DD hh24:mi:ss')
                                        FROM
                                                DOO_FULFILL_LINES_ALL DFLA_CANCEL
                                        WHERE
                                                1                   =1
                                        AND     DFLA.FULFILL_LINE_ID= DFLA_CANCEL.SPLIT_FROM_FLINE_ID
                                        AND     ROWNUM              =1 )
                        END                                                    AS CANCELLATION_DATE
                      , TO_CHAR(DFLA.CREATION_DATE,'YYYY-MM-DD hh24:mi:ss')    AS CREATION_DATE
                      , TO_CHAR(DFLA.LAST_UPDATE_DATE,'YYYY-MM-DD hh24:mi:ss') AS LAST_UPDATE_DATE
                      , DHA.STATUS_CODE                                        AS HEADER_STATUS
                        -- , DHA.CANCEL_REASON_CODE                      AS HEADER_CANCEL_REASON
                      ,
                        CASE
                        WHEN
                                DFLA.CANCELED_QTY IS not NULL
                        THEN
                                (
                                        SELECT
                                                FL.MEANING
                                        FROM
                                                MSC_SR_LOOKUP_VALUES_VL FL
                                        WHERE
                                                DFLA.CANCEL_REASON_CODE=FL.LOOKUP_CODE
                                        AND     FL.LOOKUP_TYPE(+)      = 'RETURN_REASON'
                                        AND     ROWNUM                 =1 )
                        ELSE
                                (
                                        SELECT
                                                FL.MEANING
                                        FROM
                                                DOO_FULFILL_LINES_ALL DFLA_CANCEL
                                              , MSC_SR_LOOKUP_VALUES_VL FL
                                        WHERE
                                                1                             =1
                                        AND     DFLA.FULFILL_LINE_ID          = DFLA_CANCEL.SPLIT_FROM_FLINE_ID
                                        AND     DFLA_CANCEL.CANCEL_REASON_CODE= FL.LOOKUP_CODE
                                        AND     FL.LOOKUP_TYPE(+)             = 'RETURN_REASON'
                                        AND     ROWNUM                        =1 )
                        END AS LINE_CANCEL_REASON
                      , (
                                SELECT
                                        DHE.ATTRIBUTE_CHAR2
                                FROM
                                        DOO_HEADERS_EFF_B DHE
                                WHERE
                                        DHE.CONTEXT_CODE ='ORDER_TYPE_FOR_PASS_THRU'
                                AND     DHE.HEADER_ID    =DHA.HEADER_ID
                                AND     ROWNUM           =1 ) SHIPMENT_NUMBER
                      , (
                                SELECT
                                        WDD.ATTRIBUTE2
                                FROM
                                        WSH_DELIVERY_DETAILS WDD
                                WHERE
                                        WDD.ATTRIBUTE_CATEGORY ='SHIPMENT_LINE_INFORMATION'
                                AND     DFLA.FULFILL_LINE_ID   = WDD.SOURCE_SHIPMENT_ID
                                AND     ROWNUM                 =1 ) ACTUAL_SHIPMENT
                      ,
                        CASE
                        WHEN
                                DFLA.CANCELED_QTY IS not NULL
                        THEN
                                DFLA.CANCELED_QTY
                        ELSE
                                (
                                        SELECT
                                                DFLA_CANCEL.CANCELED_QTY
                                        FROM
                                                DOO_FULFILL_LINES_ALL DFLA_CANCEL
                                        WHERE
                                                1                   =1
                                        AND     DFLA.FULFILL_LINE_ID= DFLA_CANCEL.SPLIT_FROM_FLINE_ID
                                        AND     ROWNUM              =1 )
                        END CANCELED_QTY
                      , RELEASED_STATUS
                      , OS.CARRIER_NAME
                      , OS.MODE_OF_TRANSPORT
                      , OS.SERVICE_LEVEL
                        --, OS.TRACKING_NUMBER
                FROM
                        DOO_HEADERS_ALL DHA
                      , DOO_LINES_ALL DLA
                      , DOO_FULFILL_LINES_ALL DFLA
                      , ORDER_SHIPMENTS OS
                      , fnd_lookup_values_vl FL
                      , PASS_THRU PT
                WHERE
                        DHA.HEADER_ID        =DLA.HEADER_ID
                AND     DLA.LINE_ID          =DFLA.LINE_ID
                AND     DHA.SUBMITTED_FLAG   ='Y'
                AND     DFLA.FULFILL_LINE_ID =PT.FULFILL_LINE_ID(+)
                AND     DFLA.FULFILL_LINE_ID = OS.SOURCE_SHIPMENT_ID
                AND     FL.lookup_type(+)    = 'WSH_PICK_STATUS'
                AND     FL.lookup_code(+)    = OS.released_status
                AND     DFLA.LAST_UPDATE_DATE BETWEEN :P_FROM_DATE AND :P_TO_DATE
                
                UNION ALL
                
                SELECT
                        ITOH.HEADER_NUMBER                                                      AS PACKING_LIST_NUMBER
                      , TO_CHAR(ITOL.LINE_NUMBER)                                               AS PACKING_LIST_LINE_NUMBER
                      , NVL(TS.T_Century_Order_Number, IO.I_Century_Order_Number )              AS OrderID
                      , NVL(TS.T_Century_Order_Line_Number,IO.I_Century_Order_Line_Number)      AS ORDERITEMID
                      , SH.SRC_REQUESTED_QUANTITY                                               AS QTY
                      , ITOL.SHIPPED_QTY                                                        AS SHIPPED_QTY
                      , Fl.meaning                                                              AS LINE_STATUS
                      , METHOD_TAB.SHIPPING_METHOD                                              AS SHIPPING_METHOD
                      , TO_CHAR(SH.ACTUAL_SHIP_DATE,'YYYY-MM-DD hh24:mi:ss')                    AS SHIP_DATE
                      , TO_CHAR(NULL,'YYYY-MM-DD hh24:mi:ss')                                   AS CANCELLATION_DATE
                      , TO_CHAR(ITOL.CREATION_DATE,'YYYY-MM-DD hh24:mi:ss')                     AS CREATION_DATE
                      , TO_CHAR(ITOL.LAST_UPDATE_DATE,'YYYY-MM-DD hh24:mi:ss')                  AS LAST_UPDATE_DATE
                      , UPPER(INV_TRANSACTION_INQUIRY_PUB.GET_TO_HEADER_STATUS(ITOH.HEADER_ID)) AS HEADER_STATUS
                      , NULL                                                                    AS LINE_CANCEL_REASON
                      , NULL                                                                    AS SHIPMENT_NUMBER
                      , SH.ATTRIBUTE2                                                           AS ACTUAL_SHIPMENT
                      , SH.CANCELED_QTY                                                         AS CANCELED_QTY
                      , RELEASED_STATUS                                                         AS RELEASED_STATUS
                      , METHOD_TAB.PARTY_NAME                                                   AS CARRIER_NAME
                      , METHOD_TAB.MODE_OF_TRANSPORT                                            AS MODE_OF_TRANSPORT
                      , METHOD_TAB.SERVICE_LEVEL                                                AS SERVICE_LEVEL
                        --, SH.TRACKING_NUMBER
                FROM
                        INV_TRANSFER_ORDER_HEADERS ITOH
                      , INV_TRANSFER_ORDER_LINES ITOL
                      , SHIPMENT SH
                      , METHOD_TAB
                      , TRADESHOW TS
                      , INTERORG IO
                      , fnd_lookup_values_vl FL
                WHERE
                        1              =1
                AND     ITOH.HEADER_ID = ITOL.HEADER_ID
                and     itol.line_id   = TS.line_id(+)
                and     itol.line_id   = IO.line_id(+)
                        -- AND ITOL.ATTRIBUTE_CATEGORY = 'TRADESHOW'
                AND     SH.DELIVERY_ID         = METHOD_TAB.DELIVERY_ID(+)
                AND     ITOL.LINE_NUMBER       = SH.SOURCE_LINE_NUMBER
                AND     ITOH.HEADER_NUMBER     = SH.SOURCE_HEADER_NUMBER
                AND     ITOL.INVENTORY_ITEM_ID = SH.INVENTORY_ITEM_ID
                AND     FL.lookup_type(+)      = 'WSH_PICK_STATUS'
                AND     FL.lookup_code(+)      = SH.released_status
                AND     ITOL.LAST_UPDATE_DATE BETWEEN :P_FROM_DATE AND :P_TO_DATE )
where
        1=1
AND     (
                LAST_UPDATE_DATE BETWEEN :P_FROM_DATE AND :P_TO_DATE )
ORDER BY
        PACKING_LIST_NUMBER
      , PACKING_LIST_LINE_NUMBER
      , OrderID
      , ORDERITEMID