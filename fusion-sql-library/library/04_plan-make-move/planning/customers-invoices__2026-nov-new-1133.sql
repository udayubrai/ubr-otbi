-- ============================================================
-- REPORT  : Customers Invoices (planning)
-- MODULE  : 04_plan-make-move / planning
-- TABLES  : DOO_FULFILL_LINES_ALL, DOO_HEADERS_ALL, EGO_ITEM_EFF_B, EGP_CATEGORIES_TL, EGP_COMPONENTS_B, EGP_ITEM_CATEGORIES, EGP_STRUCTURES_B, EGP_SYSTEM_ITEMS_B, EGP_SYSTEM_ITEMS_TL, HZ_CUST_ACCOUNTS, HZ_PARTIES, INV_ORG_PARAMETERS, MSC_ITEMORGDEP_GT, MSC_ITEMORGDEP_IMO, MSC_SNAPSHOT_ITEMS, RA_CUSTOMER_TRX_ALL
-- PARAMS  : :P_CALENDAR_YEAR, :P_CUSTOMER_NAME
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 1133.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : customers, invoices
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
/* =====================================================================
   REPORT  : RSPO Customer Sales
   MODEL   : Oracle Fusion 26C
   BINDS   : :P_CALENDAR_YEAR  (NULL = all years)
             :P_CUSTOMER_NAME  (NULL = all customers)
=======================================================================================
Change History:
Ver   Date           Author        Description
--   --------       -------        -------------------------------
1    09/21/26        AI        Initial Version 1.0
1    10/05/26        Uday      Added Comments and (+) joins
2    10/15/26        AI        Revised: shipping-org BOM preference, shortening
                               parent rule, palm substance from IMO only
======================================================================================== */

WITH

-- ===== CTE: CTO_ITEM_ORG_GT =====
-- Purpose: Inventory organization in scope (org code IMO).
CTO_ITEM_ORG_GT AS (
    SELECT INV_ORG_PARAMETERS.ORGANIZATION_ID   AS ORGANIZATION_ID,
           INV_ORG_PARAMETERS.ORGANIZATION_CODE AS ORGANIZATION_CODE
    FROM   INV_ORG_PARAMETERS
    WHERE  INV_ORG_PARAMETERS.ORGANIZATION_CODE = 'IMO'
),

-- ===== CTE: MSC_SNAPSHOT_ITEMS =====
-- Purpose: Finished-good items with claim "RSPO MB (KCO Mass Balance Required)".
MSC_SNAPSHOT_ITEMS AS (
    SELECT DISTINCT
           EGO_ITEM_EFF_B.INVENTORY_ITEM_ID
    FROM   EGO_ITEM_EFF_B
    WHERE  EGO_ITEM_EFF_B.CONTEXT_CODE    = 'RegulatoryClaims'
      AND  EGO_ITEM_EFF_B.ATTRIBUTE_CHAR1 = 'Sustainability'
      AND  EGO_ITEM_EFF_B.ATTRIBUTE_CHAR3 = 'RSPO MB (KCO Mass Balance Required)'
),

-- ===== CTE: VCS_VMI_REPLENISHMENT_ITEMS =====
-- Purpose: Ingredient items carrying a sustainability claim
VCS_VMI_REPLENISHMENT_ITEMS AS (
    SELECT DISTINCT
           EGO_ITEM_EFF_B.INVENTORY_ITEM_ID,
           EGO_ITEM_EFF_B.ATTRIBUTE_CHAR3 AS SUSTAINABILITY_CLAIM
    FROM   EGO_ITEM_EFF_B
    WHERE  EGO_ITEM_EFF_B.CONTEXT_CODE    = 'RegulatoryClaims'
      AND  EGO_ITEM_EFF_B.ATTRIBUTE_CHAR1 = 'Sustainability'
      AND  EGO_ITEM_EFF_B.ATTRIBUTE_CHAR3 IN (
               'RSPO MB (KCO Mass Balance Not Required)',
               'RSPO MB (KCO Mass Balance Required)',
               'RSPO Segregated',
               'Conventional Palm'
           )
),

