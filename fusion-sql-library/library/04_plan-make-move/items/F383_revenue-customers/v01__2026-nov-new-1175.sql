-- ============================================================
-- REPORT  : Revenue Customers (items)
-- MODULE  : 04_plan-make-move / items
-- TABLES  : DOO_FULFILL_LINES_ALL, DOO_HEADERS_ALL, EGO_ITEM_EFF_B, EGP_CATEGORIES_TL, EGP_COMPONENTS_B, EGP_ITEM_CATEGORIES, EGP_STRUCTURES_B, EGP_SYSTEM_ITEMS_B, EGP_SYSTEM_ITEMS_TL, HZ_CUST_ACCOUNTS, HZ_PARTIES, INV_ORG_PARAMETERS, MSC_SNAPSHOT_ITEMS, RA_CUSTOMER_TRX_ALL
-- PARAMS  : :P_CALENDAR_YEAR, :P_CUSTOMER_NAME
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 1175.sql (last saved 2026-11-25)
-- FAMILY  : F383 (variant)
-- TAGS    : revenue, customers
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
/* =========================================================================================================
   REPORT  : RSPO Customer Sales
   MODEL   : Oracle Fusion 26C
   BINDS   : :P_CALENDAR_YEAR  (NULL = all years)
             :P_CUSTOMER_NAME  (NULL = all customers)
   Change History:
   Ver Date      Author  Description
   1   09/21/26  AI      Initial Version 1.0
   1   10/05/26  Uday    Added Comments and (+) joins
   2   10/08/26  Uday    %RSPO rebuilt: ship-org-first BOM per FG, stop at RSPO ingredient,
                         ingredient qty x shortening-parent qty, palm from IMO (% w/w / 100),
                         duplicate BOM lines removed. Bind :P_SHORTENING_CATEGORY (default SHORTENING)
   3   10/09/26  Uday    Modified the code for return order
   4   10/09/26  Uday      ITEM_EFF one row per FG + ship org (fixes qty x number of orgs: 36 -> 108)
   5   10/10/26  Uday      FIX A: v4 COMPONENT_SEQUENCE_ID in the BOM_LINES DISTINCT re-introduced duplicate
                                claim-child lines (305-00001 counted twice -> qty 0.208, palm 0.4085).
                                Claim / palm child lines are de-duplicated by content again (LINE_KEY);
                                intermediate lines keep their sequence id (9-00003 seq 110 + 120 = 0.13).
                           FIX B: BOM_FLAT_FG stopped at 510-0890 (itself a claim item), so 3-0883 (12 lb)
                                was never reached and total formula weight was 36 instead of 42.
                                Explosion now continues past a claim item that has NO palm directly below
                                it and stops at the first claim item that does (305-00001 / 305-0420).
                                Only LEAF claim items (no claim item below them) are RSPO ingredients.
   6   10/10/26  Uday      FIX C: duplicate lines came from structure REVISIONS: a change order creates a new
                                BILL_SEQUENCE_ID holding a full copy of the lines while the old bill stays
                                active (9-00003 / 9-9015). BOM_CURRENT_BILL now keeps only the CURRENT bill
                                per parent item + org (latest effectivity <= SYSDATE). All lines of that bill
                                are kept, so genuine repeated lines survive (9-00004: ITEM_NUM 10 + 60, 0.432
                                each = 0.864). The v5 claim-line LINE_KEY workaround is removed.
=============================================================================================================== */

WITH

-- ===== CTE: CTO_ITEM_ORG_GT =====
-- Purpose: IMO organization (master org that holds palm raw materials and fallback structures).
CTO_ITEM_ORG_GT AS (
    SELECT INV_ORG_PARAMETERS.ORGANIZATION_ID   AS ORGANIZATION_ID,
           INV_ORG_PARAMETERS.ORGANIZATION_CODE AS ORGANIZATION_CODE
    FROM   INV_ORG_PARAMETERS
    WHERE  INV_ORG_PARAMETERS.ORGANIZATION_CODE = 'IMO'
)

