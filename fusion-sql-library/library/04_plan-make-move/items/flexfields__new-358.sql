-- ============================================================
-- REPORT  : Flexfields (items)
-- MODULE  : 04_plan-make-move / items
-- TABLES  : EGO_ITEM_EFF_B
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 358.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : flexfields
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT -- Union for Finished Goods  item class
  e.inventory_item_id
, e.organization_id
, e.attribute_char2   pack_type
, e.attribute_char3   base_item
, e.attribute_char6   uom_for_volume
, e.attribute_char7   uom_for_weight
, e.attribute_number8 Volume_old
, e.attribute_number9 Weight_old
, e.attribute_number1 sl_no
FROM
  EGO_ITEM_EFF_B e
UNION
SELECT
  e.inventory_item_id
, e.organization_id
, e.attribute_number1 sl_no
, e.attribute_char1   pack_type
, TO_CHAR(NULL)       base_item
, e.attribute_char3   uom_for_volume
, e.attribute_char4   uom_for_weight
, e.attribute_number6 Volume_old
, e.attribute_number7 Weight_old
FROM
  EGO_ITEM_EFF_B e