-- ===== CTE: SHORTENING_ITEMS =====
-- Purpose: Items belonging to a "Shortening" category.
--          Adjust the category filter to match your category set / name.
SHORTENING_ITEMS AS (
    SELECT DISTINCT IC.INVENTORY_ITEM_ID
    FROM   EGP_ITEM_CATEGORIES IC
    JOIN   EGP_CATEGORIES_TL CTL
      ON   IC.CATEGORY_ID = CTL.CATEGORY_ID
    WHERE  CTL.LANGUAGE = USERENV('LANG')
      AND  UPPER(CTL.CATEGORY_NAME) LIKE '%SHORTENING%'
),

-- ===== CTE: SHIP_FG_ORG_PAIRS =====
-- Purpose: Distinct (FG, shipping org) pairs from shipments in scope.
--          Used to determine which BOM org to use per FG.
SHIP_FG_ORG_PAIRS AS (
    SELECT DISTINCT
           DFL.INVENTORY_ITEM_ID AS FG_ITEM_ID,
           DFL.FULFILL_ORG_ID    AS SHIPPING_ORG_ID
    FROM   DOO_FULFILL_LINES_ALL DFL
    WHERE  DFL.ACTUAL_SHIP_DATE IS NOT NULL
      AND  DFL.BILL_TO_CUSTOMER_ID IS NOT NULL
      AND  DFL.INVENTORY_ITEM_ID IN (
               SELECT MSC_SNAPSHOT_ITEMS.INVENTORY_ITEM_ID
               FROM   MSC_SNAPSHOT_ITEMS
           )
      AND  EXISTS (
               SELECT 1
               FROM   DOO_HEADERS_ALL DHA
               WHERE  DFL.HEADER_ID = DHA.HEADER_ID
                 AND  DHA.SUBMITTED_FLAG = 'Y'
                 AND  NVL(DHA.SOURCE_DOCUMENT_TYPE_CODE, 'SO') = 'SO'
           )
      AND  (
               :P_CALENDAR_YEAR IS NULL
            OR TO_CHAR(DFL.ACTUAL_SHIP_DATE, 'YYYY') = :P_CALENDAR_YEAR
           )
),

-- ===== CTE: ALL_RELEVANT_ORGS =====
-- Purpose: All organizations we need BOM lines for (IMO + every shipping org).
ALL_RELEVANT_ORGS AS (
    SELECT ORGANIZATION_ID FROM CTO_ITEM_ORG_GT
    UNION
    SELECT SHIPPING_ORG_ID AS ORGANIZATION_ID FROM SHIP_FG_ORG_PAIRS
),

-- ===== CTE: MSC_ITEMORGDEP_GT =====
-- Purpose: BOM parent -> child rows for ALL relevant orgs (IMO + shipping orgs),
--          with yield-adjusted factor.
MSC_ITEMORGDEP_GT AS (
    SELECT TO_NUMBER(EGP_STRUCTURES_B.PK1_VALUE) AS PARENT_ITEM_ID,
           TO_NUMBER(EGP_STRUCTURES_B.PK2_VALUE) AS PARENT_ORG_ID,
           TO_NUMBER(EGP_COMPONENTS_B.PK1_VALUE) AS CHILD_ITEM_ID,
           TO_NUMBER(EGP_COMPONENTS_B.PK2_VALUE) AS CHILD_ORG_ID,
           EGP_COMPONENTS_B.COMPONENT_QUANTITY,
           NVL(EGP_COMPONENTS_B.COMPONENT_YIELD_FACTOR, 1) AS COMPONENT_YIELD_FACTOR,
           EGP_COMPONENTS_B.COMPONENT_QUANTITY
               / NULLIF(NVL(EGP_COMPONENTS_B.COMPONENT_YIELD_FACTOR, 1), 0)
               AS EFFECTIVE_COMPONENT_FACTOR
    FROM   EGP_STRUCTURES_B,
           EGP_COMPONENTS_B
    WHERE  EGP_COMPONENTS_B.BILL_SEQUENCE_ID (+) = EGP_STRUCTURES_B.BILL_SEQUENCE_ID
      AND  EGP_STRUCTURES_B.OBJ_NAME = 'EGO_ITEM'
      AND  EGP_COMPONENTS_B.IMPLEMENTATION_DATE IS NOT NULL
      AND  NVL(EGP_COMPONENTS_B.DISABLE_DATE, SYSDATE + 1) > SYSDATE
      AND  TO_NUMBER(EGP_STRUCTURES_B.PK2_VALUE) IN (
               SELECT ALL_RELEVANT_ORGS.ORGANIZATION_ID
               FROM   ALL_RELEVANT_ORGS
           )
),

