-- ============================================================
-- REPORT  : Query (inventory-costing)
-- MODULE  : 04_plan-make-move / inventory-costing
-- TABLES  : INV_UNITS_OF_MEASURE_B, INV_UOM_CLASSES_B, INV_UOM_CONVERSIONS
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2025/new 59@2024-09-10_155933 (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : query
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
      INTRACONV.CONVERSION_RATE
      ,INTRACONV.INVENTORY_ITEM_ID
	  , uom.uom_class
	  , cls.uom_class_code
    FROM
      INV_UOM_CONVERSIONS INTRACONV
      ,INV_UNITS_OF_MEASURE_B UOM
      ,INV_UOM_CLASSES_B cls
    WHERE
      1                             =1
    AND UOM.UOM_CLASS               = INTRACONV.UOM_CLASS
    and cls.uom_class               = uom.uom_class
    AND UOM.BASE_UOM_FLAG           = 'Y'
    AND INTRACONV.INVENTORY_ITEM_ID > 0
    AND upper(cls.uom_class_code)   = 'QTY'
	and INTRACONV.INVENTORY_ITEM_ID=100000013155296