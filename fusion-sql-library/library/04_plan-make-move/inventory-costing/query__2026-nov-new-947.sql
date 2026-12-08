-- ============================================================
-- REPORT  : Query (inventory-costing)
-- MODULE  : 04_plan-make-move / inventory-costing
-- TABLES  : INV_UNITS_OF_MEASURE_VL, INV_UOM_CONVERSIONS
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 947.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : query
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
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
           1
         ELSE
           NVL(uc.conversion_rate, 1)
         END                     AS conversion_rate_to_primary
FROM     inv_units_of_measure_vl from_uom
       , inv_units_of_measure_vl base_uom
       , inv_uom_conversions     uc
WHERE    base_uom.uom_class                   = from_uom.uom_class
AND      base_uom.base_uom_flag               = 'Y'
AND      uc.uom_code(                    +)   = from_uom.uom_code
AND      uc.inventory_item_id(           +)   = 0
AND      NVL(uc.disable_date(+), SYSDATE + 1) > SYSDATE
ORDER BY from_uom.uom_class
       , from_uom.uom_code