-- ============================================================
-- REPORT  : Customers Invoices (planning)
-- MODULE  : 04_plan-make-move / planning
-- TABLES  : DOO_FULFILL_LINES_ALL, DOO_HEADERS_ALL, EGO_ITEM_EFF_B, EGP_COMPONENTS_B, EGP_STRUCTURES_B, EGP_SYSTEM_ITEMS_B, EGP_SYSTEM_ITEMS_TL, HZ_CUST_ACCOUNTS, HZ_PARTIES, INV_ORG_PARAMETERS, MSC_ITEMORGDEP_GT, MSC_SNAPSHOT_ITEMS, RA_CUSTOMER_TRX_ALL
-- PARAMS  : :P_CALENDAR_YEAR, :P_CUSTOMER_NAME
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 1132.sql (last saved 2026-11-25)
-- FAMILY  : F405 (variant)
-- TAGS    : customers, invoices
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
/* =====================================================================
   REPORT  : RSPO Customer Sales - %RSPO (org-aware BOM logic)
   MODEL   : Oracle Fusion 26C
   BINDS   : :P_CALENDAR_YEAR  (NULL = all years)
             :P_CUSTOMER_NAME  (NULL = all customers)
=======================================================================
   Logic:
     %RSPO per FG = SUM over RSPO claim ingredients of
         (ingredient qty in FG BOM  -- shipping-org structure, else IMO)
       x (palm fraction in ingredient -- palm items SB000665 / SB010097
          resolved from IMO only, %w/w /100)
     Org rule applied at EVERY explosion level: use the current org's
     structure if one exists, otherwise fall back to IMO.
   Verified: FG 750-1141 = 0.06x0.96 + 0.04x1x0.76982 = 0.0883928
===================================================================== */

WITH

-- ===== CTE: IMO_ORG =====
-- Purpose: IMO organization (palm raw-material structures live here only).
IMO_ORG AS (
    SELECT ORGANIZATION_ID,
           ORGANIZATION_CODE
    FROM   INV_ORG_PARAMETERS
    WHERE  ORGANIZATION_CODE = 'IMO'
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
-- Purpose: Ingredient items carrying a sustainability claim.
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

-- ===== CTE: RA_CUSTOMER_TRX_ALL =====
-- Purpose: Net shipped quantity by year / FG / ship org / customer.
--          Also defines the FG + shipping-org pairs that drive the explosion.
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
      AND  EXISTS (
               SELECT 1
               FROM   DOO_HEADERS_ALL DHA
               WHERE  DOO_FULFILL_LINES_ALL.HEADER_ID = DHA.HEADER_ID
                 AND  DHA.SUBMITTED_FLAG = 'Y'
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

-- ===== CTE: RELEVANT_ORGS =====
-- Purpose: IMO + the shipping orgs in scope (limits BOM scan for performance).
RELEVANT_ORGS AS (
    SELECT ORGANIZATION_ID FROM IMO_ORG
    UNION
    SELECT DISTINCT SHIPPING_ORG_ID FROM RA_CUSTOMER_TRX_ALL
),

-- ===== CTE: MSC_ITEMORGDEP_GT (ALL_BOM) =====
-- Purpose: BOM parent -> child rows for ALL relevant orgs (IMO + shipping
--          orgs), with yield-adjusted factor. Org selection happens at
--          explosion time, not here.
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
               SELECT ORGANIZATION_ID FROM RELEVANT_ORGS
           )
),

