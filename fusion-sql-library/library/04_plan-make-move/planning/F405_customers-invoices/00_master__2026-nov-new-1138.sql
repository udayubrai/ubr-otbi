-- ============================================================
-- REPORT  : Customers Invoices (planning)
-- MODULE  : 04_plan-make-move / planning
-- TABLES  : DOO_FULFILL_LINES_ALL, DOO_HEADERS_ALL, EGO_ITEM_EFF_B, EGP_COMPONENTS_B, EGP_STRUCTURES_B, EGP_SYSTEM_ITEMS_B, EGP_SYSTEM_ITEMS_TL, HZ_CUST_ACCOUNTS, HZ_PARTIES, INV_ORG_PARAMETERS, MSC_ITEMORGDEP_GT, MSC_SNAPSHOT_ITEMS, RA_CUSTOMER_TRX_ALL
-- PARAMS  : :P_CALENDAR_YEAR, :P_CUSTOMER_NAME
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 1138.sql (last saved 2026-11-25)
-- FAMILY  : F405 (master)
-- TAGS    : customers, invoices
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
/* =====================================================================
   REPORT  : RSPO Customer Sales
   MODEL   : Oracle Fusion 26C.
   BINDS   : :P_CALENDAR_YEAR  (NULL = all years)
             :P_CUSTOMER_NAME  (NULL = all customers)
=======================================================================================
Change History:
Ver   Date           Author        Description
--   --------       -------        -------------------------------
1    09/21/26        AI        Initial Version 1.0
1    10/05/26        Uday        Added Comments and (+) joins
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
--          (MB Required / MB Not Required / Segregated / Conventional Palm).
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

-- ===== CTE: MSC_ITEMORGDEP_GT =====
-- Purpose: BOM parent -> child rows for the org in scope, with yield-adjusted factor.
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
    WHERE  -- Join (OUTER): BOM header -> its component lines (a structure owns its components)
           EGP_COMPONENTS_B.BILL_SEQUENCE_ID (+) = EGP_STRUCTURES_B.BILL_SEQUENCE_ID
           -- Filter: item structures only
      AND  EGP_STRUCTURES_B.OBJ_NAME = 'EGO_ITEM'
           -- Filters on EGP_COMPONENTS_B (same as original): implemented and not yet disabled
      AND  EGP_COMPONENTS_B.IMPLEMENTATION_DATE IS NOT NULL
      AND  NVL(EGP_COMPONENTS_B.DISABLE_DATE, SYSDATE + 1) > SYSDATE
           -- Filter: BOM parent organization must be the org in scope
      AND  TO_NUMBER(EGP_STRUCTURES_B.PK2_VALUE) IN (
               SELECT CTO_ITEM_ORG_GT.ORGANIZATION_ID FROM CTO_ITEM_ORG_GT
           )
),

-- ===== CTE: FG_CONSUMER_UNITS =====
-- Purpose: Consumer units (child items of type 'CU') per primary UOM of each finished good.
FG_CONSUMER_UNITS AS (
    SELECT MSC_ITEMORGDEP_GT.PARENT_ITEM_ID     AS FG_ITEM_ID,
           MSC_ITEMORGDEP_GT.PARENT_ORG_ID      AS FG_ORG_ID,
           MSC_ITEMORGDEP_GT.COMPONENT_QUANTITY AS CONSUMER_UNITS_PER_PRIMARY_UOM
           -- 1 AS CONSUMER_UNITS_PER_PRIMARY_UOM
    FROM   MSC_ITEMORGDEP_GT,
           EGP_SYSTEM_ITEMS_B CU_ITEM_B
    WHERE  -- Join (OUTER): BOM child -> item master to read ITEM_TYPE
           CU_ITEM_B.INVENTORY_ITEM_ID (+) = MSC_ITEMORGDEP_GT.CHILD_ITEM_ID
      AND  CU_ITEM_B.ORGANIZATION_ID   (+) = MSC_ITEMORGDEP_GT.CHILD_ORG_ID
           -- Filter: consumer-unit items only
      AND  CU_ITEM_B.ITEM_TYPE = 'CU'
),

-- ===== CTE: FG_BOM_ROOTS =====
-- Purpose: RSPO finished goods that have a BOM in the org (start points of the explosion).
FG_BOM_ROOTS AS (
    SELECT DISTINCT
           MSC_SNAPSHOT_ITEMS.INVENTORY_ITEM_ID AS ROOT_FG_ITEM_ID,
           CTO_ITEM_ORG_GT.ORGANIZATION_ID      AS ROOT_FG_ORG_ID
    FROM   MSC_SNAPSHOT_ITEMS,
           CTO_ITEM_ORG_GT   -- Cartesian by design: every FG x every org in scope (1 org)
    WHERE  EXISTS (
               -- Keep only FG/org pairs that have at least one BOM line
               SELECT 1
               FROM   MSC_ITEMORGDEP_GT BF2
               WHERE  BF2.PARENT_ITEM_ID = MSC_SNAPSHOT_ITEMS.INVENTORY_ITEM_ID
                 AND  BF2.PARENT_ORG_ID  = CTO_ITEM_ORG_GT.ORGANIZATION_ID
           )
),

-- ===== CTE: BOM_FLAT_FG (recursive) =====
-- Purpose: Multi-level BOM explosion per finished good with cumulative factor.
--          Cycle-safe through BOM_PATH, depth capped at 25 levels.
BOM_FLAT_FG (
    ROOT_FG_ITEM_ID,
    ROOT_FG_ORG_ID,
    PARENT_ITEM_ID,
    PARENT_ORG_ID,
    CHILD_ITEM_ID,
    CHILD_ORG_ID,
    BOM_LEVEL,
    CUMULATIVE_FACTOR,
    BOM_PATH
) AS (
    -- Anchor member: level-1 components of each root FG
    SELECT FG_BOM_ROOTS.ROOT_FG_ITEM_ID,
           FG_BOM_ROOTS.ROOT_FG_ORG_ID,
           MSC_ITEMORGDEP_GT.PARENT_ITEM_ID,
           MSC_ITEMORGDEP_GT.PARENT_ORG_ID,
           MSC_ITEMORGDEP_GT.CHILD_ITEM_ID,
           MSC_ITEMORGDEP_GT.CHILD_ORG_ID,
           1 AS BOM_LEVEL,
           MSC_ITEMORGDEP_GT.EFFECTIVE_COMPONENT_FACTOR AS CUMULATIVE_FACTOR,
           '/' || TO_CHAR(MSC_ITEMORGDEP_GT.PARENT_ITEM_ID)
               || ':' || TO_CHAR(MSC_ITEMORGDEP_GT.PARENT_ORG_ID)
               || '/' || TO_CHAR(MSC_ITEMORGDEP_GT.CHILD_ITEM_ID)
               || ':' || TO_CHAR(MSC_ITEMORGDEP_GT.CHILD_ORG_ID)
               || '/' AS BOM_PATH
    FROM   FG_BOM_ROOTS,
           MSC_ITEMORGDEP_GT
    WHERE  -- Join (INNER): root FG -> its direct BOM components
           MSC_ITEMORGDEP_GT.PARENT_ITEM_ID = FG_BOM_ROOTS.ROOT_FG_ITEM_ID
      AND  MSC_ITEMORGDEP_GT.PARENT_ORG_ID  = FG_BOM_ROOTS.ROOT_FG_ORG_ID
    UNION ALL
    -- Recursive member: explode every child as a parent of the next level
    SELECT BOM_FLAT_FG.ROOT_FG_ITEM_ID,
           BOM_FLAT_FG.ROOT_FG_ORG_ID,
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
    WHERE  -- Join (INNER): previous-level child becomes next-level parent
           BOM_FLAT_R.PARENT_ITEM_ID = BOM_FLAT_FG.CHILD_ITEM_ID
      AND  BOM_FLAT_R.PARENT_ORG_ID  = BOM_FLAT_FG.CHILD_ORG_ID
           -- Depth cap
      AND  BOM_FLAT_FG.BOM_LEVEL < 25
           -- Cycle guard: child must not already be in the path
      AND  INSTR(
               BOM_FLAT_FG.BOM_PATH,
               '/' || TO_CHAR(BOM_FLAT_R.CHILD_ITEM_ID)
                   || ':' || TO_CHAR(BOM_FLAT_R.CHILD_ORG_ID)
                   || '/'
           ) = 0
),

-- ===== CTE: FG_INGREDIENT_USAGE =====
-- Purpose: Quantity of each claim-bearing ingredient needed for ONE unit of FG.
FG_INGREDIENT_USAGE AS (
    SELECT BOM_FLAT_FG.ROOT_FG_ITEM_ID,
           BOM_FLAT_FG.ROOT_FG_ORG_ID,
           BOM_FLAT_FG.CHILD_ITEM_ID          AS INGREDIENT_ITEM_ID,
           SUM(BOM_FLAT_FG.CUMULATIVE_FACTOR) AS INGREDIENT_QTY_PER_ONE_FG
    FROM   BOM_FLAT_FG,
           VCS_VMI_REPLENISHMENT_ITEMS
    WHERE  -- Join (INNER): keep only exploded components that are claim-bearing ingredients
           VCS_VMI_REPLENISHMENT_ITEMS.INVENTORY_ITEM_ID = BOM_FLAT_FG.CHILD_ITEM_ID
    GROUP BY
           BOM_FLAT_FG.ROOT_FG_ITEM_ID,
           BOM_FLAT_FG.ROOT_FG_ORG_ID,
           BOM_FLAT_FG.CHILD_ITEM_ID
),

-- ===== CTE: INGREDIENT_BOM_ROOTS =====
-- Purpose: Claim-bearing ingredients that have their own BOM (start points for palm lookup).
INGREDIENT_BOM_ROOTS AS (
    SELECT DISTINCT
           VCS_VMI_REPLENISHMENT_ITEMS.INVENTORY_ITEM_ID AS ROOT_INGREDIENT_ITEM_ID,
           CTO_ITEM_ORG_GT.ORGANIZATION_ID               AS ROOT_BOM_ORG_ID,
           VCS_VMI_REPLENISHMENT_ITEMS.SUSTAINABILITY_CLAIM
    FROM   VCS_VMI_REPLENISHMENT_ITEMS,
           CTO_ITEM_ORG_GT   -- Cartesian by design: every ingredient x every org in scope (1 org)
    WHERE  EXISTS (
               -- Keep only ingredient/org pairs that have at least one BOM line
               SELECT 1
               FROM   MSC_ITEMORGDEP_GT BF3
               WHERE  BF3.PARENT_ITEM_ID = VCS_VMI_REPLENISHMENT_ITEMS.INVENTORY_ITEM_ID
                 AND  BF3.PARENT_ORG_ID  = CTO_ITEM_ORG_GT.ORGANIZATION_ID
           )
),

-- ===== CTE: BOM_FLAT_ING (recursive) =====
-- Purpose: Multi-level BOM explosion per ingredient down to raw materials.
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
    -- Anchor member: level-1 components of each root ingredient
    SELECT INGREDIENT_BOM_ROOTS.ROOT_INGREDIENT_ITEM_ID,
           INGREDIENT_BOM_ROOTS.ROOT_BOM_ORG_ID,
           INGREDIENT_BOM_ROOTS.SUSTAINABILITY_CLAIM,
           MSC_ITEMORGDEP_GT.PARENT_ITEM_ID,
           MSC_ITEMORGDEP_GT.PARENT_ORG_ID,
           MSC_ITEMORGDEP_GT.CHILD_ITEM_ID,
           MSC_ITEMORGDEP_GT.CHILD_ORG_ID,
           1 AS BOM_LEVEL,
           MSC_ITEMORGDEP_GT.EFFECTIVE_COMPONENT_FACTOR AS CUMULATIVE_FACTOR,
           '/' || TO_CHAR(MSC_ITEMORGDEP_GT.PARENT_ITEM_ID)
               || ':' || TO_CHAR(MSC_ITEMORGDEP_GT.PARENT_ORG_ID)
               || '/' || TO_CHAR(MSC_ITEMORGDEP_GT.CHILD_ITEM_ID)
               || ':' || TO_CHAR(MSC_ITEMORGDEP_GT.CHILD_ORG_ID)
               || '/' AS BOM_PATH
    FROM   INGREDIENT_BOM_ROOTS,
           MSC_ITEMORGDEP_GT
    WHERE  -- Join (INNER): root ingredient -> its direct BOM components
           MSC_ITEMORGDEP_GT.PARENT_ITEM_ID = INGREDIENT_BOM_ROOTS.ROOT_INGREDIENT_ITEM_ID
      AND  MSC_ITEMORGDEP_GT.PARENT_ORG_ID  = INGREDIENT_BOM_ROOTS.ROOT_BOM_ORG_ID
    UNION ALL
    -- Recursive member: next BOM level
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
           MSC_ITEMORGDEP_GT BOM_FLAT_I
    WHERE  -- Join (INNER): previous-level child becomes next-level parent
           BOM_FLAT_I.PARENT_ITEM_ID = BOM_FLAT_ING.CHILD_ITEM_ID
      AND  BOM_FLAT_I.PARENT_ORG_ID  = BOM_FLAT_ING.CHILD_ORG_ID
           -- Depth cap
      AND  BOM_FLAT_ING.BOM_LEVEL < 25
           -- Cycle guard
      AND  INSTR(
               BOM_FLAT_ING.BOM_PATH,
               '/' || TO_CHAR(BOM_FLAT_I.CHILD_ITEM_ID)
                   || ':' || TO_CHAR(BOM_FLAT_I.CHILD_ORG_ID)
                   || '/'
           ) = 0
),

-- ===== CTE: INGREDIENT_PALM_FACTOR =====
-- Purpose: Palm raw material (SB000665, SB010097) quantity contained in ONE unit of each ingredient.
INGREDIENT_PALM_FACTOR AS (
    SELECT BOM_FLAT_ING.ROOT_INGREDIENT_ITEM_ID AS INGREDIENT_ITEM_ID,
           SUM(BOM_FLAT_ING.CUMULATIVE_FACTOR)  AS PALM_FACTOR
    FROM   BOM_FLAT_ING,
           EGP_SYSTEM_ITEMS_B PALM_B
    WHERE  -- Join (INNER): exploded child -> item master to identify palm raw materials
           PALM_B.INVENTORY_ITEM_ID = BOM_FLAT_ING.CHILD_ITEM_ID
      AND  PALM_B.ORGANIZATION_ID   = BOM_FLAT_ING.CHILD_ORG_ID
      AND  PALM_B.ITEM_NUMBER IN ('SB000665', 'SB010097')
    GROUP BY
           BOM_FLAT_ING.ROOT_INGREDIENT_ITEM_ID
),

-- ===== CTE: FG_PALM_USAGE =====
-- Purpose: Palm quantity consumed per ONE unit of each finished good.
FG_PALM_USAGE AS (
    SELECT FG_INGREDIENT_USAGE.ROOT_FG_ITEM_ID,
           SUM(
               FG_INGREDIENT_USAGE.INGREDIENT_QTY_PER_ONE_FG
               * NVL(INGREDIENT_PALM_FACTOR.PALM_FACTOR, 0)
           ) AS PALM_QTY_PER_ONE_FG
    FROM   FG_INGREDIENT_USAGE,
           INGREDIENT_PALM_FACTOR
    WHERE  -- Join (OUTER): ingredients without palm content are retained (counted as zero)
           INGREDIENT_PALM_FACTOR.INGREDIENT_ITEM_ID (+) = FG_INGREDIENT_USAGE.INGREDIENT_ITEM_ID
    GROUP BY
           FG_INGREDIENT_USAGE.ROOT_FG_ITEM_ID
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
    WHERE  -- Join (INNER): limit fulfillment lines to RSPO Mass Balance finished goods
           MSC_SNAPSHOT_ITEMS.INVENTORY_ITEM_ID = DOO_FULFILL_LINES_ALL.INVENTORY_ITEM_ID
           -- Filter: only shipped lines
      AND  DOO_FULFILL_LINES_ALL.ACTUAL_SHIP_DATE IS NOT NULL
	  AND DOO_FULFILL_LINES_ALL.BILL_TO_CUSTOMER_ID IS NOT NULL
	  -- Added the below Logic to pick only sales order which has submitted flag only
	  AND    EXISTS
       (
              SELECT
                     1
              FROM   DOO_HEADERS_all DHA
              WHERE  DOO_FULFILL_LINES_ALL.HEADER_ID = dha.HEADER_ID
              AND    SUBMITTED_FLAG                  ='Y'
			  AND 	 nvl(dha.SOURCE_DOCUMENT_TYPE_CODE ,'SO') = 'SO'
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
)
, item_eff AS
     (
            SELECT
                   organization_id
                 , inventory_item_id
                 , nvl(ATTRIBUTE_NUMBER1, 0) AS Net_weight
            FROM   ego_item_eff_b
            WHERE  context_code = 'NetWeightDetails' )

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
        * NVL(item_eff.Net_weight, 0),
        6
    )                                                                                 AS Sum_of_Net_Weight_in_Pounds,
    ROUND(
        RA_CUSTOMER_TRX_ALL.NET_SHIPPED_QTY
        * NVL(item_eff.Net_weight, 0)
        * 0.000453592,
        6
    )                                                                                 AS Sum_of_Net_Weight_in_Metric_Tonnes,
    ROUND(
        NVL(FG_PALM_USAGE.PALM_QTY_PER_ONE_FG, 0)
        * RA_CUSTOMER_TRX_ALL.NET_SHIPPED_QTY
        * NVL(item_eff.Net_weight, 0),
        6
    )                                                                                 AS RSPO_Qty_Shipped_in_Pounds,
    ROUND(
        NVL(FG_PALM_USAGE.PALM_QTY_PER_ONE_FG, 0)
        * RA_CUSTOMER_TRX_ALL.NET_SHIPPED_QTY
        * NVL(item_eff.Net_weight, 0)
        * 0.000453592,
        6
    )                                                                                 AS RSPO_Qty_Shipped_in_Metric_Tonnes
	, NVL(FG_PALM_USAGE.PALM_QTY_PER_ONE_FG, 0) per_RSPO
	
FROM   RA_CUSTOMER_TRX_ALL,
       EGP_SYSTEM_ITEMS_B  FG_B,
       EGP_SYSTEM_ITEMS_TL FG_TL,
       INV_ORG_PARAMETERS  SHIP_ORG,
       HZ_CUST_ACCOUNTS    CUST_ACCT,
       HZ_PARTIES          CUST_PARTY,
       FG_CONSUMER_UNITS,
       FG_PALM_USAGE,
	   item_eff
WHERE  -- Join (OUTER): shipment -> item master in the shipping org
       FG_B.INVENTORY_ITEM_ID (+) = RA_CUSTOMER_TRX_ALL.FG_ITEM_ID
  AND  FG_B.ORGANIZATION_ID   (+) = RA_CUSTOMER_TRX_ALL.SHIPPING_ORG_ID
  AND FG_B.INVENTORY_ITEM_ID  = item_eff.inventory_item_id(+)
  -- AND  FG_B.ORGANIZATION_ID    = item_eff.organization_id(+)
       -- Join (OUTER): shipment -> item description in the session language
  AND  FG_TL.INVENTORY_ITEM_ID (+) = RA_CUSTOMER_TRX_ALL.FG_ITEM_ID
  AND  FG_TL.ORGANIZATION_ID   (+) = RA_CUSTOMER_TRX_ALL.SHIPPING_ORG_ID
  AND  FG_TL.LANGUAGE          (+) = USERENV('LANG')
       -- Join (OUTER): shipment -> shipping organization code
  AND  SHIP_ORG.ORGANIZATION_ID (+) = RA_CUSTOMER_TRX_ALL.SHIPPING_ORG_ID
       -- Join (OUTER): shipment -> ship-to customer account
  -- AND  CUST_ACCT.CUST_ACCOUNT_ID (+) = RA_CUSTOMER_TRX_ALL.SHIP_TO_CUSTOMER_ID-- 
  AND  CUST_ACCT.CUST_ACCOUNT_ID (+) = RA_CUSTOMER_TRX_ALL.BILL_TO_CUSTOMER_ID
       -- Join (OUTER): customer account -> party (customer name)
  AND  CUST_PARTY.PARTY_ID (+) = CUST_ACCT.PARTY_ID
       -- Join (OUTER): finished good -> consumer units per primary UOM
  AND  FG_CONSUMER_UNITS.FG_ITEM_ID (+) = RA_CUSTOMER_TRX_ALL.FG_ITEM_ID
  -- AND  FG_CONSUMER_UNITS.FG_ORG_ID  (+) = RA_CUSTOMER_TRX_ALL.SHIPPING_ORG_ID
       -- Join (OUTER): finished good -> palm quantity per unit
  AND  FG_PALM_USAGE.ROOT_FG_ITEM_ID (+) = RA_CUSTOMER_TRX_ALL.FG_ITEM_ID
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