-- ============================================================
-- REPORT  : Revenue (fragments-and-notes)
-- MODULE  : 07_custom-and-unclassified / fragments-and-notes
-- TABLES  : 
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 1161.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : revenue
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
/* =====================================================================
   PATCH v3 - weighted %RSPO (apply to your latest code)

   A) In CTE BOM_LINES (2 small edits)
      1. Add to the SELECT DISTINCT list, e.g. after CHILD_ORG_ID:
             EGP_COMPONENTS_B.ITEM_NUM AS ITEM_NUM,
         (Item Sequence. Keeps two real lines of the same item, like 9-00003 at seq 110 and 120,
          while still removing identical duplicate rows.)
      2. Add to the WHERE clause:
             AND EGP_COMPONENTS_B.EFFECTIVITY_DATE <= SYSDATE
         (ignore future-dated rows)

   B) Replace these CTEs with the ones below:
        BOM_FLAT_FG, FG_INGREDIENT_USAGE, FG_PALM_USAGE
      and ADD the two new CTEs FG_FORMULAS, FG_FORMULA_TOTAL right after FG_INGREDIENT_USAGE.
      Everything else (BOM_FLAT_ING, INGREDIENT_PALM_FACTOR, FG_CONSUMER_UNITS, main SELECT) is unchanged.
   ===================================================================== */

-- ===== CTE: BOM_FLAT_FG (recursive) =====
-- Purpose: Explode each FG + ship org until the first RSPO ingredient (no descent below it).
--          LINE_FACTOR  = this line's qty/yield          PREV_FACTOR = parent's own line factor
--          CUM_QTY      = product of RAW line qtys FG -> this child (weight basis, no yield)
--          PREV_CUM_QTY / PREV2_CUM_QTY = same value at the parent / grandparent
--          PARENT_PATH / PREV_PARENT_PATH = path key of parent / grandparent
,BOM_FLAT_FG (
    ROOT_FG_ITEM_ID,
    SHIP_ORG_ID,
    CHILD_ITEM_ID,
    IS_CLAIM,
    IS_SHORT_PARENT,
    LINE_FACTOR,
    PREV_FACTOR,
    CUM_QTY,
    PREV_CUM_QTY,
    PREV2_CUM_QTY,
    PARENT_PATH,
    PREV_PARENT_PATH,
    BOM_LEVEL,
    BOM_PATH
) AS (
    -- Anchor: level-1 components of each FG
    SELECT FG_ROOTS.FG_ITEM_ID,
           FG_ROOTS.SHIPPING_ORG_ID,
           BOM_LINES_SEL.CHILD_ITEM_ID,
           BOM_LINES_SEL.IS_CLAIM,
           BOM_LINES_SEL.IS_SHORT_PARENT,
           BOM_LINES_SEL.EFFECTIVE_COMPONENT_FACTOR,
           1,
           BOM_LINES_SEL.COMPONENT_QUANTITY,
           1,
           1,
           '/' || TO_CHAR(FG_ROOTS.FG_ITEM_ID) || '/',
           '/' || TO_CHAR(FG_ROOTS.FG_ITEM_ID) || '/',
           1,
           '/' || TO_CHAR(FG_ROOTS.FG_ITEM_ID) || '/' || TO_CHAR(BOM_LINES_SEL.CHILD_ITEM_ID) || '/'
    FROM   FG_ROOTS,
           BOM_LINES_SEL
    WHERE  -- Join (INNER): FG + ship org -> its effective direct components
           BOM_LINES_SEL.SHIP_ORG_ID    = FG_ROOTS.SHIPPING_ORG_ID
      AND  BOM_LINES_SEL.PARENT_ITEM_ID = FG_ROOTS.FG_ITEM_ID
    UNION ALL
    -- Recursive: child becomes parent; stop below an RSPO ingredient
    SELECT BOM_FLAT_FG.ROOT_FG_ITEM_ID,
           BOM_FLAT_FG.SHIP_ORG_ID,
           BOM_LINES_SEL.CHILD_ITEM_ID,
           BOM_LINES_SEL.IS_CLAIM,
           BOM_LINES_SEL.IS_SHORT_PARENT,
           BOM_LINES_SEL.EFFECTIVE_COMPONENT_FACTOR,
           BOM_FLAT_FG.LINE_FACTOR,
           BOM_FLAT_FG.CUM_QTY * BOM_LINES_SEL.COMPONENT_QUANTITY,
           BOM_FLAT_FG.CUM_QTY,
           BOM_FLAT_FG.PREV_CUM_QTY,
           BOM_FLAT_FG.BOM_PATH,
           BOM_FLAT_FG.PARENT_PATH,
           BOM_FLAT_FG.BOM_LEVEL + 1,
           BOM_FLAT_FG.BOM_PATH || TO_CHAR(BOM_LINES_SEL.CHILD_ITEM_ID) || '/'
    FROM   BOM_FLAT_FG,
           BOM_LINES_SEL
    WHERE  -- Join (INNER): same ship org; previous child is the next parent (org choice per item)
           BOM_LINES_SEL.SHIP_ORG_ID    = BOM_FLAT_FG.SHIP_ORG_ID
      AND  BOM_LINES_SEL.PARENT_ITEM_ID = BOM_FLAT_FG.CHILD_ITEM_ID
      AND  BOM_FLAT_FG.IS_CLAIM = 0
      AND  BOM_FLAT_FG.BOM_LEVEL < 25
      AND  INSTR(BOM_FLAT_FG.BOM_PATH, '/' || TO_CHAR(BOM_LINES_SEL.CHILD_ITEM_ID) || '/') = 0
)

