-- ============================================================
-- REPORT  : Flexfields (items)
-- MODULE  : 04_plan-make-move / items
-- TABLES  : EGO_ITEM_EFF_B
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2025/new 12@2024-11-12_164055 (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : flexfields
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
      EFF.inventory_item_id
      , EFF.organization_id
      , EFF.ATTRIBUTE_NUMBER1 AS Case_Quantity
      , EFF.ATTRIBUTE_CHAR2   AS Case_Weight_UOM
      , EFF.ATTRIBUTE_CHAR3   AS Case_Volume_UOM
      , EFF.CONTEXT_CODE
      ,ROUND(
        CASE
        WHEN
          eff.attribute_char2='KG'
        THEN
          eff.attribute_number5*2.2046
        WHEN
          eff.attribute_char2='GR'
        THEN
          eff.attribute_number5*0.00220
        WHEN
          eff.attribute_char2='OZ'
        THEN
          eff.attribute_number5*0.0625
        ELSE
          eff.attribute_number5
        END,2) AS Case_Weight
      ,ROUND(
        CASE
        WHEN
          eff.attribute_char3='CI'
        THEN
          eff.ATTRIBUTE_NUMBER6*0.0005787
        WHEN
          eff.attribute_char3='CBM'
        THEN
          eff.ATTRIBUTE_NUMBER6*35.3147
        WHEN
          eff.attribute_char3='GL'
        THEN
          eff.ATTRIBUTE_NUMBER6*0.133681
        WHEN
          eff.attribute_char3='LT'
        THEN
          eff.ATTRIBUTE_NUMBER6*0.0353
        WHEN
          eff.attribute_char3='ML'
        THEN
          eff.ATTRIBUTE_NUMBER6*3.5314
        ELSE
          eff.ATTRIBUTE_NUMBER6
        END,2) AS Case_Volume
    FROM
      EGO_ITEM_EFF_B EFF
    WHERE
      1                        =1
    AND UPPER(EFF.CONTEXT_CODE)='CMB_CASE_DIMENSIONS'
    and EFF.ACD_TYPE           ='PROD'