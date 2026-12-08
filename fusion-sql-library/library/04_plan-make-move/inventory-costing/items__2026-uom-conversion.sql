-- ============================================================
-- REPORT  : Items (inventory-costing)
-- MODULE  : 04_plan-make-move / inventory-costing
-- TABLES  : EGP_SYSTEM_ITEMS_B, INV_UNITS_OF_MEASURE_VL, INV_UOM_CONVERSIONS
-- PARAMS  : :P_FROM_UOM_CODE, :P_ITEM_ID, :P_ORG_ID, :P_QUANTITY
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/UOM conversion.sql (last saved 2026-07-14)
-- FAMILY  : none (single query)
-- TAGS    : items
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
/*=============================================================================
|  UOM TO PRIMARY UOM CONVERSION — Oracle Fusion Inventory
|=============================================================================
|  Three queries covering all scenarios:
|
|  Query 1 — Standard class-level conversions to base UOM
|             (no item context; works for all items using standard rates)
|
|  Query 2 — Item-specific UOM to item Primary UOM
|             (item-level overrides take precedence over standard rates)
|
|  Query 3 — Convert a specific quantity from any UOM to Primary UOM
|             (ready to plug into a report with :p_item_id, :p_from_uom,
|              :p_quantity)
|
|  KEY TABLES
|  ----------
|  INV_UNITS_OF_MEASURE_VL    UOM master (code, class, base flag, description)
|  INV_UOM_CONVERSIONS        Conversion rates UOM → class base UOM
|                              INVENTORY_ITEM_ID = 0  → standard (all items)
|                              INVENTORY_ITEM_ID > 0  → item-specific override
|  EGP_SYSTEM_ITEMS_B         Item master; PRIMARY_UOM_CODE = item's primary UOM
|
|  CONVERSION RATE MEANING
|  -----------------------
|  CONVERSION_RATE = number of PRIMARY UOM units in 1 unit of the FROM UOM
|  qty_in_primary_uom = qty_in_from_uom × CONVERSION_RATE
|
|  Example: Base UOM = EA,  DOZ has CONVERSION_RATE = 12
|           → 5 DOZ × 12 = 60 EA
|
|  Base UOM row in INV_UOM_CONVERSIONS has CONVERSION_RATE = 1
|  (or no row at all — handled via NVL to 1 in the queries)
|=============================================================================*/
/*-----------------------------------------------------------------------------
QUERY 1 — Standard Class-Level: Every UOM → its Class Base (Primary) UOM
--------------------------------------------------------------------------
Use when:
- No item context is needed
- You want all standard UOM conversions in the system
- BASE_UOM_FLAG = 'Y' identifies the primary/base UOM within each class
Output: one row per UOM showing its class base UOM and conversion rate.
The base UOM itself appears with conversion_rate_to_primary = 1.
-----------------------------------------------------------------------------*/
SELECT
          from_uom.uom_code        AS from_uom_code
        , from_uom.unit_of_measure AS from_uom_description
        , from_uom.uom_class       AS uom_class
        , base_uom.uom_code        AS primary_uom_code
        , base_uom.unit_of_measure AS primary_uom_description
        ,
          CASE
          WHEN
            from_uom.base_uom_flag = 'Y'
          THEN
            1 -- base UOM converts to itself at 1:1
          ELSE
            NVL(uc.conversion_rate, 1) -- standard conversion rate
          END                     AS conversion_rate_to_primary
FROM      inv_units_of_measure_vl from_uom
          -- Self-join: find the base (primary) UOM of the same class
JOIN      inv_units_of_measure_vl base_uom
ON        base_uom.uom_class     = from_uom.uom_class
AND       base_uom.base_uom_flag = 'Y'
          -- Standard conversion rate (INVENTORY_ITEM_ID = 0 = applies to all items)
LEFT JOIN inv_uom_conversions uc
ON        uc.uom_code                       = from_uom.uom_code
AND       uc.inventory_item_id              = 0
AND       NVL(uc.disable_date, SYSDATE + 1) > SYSDATE
ORDER BY  from_uom.uom_class
        , from_uom.uom_code;