-- ===== CTE: BOM_FLAT_FG (recursive) =====
-- Purpose: Multi-level BOM explosion per FG per SHIPPING ORG.
--   ORG RULE at every level:
--     - use the structure in the current context org (level 1 = shipping org,
--       deeper levels = org of the structure just used)
--     - if no structure exists there, fall back to IMO.
BOM_FLAT_FG (
    ROOT_FG_ITEM_ID,
    ROOT_SHIP_ORG_ID,
    BOM_ORG_ID,
    PARENT_ITEM_ID,
    PARENT_ORG_ID,
    CHILD_ITEM_ID,
    CHILD_ORG_ID,
    BOM_LEVEL,
    CUMULATIVE_FACTOR,
    BOM_PATH
) AS (
    -- Anchor: level-1 components of each shipped FG.
    -- Level 1 prefers the SHIPPING-ORG structure, else IMO.
    SELECT FG_SET.FG_ITEM_ID,
           FG_SET.SHIPPING_ORG_ID,
           MSC_ITEMORGDEP_GT.PARENT_ORG_ID,              -- org actually used
           MSC_ITEMORGDEP_GT.PARENT_ITEM_ID,
           MSC_ITEMORGDEP_GT.PARENT_ORG_ID,
           MSC_ITEMORGDEP_GT.CHILD_ITEM_ID,
           MSC_ITEMORGDEP_GT.CHILD_ORG_ID,
           1 AS BOM_LEVEL,
           MSC_ITEMORGDEP_GT.EFFECTIVE_COMPONENT_FACTOR,
           '/' || TO_CHAR(MSC_ITEMORGDEP_GT.PARENT_ITEM_ID)
               || ':' || TO_CHAR(MSC_ITEMORGDEP_GT.PARENT_ORG_ID)
               || '/' || TO_CHAR(MSC_ITEMORGDEP_GT.CHILD_ITEM_ID)
               || ':' || TO_CHAR(MSC_ITEMORGDEP_GT.CHILD_ORG_ID)
               || '/'
    FROM   (SELECT DISTINCT FG_ITEM_ID, SHIPPING_ORG_ID
            FROM   RA_CUSTOMER_TRX_ALL) FG_SET,
           MSC_ITEMORGDEP_GT
    WHERE  MSC_ITEMORGDEP_GT.PARENT_ITEM_ID = FG_SET.FG_ITEM_ID
      AND  (
               -- shipping-org structure exists -> use it
               MSC_ITEMORGDEP_GT.PARENT_ORG_ID = FG_SET.SHIPPING_ORG_ID
               -- otherwise fall back to IMO
            OR (
                   MSC_ITEMORGDEP_GT.PARENT_ORG_ID = (SELECT ORGANIZATION_ID FROM IMO_ORG)
               AND NOT EXISTS (
                       SELECT 1
                       FROM   MSC_ITEMORGDEP_GT X
                       WHERE  X.PARENT_ITEM_ID = FG_SET.FG_ITEM_ID
                         AND  X.PARENT_ORG_ID  = FG_SET.SHIPPING_ORG_ID
                   )
               )
           )
    UNION ALL
    -- Recursive member: explode each child further down.
    -- Same org rule: current org first, IMO as fallback.
    SELECT BOM_FLAT_FG.ROOT_FG_ITEM_ID,
           BOM_FLAT_FG.ROOT_SHIP_ORG_ID,
           BOM_FLAT_R.PARENT_ORG_ID,                      -- org used at this level
           BOM_FLAT_R.PARENT_ITEM_ID,
           BOM_FLAT_R.PARENT_ORG_ID,
           BOM_FLAT_R.CHILD_ITEM_ID,
           BOM_FLAT_R.CHILD_ORG_ID,
           BOM_FLAT_FG.BOM_LEVEL + 1,
           BOM_FLAT_FG.CUMULATIVE_FACTOR * BOM_FLAT_R.EFFECTIVE_COMPONENT_FACTOR,
           BOM_FLAT_FG.BOM_PATH
               || TO_CHAR(BOM_FLAT_R.CHILD_ITEM_ID)
               || ':' || TO_CHAR(BOM_FLAT_R.CHILD_ORG_ID)
               || '/'
    FROM   BOM_FLAT_FG,
           MSC_ITEMORGDEP_GT BOM_FLAT_R
    WHERE  BOM_FLAT_R.PARENT_ITEM_ID = BOM_FLAT_FG.CHILD_ITEM_ID
      AND  BOM_FLAT_FG.BOM_LEVEL < 25
      AND  INSTR(
               BOM_FLAT_FG.BOM_PATH,
               '/' || TO_CHAR(BOM_FLAT_R.CHILD_ITEM_ID)
                   || ':' || TO_CHAR(BOM_FLAT_R.CHILD_ORG_ID)
                   || '/'
           ) = 0
      AND  (
               -- structure exists in the current context org -> use it
               BOM_FLAT_R.PARENT_ORG_ID = BOM_FLAT_FG.BOM_ORG_ID
               -- otherwise fall back to IMO
            OR (
                   BOM_FLAT_R.PARENT_ORG_ID = (SELECT ORGANIZATION_ID FROM IMO_ORG)
               AND NOT EXISTS (
                       SELECT 1
                       FROM   MSC_ITEMORGDEP_GT X
                       WHERE  X.PARENT_ITEM_ID = BOM_FLAT_FG.CHILD_ITEM_ID
                         AND  X.PARENT_ORG_ID  = BOM_FLAT_FG.BOM_ORG_ID
                   )
               )
           )
),

