-- ============================================================
-- REPORT  : Flexfields (inventory-costing)
-- MODULE  : 04_plan-make-move / inventory-costing
-- TABLES  : EGO_ITEM_EFF_B, INV_UNITS_OF_MEASURE_VL, INV_UOM_CLASSES_B
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 369.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : flexfields
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
  uom.unit_of_measure
  , cls.uom_class_code
  , uom.base_uom_flag
FROM
  INV_UNITS_OF_MEASURE_vl uom
, INV_UOM_CLASSES_B       cls
WHERE
  1                             =1
  AND cls.uom_class             = uom.uom_class
  -- AND UPPER(cls.uom_class_code) = 'Volume'
  -- AND uom.base_uom_flag         = 'Y'
  
  
  
  
  select * 
  
          FROM
          EGO_ITEM_EFF_B e
        WHERE
          1                   =1
          AND e.category_code = 'MD_Finished_Goods'
          AND UPPER(e.context_code) IN ( 'MD_GTIN_DIMENSIONS')
		  and attribute_char6 is not null
		  
		  
		  select  ROUND(inv_convert.Inv_um_convert(100000010875107,4, 1,NULL,NULL,'Grams','Kilogram'),4) uom from dual