-- ===== CTE: MSC_SNAPSHOT_ITEMS =====
-- Purpose: Finished goods carrying claim "RSPO MB (KCO Mass Balance Required)".
,MSC_SNAPSHOT_ITEMS AS (
    SELECT DISTINCT
           EGO_ITEM_EFF_B.INVENTORY_ITEM_ID
    FROM   EGO_ITEM_EFF_B
    WHERE  EGO_ITEM_EFF_B.CONTEXT_CODE    = 'RegulatoryClaims'
      AND  EGO_ITEM_EFF_B.ATTRIBUTE_CHAR1 = 'Sustainability'
      AND  EGO_ITEM_EFF_B.ATTRIBUTE_CHAR3 = 'RSPO MB (KCO Mass Balance Required)'
	  AND  EGO_ITEM_EFF_B.ACD_TYPE        = 'PROD'
)

-- ===== CTE: RA_CUSTOMER_TRX_ALL =====
-- Purpose: Net shipped quantity (shipped - RMA delivered) by year / FG / ship org / customer.
,RA_CUSTOMER_TRX_ALL AS (
    SELECT /*+ MATERIALIZE */
            TO_CHAR( COALESCE( DFL.ACTUAL_SHIP_DATE, DFL.FULFILLMENT_DATE, DFL.ACTUAL_COMPLETION_DATE ), 'YYYY' ) AS SHIPMENT_YEAR,
           DFL.INVENTORY_ITEM_ID                  AS FG_ITEM_ID,
           DFL.FULFILL_ORG_ID                     AS SHIPPING_ORG_ID,
           DFL.BILL_TO_CUSTOMER_ID                AS BILL_TO_CUSTOMER_ID,
           SUM(NVL(DFL.SHIPPED_QTY, 0)) - SUM(NVL(DFL.RMA_DELIVERED_QTY, 0)) AS NET_SHIPPED_QTY
    FROM   DOO_FULFILL_LINES_ALL DFL,
           MSC_SNAPSHOT_ITEMS
    WHERE  -- Join (INNER): limit fulfillment lines to RSPO Mass Balance finished goods
           MSC_SNAPSHOT_ITEMS.INVENTORY_ITEM_ID = DFL.INVENTORY_ITEM_ID
      AND  DFL.BILL_TO_CUSTOMER_ID IS NOT NULL
           -- Only submitted sales orders (not RMA / other source docs)
      AND  EXISTS (
               SELECT 1
               FROM   DOO_HEADERS_ALL DHA
               WHERE  DFL.HEADER_ID = DHA.HEADER_ID
                 AND  DHA.SUBMITTED_FLAG = 'Y'
                 AND  NVL(DHA.SOURCE_DOCUMENT_TYPE_CODE, 'SO') = 'SO'
           )
           -- Filter: optional calendar year (NULL = all years)
      AND  (
               :P_CALENDAR_YEAR IS NULL
            OR TO_CHAR( COALESCE( DFL.ACTUAL_SHIP_DATE, DFL.FULFILLMENT_DATE, DFL.ACTUAL_COMPLETION_DATE ), 'YYYY' ) = :P_CALENDAR_YEAR
           )
    GROUP BY
           TO_CHAR( COALESCE( DFL.ACTUAL_SHIP_DATE, DFL.FULFILLMENT_DATE, DFL.ACTUAL_COMPLETION_DATE ), 'YYYY' ),
           DFL.INVENTORY_ITEM_ID,
           DFL.FULFILL_ORG_ID,
           DFL.BILL_TO_CUSTOMER_ID
)

-- ===== CTE: FG_ROOTS =====
-- Purpose: Distinct FG + shipping org combinations to explode (start points).
,FG_ROOTS AS (
    SELECT DISTINCT
           RA_CUSTOMER_TRX_ALL.FG_ITEM_ID,
           RA_CUSTOMER_TRX_ALL.SHIPPING_ORG_ID
    FROM   RA_CUSTOMER_TRX_ALL
)

