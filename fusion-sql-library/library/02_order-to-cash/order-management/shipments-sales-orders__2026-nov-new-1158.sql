-- ============================================================
-- REPORT  : Shipments Sales Orders (order-management)
-- MODULE  : 02_order-to-cash / order-management
-- TABLES  : DOO_FULFILL_LINES_ALL, DOO_HEADERS_ALL
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 1158.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : shipments, sales-orders
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
         TO_CHAR( COALESCE( DFL.ACTUAL_SHIP_DATE, DFL.FULFILLMENT_DATE, DFL.ACTUAL_COMPLETION_DATE ), 'YYYY' ) AS SHIPMENT_YEAR
       , DFL.INVENTORY_ITEM_ID                                                                                 AS FG_ITEM_ID
       , DFL.FULFILL_ORG_ID                                                                                    AS SHIPPING_ORG_ID
       , DFL.BILL_TO_CUSTOMER_ID
       , SUM(NVL(DFL.SHIPPED_QTY, 0))                                      AS SHIPPED_QTY
       , SUM(NVL(DFL.RMA_DELIVERED_QTY, 0))                                AS RMA_DELIVERED_QTY
       , SUM(NVL(DFL.SHIPPED_QTY, 0)) - SUM(NVL(DFL.RMA_DELIVERED_QTY, 0)) AS NET_SHIPPED_QTY
FROM     DOO_FULFILL_LINES_ALL                                             DFL
JOIN     DOO_HEADERS_ALL DHA
ON       DHA.HEADER_ID = DFL.HEADER_ID
WHERE    DFL.BILL_TO_CUSTOMER_ID IS NOT NULL
AND      DHA.SUBMITTED_FLAG                       = 'Y'
AND      NVL(DHA.SOURCE_DOCUMENT_TYPE_CODE, 'SO') = 'SO'
AND      DHA.ORDER_TYPE_CODE                      = 'STANDARD'
AND      COALESCE( DFL.ACTUAL_SHIP_DATE, DFL.FULFILLMENT_DATE, DFL.ACTUAL_COMPLETION_DATE ) IS NOT NULL
GROUP BY TO_CHAR( COALESCE( DFL.ACTUAL_SHIP_DATE, DFL.FULFILLMENT_DATE, DFL.ACTUAL_COMPLETION_DATE ), 'YYYY' )
       , DFL.INVENTORY_ITEM_ID
       , DFL.FULFILL_ORG_ID
       , DFL.BILL_TO_CUSTOMER_ID
ORDER BY SHIPMENT_YEAR
       , FG_ITEM_ID