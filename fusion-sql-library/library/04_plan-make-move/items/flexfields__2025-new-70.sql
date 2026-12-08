-- ============================================================
-- REPORT  : Flexfields (items)
-- MODULE  : 04_plan-make-move / items
-- TABLES  : EGO_ITEM_EFF_B
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2025/new 70@2024-09-12_183916 (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : flexfields
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
  EFF.inventory_item_id
  , EFF.organization_id
  , EFF.ATTRIBUTE_NUMBER1 AS Case_Quantity
  , EFF.ATTRIBUTE_NUMBER5 AS Case_Weight
  , EFF.ATTRIBUTE_NUMBER6 AS Case_Volume
  , EFF.ATTRIBUTE_CHAR2   AS Case_Weight_UOM
  , EFF.ATTRIBUTE_CHAR3   AS Case_Volume_UOM
  , EFF.CONTEXT_CODE
  , round(inv_convert.inv_um_convert_no_precision(eff.inventory_item_id,
										eff.ATTRIBUTE_NUMBER6,
										eff.attribute_char3,
										'CF', --target uom code
										null,
										null),2) new_Case_Weight
  
FROM
  EGO_ITEM_EFF_B EFF
WHERE
  1                        =1
AND UPPER(EFF.CONTEXT_CODE)='CMB_CASE_DIMENSIONS'
and EFF.ACD_TYPE           ='PROD'
-- AND EFF.ATTRIBUTE_CHAR2 <> 'LB'
-- AND EFF.ATTRIBUTE_CHAR2 = 'LB'
and EFF.inventory_item_id  IN (100000013150504, 100000013152067,100000011475165)

