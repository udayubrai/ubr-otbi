-- ============================================================
-- REPORT  : Customers Invoices (items)
-- MODULE  : 04_plan-make-move / items
-- TABLES  : DOO_FULFILL_LINES_ALL, DOO_HEADERS_ALL, EGO_ITEM_EFF_B, EGP_COMPONENTS_B, EGP_STRUCTURES_B, EGP_SYSTEM_ITEMS_B, EGP_SYSTEM_ITEMS_TL, HZ_CUST_ACCOUNTS, HZ_PARTIES, INV_ORG_PARAMETERS, MSC_SNAPSHOT_ITEMS, RA_CUSTOMER_TRX_ALL
-- PARAMS  : :P_CALENDAR_YEAR, :P_CUSTOMER_NAME
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 1139.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : customers, invoices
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
   2   10/08/26  AI      %RSPO rebuilt: single path-based BOM explosion per FG + ship org,
                         ship-org structure first / IMO fallback per item, palm from IMO,
                         stop at palm item, palm % w/w divided by 100
======================================================================= */

WITH

-- ===== CTE: CTO_ITEM_ORG_GT =====
-- Purpose: IMO organization (master org that holds palm raw materials and fallback structures).
CTO_ITEM_ORG_GT AS (
    SELECT INV_ORG_PARAMETERS.ORGANIZATION_ID   AS ORGANIZATION_ID,
           INV_ORG_PARAMETERS.ORGANIZATION_CODE AS ORGANIZATION_CODE
    FROM   INV_ORG_PARAMETERS
    WHERE  INV_ORG_PARAMETERS.ORGANIZATION_CODE = 'IMO'
),

-- ===== CTE: MSC_SNAPSHOT_ITEMS =====
-- Purpose: Finished goods carrying claim "RSPO MB (KCO Mass Balance Required)".
MSC_SNAPSHOT_ITEMS AS (
    SELECT DISTINCT
           EGO_ITEM_EFF_B.INVENTORY_ITEM_ID
    FROM   EGO_ITEM_EFF_B
    WHERE  EGO_ITEM_EFF_B.CONTEXT_CODE    = 'RegulatoryClaims'
      AND  EGO_ITEM_EFF_B.ATTRIBUTE_CHAR1 = 'Sustainability'
      AND  EGO_ITEM_EFF_B.ATTRIBUTE_CHAR3 = 'RSPO MB (KCO Mass Balance Required)'
),

-- ===== CTE: RA_CUSTOMER_TRX_ALL =====
-- Purpose: Net shipped quantity (shipped - RMA delivered) by year / FG / ship org / customer.
RA_CUSTOMER_TRX_ALL AS (
    SELECT /*+ MATERIALIZE */
           TO_CHAR(DOO_FULFILL_LINES_ALL.ACTUAL_SHIP_DATE, 'YYYY') AS SHIPMENT_YEAR,
           DOO_FULFILL_LINES_ALL.INVENTORY_ITEM_ID                  AS FG_ITEM_ID,
           DOO_FULFILL_LINES_ALL.FULFILL_ORG_ID                     AS SHIPPING_ORG_ID,
           DOO_FULFILL_LINES_ALL.BILL_TO_CUSTOMER_ID                AS BILL_TO_CUSTOMER_ID,
           SUM(
               NVL(DOO_FULFILL_LINES_ALL.SHIPPED_QTY, 0)
               - NVL(DOO_FULFILL_LINES_ALL.RMA_DELIVERED_QTY, 0)
           )                                                         AS NET_SHIPPED_QTY
    FROM   DOO_FULFILL_LINES_ALL,
           MSC_SNAPSHOT_ITEMS
    WHERE  -- Join (INNER): limit fulfillment lines to RSPO Mass Balance finished goods
           MSC_SNAPSHOT_ITEMS.INVENTORY_ITEM_ID = DOO_FULFILL_LINES_ALL.INVENTORY_ITEM_ID
      AND  DOO_FULFILL_LINES_ALL.ACTUAL_SHIP_DATE IS NOT NULL
      AND  DOO_FULFILL_LINES_ALL.BILL_TO_CUSTOMER_ID IS NOT NULL
           -- Only submitted sales orders (not RMA / other source docs)
      AND  EXISTS (
               SELECT 1
               FROM   DOO_HEADERS_ALL DHA
               WHERE  DOO_FULFILL_LINES_ALL.HEADER_ID = DHA.HEADER_ID
                 AND  DHA.SUBMITTED_FLAG = 'Y'
                 AND  NVL(DHA.SOURCE_DOCUMENT_TYPE_CODE, 'SO') = 'SO'
           )
           -- Filter: optional calendar year (NULL = all years)
      AND  (
               :P_CALENDAR_YEAR IS NULL
            OR TO_CHAR(DOO_FULFILL_LINES_ALL.ACTUAL_SHIP_DATE, 'YYYY') = :P_CALENDAR_YEAR
           )
    GROUP BY
           TO_CHAR(DOO_FULFILL_LINES_ALL.ACTUAL_SHIP_DATE, 'YYYY'),
           DOO_FULFILL_LINES_ALL.INVENTORY_ITEM_ID,
           DOO_FULFILL_LINES_ALL.FULFILL_ORG_ID,
           DOO_FULFILL_LINES_ALL.BILL_TO_CUSTOMER_ID
),

