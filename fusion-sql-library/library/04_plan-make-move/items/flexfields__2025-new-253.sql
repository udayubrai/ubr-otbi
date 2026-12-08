-- ============================================================
-- REPORT  : Flexfields (items)
-- MODULE  : 04_plan-make-move / items
-- TABLES  : EGO_ITEM_EFF_B, EGP_SYSTEM_ITEMS_VL
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2025/new 253@2025-01-13_181514 (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : flexfields
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
WITH PRODUCT_CHARACTERISTICS as
  (
    SELECT
      e.inventory_item_id
      , e.organization_id
      , e.attribute_char9  as Innermost_Package
      , e.ATTRIBUTE_CHAR12 as QC_CATEGORY_CODE
    FROM
      EGO_ITEM_EFF_B e
    where
      UPPER(e.context_code) IN ('CMB_PRODUCT_CHARACTERISTICS'))
SELECT
  esiv.inventory_item_id
  , esiv.organization_id
  , e.attribute_char1 as UPC_5
  , esiv.DESCRIPTION pcd_desc
  , PCH.Innermost_Package
  , PCH.QC_CATEGORY_CODE
  -- ,pcd.Segment_Value_Description pcd_desc
FROM
  EGO_ITEM_EFF_B e
  ,egp_system_items_vl esiv
  ,PRODUCT_CHARACTERISTICS PCH
where
  UPPER(e.context_code)                         IN ('CMB_PRODUCT_CODE' )
AND ESIV.INVENTORY_ITEM_ID = PCH.INVENTORY_ITEM_ID(+)
AND e.ATTRIBUTE_CHAR1   =esiv.ITEM_NUMBER(      +)
and e.attribute_char1   ='PC100148'