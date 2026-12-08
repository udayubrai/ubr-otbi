-- ============================================================
-- REPORT  : Flexfields (items)
-- MODULE  : 04_plan-make-move / items
-- TABLES  : EGO_ITEM_EFF_B
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 944.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : flexfields
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
  e.ATTRIBUTE_NUMBER9 Quantity_per_Master_Carton
  , e.ATTRIBUTE_NUMBER4 Master_Box_Volume
  , e.ATTRIBUTE_NUMBER4_UOM Master_Box_Volume_UOM
  , e.inventory_item_id
  , e.organization_id
  ,
  CASE
  WHEN
    ATTRIBUTE_NUMBER4_UOM='CM3'
  THEN
    ATTRIBUTE_NUMBER4*0.00003531
  WHEN
    ATTRIBUTE_NUMBER4_UOM='CBM'
  THEN
    ATTRIBUTE_NUMBER4*35.3146667
  ELSE
    e.ATTRIBUTE_NUMBER4
  END Master_Box_Volume_Converted
FROM
  EGO_ITEM_EFF_B e
WHERE
  1                       =1
AND UPPER(e.context_code) = ('PRODUCT DEVELOPMENT')
AND implementation_date IS NOT NULL
  -- AND organization_id               = :p_morg
AND acd_type = 'PROD'
AND SYSDATE BETWEEN version_start_date AND NVL(version_end_date, SYSDATE + 1)