-- ===== CTE: ITEM_EFF =====
-- Purpose: Net weight (lb) per item.
ITEM_EFF AS (
    SELECT EGO_ITEM_EFF_B.ORGANIZATION_ID,
           EGO_ITEM_EFF_B.INVENTORY_ITEM_ID,
           NVL(EGO_ITEM_EFF_B.ATTRIBUTE_NUMBER1, 0) AS NET_WEIGHT
    FROM   EGO_ITEM_EFF_B
    WHERE  EGO_ITEM_EFF_B.CONTEXT_CODE = 'NetWeightDetails'
),

-- ===== CTE: FG_ROOTS =====
-- Purpose: Distinct FG + shipping org combinations to explode (start points).
FG_ROOTS AS (
    SELECT DISTINCT
           RA_CUSTOMER_TRX_ALL.FG_ITEM_ID,
           RA_CUSTOMER_TRX_ALL.SHIPPING_ORG_ID
    FROM   RA_CUSTOMER_TRX_ALL
),

-- ===== CTE: SCOPE_ORGS =====
-- Purpose: Orgs whose structures are needed: IMO (fallback / palm) + every shipping org.
SCOPE_ORGS AS (
    SELECT CTO_ITEM_ORG_GT.ORGANIZATION_ID AS ORG_ID FROM CTO_ITEM_ORG_GT
    UNION
    SELECT FG_ROOTS.SHIPPING_ORG_ID        AS ORG_ID FROM FG_ROOTS
),

-- ===== CTE: PALM_ITEMS =====
-- Purpose: Palm raw materials, identified in IMO (item id is the same in every org).
PALM_ITEMS AS (
    SELECT PALM_B.INVENTORY_ITEM_ID
    FROM   EGP_SYSTEM_ITEMS_B PALM_B,
           CTO_ITEM_ORG_GT
    WHERE  -- Join (INNER): palm items exist only in IMO
           PALM_B.ORGANIZATION_ID = CTO_ITEM_ORG_GT.ORGANIZATION_ID
      AND  PALM_B.ITEM_NUMBER IN ('SB000665', 'SB010097')
),

