-- ============================================================
-- REPORT  : Shipments (order-management)
-- MODULE  : 02_order-to-cash / order-management
-- TABLES  : HZ_PARTIES, WSH_NEW_DELIVERIES
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 423.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : shipments
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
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