-- ===== CTE: ITEM_EFF =====
-- Purpose: Net weight (lb) per FG + ship org - EXACTLY ONE ROW per FG + ship org
--          (ship-org row first, IMO row as fallback; MAX guards residual duplicates).
,ITEM_EFF AS (
    SELECT FG_ROOTS.FG_ITEM_ID,
           FG_ROOTS.SHIPPING_ORG_ID,
           NVL(
               MAX( CASE WHEN EGO_ITEM_EFF_B.ORGANIZATION_ID = FG_ROOTS.SHIPPING_ORG_ID
                         THEN EGO_ITEM_EFF_B.ATTRIBUTE_NUMBER1 END ),
               NVL(
                   MAX( CASE WHEN EGO_ITEM_EFF_B.ORGANIZATION_ID = CTO_ITEM_ORG_GT.ORGANIZATION_ID
                             THEN EGO_ITEM_EFF_B.ATTRIBUTE_NUMBER1 END ),
                   0)
           ) AS NET_WEIGHT
    FROM   FG_ROOTS,
           CTO_ITEM_ORG_GT,
           EGO_ITEM_EFF_B
    WHERE  -- Join (INNER): FG -> its EFF rows, only ship org or IMO
           EGO_ITEM_EFF_B.INVENTORY_ITEM_ID = FG_ROOTS.FG_ITEM_ID
      AND  EGO_ITEM_EFF_B.ORGANIZATION_ID IN (FG_ROOTS.SHIPPING_ORG_ID, CTO_ITEM_ORG_GT.ORGANIZATION_ID)
      AND  EGO_ITEM_EFF_B.CONTEXT_CODE = 'NetWeightDetails'
      AND  EGO_ITEM_EFF_B.ACD_TYPE     = 'PROD'
    GROUP BY
           FG_ROOTS.FG_ITEM_ID,
           FG_ROOTS.SHIPPING_ORG_ID
)

-- ===== CTE: SCOPE_ORGS =====
-- Purpose: Orgs whose structures are needed: IMO (fallback / palm) + every shipping org.
,SCOPE_ORGS AS (
    SELECT CTO_ITEM_ORG_GT.ORGANIZATION_ID AS ORG_ID FROM CTO_ITEM_ORG_GT
    UNION
    SELECT FG_ROOTS.SHIPPING_ORG_ID        AS ORG_ID FROM FG_ROOTS
)

-- ===== CTE: PALM_ITEMS =====
-- Purpose: Palm raw materials, identified in IMO (item id is the same in every org).
,PALM_ITEMS AS (
    SELECT PALM_B.INVENTORY_ITEM_ID
    FROM   EGP_SYSTEM_ITEMS_B PALM_B,
           CTO_ITEM_ORG_GT
    WHERE  -- Join (INNER): palm items exist only in IMO
           PALM_B.ORGANIZATION_ID = CTO_ITEM_ORG_GT.ORGANIZATION_ID
      AND  PALM_B.ITEM_NUMBER IN ('SB000665', 'SB010097')
)

-- ===== CTE: CLAIM_ITEMS =====
-- Purpose: Claim-bearing items (RSPO ingredient candidates).
,CLAIM_ITEMS AS (
    SELECT DISTINCT
           EGO_ITEM_EFF_B.INVENTORY_ITEM_ID
    FROM   EGO_ITEM_EFF_B
    WHERE  EGO_ITEM_EFF_B.CONTEXT_CODE    = 'RegulatoryClaims'
      AND  EGO_ITEM_EFF_B.ATTRIBUTE_CHAR1 = 'Sustainability'
	  AND  EGO_ITEM_EFF_B.ACD_TYPE     	  = 'PROD'
      AND  EGO_ITEM_EFF_B.ATTRIBUTE_CHAR3 IN (
               'RSPO MB (KCO Mass Balance Not Required)',
               'RSPO MB (KCO Mass Balance Required)',
               'RSPO Segregated',
               'Conventional Palm'
           )
)