-- ===== CTE: BOM_LINES =====
-- Purpose: Active BOM component lines (parent -> child) for IMO and shipping orgs,
--          with yield-adjusted factor and palm flag on the child.
BOM_LINES AS (
    SELECT /*+ MATERIALIZE PARALLEL */
           TO_NUMBER(EGP_STRUCTURES_B.PK1_VALUE) AS PARENT_ITEM_ID,
           TO_NUMBER(EGP_STRUCTURES_B.PK2_VALUE) AS PARENT_ORG_ID,
           TO_NUMBER(EGP_COMPONENTS_B.PK1_VALUE) AS CHILD_ITEM_ID,
           TO_NUMBER(EGP_COMPONENTS_B.PK2_VALUE) AS CHILD_ORG_ID,
           EGP_COMPONENTS_B.COMPONENT_QUANTITY,
           EGP_COMPONENTS_B.COMPONENT_QUANTITY
               / NULLIF(NVL(EGP_COMPONENTS_B.COMPONENT_YIELD_FACTOR, 1), 0) AS EFFECTIVE_COMPONENT_FACTOR,
           CASE WHEN PALM_ITEMS.INVENTORY_ITEM_ID IS NOT NULL THEN 1 ELSE 0 END AS IS_PALM
    FROM   EGP_STRUCTURES_B,
           EGP_COMPONENTS_B,
           SCOPE_ORGS,
           PALM_ITEMS
    WHERE  -- Join (INNER): BOM header -> its component lines
           EGP_COMPONENTS_B.BILL_SEQUENCE_ID = EGP_STRUCTURES_B.BILL_SEQUENCE_ID
           -- Join (INNER): keep only structures owned by an org in scope
      AND  TO_NUMBER(EGP_STRUCTURES_B.PK2_VALUE) = SCOPE_ORGS.ORG_ID
           -- Join (OUTER): flag child as palm raw material
      AND  PALM_ITEMS.INVENTORY_ITEM_ID (+) = TO_NUMBER(EGP_COMPONENTS_B.PK1_VALUE)
      AND  EGP_STRUCTURES_B.OBJ_NAME = 'EGO_ITEM'
      AND  EGP_COMPONENTS_B.IMPLEMENTATION_DATE IS NOT NULL
      AND  NVL(EGP_COMPONENTS_B.DISABLE_DATE, SYSDATE + 1) > SYSDATE
),

-- ===== CTE: PARENT_HAS_BOM =====
-- Purpose: (item, org) pairs that own a structure with at least one active line.
PARENT_HAS_BOM AS (
    SELECT DISTINCT
           BOM_LINES.PARENT_ITEM_ID,
           BOM_LINES.PARENT_ORG_ID
    FROM   BOM_LINES
),

-- ===== CTE: BOM_LINES_SEL =====
-- Purpose: Effective BOM lines per SHIPPING ORG: the ship-org structure if the item has one
--          there, otherwise the IMO structure (decided per parent item).
BOM_LINES_SEL AS (
    SELECT /*+ MATERIALIZE */
           SCOPE_ORGS.ORG_ID AS SHIP_ORG_ID,
           BOM_LINES.PARENT_ITEM_ID,
           BOM_LINES.CHILD_ITEM_ID,
           BOM_LINES.CHILD_ORG_ID,
           BOM_LINES.COMPONENT_QUANTITY,
           BOM_LINES.EFFECTIVE_COMPONENT_FACTOR,
           BOM_LINES.IS_PALM
    FROM   SCOPE_ORGS,
           BOM_LINES
    WHERE  -- Branch 1: item has its own structure in the ship org
           BOM_LINES.PARENT_ORG_ID = SCOPE_ORGS.ORG_ID
    UNION ALL
    SELECT SCOPE_ORGS.ORG_ID AS SHIP_ORG_ID,
           BOM_LINES.PARENT_ITEM_ID,
           BOM_LINES.CHILD_ITEM_ID,
           BOM_LINES.CHILD_ORG_ID,
           BOM_LINES.COMPONENT_QUANTITY,
           BOM_LINES.EFFECTIVE_COMPONENT_FACTOR,
           BOM_LINES.IS_PALM
    FROM   SCOPE_ORGS,
           CTO_ITEM_ORG_GT,
           BOM_LINES,
           PARENT_HAS_BOM
    WHERE  -- Branch 2: IMO structure, only where the item has NO structure in the ship org
           BOM_LINES.PARENT_ORG_ID      = CTO_ITEM_ORG_GT.ORGANIZATION_ID
      AND  SCOPE_ORGS.ORG_ID           <> CTO_ITEM_ORG_GT.ORGANIZATION_ID
           -- Join (OUTER) anti-join: does the parent item have a structure in the ship org?
      AND  PARENT_HAS_BOM.PARENT_ITEM_ID (+) = BOM_LINES.PARENT_ITEM_ID
      AND  PARENT_HAS_BOM.PARENT_ORG_ID  (+) = SCOPE_ORGS.ORG_ID
      AND  PARENT_HAS_BOM.PARENT_ITEM_ID IS NULL
),