-- ===== CTE: FG_INGREDIENT_USAGE =====
-- Purpose: Qty of each claim-bearing ingredient per ONE unit of FG,
--          keyed by FG + SHIPPING ORG.
FG_INGREDIENT_USAGE AS (
    SELECT BOM_FLAT_FG.ROOT_FG_ITEM_ID,
           BOM_FLAT_FG.ROOT_SHIP_ORG_ID,
           BOM_FLAT_FG.CHILD_ITEM_ID          AS INGREDIENT_ITEM_ID,
           SUM(BOM_FLAT_FG.CUMULATIVE_FACTOR) AS INGREDIENT_QTY_PER_ONE_FG
    FROM   BOM_FLAT_FG,
           VCS_VMI_REPLENISHMENT_ITEMS
    WHERE  VCS_VMI_REPLENISHMENT_ITEMS.INVENTORY_ITEM_ID = BOM_FLAT_FG.CHILD_ITEM_ID
    GROUP BY
           BOM_FLAT_FG.ROOT_FG_ITEM_ID,
           BOM_FLAT_FG.ROOT_SHIP_ORG_ID,
           BOM_FLAT_FG.CHILD_ITEM_ID
),

-- ===== CTE: BOM_FLAT_PALM (recursive) =====
-- Purpose: Explode each claim ingredient down to palm raw materials.
--   Same org rule at every level: current org first, else IMO.
--   Anchored once per (ingredient, shipping org).
BOM_FLAT_PALM (
    ROOT_INGREDIENT_ITEM_ID,
    ROOT_SHIP_ORG_ID,
    BOM_ORG_ID,
    PARENT_ITEM_ID,
    PARENT_ORG_ID,
    CHILD_ITEM_ID,
    CHILD_ORG_ID,
    BOM_LEVEL,
    CUMULATIVE_FACTOR,
    BOM_PATH
) AS (
    -- Anchor: level-1 components of each distinct (ingredient, ship org).
    -- Level 1 prefers the SHIPPING-ORG structure, else IMO.
    SELECT ING_SET.INGREDIENT_ITEM_ID,
           ING_SET.ROOT_SHIP_ORG_ID,
           MSC_ITEMORGDEP_GT.PARENT_ORG_ID,
           MSC_ITEMORGDEP_GT.PARENT_ITEM_ID,
           MSC_ITEMORGDEP_GT.PARENT_ORG_ID,
           MSC_ITEMORGDEP_GT.CHILD_ITEM_ID,
           MSC_ITEMORGDEP_GT.CHILD_ORG_ID,
           1 AS BOM_LEVEL,
           MSC_ITEMORGDEP_GT.EFFECTIVE_COMPONENT_FACTOR,
           '/' || TO_CHAR(MSC_ITEMORGDEP_GT.PARENT_ITEM_ID)
               || ':' || TO_CHAR(MSC_ITEMORGDEP_GT.PARENT_ORG_ID)
               || '/' || TO_CHAR(MSC_ITEMORGDEP_GT.CHILD_ITEM_ID)
               || ':' || TO_CHAR(MSC_ITEMORGDEP_GT.CHILD_ORG_ID)
               || '/'
    FROM   (SELECT DISTINCT INGREDIENT_ITEM_ID, ROOT_SHIP_ORG_ID
            FROM   FG_INGREDIENT_USAGE) ING_SET,
           MSC_ITEMORGDEP_GT
    WHERE  MSC_ITEMORGDEP_GT.PARENT_ITEM_ID = ING_SET.INGREDIENT_ITEM_ID
      AND  (
               MSC_ITEMORGDEP_GT.PARENT_ORG_ID = ING_SET.ROOT_SHIP_ORG_ID
            OR (
                   MSC_ITEMORGDEP_GT.PARENT_ORG_ID = (SELECT ORGANIZATION_ID FROM IMO_ORG)
               AND NOT EXISTS (
                       SELECT 1
                       FROM   MSC_ITEMORGDEP_GT X
                       WHERE  X.PARENT_ITEM_ID = ING_SET.INGREDIENT_ITEM_ID
                         AND  X.PARENT_ORG_ID  = ING_SET.ROOT_SHIP_ORG_ID
                   )
               )
           )
    UNION ALL
    -- Recursive member
    SELECT BOM_FLAT_PALM.ROOT_INGREDIENT_ITEM_ID,
           BOM_FLAT_PALM.ROOT_SHIP_ORG_ID,
           BOM_FLAT_I.PARENT_ORG_ID,
           BOM_FLAT_I.PARENT_ITEM_ID,
           BOM_FLAT_I.PARENT_ORG_ID,
           BOM_FLAT_I.CHILD_ITEM_ID,
           BOM_FLAT_I.CHILD_ORG_ID,
           BOM_FLAT_PALM.BOM_LEVEL + 1,
           BOM_FLAT_PALM.CUMULATIVE_FACTOR * BOM_FLAT_I.EFFECTIVE_COMPONENT_FACTOR,
           BOM_FLAT_PALM.BOM_PATH
               || TO_CHAR(BOM_FLAT_I.CHILD_ITEM_ID)
               || ':' || TO_CHAR(BOM_FLAT_I.CHILD_ORG_ID)
               || '/'
    FROM   BOM_FLAT_PALM,
           MSC_ITEMORGDEP_GT BOM_FLAT_I
    WHERE  BOM_FLAT_I.PARENT_ITEM_ID = BOM_FLAT_PALM.CHILD_ITEM_ID
      AND  BOM_FLAT_PALM.BOM_LEVEL < 25
      AND  INSTR(
               BOM_FLAT_PALM.BOM_PATH,
               '/' || TO_CHAR(BOM_FLAT_I.CHILD_ITEM_ID)
                   || ':' || TO_CHAR(BOM_FLAT_I.CHILD_ORG_ID)
                   || '/'
           ) = 0
      AND  (
               BOM_FLAT_I.PARENT_ORG_ID = BOM_FLAT_PALM.BOM_ORG_ID
            OR (
                   BOM_FLAT_I.PARENT_ORG_ID = (SELECT ORGANIZATION_ID FROM IMO_ORG)
               AND NOT EXISTS (
                       SELECT 1
                       FROM   MSC_ITEMORGDEP_GT X
                       WHERE  X.PARENT_ITEM_ID = BOM_FLAT_PALM.CHILD_ITEM_ID
                         AND  X.PARENT_ORG_ID  = BOM_FLAT_PALM.BOM_ORG_ID
                   )
               )
           )
),