-- ===== CTE: MSC_ITEMORGDEP_IMO =====
-- Purpose: BOM lines for IMO only.
--          Used for ingredient -> palm substance explosion (palm is only in IMO).
MSC_ITEMORGDEP_IMO AS (
    SELECT M.*
    FROM   MSC_ITEMORGDEP_GT M
    WHERE  M.PARENT_ORG_ID IN (
               SELECT CTO_ITEM_ORG_GT.ORGANIZATION_ID
               FROM   CTO_ITEM_ORG_GT
           )
),

-- ===== CTE: FG_BOM_ORG =====
-- Purpose: For each (FG, shipping org) pair, determine the BOM org:
--          shipping org if FG has a BOM there, otherwise IMO.
FG_BOM_ORG AS (
    SELECT SHIP_FG_ORG_PAIRS.FG_ITEM_ID,
           SHIP_FG_ORG_PAIRS.SHIPPING_ORG_ID,
           CASE
               WHEN EXISTS (
                   SELECT 1
                   FROM   MSC_ITEMORGDEP_GT M
                   WHERE  M.PARENT_ITEM_ID = SHIP_FG_ORG_PAIRS.FG_ITEM_ID
                     AND  M.PARENT_ORG_ID  = SHIP_FG_ORG_PAIRS.SHIPPING_ORG_ID
               )
               THEN SHIP_FG_ORG_PAIRS.SHIPPING_ORG_ID
               ELSE (SELECT CTO_ITEM_ORG_GT.ORGANIZATION_ID FROM CTO_ITEM_ORG_GT)
           END AS FG_BOM_ORG_ID
    FROM   SHIP_FG_ORG_PAIRS
),

-- ===== CTE: FG_BOM_ROOTS =====
-- Purpose: Start points for the FG BOM explosion (one per FG / shipping org).
FG_BOM_ROOTS AS (
    SELECT DISTINCT
           FG_BOM_ORG.FG_ITEM_ID      AS ROOT_FG_ITEM_ID,
           FG_BOM_ORG.SHIPPING_ORG_ID AS ROOT_SHIPPING_ORG_ID,
           FG_BOM_ORG.FG_BOM_ORG_ID   AS ROOT_FG_ORG_ID
    FROM   FG_BOM_ORG
),