/*-----------------------------------------------------------------------------
QUERY 2 — Item-Specific: UOM → Item's Primary UOM (with override priority)
--------------------------------------------------------------------------
Use when:
- You need item-level UOM conversions (e.g. CS → EA varies by item)
- Item-specific rates override standard class rates
Priority logic (CASE in conversion_rate column):
1. Item-specific override  (INV_UOM_CONVERSIONS.INVENTORY_ITEM_ID = item)
2. Standard class rate     (INV_UOM_CONVERSIONS.INVENTORY_ITEM_ID = 0)
3. 1:1 when from_uom = primary_uom (same UOM, no conversion needed)
Replace :p_org_id with the relevant inventory organisation ID.
Remove the WHERE clause to get all items and all their UOM conversions.
-----------------------------------------------------------------------------*/
SELECT
          esib.inventory_item_id
        , esib.item_number
        , esib.description            AS item_description
        , esib.primary_uom_code       AS primary_uom_code
        , primary_uom.unit_of_measure AS primary_uom_description
        , from_uom.uom_code           AS from_uom_code
        , from_uom.unit_of_measure    AS from_uom_description
        , from_uom.uom_class          AS uom_class
          -- Conversion rate: item-specific rate takes priority over standard rate
        ,
          CASE
          WHEN
            from_uom.uom_code = esib.primary_uom_code
          THEN
            1 -- same UOM, no conversion
          ELSE
            NVL( item_uc.conversion_rate, -- 1st: item-specific override
            NVL( std_uc.conversion_rate,  -- 2nd: standard class rate
            1                             -- 3rd: fallback (shouldn't occur)
            ) )
          END AS conversion_rate_to_primary
        ,
          CASE
          WHEN
            item_uc.conversion_rate IS NOT NULL
          THEN
            'Item-Specific'
          WHEN
            std_uc.conversion_rate IS NOT NULL
          THEN
            'Standard Class'
          WHEN
            from_uom.uom_code = esib.primary_uom_code
          THEN
            'Same UOM'
          ELSE
            'No Conversion Found'
          END                AS conversion_source
FROM      egp_system_items_b esib
          -- All UOMs within the same class as the item's primary UOM
JOIN      inv_units_of_measure_vl from_uom
ON        from_uom.uom_class =
          (
                 SELECT
                        u.uom_class
                 FROM   inv_units_of_measure_vl u
                 WHERE  u.uom_code = esib.primary_uom_code )
          -- Primary UOM description
JOIN      inv_units_of_measure_vl primary_uom
ON        primary_uom.uom_code = esib.primary_uom_code
          -- Item-specific conversion (highest priority)
LEFT JOIN inv_uom_conversions item_uc
ON        item_uc.uom_code                       = from_uom.uom_code
AND       item_uc.inventory_item_id              = esib.inventory_item_id
AND       NVL(item_uc.disable_date, SYSDATE + 1) > SYSDATE
          -- Standard class conversion (fallback)
LEFT JOIN inv_uom_conversions std_uc
ON        std_uc.uom_code                       = from_uom.uom_code
AND       std_uc.inventory_item_id              = 0
AND       NVL(std_uc.disable_date, SYSDATE + 1) > SYSDATE
WHERE     esib.organization_id                  = :p_org_id -- filter to relevant org
          -- Optional: filter to a specific item
          -- AND esib.inventory_item_id = :p_item_id
ORDER BY  esib.item_number
        , from_uom.uom_code;
/*-----------------------------------------------------------------------------
QUERY 3 — Convert a Specific Quantity from any UOM to Primary UOM
--------------------------------------------------------------------------
Use when:
- You need the converted quantity inline in a report (e.g. shipped qty
in transaction UOM → converted qty in item's primary UOM)
- Parameters: :p_item_id, :p_org_id, :p_from_uom_code, :p_quantity
Inline conversion logic used in SELECT — safe to embed as a subquery
or scalar expression in larger reports.
-----------------------------------------------------------------------------*/
SELECT
          esib.inventory_item_id
        , esib.item_number
        , esib.description      AS item_description
        , :p_from_uom_code      AS from_uom_code
        , :p_quantity           AS original_quantity
        , esib.primary_uom_code AS primary_uom_code
          -- Conversion rate resolution (item-specific → standard → 1:1)
        ,
          CASE
          WHEN
            :p_from_uom_code = esib.primary_uom_code
          THEN
            1
          ELSE
            NVL( item_uc.conversion_rate, NVL(std_uc.conversion_rate, 1) )
          END AS conversion_rate
          -- Converted quantity in primary UOM
        , :p_quantity *
          CASE
          WHEN
            :p_from_uom_code = esib.primary_uom_code
          THEN
            1
          ELSE
            NVL( item_uc.conversion_rate, NVL(std_uc.conversion_rate, 1) )
          END AS converted_quantity_primary_uom
        ,
          CASE
          WHEN
            item_uc.conversion_rate IS NOT NULL
          THEN
            'Item-Specific'
          WHEN
            std_uc.conversion_rate IS NOT NULL
          THEN
            'Standard Class'
          WHEN
            :p_from_uom_code = esib.primary_uom_code
          THEN
            'Same UOM'
          ELSE
            'No Conversion Found — verify UOM setup'
          END                AS conversion_source
FROM      egp_system_items_b esib
          -- Item-specific conversion (highest priority)
LEFT JOIN inv_uom_conversions item_uc
ON        item_uc.uom_code                       = :p_from_uom_code
AND       item_uc.inventory_item_id              = esib.inventory_item_id
AND       NVL(item_uc.disable_date, SYSDATE + 1) > SYSDATE
          -- Standard class conversion (fallback)
LEFT JOIN inv_uom_conversions std_uc
ON        std_uc.uom_code                       = :p_from_uom_code
AND       std_uc.inventory_item_id              = 0
AND       NVL(std_uc.disable_date, SYSDATE + 1) > SYSDATE
WHERE     esib.inventory_item_id                = :p_item_id
AND       esib.organization_id                  = :p_org_id