-- ===== CTE: FG_INGREDIENT_USAGE =====
-- Purpose: Per RSPO ingredient and FORMULA (the item that holds the shortening, or the item that
--          directly holds the ingredient when its parent is not a shortening item):
--          qty per lb of formula = own line qty x (shortening parent's line qty, if any)
--          FORMULA_WEIGHT = lb of that formula in ONE FG (e.g. 6 CU x 5 lb = 30 ; 6 x 1 x 2 = 12)
,FG_INGREDIENT_USAGE AS (
    SELECT BOM_FLAT_FG.ROOT_FG_ITEM_ID,
           BOM_FLAT_FG.SHIP_ORG_ID,
           BOM_FLAT_FG.CHILD_ITEM_ID AS INGREDIENT_ITEM_ID,
           CASE WHEN BOM_FLAT_FG.IS_SHORT_PARENT = 1
                THEN BOM_FLAT_FG.PREV_PARENT_PATH ELSE BOM_FLAT_FG.PARENT_PATH END AS FORMULA_PATH,
           CASE WHEN BOM_FLAT_FG.IS_SHORT_PARENT = 1
                THEN BOM_FLAT_FG.PREV2_CUM_QTY ELSE BOM_FLAT_FG.PREV_CUM_QTY END   AS FORMULA_WEIGHT,
           SUM(
               BOM_FLAT_FG.LINE_FACTOR
               * CASE WHEN BOM_FLAT_FG.IS_SHORT_PARENT = 1 THEN BOM_FLAT_FG.PREV_FACTOR ELSE 1 END
           ) AS INGREDIENT_QTY_PER_ONE_FG
    FROM   BOM_FLAT_FG
    WHERE  BOM_FLAT_FG.IS_CLAIM = 1
    GROUP BY
           BOM_FLAT_FG.ROOT_FG_ITEM_ID,
           BOM_FLAT_FG.SHIP_ORG_ID,
           BOM_FLAT_FG.CHILD_ITEM_ID,
           CASE WHEN BOM_FLAT_FG.IS_SHORT_PARENT = 1
                THEN BOM_FLAT_FG.PREV_PARENT_PATH ELSE BOM_FLAT_FG.PARENT_PATH END,
           CASE WHEN BOM_FLAT_FG.IS_SHORT_PARENT = 1
                THEN BOM_FLAT_FG.PREV2_CUM_QTY ELSE BOM_FLAT_FG.PREV_CUM_QTY END
)

-- ===== CTE: FG_FORMULAS =====
-- Purpose: Each distinct formula once per FG + ship org (several ingredients can share a formula).
,FG_FORMULAS AS (
    SELECT DISTINCT
           FG_INGREDIENT_USAGE.ROOT_FG_ITEM_ID,
           FG_INGREDIENT_USAGE.SHIP_ORG_ID,
           FG_INGREDIENT_USAGE.FORMULA_PATH,
           FG_INGREDIENT_USAGE.FORMULA_WEIGHT
    FROM   FG_INGREDIENT_USAGE
)

-- ===== CTE: FG_FORMULA_TOTAL =====
-- Purpose: Total formula weight per ONE FG (denominator of the weighting, e.g. 30 + 12 = 42).
,FG_FORMULA_TOTAL AS (
    SELECT FG_FORMULAS.ROOT_FG_ITEM_ID,
           FG_FORMULAS.SHIP_ORG_ID,
           SUM(FG_FORMULAS.FORMULA_WEIGHT) AS TOTAL_FORMULA_WEIGHT
    FROM   FG_FORMULAS
    GROUP BY
           FG_FORMULAS.ROOT_FG_ITEM_ID,
           FG_FORMULAS.SHIP_ORG_ID
)

-- ===== CTE: FG_PALM_USAGE =====
-- Purpose: %RSPO per ONE FG = SUM(ingredient qty x palm fraction x formula weight) / total formula weight
--          591-3132: (0.104*30 + 0.13*12) * 0.76982 / 42 = 0.08578
--          750-1141: single formula -> weight cancels -> 0.0883928
,FG_PALM_USAGE AS (
    SELECT FG_INGREDIENT_USAGE.ROOT_FG_ITEM_ID,
           FG_INGREDIENT_USAGE.SHIP_ORG_ID,
           SUM(
               FG_INGREDIENT_USAGE.INGREDIENT_QTY_PER_ONE_FG
               * NVL(INGREDIENT_PALM_FACTOR.PALM_FACTOR, 0)
               * FG_INGREDIENT_USAGE.FORMULA_WEIGHT
           ) / NULLIF(FG_FORMULA_TOTAL.TOTAL_FORMULA_WEIGHT, 0) AS PALM_QTY_PER_ONE_FG
    FROM   FG_INGREDIENT_USAGE,
           INGREDIENT_PALM_FACTOR,
           FG_FORMULA_TOTAL
    WHERE  -- Join (OUTER): ingredients without palm are kept (counted as zero)
           INGREDIENT_PALM_FACTOR.INGREDIENT_ITEM_ID (+) = FG_INGREDIENT_USAGE.INGREDIENT_ITEM_ID
           -- Join (INNER): FG + ship org -> total formula weight
      AND  FG_FORMULA_TOTAL.ROOT_FG_ITEM_ID = FG_INGREDIENT_USAGE.ROOT_FG_ITEM_ID
      AND  FG_FORMULA_TOTAL.SHIP_ORG_ID     = FG_INGREDIENT_USAGE.SHIP_ORG_ID
    GROUP BY
           FG_INGREDIENT_USAGE.ROOT_FG_ITEM_ID,
           FG_INGREDIENT_USAGE.SHIP_ORG_ID,
           FG_FORMULA_TOTAL.TOTAL_FORMULA_WEIGHT
)