-- ===== CTE: BOM_FLAT_FG (recursive) =====
-- Purpose: Multi-level explosion per FG + ship org with cumulative factor along the path.
--          Stops at palm items. Cycle-safe via BOM_PATH, depth capped at 25.
BOM_FLAT_FG (
    ROOT_FG_ITEM_ID,
    SHIP_ORG_ID,
    CHILD_ITEM_ID,
    IS_PALM,
    BOM_LEVEL,
    CUMULATIVE_FACTOR,
    BOM_PATH
) AS (
    -- Anchor: level-1 components of each FG (ship-org structure, else IMO)
    SELECT FG_ROOTS.FG_ITEM_ID,
           FG_ROOTS.SHIPPING_ORG_ID,
           BOM_LINES_SEL.CHILD_ITEM_ID,
           BOM_LINES_SEL.IS_PALM,
           1,
           BOM_LINES_SEL.EFFECTIVE_COMPONENT_FACTOR,
           '/' || TO_CHAR(FG_ROOTS.FG_ITEM_ID) || '/' || TO_CHAR(BOM_LINES_SEL.CHILD_ITEM_ID) || '/'
    FROM   FG_ROOTS,
           BOM_LINES_SEL
    WHERE  -- Join (INNER): FG + ship org -> its effective direct components
           BOM_LINES_SEL.SHIP_ORG_ID    = FG_ROOTS.SHIPPING_ORG_ID
      AND  BOM_LINES_SEL.PARENT_ITEM_ID = FG_ROOTS.FG_ITEM_ID
    UNION ALL
    -- Recursive: child becomes parent; qty multiplied down the path; no descent below palm
    SELECT BOM_FLAT_FG.ROOT_FG_ITEM_ID,
           BOM_FLAT_FG.SHIP_ORG_ID,
           BOM_LINES_SEL.CHILD_ITEM_ID,
           BOM_LINES_SEL.IS_PALM,
           BOM_FLAT_FG.BOM_LEVEL + 1,
           BOM_FLAT_FG.CUMULATIVE_FACTOR * BOM_LINES_SEL.EFFECTIVE_COMPONENT_FACTOR,
           BOM_FLAT_FG.BOM_PATH || TO_CHAR(BOM_LINES_SEL.CHILD_ITEM_ID) || '/'
    FROM   BOM_FLAT_FG,
           BOM_LINES_SEL
    WHERE  -- Join (INNER): same ship org; previous child is the next parent (org choice per item)
           BOM_LINES_SEL.SHIP_ORG_ID    = BOM_FLAT_FG.SHIP_ORG_ID
      AND  BOM_LINES_SEL.PARENT_ITEM_ID = BOM_FLAT_FG.CHILD_ITEM_ID
      AND  BOM_FLAT_FG.IS_PALM = 0
      AND  BOM_FLAT_FG.BOM_LEVEL < 25
      AND  INSTR(BOM_FLAT_FG.BOM_PATH, '/' || TO_CHAR(BOM_LINES_SEL.CHILD_ITEM_ID) || '/') = 0
),

-- ===== CTE: FG_PALM_USAGE =====
-- Purpose: %RSPO = palm quantity per ONE FG = SUM(path factor to each palm item) / 100
--          (palm lines are % w/w).  750-1141: .04*1*76.982/100 + .06*96/100 = 0.0883928
FG_PALM_USAGE AS (
    SELECT BOM_FLAT_FG.ROOT_FG_ITEM_ID,
           BOM_FLAT_FG.SHIP_ORG_ID,
           SUM(BOM_FLAT_FG.CUMULATIVE_FACTOR) / 100 AS PALM_QTY_PER_ONE_FG
    FROM   BOM_FLAT_FG
    WHERE  BOM_FLAT_FG.IS_PALM = 1
    GROUP BY
           BOM_FLAT_FG.ROOT_FG_ITEM_ID,
           BOM_FLAT_FG.SHIP_ORG_ID
),

