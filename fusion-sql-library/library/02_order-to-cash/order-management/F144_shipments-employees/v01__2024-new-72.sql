-- ============================================================
-- REPORT  : Shipments Employees (order-management)
-- MODULE  : 02_order-to-cash / order-management
-- TABLES  : HZ_PARTIES, WSH_DELIVERY_ASSIGNMENTS, WSH_DELIVERY_DETAILS, WSH_NEW_DELIVERIES
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 72.sql (last saved 2025-07-28)
-- FAMILY  : F144 (variant)
-- TAGS    : shipments, employees
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT DISTINCT
                               wdd.*
                          FROM
                                 WSH_DELIVERY_DETAILS     WDD
                               , WSH_DELIVERY_ASSIGNMENTS WDA
                               , WSH_NEW_DELIVERIES       WND
                               , HZ_PARTIES               PARTY
                               , HZ_PARTIES               PARTY1
                          WHERE
                                 1                          =1
                                 AND WDD.DELIVERY_DETAIL_ID = WDA.DELIVERY_DETAIL_ID
                                 AND WDA.DELIVERY_ID        = WND.DELIVERY_ID(+)
                                 AND WDD.RELEASED_STATUS IN ('C'
                                                           ,'D')
                                 AND wdd.CARRIER_ID                          = PARTY.PARTY_ID(+)
                                 AND WND.CARRIER_ID                          = PARTY1.PARTY_ID(+)
                                 -- and WDD.SPLIT_FROM_DELIVERY_DETAIL_ID is null
								 and WDD.SALES_ORDER_NUMBER='24300363.923640'
								 -- and wnd.DELIVERY_ID=264039