-- ===== CTE: BOM_CURRENT_BILL =====  (FIX C)
-- Purpose: ONE current structure (BILL_SEQUENCE_ID) per parent item + org. A change order creates a new
--          bill holding a full copy of the lines; the previous bill is not disabled, so both were read
--          and every line was doubled. Current bill = latest component effectivity <= SYSDATE among
--          active (implemented, not disabled) lines; BILL_SEQUENCE_ID breaks ties.
,BOM_CURRENT_BILL AS (
    SELECT RANKED_BILLS.PARENT_ITEM_ID,
           RANKED_BILLS.PARENT_ORG_ID,
           RANKED_BILLS.BILL_SEQUENCE_ID
    FROM  (SELECT TO_NUMBER(EGP_STRUCTURES_B.PK1_VALUE)  AS PARENT_ITEM_ID,
                  TO_NUMBER(EGP_STRUCTURES_B.PK2_VALUE)  AS PARENT_ORG_ID,
                  EGP_STRUCTURES_B.BILL_SEQUENCE_ID      AS BILL_SEQUENCE_ID,
                  ROW_NUMBER() OVER (
                      PARTITION BY EGP_STRUCTURES_B.PK1_VALUE, EGP_STRUCTURES_B.PK2_VALUE
                      ORDER BY MAX(EGP_COMPONENTS_B.EFFECTIVITY_DATE) DESC,
                               EGP_STRUCTURES_B.BILL_SEQUENCE_ID DESC
                  ) AS RN
           FROM   EGP_STRUCTURES_B,
                  EGP_COMPONENTS_B,
                  SCOPE_ORGS
           WHERE  -- Join (INNER): BOM header -> its component lines
                  EGP_COMPONENTS_B.BILL_SEQUENCE_ID = EGP_STRUCTURES_B.BILL_SEQUENCE_ID
                  -- Join (INNER): structures owned by an org in scope
             AND  TO_NUMBER(EGP_STRUCTURES_B.PK2_VALUE) = SCOPE_ORGS.ORG_ID
             AND  EGP_STRUCTURES_B.OBJ_NAME = 'EGO_ITEM'
             AND  EGP_COMPONENTS_B.IMPLEMENTATION_DATE IS NOT NULL
             AND  NVL(EGP_COMPONENTS_B.DISABLE_DATE, SYSDATE + 1) > SYSDATE
             AND  EGP_COMPONENTS_B.EFFECTIVITY_DATE <= SYSDATE
           GROUP BY
                  EGP_STRUCTURES_B.PK1_VALUE,
                  EGP_STRUCTURES_B.PK2_VALUE,
                  EGP_STRUCTURES_B.BILL_SEQUENCE_ID
          ) RANKED_BILLS
    WHERE  RANKED_BILLS.RN = 1
)

-- ===== CTE: CLAIM_DIRECT_PALM =====
-- Purpose: Items that hold a palm raw material DIRECTLY in their current IMO structure
--          (305-00001 -> SB010097 ; 305-0420 -> SB000665). A claim item in this list is where the
--          FG explosion stops. A claim item NOT in this list (e.g. 510-0890) is a pass-through.
,CLAIM_DIRECT_PALM AS (
    SELECT DISTINCT
           TO_NUMBER(EGP_STRUCTURES_B.PK1_VALUE) AS ITEM_ID
    FROM   EGP_STRUCTURES_B,
           EGP_COMPONENTS_B,
           BOM_CURRENT_BILL,
           PALM_ITEMS,
           CTO_ITEM_ORG_GT
    WHERE  EGP_COMPONENTS_B.BILL_SEQUENCE_ID    = EGP_STRUCTURES_B.BILL_SEQUENCE_ID
      AND  BOM_CURRENT_BILL.BILL_SEQUENCE_ID    = EGP_STRUCTURES_B.BILL_SEQUENCE_ID
      AND  EGP_STRUCTURES_B.OBJ_NAME            = 'EGO_ITEM'
      AND  TO_NUMBER(EGP_STRUCTURES_B.PK2_VALUE) = CTO_ITEM_ORG_GT.ORGANIZATION_ID
      AND  TO_NUMBER(EGP_COMPONENTS_B.PK1_VALUE) = PALM_ITEMS.INVENTORY_ITEM_ID
      AND  EGP_COMPONENTS_B.IMPLEMENTATION_DATE IS NOT NULL
      AND  NVL(EGP_COMPONENTS_B.DISABLE_DATE, SYSDATE + 1) > SYSDATE
)

