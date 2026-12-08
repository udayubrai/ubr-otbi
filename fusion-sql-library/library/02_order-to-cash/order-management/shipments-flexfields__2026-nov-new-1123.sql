-- ============================================================
-- REPORT  : Shipments Flexfields (order-management)
-- MODULE  : 02_order-to-cash / order-management
-- TABLES  : DOO_FULFILL_LINES_ALL, DOO_HEADERS_ALL, EGO_ITEM_EFF_B, MSC_SNAPSHOT_ITEMS
-- PARAMS  : :P_CALENDAR_YEAR
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 1123.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : shipments, flexfields
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
With MSC_SNAPSHOT_ITEMS AS
     (
                     SELECT DISTINCT
                                     EGO_ITEM_EFF_B.INVENTORY_ITEM_ID
                     FROM            EGO_ITEM_EFF_B
                     WHERE           EGO_ITEM_EFF_B.CONTEXT_CODE      = 'RegulatoryClaims'
                     AND             EGO_ITEM_EFF_B.ATTRIBUTE_CHAR1   = 'Sustainability'
                     AND             EGO_ITEM_EFF_B.ATTRIBUTE_CHAR3   = 'RSPO MB (KCO Mass Balance Required)'
                     AND             EGO_ITEM_EFF_B.INVENTORY_ITEM_ID = 100000030257526 )
SELECT
       TO_CHAR(DOO_FULFILL_LINES_ALL.ACTUAL_SHIP_DATE, 'YYYY') AS SHIPMENT_YEAR
     , DOO_FULFILL_LINES_ALL.INVENTORY_ITEM_ID                 AS FG_ITEM_ID
     , DOO_FULFILL_LINES_ALL.FULFILL_ORG_ID                    AS SHIPPING_ORG_ID
     , DOO_FULFILL_LINES_ALL.BILL_TO_CUSTOMER_ID               AS BILL_TO_CUSTOMER_ID
     , HEADER_ID
     , NVL(DOO_FULFILL_LINES_ALL.SHIPPED_QTY, 0)       SHIPPED_QTY
     , NVL(DOO_FULFILL_LINES_ALL.RMA_DELIVERED_QTY, 0) RMA_DELIVERED_QTY
       -- SUM(
       -- NVL(DOO_FULFILL_LINES_ALL.SHIPPED_QTY, 0)
       -- - NVL(DOO_FULFILL_LINES_ALL.RMA_DELIVERED_QTY, 0)
       -- )                                                         AS NET_SHIPPED_QTY
FROM   DOO_FULFILL_LINES_ALL
     , MSC_SNAPSHOT_ITEMS
WHERE -- Join (INNER): limit fulfillment lines to RSPO Mass Balance finished goods
       MSC_SNAPSHOT_ITEMS.INVENTORY_ITEM_ID = DOO_FULFILL_LINES_ALL.INVENTORY_ITEM_ID
       -- Filter: only shipped lines
AND    DOO_FULFILL_LINES_ALL.ACTUAL_SHIP_DATE IS NOT NULL
AND    DOO_FULFILL_LINES_ALL.BILL_TO_CUSTOMER_ID is not null
AND    EXISTS
       (
              SELECT
                     1
              FROM   DOO_HEADERS_all DHA
              WHERE  DOO_FULFILL_LINES_ALL.HEADER_ID = dha.HEADER_ID
              and    submitted_flag                  ='Y' )
       -- Filter: optional calendar year (NULL = all years)
AND    (
         :P_CALENDAR_YEAR IS NULL
         OR TO_CHAR(DOO_FULFILL_LINES_ALL.ACTUAL_SHIP_DATE, 'YYYY') = :P_CALENDAR_YEAR )
       -- GROUP BY
       -- TO_CHAR(DOO_FULFILL_LINES_ALL.ACTUAL_SHIP_DATE, 'YYYY'),
       -- DOO_FULFILL_LINES_ALL.INVENTORY_ITEM_ID,
       -- DOO_FULFILL_LINES_ALL.FULFILL_ORG_ID,
       -- DOO_FULFILL_LINES_ALL.BILL_TO_CUSTOMER_ID