-- ===== CTE: FG_CONSUMER_UNITS =====
-- Purpose: Consumer units (child items of type 'CU') per primary UOM of each FG + ship org.
FG_CONSUMER_UNITS AS (
    SELECT BOM_LINES_SEL.PARENT_ITEM_ID AS FG_ITEM_ID,
           BOM_LINES_SEL.SHIP_ORG_ID    AS SHIP_ORG_ID,
           SUM(BOM_LINES_SEL.COMPONENT_QUANTITY) AS CONSUMER_UNITS_PER_PRIMARY_UOM
    FROM   BOM_LINES_SEL,
           FG_ROOTS,
           EGP_SYSTEM_ITEMS_B CU_ITEM_B
    WHERE  -- Join (INNER): only FGs / ship orgs in the report
           BOM_LINES_SEL.PARENT_ITEM_ID = FG_ROOTS.FG_ITEM_ID
      AND  BOM_LINES_SEL.SHIP_ORG_ID    = FG_ROOTS.SHIPPING_ORG_ID
           -- Join (INNER): BOM child -> item master to read ITEM_TYPE
      AND  CU_ITEM_B.INVENTORY_ITEM_ID  = BOM_LINES_SEL.CHILD_ITEM_ID
      AND  CU_ITEM_B.ORGANIZATION_ID    = BOM_LINES_SEL.CHILD_ORG_ID
      AND  CU_ITEM_B.ITEM_TYPE          = 'CU'
    GROUP BY
           BOM_LINES_SEL.PARENT_ITEM_ID,
           BOM_LINES_SEL.SHIP_ORG_ID
)

-- ===== MAIN SELECT =====
-- Purpose: Enrich shipments with item, org, customer, consumer-unit and palm data.
SELECT
    RA_CUSTOMER_TRX_ALL.SHIPMENT_YEAR                                                 AS Year,
    FG_B.ITEM_NUMBER                                                                  AS "Item Number",
    FG_TL.DESCRIPTION                                                                 AS Item_Description,
    SHIP_ORG.ORGANIZATION_CODE                                                        AS Shipping_Organization_Code,
    CUST_PARTY.PARTY_NAME                                                             AS Customer,
    RA_CUSTOMER_TRX_ALL.NET_SHIPPED_QTY                                               AS Quantity_Shipped,
    FG_B.PRIMARY_UOM_CODE                                                             AS UOM,
    NVL(FG_CONSUMER_UNITS.CONSUMER_UNITS_PER_PRIMARY_UOM, 1)                          AS Consumer_Units,
    RA_CUSTOMER_TRX_ALL.NET_SHIPPED_QTY
        * NVL(FG_CONSUMER_UNITS.CONSUMER_UNITS_PER_PRIMARY_UOM, 1)                    AS Consumer_Units_Shipped,
    ROUND(RA_CUSTOMER_TRX_ALL.NET_SHIPPED_QTY * NVL(ITEM_EFF.NET_WEIGHT, 0), 6)       AS Sum_of_Net_Weight_in_Pounds,
    ROUND(RA_CUSTOMER_TRX_ALL.NET_SHIPPED_QTY * NVL(ITEM_EFF.NET_WEIGHT, 0)
          * 0.000453592, 6)                                                           AS Sum_of_Net_Weight_in_Metric_Tonnes,
    ROUND(NVL(FG_PALM_USAGE.PALM_QTY_PER_ONE_FG, 0)
          * RA_CUSTOMER_TRX_ALL.NET_SHIPPED_QTY
          * NVL(ITEM_EFF.NET_WEIGHT, 0), 6)                                           AS RSPO_Qty_Shipped_in_Pounds,
    ROUND(NVL(FG_PALM_USAGE.PALM_QTY_PER_ONE_FG, 0)
          * RA_CUSTOMER_TRX_ALL.NET_SHIPPED_QTY
          * NVL(ITEM_EFF.NET_WEIGHT, 0)
          * 0.000453592, 6)                                                           AS RSPO_Qty_Shipped_in_Metric_Tonnes,
    ROUND(NVL(FG_PALM_USAGE.PALM_QTY_PER_ONE_FG, 0) , 6)                                          AS per_RSPO