-- ===== CTE: INGREDIENT_PALM_FACTOR =====
-- Purpose: Palm fraction contained in ONE unit of each ingredient,
--          per shipping org. Palm leaf items must resolve from IMO
--          (that is where their structures exist). Component UOM is
--          %w/w, hence /100.
INGREDIENT_PALM_FACTOR AS (
    SELECT BOM_FLAT_PALM.ROOT_INGREDIENT_ITEM_ID AS INGREDIENT_ITEM_ID,
           BOM_FLAT_PALM.ROOT_SHIP_ORG_ID,
           SUM(BOM_FLAT_PALM.CUMULATIVE_FACTOR) / 100 AS PALM_FACTOR
    FROM   BOM_FLAT_PALM,
           EGP_SYSTEM_ITEMS_B PALM_B
    WHERE  PALM_B.INVENTORY_ITEM_ID = BOM_FLAT_PALM.CHILD_ITEM_ID
      AND  PALM_B.ORGANIZATION_ID   = BOM_FLAT_PALM.CHILD_ORG_ID
           -- Palm raw materials are defined in IMO only
      AND  PALM_B.ORGANIZATION_ID   = (SELECT ORGANIZATION_ID FROM IMO_ORG)
      AND  PALM_B.ITEM_NUMBER IN ('SB000665', 'SB010097')
    GROUP BY
           BOM_FLAT_PALM.ROOT_INGREDIENT_ITEM_ID,
           BOM_FLAT_PALM.ROOT_SHIP_ORG_ID
),

-- ===== CTE: FG_PALM_USAGE =====
-- Purpose: Total palm qty (= %RSPO as a fraction) per ONE unit of each FG,
--          per shipping org. Adds up the contribution of every RSPO
--          ingredient (outer join keeps zero-palm ingredients as 0).
FG_PALM_USAGE AS (
    SELECT FG_INGREDIENT_USAGE.ROOT_FG_ITEM_ID,
           FG_INGREDIENT_USAGE.ROOT_SHIP_ORG_ID,
           SUM(
               FG_INGREDIENT_USAGE.INGREDIENT_QTY_PER_ONE_FG
               * NVL(INGREDIENT_PALM_FACTOR.PALM_FACTOR, 0)
           ) AS PALM_QTY_PER_ONE_FG
    FROM   FG_INGREDIENT_USAGE,
           INGREDIENT_PALM_FACTOR
    WHERE  INGREDIENT_PALM_FACTOR.INGREDIENT_ITEM_ID (+) = FG_INGREDIENT_USAGE.INGREDIENT_ITEM_ID
      AND  INGREDIENT_PALM_FACTOR.ROOT_SHIP_ORG_ID  (+) = FG_INGREDIENT_USAGE.ROOT_SHIP_ORG_ID
    GROUP BY
           FG_INGREDIENT_USAGE.ROOT_FG_ITEM_ID,
           FG_INGREDIENT_USAGE.ROOT_SHIP_ORG_ID
),