-- ===== CTE: SHORTENING_ITEMS =====
-- Purpose: Items in the Shortening category (e.g. 9-9015, 9-00003). Category name match; default 'SHORTENING'.
,SHORTENING_ITEMS AS (
    SELECT DISTINCT
           EGP_ITEM_CATEGORIES.INVENTORY_ITEM_ID
    FROM   EGP_ITEM_CATEGORIES,
           EGP_CATEGORIES_TL
    WHERE  -- Join (INNER): item category assignment -> category name
           EGP_CATEGORIES_TL.CATEGORY_ID = EGP_ITEM_CATEGORIES.CATEGORY_ID
      AND  EGP_CATEGORIES_TL.LANGUAGE    = USERENV('LANG')
      AND  UPPER(EGP_CATEGORIES_TL.CATEGORY_NAME)
               LIKE '%'||UPPER('SHORTENING')||'%'
)

-- ===== CTE: BOM_LINES =====  (FIX C)
-- Purpose: Active BOM component lines (parent -> child) of the CURRENT bill per item + org, for IMO and
--          shipping orgs. COMPONENT_SEQUENCE_ID keeps genuinely separate lines apart
--          (9-00004 ITEM_NUM 10 and 60, 0.432 each); revision duplicates are gone because only the
--          current bill is read (BOM_CURRENT_BILL).
--          Flags: child is palm / child is RSPO claim item / parent is a shortening item /
--                 child holds palm directly.
,BOM_LINES AS (
    SELECT /*+ MATERIALIZE PARALLEL */ DISTINCT
           TO_NUMBER(EGP_STRUCTURES_B.PK1_VALUE) AS PARENT_ITEM_ID,
           TO_NUMBER(EGP_STRUCTURES_B.PK2_VALUE) AS PARENT_ORG_ID,
           TO_NUMBER(EGP_COMPONENTS_B.PK1_VALUE) AS CHILD_ITEM_ID,
           TO_NUMBER(EGP_COMPONENTS_B.PK2_VALUE) AS CHILD_ORG_ID,
           EGP_COMPONENTS_B.COMPONENT_SEQUENCE_ID AS COMPONENT_SEQUENCE_ID,
           EGP_COMPONENTS_B.COMPONENT_QUANTITY,
           EGP_COMPONENTS_B.COMPONENT_QUANTITY
               / NULLIF(NVL(EGP_COMPONENTS_B.COMPONENT_YIELD_FACTOR, 1), 0) AS EFFECTIVE_COMPONENT_FACTOR,
           CASE WHEN PALM_ITEMS.INVENTORY_ITEM_ID       IS NOT NULL THEN 1 ELSE 0 END AS IS_PALM,
           CASE WHEN CLAIM_ITEMS.INVENTORY_ITEM_ID      IS NOT NULL THEN 1 ELSE 0 END AS IS_CLAIM,
           CASE WHEN CLAIM_DIRECT_PALM.ITEM_ID          IS NOT NULL THEN 1 ELSE 0 END AS HAS_DIRECT_PALM,
           CASE WHEN SHORTENING_ITEMS.INVENTORY_ITEM_ID IS NOT NULL THEN 1 ELSE 0 END AS IS_SHORT_PARENT
    FROM   EGP_STRUCTURES_B,
           EGP_COMPONENTS_B,
           BOM_CURRENT_BILL,
           SCOPE_ORGS,
           PALM_ITEMS,
           CLAIM_ITEMS,
           CLAIM_DIRECT_PALM,
           SHORTENING_ITEMS
    WHERE  -- Join (INNER): BOM header -> its component lines
           EGP_COMPONENTS_B.BILL_SEQUENCE_ID = EGP_STRUCTURES_B.BILL_SEQUENCE_ID
           -- Join (INNER): only the current bill of each item + org
      AND  BOM_CURRENT_BILL.BILL_SEQUENCE_ID = EGP_STRUCTURES_B.BILL_SEQUENCE_ID
           -- Join (INNER): structures owned by an org in scope
      AND  TO_NUMBER(EGP_STRUCTURES_B.PK2_VALUE) = SCOPE_ORGS.ORG_ID
           -- Join (OUTER): flag child as palm raw material
      AND  PALM_ITEMS.INVENTORY_ITEM_ID (+)      = TO_NUMBER(EGP_COMPONENTS_B.PK1_VALUE)
           -- Join (OUTER): flag child as RSPO claim item
      AND  CLAIM_ITEMS.INVENTORY_ITEM_ID (+)     = TO_NUMBER(EGP_COMPONENTS_B.PK1_VALUE)
           -- Join (OUTER): flag child as holding palm directly
      AND  CLAIM_DIRECT_PALM.ITEM_ID (+)         = TO_NUMBER(EGP_COMPONENTS_B.PK1_VALUE)
           -- Join (OUTER): flag parent as shortening-category item
      AND  SHORTENING_ITEMS.INVENTORY_ITEM_ID (+) = TO_NUMBER(EGP_STRUCTURES_B.PK1_VALUE)
      AND  EGP_STRUCTURES_B.OBJ_NAME = 'EGO_ITEM'
      AND  EGP_COMPONENTS_B.IMPLEMENTATION_DATE IS NOT NULL
      AND  NVL(EGP_COMPONENTS_B.DISABLE_DATE, SYSDATE + 1) > SYSDATE
)