-- ===== CTE: BOM_FLAT_FG (recursive) =====
-- Purpose: Multi-level BOM explosion per FG with cumulative factor,
--          immediate parent tracking, and parent cumulative factor.
--          Cycle-safe through BOM_PATH, depth capped at 25 levels.
BOM_FLAT_FG (
    ROOT_FG_ITEM_ID,
    ROOT_SHIPPING_ORG_ID,
    ROOT_FG_ORG_ID,
    PARENT_ITEM_ID,
    PARENT_ORG_ID,
    CHILD_ITEM_ID,
    CHILD_ORG_ID,
    BOM_LEVEL,
    CUMULATIVE_FACTOR,
    PARENT_CUMULATIVE_FACTOR,
    IMMEDIATE_PARENT_ITEM_ID,
    IMMEDIATE_PARENT_ORG_ID,
    BOM_PATH
) AS (
    -- Anchor member: level-1 components of each root FG
    SELECT FG_BOM_ROOTS.ROOT_FG_ITEM_ID,
           FG_BOM_ROOTS.ROOT_SHIPPING_ORG_ID,
           FG_BOM_ROOTS.ROOT_FG_ORG_ID,
           MSC_ITEMORGDEP_GT.PARENT_ITEM_ID,
           MSC_ITEMORGDEP_GT.PARENT_ORG_ID,
           MSC_ITEMORGDEP_GT.CHILD_ITEM_ID,
           MSC_ITEMORGDEP_GT.CHILD_ORG_ID,
           1 AS BOM_LEVEL,
           MSC_ITEMORGDEP_GT.EFFECTIVE_COMPONENT_FACTOR AS CUMULATIVE_FACTOR,
           1 AS PARENT_CUMULATIVE_FACTOR,
           MSC_ITEMORGDEP_GT.PARENT_ITEM_ID AS IMMEDIATE_PARENT_ITEM_ID,
           MSC_ITEMORGDEP_GT.PARENT_ORG_ID  AS IMMEDIATE_PARENT_ORG_ID,
           '/' || TO_CHAR(MSC_ITEMORGDEP_GT.PARENT_ITEM_ID)
               || ':' || TO_CHAR(MSC_ITEMORGDEP_GT.PARENT_ORG_ID)
               || '/' || TO_CHAR(MSC_ITEMORGDEP_GT.CHILD_ITEM_ID)
               || ':' || TO_CHAR(MSC_ITEMORGDEP_GT.CHILD_ORG_ID)
               || '/' AS BOM_PATH
    FROM   FG_BOM_ROOTS,
           MSC_ITEMORGDEP_GT
    WHERE  MSC_ITEMORGDEP_GT.PARENT_ITEM_ID = FG_BOM_ROOTS.ROOT_FG_ITEM_ID
      AND  MSC_ITEMORGDEP_GT.PARENT_ORG_ID  = FG_BOM_ROOTS.ROOT_FG_ORG_ID
    UNION ALL
    -- Recursive member: explode every child as a parent of the next level
    SELECT BOM_FLAT_FG.ROOT_FG_ITEM_ID,
           BOM_FLAT_FG.ROOT_SHIPPING_ORG_ID,
           BOM_FLAT_FG.ROOT_FG_ORG_ID,
           BOM_FLAT_R.PARENT_ITEM_ID,
           BOM_FLAT_R.PARENT_ORG_ID,
           BOM_FLAT_R.CHILD_ITEM_ID,
           BOM_FLAT_R.CHILD_ORG_ID,
           BOM_FLAT_FG.BOM_LEVEL + 1,
           BOM_FLAT_FG.CUMULATIVE_FACTOR * BOM_FLAT_R.EFFECTIVE_COMPONENT_FACTOR,
           BOM_FLAT_FG.CUMULATIVE_FACTOR AS PARENT_CUMULATIVE_FACTOR,
           BOM_FLAT_R.PARENT_ITEM_ID AS IMMEDIATE_PARENT_ITEM_ID,
           BOM_FLAT_R.PARENT_ORG_ID  AS IMMEDIATE_PARENT_ORG_ID,
           BOM_FLAT_FG.BOM_PATH
               || TO_CHAR(BOM_FLAT_R.CHILD_ITEM_ID)
               || ':' || TO_CHAR(BOM_FLAT_R.CHILD_ORG_ID)
               || '/'
    FROM   BOM_FLAT_FG,
           MSC_ITEMORGDEP_GT BOM_FLAT_R
    WHERE  BOM_FLAT_R.PARENT_ITEM_ID = BOM_FLAT_FG.CHILD_ITEM_ID
      AND  BOM_FLAT_R.PARENT_ORG_ID  = BOM_FLAT_FG.CHILD_ORG_ID
      AND  BOM_FLAT_FG.BOM_LEVEL < 25
      AND  INSTR(
               BOM_FLAT_FG.BOM_PATH,
               '/' || TO_CHAR(BOM_FLAT_R.CHILD_ITEM_ID)
                   || ':' || TO_CHAR(BOM_FLAT_R.CHILD_ORG_ID)
                   || '/'
           ) = 0
),

-- ===== CTE: FG_INGREDIENT_USAGE =====
-- Purpose: For each claim-bearing ingredient found in the FG BOM, track:
--          - ingredient cumulative factor in FG
--          - immediate parent item/org
--          - parent cumulative factor (used when parent is a shortening item)
FG_INGREDIENT_USAGE AS (
    SELECT BOM_FLAT_FG.ROOT_FG_ITEM_ID,
           BOM_FLAT_FG.ROOT_SHIPPING_ORG_ID,
           BOM_FLAT_FG.ROOT_FG_ORG_ID,
           BOM_FLAT_FG.CHILD_ITEM_ID          AS INGREDIENT_ITEM_ID,
           BOM_FLAT_FG.CUMULATIVE_FACTOR      AS INGREDIENT_QTY_PER_ONE_FG,
           BOM_FLAT_FG.PARENT_CUMULATIVE_FACTOR,
           BOM_FLAT_FG.IMMEDIATE_PARENT_ITEM_ID,
           BOM_FLAT_FG.IMMEDIATE_PARENT_ORG_ID
    FROM   BOM_FLAT_FG,
           VCS_VMI_REPLENISHMENT_ITEMS
    WHERE  VCS_VMI_REPLENISHMENT_ITEMS.INVENTORY_ITEM_ID = BOM_FLAT_FG.CHILD_ITEM_ID
),

