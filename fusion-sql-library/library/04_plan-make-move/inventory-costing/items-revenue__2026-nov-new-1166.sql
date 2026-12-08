-- ============================================================
-- REPORT  : Items Revenue (inventory-costing)
-- MODULE  : 04_plan-make-move / inventory-costing
-- TABLES  : EGP_SYSTEM_ITEMS_B, INV_ORG_PARAMETERS
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 1166.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : items, revenue
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
/* =====================================================================
   RSPO Customer Sales - DEBUG SELECTS (AI-Generated)
   HOW TO USE: keep the v4 query from "WITH" down to the last CTE (FG_CONSUMER_UNITS).
               Delete everything from "-- ===== MAIN SELECT" onward and put ONE of the
               selects below in its place. Run D3, D1, D2 separately.
               Item numbers are resolved in IMO. Filtered to 591-3132.
======================================================================= */

-- ===== D3: exploded BOM per ship org (which structure is used, any duplicate lines) =====
SELECT SHIP.ORGANIZATION_CODE   AS SHIP_ORG,
       F.BOM_LEVEL,
       F.BOM_PATH,
       CH.ITEM_NUMBER           AS CHILD_ITEM,
       F.IS_CLAIM,
       F.IS_SHORT_PARENT,
       F.LINE_FACTOR,
       F.PREV_FACTOR,
       F.CUM_QTY,
       F.PREV_CUM_QTY,
       F.PREV2_CUM_QTY
FROM   BOM_FLAT_FG F,
       EGP_SYSTEM_ITEMS_B FG_B,
       EGP_SYSTEM_ITEMS_B CH,
       INV_ORG_PARAMETERS SHIP,
       CTO_ITEM_ORG_GT
WHERE  FG_B.INVENTORY_ITEM_ID = F.ROOT_FG_ITEM_ID
  AND  FG_B.ORGANIZATION_ID   = CTO_ITEM_ORG_GT.ORGANIZATION_ID
  AND  FG_B.ITEM_NUMBER       = '591-3132'
  AND  CH.INVENTORY_ITEM_ID   = F.CHILD_ITEM_ID
  AND  CH.ORGANIZATION_ID     = CTO_ITEM_ORG_GT.ORGANIZATION_ID
  AND  SHIP.ORGANIZATION_ID   = F.SHIP_ORG_ID
ORDER BY SHIP.ORGANIZATION_CODE, F.BOM_PATH;

-- ===== D1: ingredient usage per formula + total formula weight =====
SELECT SHIP.ORGANIZATION_CODE            AS SHIP_ORG,
       ING.ITEM_NUMBER                   AS INGREDIENT,
       U.FORMULA_PATH,
       U.FORMULA_WEIGHT,
       U.INGREDIENT_QTY_PER_ONE_FG,
       PF.PALM_FACTOR,
       T.TOTAL_FORMULA_WEIGHT
FROM   FG_INGREDIENT_USAGE U,
       INGREDIENT_PALM_FACTOR PF,
       FG_FORMULA_TOTAL T,
       EGP_SYSTEM_ITEMS_B FG_B,
       EGP_SYSTEM_ITEMS_B ING,
       INV_ORG_PARAMETERS SHIP,
       CTO_ITEM_ORG_GT
WHERE  FG_B.INVENTORY_ITEM_ID = U.ROOT_FG_ITEM_ID
  AND  FG_B.ORGANIZATION_ID   = CTO_ITEM_ORG_GT.ORGANIZATION_ID
  AND  FG_B.ITEM_NUMBER       = '591-3132'
  AND  ING.INVENTORY_ITEM_ID  = U.INGREDIENT_ITEM_ID
  AND  ING.ORGANIZATION_ID    = CTO_ITEM_ORG_GT.ORGANIZATION_ID
  AND  SHIP.ORGANIZATION_ID   = U.SHIP_ORG_ID
  AND  PF.INGREDIENT_ITEM_ID (+) = U.INGREDIENT_ITEM_ID
  AND  T.ROOT_FG_ITEM_ID      = U.ROOT_FG_ITEM_ID
  AND  T.SHIP_ORG_ID          = U.SHIP_ORG_ID
ORDER BY SHIP.ORGANIZATION_CODE, U.FORMULA_PATH;

-- ===== D2: palm paths behind each RSPO ingredient (expect 305-00001 = 0.76982 after /100) =====
SELECT ING.ITEM_NUMBER   AS INGREDIENT,
       PALM.ITEM_NUMBER  AS PALM_ITEM,
       B.BOM_LEVEL,
       B.BOM_PATH,
       B.CUMULATIVE_FACTOR
FROM   BOM_FLAT_ING B,
       EGP_SYSTEM_ITEMS_B ING,
       EGP_SYSTEM_ITEMS_B PALM,
       CTO_ITEM_ORG_GT
WHERE  B.IS_PALM = 1
  AND  ING.INVENTORY_ITEM_ID  = B.ROOT_ING_ITEM_ID
  AND  ING.ORGANIZATION_ID    = CTO_ITEM_ORG_GT.ORGANIZATION_ID
  AND  PALM.INVENTORY_ITEM_ID = B.CHILD_ITEM_ID
  AND  PALM.ORGANIZATION_ID   = CTO_ITEM_ORG_GT.ORGANIZATION_ID
ORDER BY ING.ITEM_NUMBER, B.BOM_PATH;