-- ===== CTE: PARENT_HAS_BOM =====
-- Purpose: (item, org) pairs that own a structure with at least one active line.
,PARENT_HAS_BOM AS (
    SELECT DISTINCT
           BOM_LINES.PARENT_ITEM_ID,
           BOM_LINES.PARENT_ORG_ID
    FROM   BOM_LINES
)

-- ===== CTE: BOM_LINES_SEL =====
-- Purpose: Effective BOM lines per SHIPPING ORG: ship-org structure if the item has one there,
--          otherwise the IMO structure (decided per parent item).
,BOM_LINES_SEL AS (
    SELECT /*+ MATERIALIZE */
           SCOPE_ORGS.ORG_ID AS SHIP_ORG_ID,
           BOM_LINES.PARENT_ITEM_ID,
           BOM_LINES.CHILD_ITEM_ID,
           BOM_LINES.CHILD_ORG_ID,
           BOM_LINES.COMPONENT_QUANTITY,
           BOM_LINES.EFFECTIVE_COMPONENT_FACTOR,
           BOM_LINES.IS_PALM,
           BOM_LINES.IS_CLAIM,
           BOM_LINES.HAS_DIRECT_PALM,
           BOM_LINES.IS_SHORT_PARENT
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
           BOM_LINES.IS_PALM,
           BOM_LINES.IS_CLAIM,
           BOM_LINES.HAS_DIRECT_PALM,
           BOM_LINES.IS_SHORT_PARENT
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
)

-- ===== CTE: BOM_FLAT_FG (recursive) =====  (FIX B)
-- Purpose: Explode each FG + ship org. Descent stops below a claim item that holds palm directly
--          (the RSPO ingredient, e.g. 305-00001). A claim item with NO direct palm (e.g. 510-0890) is
--          a pass-through: the explosion continues to 3-0883 -> shortening -> 305-00001.
--          LINE_FACTOR = this line's qty/yield; PREV_FACTOR = parent's own line factor.
--          CUM_QTY = lb of this item in one FG; PREV_CUM_QTY = parent's CUM_QTY; PREV2_CUM_QTY = grand-parent's.
,BOM_FLAT_FG (
    ROOT_FG_ITEM_ID,
    SHIP_ORG_ID,
    CHILD_ITEM_ID,
    IS_CLAIM,
    HAS_DIRECT_PALM,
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
           BOM_LINES_SEL.HAS_DIRECT_PALM,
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
    -- Recursive: child becomes parent; stop only below a claim item that holds palm directly
    SELECT BOM_FLAT_FG.ROOT_FG_ITEM_ID,
           BOM_FLAT_FG.SHIP_ORG_ID,
           BOM_LINES_SEL.CHILD_ITEM_ID,
           BOM_LINES_SEL.IS_CLAIM,
           BOM_LINES_SEL.HAS_DIRECT_PALM,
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
      AND  (BOM_FLAT_FG.IS_CLAIM = 0 OR BOM_FLAT_FG.HAS_DIRECT_PALM = 0)
      AND  BOM_FLAT_FG.BOM_LEVEL < 25
      AND  INSTR(BOM_FLAT_FG.BOM_PATH, '/' || TO_CHAR(BOM_LINES_SEL.CHILD_ITEM_ID) || '/') = 0
)