-- ===== CTE: FG_INGREDIENT_WITH_SHORTENING =====
-- Purpose: Apply the shortening-parent rule:
--   - If ingredient's immediate parent is a Shortening-category item,
--     use the PARENT (shortening) cumulative factor in the FG.
--   - Otherwise, use the ingredient's own cumulative factor in the FG.
-- Example for 750-1141:
--   305-00001 (parent 9-9015 shortening, qty 0.96) -> effective = 0.96
--   305-0420 (no shortening parent, qty 0.76982)  -> effective = 0.76982
FG_INGREDIENT_WITH_SHORTENING AS (
    SELECT FG_INGREDIENT_USAGE.ROOT_FG_ITEM_ID,
           FG_INGREDIENT_USAGE.ROOT_SHIPPING_ORG_ID,
           FG_INGREDIENT_USAGE.INGREDIENT_ITEM_ID,
           CASE
               WHEN SHORTENING_ITEMS.INVENTORY_ITEM_ID IS NOT NULL
               THEN FG_INGREDIENT_USAGE.PARENT_CUMULATIVE_FACTOR
               ELSE FG_INGREDIENT_USAGE.INGREDIENT_QTY_PER_ONE_FG
           END AS EFFECTIVE_QTY_IN_FG
    FROM   FG_INGREDIENT_USAGE,
           SHORTENING_ITEMS
    WHERE  SHORTENING_ITEMS.INVENTORY_ITEM_ID (+) = FG_INGREDIENT_USAGE.IMMEDIATE_PARENT_ITEM_ID
),

-- ===== CTE: INGREDIENT_BOM_ROOTS =====
-- Purpose: Claim-bearing ingredients that have their own BOM in IMO
--          (start points for palm substance lookup — palm is only in IMO).
INGREDIENT_BOM_ROOTS AS (
    SELECT DISTINCT
           VCS_VMI_REPLENISHMENT_ITEMS.INVENTORY_ITEM_ID AS ROOT_INGREDIENT_ITEM_ID,
           CTO_ITEM_ORG_GT.ORGANIZATION_ID               AS ROOT_BOM_ORG_ID,
           VCS_VMI_REPLENISHMENT_ITEMS.SUSTAINABILITY_CLAIM
    FROM   VCS_VMI_REPLENISHMENT_ITEMS,
           CTO_ITEM_ORG_GT
    WHERE  EXISTS (
               SELECT 1
               FROM   MSC_ITEMORGDEP_IMO BF3
               WHERE  BF3.PARENT_ITEM_ID = VCS_VMI_REPLENISHMENT_ITEMS.INVENTORY_ITEM_ID
                 AND  BF3.PARENT_ORG_ID  = CTO_ITEM_ORG_GT.ORGANIZATION_ID
           )
),