-- ===== CTE: FG_CONSUMER_UNITS =====
-- Purpose: Consumer units (child items of type 'CU') per primary UOM.
FG_CONSUMER_UNITS AS (
    SELECT MSC_ITEMORGDEP_GT.PARENT_ITEM_ID     AS FG_ITEM_ID,
           MSC_ITEMORGDEP_GT.PARENT_ORG_ID      AS FG_ORG_ID,
           MSC_ITEMORGDEP_GT.COMPONENT_QUANTITY AS CONSUMER_UNITS_PER_PRIMARY_UOM
    FROM   MSC_ITEMORGDEP_GT,
           EGP_SYSTEM_ITEMS_B CU_ITEM_B
    WHERE  CU_ITEM_B.INVENTORY_ITEM_ID (+) = MSC_ITEMORGDEP_GT.CHILD_ITEM_ID
      AND  CU_ITEM_B.ORGANIZATION_ID   (+) = MSC_ITEMORGDEP_GT.CHILD_ORG_ID
      AND  CU_ITEM_B.ITEM_TYPE = 'CU'
),

-- ===== CTE: ITEM_EFF =====
-- Purpose: Net weight per item (user-entered flexfield).
ITEM_EFF AS (
    SELECT ORGANIZATION_ID,
           INVENTORY_ITEM_ID,
           NVL(ATTRIBUTE_NUMBER1, 0) AS NET_WEIGHT
    FROM   EGO_ITEM_EFF_B
    WHERE  CONTEXT_CODE = 'NetWeightDetails'
)

-- ===== MAIN SELECT =====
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
    NVL(FG_PALM_USAGE.PALM_QTY_PER_ONE_FG, 0)                                         AS PER_RSPO
FROM
    RA_CUSTOMER_TRX_ALL,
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
       -- Join (OUTER): net weight by item (org-level join available if needed)
  AND  FG_B.INVENTORY_ITEM_ID  = ITEM_EFF.INVENTORY_ITEM_ID (+)
  -- AND  FG_B.ORGANIZATION_ID    = ITEM_EFF.ORGANIZATION_ID (+)
       -- Join (OUTER): item description in session language
  AND  FG_TL.INVENTORY_ITEM_ID (+) = RA_CUSTOMER_TRX_ALL.FG_ITEM_ID
  AND  FG_TL.ORGANIZATION_ID   (+) = RA_CUSTOMER_TRX_ALL.SHIPPING_ORG_ID
  AND  FG_TL.LANGUAGE          (+) = USERENV('LANG')
       -- Join (OUTER): shipping organization code
  AND  SHIP_ORG.ORGANIZATION_ID (+) = RA_CUSTOMER_TRX_ALL.SHIPPING_ORG_ID
       -- Join (OUTER): bill-to customer account -> party
  AND  CUST_ACCT.CUST_ACCOUNT_ID (+) = RA_CUSTOMER_TRX_ALL.BILL_TO_CUSTOMER_ID
  AND  CUST_PARTY.PARTY_ID (+) = CUST_ACCT.PARTY_ID
       -- Join (OUTER): consumer units - prefer shipping-org structure, else IMO
  AND  FG_CONSUMER_UNITS.FG_ITEM_ID (+) = RA_CUSTOMER_TRX_ALL.FG_ITEM_ID
  AND  (
            FG_CONSUMER_UNITS.FG_ORG_ID = RA_CUSTOMER_TRX_ALL.SHIPPING_ORG_ID
         OR (
                FG_CONSUMER_UNITS.FG_ORG_ID = (SELECT ORGANIZATION_ID FROM IMO_ORG)
            AND NOT EXISTS (
                    SELECT 1
                    FROM   FG_CONSUMER_UNITS CU2
                    WHERE  CU2.FG_ITEM_ID = RA_CUSTOMER_TRX_ALL.FG_ITEM_ID
                      AND  CU2.FG_ORG_ID  = RA_CUSTOMER_TRX_ALL.SHIPPING_ORG_ID
                )
            )
       )
       -- Join (OUTER): palm qty per unit - now keyed by FG + SHIPPING ORG
  AND  FG_PALM_USAGE.ROOT_FG_ITEM_ID  (+) = RA_CUSTOMER_TRX_ALL.FG_ITEM_ID
  AND  FG_PALM_USAGE.ROOT_SHIP_ORG_ID (+) = RA_CUSTOMER_TRX_ALL.SHIPPING_ORG_ID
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