-- ===== CTE: FG_INGREDIENT_USAGE =====  (FIX B)
-- Purpose: Per RSPO ingredient and FORMULA (the item that holds the shortening, or the item that
--          directly holds the ingredient when its parent is not a shortening item):
--          qty per lb of formula = own line qty x (shortening parent's line qty, if any)
--          FORMULA_WEIGHT = lb of that formula in ONE FG (e.g. 6 CU x 5 lb = 30 ; 6 x 1 x 2 = 12)
--          Only LEAF claim items are ingredients: a claim item with another claim item below it
--          (510-0890 -> 305-00001) is a pass-through and is not counted.
--          Several lines of the same ingredient under the same shortening share one FORMULA_PATH
--          and are SUMmed (9-00003 seq 110 + 120: 0.065 + 0.065 = 0.13).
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
      AND  (   BOM_FLAT_FG.HAS_DIRECT_PALM = 1
            OR NOT EXISTS (
                   SELECT 1
                   FROM   BOM_FLAT_FG BOM_FLAT_DESC
                   WHERE  BOM_FLAT_DESC.ROOT_FG_ITEM_ID = BOM_FLAT_FG.ROOT_FG_ITEM_ID
                     AND  BOM_FLAT_DESC.SHIP_ORG_ID     = BOM_FLAT_FG.SHIP_ORG_ID
                     AND  BOM_FLAT_DESC.IS_CLAIM        = 1
                     AND  BOM_FLAT_DESC.BOM_LEVEL       > BOM_FLAT_FG.BOM_LEVEL
                     AND  BOM_FLAT_DESC.BOM_PATH     LIKE BOM_FLAT_FG.BOM_PATH || '%'
               )
           )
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

-- ===== CTE: BOM_FLAT_ING (recursive) =====
-- Purpose: Explode each RSPO ingredient in IMO ONLY (palm exists only in IMO) down to palm items.
,BOM_FLAT_ING (
    ROOT_ING_ITEM_ID,
    CHILD_ITEM_ID,
    IS_PALM,
    BOM_LEVEL,
    CUMULATIVE_FACTOR,
    BOM_PATH
) AS (
    -- Anchor: level-1 components of each ingredient in IMO
    SELECT FG_INGREDIENT_USAGE.INGREDIENT_ITEM_ID,
           BOM_LINES.CHILD_ITEM_ID,
           BOM_LINES.IS_PALM,
           1,
           BOM_LINES.EFFECTIVE_COMPONENT_FACTOR,
           '/' || TO_CHAR(FG_INGREDIENT_USAGE.INGREDIENT_ITEM_ID) || '/' || TO_CHAR(BOM_LINES.CHILD_ITEM_ID) || '/'
    FROM   (SELECT DISTINCT INGREDIENT_ITEM_ID FROM FG_INGREDIENT_USAGE) FG_INGREDIENT_USAGE,
           BOM_LINES,
           CTO_ITEM_ORG_GT
    WHERE  -- Join (INNER): ingredient -> its IMO structure lines
           BOM_LINES.PARENT_ITEM_ID = FG_INGREDIENT_USAGE.INGREDIENT_ITEM_ID
      AND  BOM_LINES.PARENT_ORG_ID  = CTO_ITEM_ORG_GT.ORGANIZATION_ID
    UNION ALL
    -- Recursive: next level, IMO only, stop at palm
    SELECT BOM_FLAT_ING.ROOT_ING_ITEM_ID,
           BOM_LINES.CHILD_ITEM_ID,
           BOM_LINES.IS_PALM,
           BOM_FLAT_ING.BOM_LEVEL + 1,
           BOM_FLAT_ING.CUMULATIVE_FACTOR * BOM_LINES.EFFECTIVE_COMPONENT_FACTOR,
           BOM_FLAT_ING.BOM_PATH || TO_CHAR(BOM_LINES.CHILD_ITEM_ID) || '/'
    FROM   BOM_FLAT_ING,
           BOM_LINES,
           CTO_ITEM_ORG_GT
    WHERE  -- Join (INNER): previous child is the next parent (IMO)
           BOM_LINES.PARENT_ITEM_ID = BOM_FLAT_ING.CHILD_ITEM_ID
      AND  BOM_LINES.PARENT_ORG_ID  = CTO_ITEM_ORG_GT.ORGANIZATION_ID
      AND  BOM_FLAT_ING.IS_PALM = 0
      AND  BOM_FLAT_ING.BOM_LEVEL < 25
      AND  INSTR(BOM_FLAT_ING.BOM_PATH, '/' || TO_CHAR(BOM_LINES.CHILD_ITEM_ID) || '/') = 0
)

-- ===== CTE: INGREDIENT_PALM_FACTOR =====
-- Purpose: Palm fraction in ONE unit of each ingredient (% w/w / 100).
--          305-0420 = 0.96 ; 305-00001 = 0.76982
,INGREDIENT_PALM_FACTOR AS (
    SELECT BOM_FLAT_ING.ROOT_ING_ITEM_ID AS INGREDIENT_ITEM_ID,
           SUM(BOM_FLAT_ING.CUMULATIVE_FACTOR) / 100 AS PALM_FACTOR
    FROM   BOM_FLAT_ING
    WHERE  BOM_FLAT_ING.IS_PALM = 1
    GROUP BY
           BOM_FLAT_ING.ROOT_ING_ITEM_ID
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

-- ===== CTE: FG_CONSUMER_UNITS =====
-- Purpose: Consumer units (child items of type 'CU') per primary UOM of each FG + ship org.
,FG_CONSUMER_UNITS AS (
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
    ROUND(NVL(FG_PALM_USAGE.PALM_QTY_PER_ONE_FG, 0), 6)                               AS per_RSPO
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
       -- Join (OUTER): FG + ship org -> net weight (one row per FG + ship org)
  AND  ITEM_EFF.FG_ITEM_ID      (+) = RA_CUSTOMER_TRX_ALL.FG_ITEM_ID
  AND  ITEM_EFF.SHIPPING_ORG_ID (+) = RA_CUSTOMER_TRX_ALL.SHIPPING_ORG_ID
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
       -- Filter: optional customer (NULL = all customers)
-- AND FG_B.ITEM_NUMBER='591-3132'
  AND  FG_B.ITEM_TYPE = 'FG'
  AND  FG_B.ITEM_CLASS_CODE = 'Finished_Good'
  AND  (
           :P_CUSTOMER_NAME IS NULL
        OR CUST_PARTY.PARTY_NAME = :P_CUSTOMER_NAME
       )
ORDER BY
    RA_CUSTOMER_TRX_ALL.SHIPMENT_YEAR,
    CUST_PARTY.PARTY_NAME,
    FG_B.ITEM_NUMBER,
    SHIP_ORG.ORGANIZATION_CODE

/* =====================================================================
   VALIDATION - expected for 591-3132 
   ---------------------------------------------------------------------
   Org     Qty Shipped  per_RSPO   RSPO lb   Net Weight lb
   KY110   36           0.08578    129.70    1512
   WA605   9            0.08578    32.42     378
   Debug check (D1 in RSPO_Debug_Selects.sql): 2 formulas, weights 30 and 12, total 42;
   305-00001 qty 0.104 (formula 2-0060) and 0.13 (formula 3-0883), palm factor 0.76982.
   Hand check: (0.104*30 + 0.13*12) * 0.76982 / 42 = 0.08578
======================================================================= */