-- ===== CTE: BOM_FLAT_ING (recursive) =====
-- Purpose: Multi-level BOM explosion per ingredient down to raw materials,
--          using IMO BOM lines ONLY (palm substance SB000665 / SB010097 is in IMO).
BOM_FLAT_ING (
    ROOT_INGREDIENT_ITEM_ID,
    ROOT_BOM_ORG_ID,
    SUSTAINABILITY_CLAIM,
    PARENT_ITEM_ID,
    PARENT_ORG_ID,
    CHILD_ITEM_ID,
    CHILD_ORG_ID,
    BOM_LEVEL,
    CUMULATIVE_FACTOR,
    BOM_PATH
) AS (
    SELECT INGREDIENT_BOM_ROOTS.ROOT_INGREDIENT_ITEM_ID,
           INGREDIENT_BOM_ROOTS.ROOT_BOM_ORG_ID,
           INGREDIENT_BOM_ROOTS.SUSTAINABILITY_CLAIM,
           MSC_ITEMORGDEP_IMO.PARENT_ITEM_ID,
           MSC_ITEMORGDEP_IMO.PARENT_ORG_ID,
           MSC_ITEMORGDEP_IMO.CHILD_ITEM_ID,
           MSC_ITEMORGDEP_IMO.CHILD_ORG_ID,
           1 AS BOM_LEVEL,
           MSC_ITEMORGDEP_IMO.EFFECTIVE_COMPONENT_FACTOR AS CUMULATIVE_FACTOR,
           '/' || TO_CHAR(MSC_ITEMORGDEP_IMO.PARENT_ITEM_ID)
               || ':' || TO_CHAR(MSC_ITEMORGDEP_IMO.PARENT_ORG_ID)
               || '/' || TO_CHAR(MSC_ITEMORGDEP_IMO.CHILD_ITEM_ID)
               || ':' || TO_CHAR(MSC_ITEMORGDEP_IMO.CHILD_ORG_ID)
               || '/' AS BOM_PATH
    FROM   INGREDIENT_BOM_ROOTS,
           MSC_ITEMORGDEP_IMO
    WHERE  MSC_ITEMORGDEP_IMO.PARENT_ITEM_ID = INGREDIENT_BOM_ROOTS.ROOT_INGREDIENT_ITEM_ID
      AND  MSC_ITEMORGDEP_IMO.PARENT_ORG_ID  = INGREDIENT_BOM_ROOTS.ROOT_BOM_ORG_ID
    UNION ALL
    SELECT BOM_FLAT_ING.ROOT_INGREDIENT_ITEM_ID,
           BOM_FLAT_ING.ROOT_BOM_ORG_ID,
           BOM_FLAT_ING.SUSTAINABILITY_CLAIM,
           BOM_FLAT_I.PARENT_ITEM_ID,
           BOM_FLAT_I.PARENT_ORG_ID,
           BOM_FLAT_I.CHILD_ITEM_ID,
           BOM_FLAT_I.CHILD_ORG_ID,
           BOM_FLAT_ING.BOM_LEVEL + 1,
           BOM_FLAT_ING.CUMULATIVE_FACTOR * BOM_FLAT_I.EFFECTIVE_COMPONENT_FACTOR,
           BOM_FLAT_ING.BOM_PATH
               || TO_CHAR(BOM_FLAT_I.CHILD_ITEM_ID)
               || ':' || TO_CHAR(BOM_FLAT_I.CHILD_ORG_ID)
               || '/'
    FROM   BOM_FLAT_ING,
           MSC_ITEMORGDEP_IMO BOM_FLAT_I
    WHERE  BOM_FLAT_I.PARENT_ITEM_ID = BOM_FLAT_ING.CHILD_ITEM_ID
      AND  BOM_FLAT_I.PARENT_ORG_ID  = BOM_FLAT_ING.CHILD_ORG_ID
      AND  BOM_FLAT_ING.BOM_LEVEL < 25
      AND  INSTR(
               BOM_FLAT_ING.BOM_PATH,
               '/' || TO_CHAR(BOM_FLAT_I.CHILD_ITEM_ID)
                   || ':' || TO_CHAR(BOM_FLAT_I.CHILD_ORG_ID)
                   || '/'
           ) = 0
),

-- ===== CTE: INGREDIENT_PALM_FACTOR =====
-- Purpose: Palm raw material (SB000665, SB010097) quantity contained in
--          ONE unit of each ingredient, from IMO BOM explosion.
INGREDIENT_PALM_FACTOR AS (
    SELECT BOM_FLAT_ING.ROOT_INGREDIENT_ITEM_ID AS INGREDIENT_ITEM_ID,
           SUM(BOM_FLAT_ING.CUMULATIVE_FACTOR)  AS PALM_FACTOR
    FROM   BOM_FLAT_ING,
           EGP_SYSTEM_ITEMS_B PALM_B
    WHERE  PALM_B.INVENTORY_ITEM_ID = BOM_FLAT_ING.CHILD_ITEM_ID
      AND  PALM_B.ORGANIZATION_ID   = BOM_FLAT_ING.CHILD_ORG_ID
      AND  PALM_B.ITEM_NUMBER IN ('SB000665', 'SB010097')
    GROUP BY
           BOM_FLAT_ING.ROOT_INGREDIENT_ITEM_ID
),

