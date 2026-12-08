-- ============================================================
-- REPORT  : Sales Orders Shipments (order-management)
-- MODULE  : 02_order-to-cash / order-management
-- TABLES  : DOO_FULFILL_LINES_ALL, DOO_HEADERS_ALL, EGO_ITEM_EFF_B, INV_ORG_PARAMETERS, RA_CUSTOMER_TRX_ALL
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 1157.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : sales-orders, shipments
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
/* =====================================================================
REPORT  : RSPO Customer Sales
MODEL   : Oracle Fusion 26C
BINDS   : :P_CALENDAR_YEAR  (NULL = all years)
:P_CUSTOMER_NAME  (NULL = all customers)
Change History:
Ver Date      Author  Description
1   09/21/26  AI      Initial Version 1.0
1   10/05/26  Uday    Added Comments and (+) joins
2   10/08/26  Uday      %RSPO rebuilt: ship-org-first BOM per FG, stop at RSPO ingredient,
ingredient qty x shortening-parent qty, palm from IMO (% w/w / 100),
duplicate BOM lines removed. Bind :P_SHORTENING_CATEGORY (default SHORTENING)
======================================================================= */
WITH
-- ===== CTE: CTO_ITEM_ORG_GT =====
-- Purpose: IMO organization (master org that holds palm raw materials and fallback structures).
CTO_ITEM_ORG_GT AS
(
       SELECT
              INV_ORG_PARAMETERS.ORGANIZATION_ID   AS ORGANIZATION_ID
            , INV_ORG_PARAMETERS.ORGANIZATION_CODE AS ORGANIZATION_CODE
       FROM   INV_ORG_PARAMETERS
       WHERE  INV_ORG_PARAMETERS.ORGANIZATION_CODE = 'IMO' )
-- ===== CTE: MSC_SNAPSHOT_ITEMS =====
-- Purpose: Finished goods carrying claim "RSPO MB (KCO Mass Balance Required)". 
,MSC_SNAPSHOT_ITEMS AS
(
                SELECT DISTINCT
                                EGO_ITEM_EFF_B.INVENTORY_ITEM_ID
                FROM            EGO_ITEM_EFF_B
                WHERE           EGO_ITEM_EFF_B.CONTEXT_CODE    = 'RegulatoryClaims'
                AND             EGO_ITEM_EFF_B.ATTRIBUTE_CHAR1 = 'Sustainability'
                AND             EGO_ITEM_EFF_B.ATTRIBUTE_CHAR3 = 'RSPO MB (KCO Mass Balance Required)' )
-- ===== CTE: RA_CUSTOMER_TRX_ALL =====
-- Purpose: Net shipped quantity (shipped - RMA delivered) by year / FG / ship org / customer.
,
RA_CUSTOMER_TRX_ALL AS
(
       SELECT  TO_CHAR(DOO_FULFILL_LINES_ALL.ACTUAL_SHIP_DATE, 'YYYY') AS SHIPMENT_YEAR,
           DOO_FULFILL_LINES_ALL.INVENTORY_ITEM_ID                  AS FG_ITEM_ID,
           DOO_FULFILL_LINES_ALL.FULFILL_ORG_ID                     AS SHIPPING_ORG_ID,
           DOO_FULFILL_LINES_ALL.BILL_TO_CUSTOMER_ID                AS BILL_TO_CUSTOMER_ID,
		    NVL(DOO_FULFILL_LINES_ALL.SHIPPED_QTY, 0) SHIPPED_QTY
               , NVL(DOO_FULFILL_LINES_ALL.RMA_DELIVERED_QTY, 0) RMA_DELIVERED_QTY, DHA.HEADER_ID, order_number
       FROM   DOO_FULFILL_LINES_ALL, DOO_HEADERS_ALL DHA
              -- MSC_SNAPSHOT_ITEMS
       WHERE 1=1-- Join (INNER): limit fulfillment lines to RSPO Mass Balance finished goods
              -- MSC_SNAPSHOT_ITEMS.INVENTORY_ITEM_ID = DOO_FULFILL_LINES_ALL.INVENTORY_ITEM_ID
       -- AND    DOO_FULFILL_LINES_ALL.ACTUAL_SHIP_DATE IS NOT NULL
       AND    DOO_FULFILL_LINES_ALL.BILL_TO_CUSTOMER_ID IS NOT NULL
	    AND DOO_FULFILL_LINES_ALL.HEADER_ID = DHA.HEADER_ID
              -- Only submitted sales orders (not RMA / other source docs)
       AND    EXISTS
              (
                     SELECT
                            1
                     FROM   DOO_HEADERS_ALL DHA
                     WHERE  DOO_FULFILL_LINES_ALL.HEADER_ID          = DHA.HEADER_ID
                     AND    DHA.SUBMITTED_FLAG                       = 'Y'
                     AND    NVL(DHA.SOURCE_DOCUMENT_TYPE_CODE, 'SO') = 'SO' )
              -- Filter: optional calendar year (NULL = all years)
       -- AND    (
                -- :P_CALENDAR_YEAR IS NULL
                -- OR TO_CHAR(DOO_FULFILL_LINES_ALL.ACTUAL_SHIP_DATE, 'YYYY') = :P_CALENDAR_YEAR )
       -- GROUP BY
       -- TO_CHAR(DOO_FULFILL_LINES_ALL.ACTUAL_SHIP_DATE, 'YYYY'),
       -- DOO_FULFILL_LINES_ALL.INVENTORY_ITEM_ID,
       -- DOO_FULFILL_LINES_ALL.FULFILL_ORG_ID,
       -- DOO_FULFILL_LINES_ALL.BILL_TO_CUSTOMER_ID
)
SELECT
       *
FROM   RA_CUSTOMER_TRX_ALL
-- where  INVENTORY_ITEM_ID     =100000030257526
where  FG_ITEM_ID     =100000030257526
-- and    FULFILL_ORG_ID=300000010654443