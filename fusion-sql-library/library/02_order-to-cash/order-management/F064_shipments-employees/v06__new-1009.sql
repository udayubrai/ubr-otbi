-- ============================================================
-- REPORT  : Shipments Sales Orders (order-management)
-- MODULE  : 02_order-to-cash / order-management
-- TABLES  : WSH_DELIVERY_ASSIGNMENTS, WSH_DELIVERY_DETAILS, WSH_NEW_DELIVERIES
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 1009.sql (last saved 2025-07-28)
-- FAMILY  : F064 (variant)
-- TAGS    : shipments, sales-orders
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
 SELECT
                               WDD.SOURCE_SHIPMENT_ID
                             , WDD.SALES_ORDER_NUMBER
                             , WDD.SALES_ORDER_LINE_NUMBER
                           
                          
                            
							 , WdD.CARRIER_ID
							 , WDD.SERVICE_LEVEL
							 , WDD.MODE_OF_TRANSPORT
                        FROM
                               WSH_DELIVERY_DETAILS     WDD
                             , WSH_DELIVERY_ASSIGNMENTS WDA
                             , WSH_NEW_DELIVERIES       WND
                             -- , WSH_ORG_CARRIER_SERVICES PARTY
                        WHERE
                               1                          =1
                               AND WDD.DELIVERY_DETAIL_ID = WDA.DELIVERY_DETAIL_ID
                               AND WDA.DELIVERY_ID        = WND.DELIVERY_ID
                               AND WDD.RELEASED_STATUS IN ('S')
                                -- AND WdD.CARRIER_ID = PARTY.CARRIER_ID(+)
							   -- and WDD.MODE_OF_TRANSPORT = PARTY.MODE_OF_TRANSPORT(+)
							   -- AND WDD.SERVICE_LEVEL=PARTY.SERVICE_LEVEL(+)
							   and WDD.SALES_ORDER_NUMBER='515'