-- ===== CTE: FG_PALM_USAGE =====
-- Purpose: Palm quantity consumed per ONE unit of each FG, per shipping org.
--          Sums each RSPO ingredient's contribution:
--            effective_qty_in_FG * palm_factor_from_IMO
--          For 750-1141: 0.96*0.06 + 0.76982*0.04
FG_PALM_USAGE AS (
    SELECT FG_INGREDIENT_WITH_SHORTENING.ROOT_FG_ITEM_ID,
           FG_INGREDIENT_WITH_SHORTENING.ROOT_SHIPPING_ORG_ID,
           SUM(
               FG_INGREDIENT_WITH_SHORTENING.EFFECTIVE_QTY_IN_FG
               * NVL(INGREDIENT_PALM_FACTOR.PALM_FACTOR, 0)
           ) AS PALM_QTY_PER_ONE_FG
    FROM   FG_INGREDIENT_WITH_SHORTENING,
           INGREDIENT_PALM_FACTOR
    WHERE  INGREDIENT_PALM_FACTOR.INGREDIENT_ITEM_ID (+)
           = FG_INGREDIENT_WITH_SHORTENING.INGREDIENT_ITEM_ID
    GROUP BY
           FG_INGREDIENT_WITH_SHORTENING.ROOT_FG_ITEM_ID,
           FG_INGREDIENT_WITH_SHORTENING.ROOT_SHIPPING_ORG_ID
),

-- ===== CTE: FG_CONSUMER_UNITS =====
-- Purpose: Consumer units (child items of type 'CU') per primary UOM of each FG.
--          Uses IMO BOM (consistent with original).
FG_CONSUMER_UNITS AS (
    SELECT MSC_ITEMORGDEP_GT.PARENT_ITEM_ID     AS FG_ITEM_ID,
           MSC_ITEMORGDEP_GT.PARENT_ORG_ID      AS FG_ORG_ID,
           MSC_ITEMORGDEP_GT.COMPONENT_QUANTITY AS CONSUMER_UNITS_PER_PRIMARY_UOM
    FROM   MSC_ITEMORGDEP_GT,
           EGP_SYSTEM_ITEMS_B CU_ITEM_B
    WHERE  CU_ITEM_B.INVENTORY_ITEM_ID (+) = MSC_ITEMORGDEP_GT.CHILD_ITEM_ID
      AND  CU_ITEM_B.ORGANIZATION_ID   (+) = MSC_ITEMORGDEP_GT.CHILD_ORG_ID
      AND  CU_ITEM_B.ITEM_TYPE = 'CU'
      AND  MSC_ITEMORGDEP_GT.PARENT_ORG_ID IN (
               SELECT CTO_ITEM_ORG_GT.ORGANIZATION_ID FROM CTO_ITEM_ORG_GT
           )
),

