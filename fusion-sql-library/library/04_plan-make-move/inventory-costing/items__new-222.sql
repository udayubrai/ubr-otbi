-- ============================================================
-- REPORT  : Items (inventory-costing)
-- MODULE  : 04_plan-make-move / inventory-costing
-- TABLES  : EGP_SYSTEM_ITEMS_VL, INV_UNITS_OF_MEASURE_VL
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 222.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : items
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
WITH base_uom AS
  (
    SELECT
      (
        SELECT
          unit_of_measure
        FROM
          INV_UNITS_OF_MEASURE_vl
        WHERE
          1             = 1
          AND uom_class = 2
          AND UOM_CODE  = 'CT'
      )
      base_uom_dim
    , (
        SELECT
          unit_of_measure
        FROM
          INV_UNITS_OF_MEASURE_vl
        WHERE
          1             =1
          AND uom_class = 5
          AND UOM_CODE  = 'KG'
      )
      base_uom_weight
    , (
        SELECT
          unit_of_measure
        FROM
          INV_UNITS_OF_MEASURE_vl
        WHERE
          1             =1
          AND uom_class = 4
          AND UOM_CODE  = 'M3'
      )
      base_uom_vol
    FROM
      dual
    WHERE
      1=1
  )
select
  inv_convert.Inv_um_convert(inventory_item_id,4,1,NULL,NULL,'Case',base_uom_dim)    cartoon
, inv_convert.Inv_um_convert(inventory_item_id,4,1,NULL,NULL,'Case',base_uom_weight) KG
, inv_convert.Inv_um_convert(inventory_item_id,4,1,NULL,NULL,'Case',base_uom_vol)	M3
, item_number
, inventory_item_id
, base_uom_dim
, base_uom_weight
, base_uom_vol
from
  base_uom
, egp_system_items_vl i
where
  1=1	