FROM   RA_CUSTOMER_TRX_ALL,
       EGP_SYSTEM_ITEMS_B  FG_B,
       EGP_SYSTEM_ITEMS_TL FG_TL,
       INV_ORG_PARAMETERS  SHIP_ORG,
       HZ_CUST_ACCOUNTS    CUST_ACCT,
       HZ_PARTIES          CUST_PARTY,
       FG_CONSUMER_UNITS,
       FG_PALM_USAGE,
       ITEM_EFF
WHERE  -- Join (OUTER): shipment -> item master in the shipping org
       FG_B.INVENTORY_ITEM_ID (+) = RA_CUSTOMER_TRX_ALL.FG_ITEM_ID
  AND  FG_B.ORGANIZATION_ID   (+) = RA_CUSTOMER_TRX_ALL.SHIPPING_ORG_ID
       -- Join (OUTER): item -> net weight
  AND  ITEM_EFF.INVENTORY_ITEM_ID (+) = RA_CUSTOMER_TRX_ALL.FG_ITEM_ID
       -- Join (OUTER): shipment -> item description in session language
  AND  FG_TL.INVENTORY_ITEM_ID (+) = RA_CUSTOMER_TRX_ALL.FG_ITEM_ID
  AND  FG_TL.ORGANIZATION_ID   (+) = RA_CUSTOMER_TRX_ALL.SHIPPING_ORG_ID
  AND  FG_TL.LANGUAGE          (+) = USERENV('LANG')
       -- Join (OUTER): shipment -> shipping organization code
  AND  SHIP_ORG.ORGANIZATION_ID (+) = RA_CUSTOMER_TRX_ALL.SHIPPING_ORG_ID
       -- Join (OUTER): shipment -> bill-to customer account
  AND  CUST_ACCT.CUST_ACCOUNT_ID (+) = RA_CUSTOMER_TRX_ALL.BILL_TO_CUSTOMER_ID
       -- Join (OUTER): customer account -> party (customer name)
  AND  CUST_PARTY.PARTY_ID (+) = CUST_ACCT.PARTY_ID
       -- Join (OUTER): FG + ship org -> consumer units
  AND  FG_CONSUMER_UNITS.FG_ITEM_ID (+) = RA_CUSTOMER_TRX_ALL.FG_ITEM_ID
  AND  FG_CONSUMER_UNITS.SHIP_ORG_ID (+) = RA_CUSTOMER_TRX_ALL.SHIPPING_ORG_ID
       -- Join (OUTER): FG + ship org -> palm quantity per unit (%RSPO)
  AND  FG_PALM_USAGE.ROOT_FG_ITEM_ID (+) = RA_CUSTOMER_TRX_ALL.FG_ITEM_ID
  AND  FG_PALM_USAGE.SHIP_ORG_ID     (+) = RA_CUSTOMER_TRX_ALL.SHIPPING_ORG_ID
  AND FG_B.ITEM_NUMBER='750-1141'
       -- Filter: optional customer (NULL = all customers)
  AND  (
           :P_CUSTOMER_NAME IS NULL
        OR CUST_PARTY.PARTY_NAME = :P_CUSTOMER_NAME
       )
ORDER BY
    RA_CUSTOMER_TRX_ALL.SHIPMENT_YEAR,
    CUST_PARTY.PARTY_NAME,
    FG_B.ITEM_NUMBER,
    SHIP_ORG.ORGANIZATION_CODE