-- ===== CTE: RA_CUSTOMER_TRX_ALL =====
-- Purpose: Net shipped quantity (shipped - RMA delivered) by year / FG / ship org / customer.
RA_CUSTOMER_TRX_ALL AS (
    SELECT TO_CHAR(DOO_FULFILL_LINES_ALL.ACTUAL_SHIP_DATE, 'YYYY') AS SHIPMENT_YEAR,
           DOO_FULFILL_LINES_ALL.INVENTORY_ITEM_ID                  AS FG_ITEM_ID,
           DOO_FULFILL_LINES_ALL.FULFILL_ORG_ID                     AS SHIPPING_ORG_ID,
           DOO_FULFILL_LINES_ALL.BILL_TO_CUSTOMER_ID                AS BILL_TO_CUSTOMER_ID,
           SUM(
               NVL(DOO_FULFILL_LINES_ALL.SHIPPED_QTY, 0)
               - NVL(DOO_FULFILL_LINES_ALL.RMA_DELIVERED_QTY, 0)
           )                                                         AS NET_SHIPPED_QTY
    FROM   DOO_FULFILL_LINES_ALL,
           MSC_SNAPSHOT_ITEMS
    WHERE  MSC_SNAPSHOT_ITEMS.INVENTORY_ITEM_ID = DOO_FULFILL_LINES_ALL.INVENTORY_ITEM_ID
      AND  DOO_FULFILL_LINES_ALL.ACTUAL_SHIP_DATE IS NOT NULL
      AND  DOO_FULFILL_LINES_ALL.BILL_TO_CUSTOMER_ID IS NOT NULL
      AND  EXISTS
           (
              SELECT 1
              FROM   DOO_HEADERS_ALL DHA
              WHERE  DOO_FULFILL_LINES_ALL.HEADER_ID = DHA.HEADER_ID
                AND  DHA.SUBMITTED_FLAG              = 'Y'
                AND  NVL(DHA.SOURCE_DOCUMENT_TYPE_CODE, 'SO') = 'SO'
           )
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
-- Purpose: Net weight per item from the NetWeightDetails EFF context.
ITEM_EFF AS (
    SELECT ORGANIZATION_ID,
           INVENTORY_ITEM_ID,
           NVL(ATTRIBUTE_NUMBER1, 0) AS NET_WEIGHT
    FROM   EGO_ITEM_EFF_B
    WHERE  CONTEXT_CODE = 'NetWeightDetails'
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
    ROUND(
        RA_CUSTOMER_TRX_ALL.NET_SHIPPED_QTY
        * NVL(ITEM_EFF.NET_WEIGHT, 0),
        6
    )                                                                                 AS Sum_of_Net_Weight_in_Pounds,
    ROUND(
        RA_CUSTOMER_TRX_ALL.NET_SHIPPED_QTY
        * NVL(ITEM_EFF.NET_WEIGHT, 0)
        * 0.000453592,
        6
    )                                                                                 AS Sum_of_Net_Weight_in_Metric_Tonnes,
    ROUND(
        NVL(FG_PALM_USAGE.PALM_QTY_PER_ONE_FG, 0)
        * RA_CUSTOMER_TRX_ALL.NET_SHIPPED_QTY
        * NVL(ITEM_EFF.NET_WEIGHT, 0),
        6
    )                                                                                 AS RSPO_Qty_Shipped_in_Pounds,
    ROUND(
        NVL(FG_PALM_USAGE.PALM_QTY_PER_ONE_FG, 0)
        * RA_CUSTOMER_TRX_ALL.NET_SHIPPED_QTY
        * NVL(ITEM_EFF.NET_WEIGHT, 0)
        * 0.000453592,
        6
    )                                                                                 AS RSPO_Qty_Shipped_in_Metric_Tonnes,
    NVL(FG_PALM_USAGE.PALM_QTY_PER_ONE_FG, 0)                                         AS per_RSPO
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
  AND  FG_B.INVENTORY_ITEM_ID  = ITEM_EFF.INVENTORY_ITEM_ID (+)
       -- Join (OUTER): shipment -> item description in the session language
  AND  FG_TL.INVENTORY_ITEM_ID (+) = RA_CUSTOMER_TRX_ALL.FG_ITEM_ID
  AND  FG_TL.ORGANIZATION_ID   (+) = RA_CUSTOMER_TRX_ALL.SHIPPING_ORG_ID
  AND  FG_TL.LANGUAGE          (+) = USERENV('LANG')
       -- Join (OUTER): shipment -> shipping organization code
  AND  SHIP_ORG.ORGANIZATION_ID (+) = RA_CUSTOMER_TRX_ALL.SHIPPING_ORG_ID
       -- Join (OUTER): shipment -> bill-to customer account
  AND  CUST_ACCT.CUST_ACCOUNT_ID (+) = RA_CUSTOMER_TRX_ALL.BILL_TO_CUSTOMER_ID
       -- Join (OUTER): customer account -> party (customer name)
  AND  CUST_PARTY.PARTY_ID (+) = CUST_ACCT.PARTY_ID
       -- Join (OUTER): finished good -> consumer units per primary UOM
  AND  FG_CONSUMER_UNITS.FG_ITEM_ID (+) = RA_CUSTOMER_TRX_ALL.FG_ITEM_ID
       -- Join (OUTER): finished good -> palm quantity per unit (per FG + shipping org)
  AND  FG_PALM_USAGE.ROOT_FG_ITEM_ID (+) = RA_CUSTOMER_TRX_ALL.FG_ITEM_ID
  AND  FG_PALM_USAGE.ROOT_SHIPPING_ORG_ID (+) = RA_CUSTOMER_TRX_ALL.SHIPPING_ORG_ID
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