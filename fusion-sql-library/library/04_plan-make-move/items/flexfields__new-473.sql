-- ============================================================
-- REPORT  : Flexfields (items)
-- MODULE  : 04_plan-make-move / items
-- TABLES  : EGO_ITEM_EFF_B
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 473.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : flexfields
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
  e.inventory_item_id
, e.organization_id
, e.ATTRIBUTE_CHAR1 MD_Metal_Detection_Required
, e.ATTRIBUTE_CHAR2 MD_Packaging_Method
, e.ATTRIBUTE_CHAR3 MD_Retail_Ready
, e.category_code
, ROW_NUMBER() OVER(PARTITION BY organization_id,inventory_item_id ORDER BY
                    version_start_date DESC ) AS row_num
, e.LAST_UPDATE_DATE
FROM
  EGO_ITEM_EFF_B e
WHERE
  UPPER(e.context_code) IN ( 'MD_SOURCING_PACKAGING_ATTRIBUTES' )
  AND implementation_date IS NOT NULL
  AND acd_type                      = 'PROD'
  AND SYSDATE BETWEEN version_start_date AND NVL(version_end_date, SYSDATE + 1)
  ---------------------------------------------------------------------------------------------
SELECT
  e.inventory_item_id
, e.organization_id
, e.ATTRIBUTE_CHAR1 MD_AGE_GROUP
, e.ATTRIBUTE_CHAR2 MD_SHELF_LIFE
, e.ATTRIBUTE_CHAR3 MD_SAFTEYWARNINGS
, e.ATTRIBUTE_CHAR4 MD_SAFTEYWARNINGS2
, e.ATTRIBUTE_CHAR5 MD_SAFTEYWARNINGS3
, e.ATTRIBUTE_CHAR6 MD_SAFTEYWARNINGS4
, e.category_code
, ROW_NUMBER() OVER(PARTITION BY organization_id,inventory_item_id ORDER BY
                    version_start_date DESC ) AS row_num
, e.LAST_UPDATE_DATE
FROM
  EGO_ITEM_EFF_B e
WHERE
  UPPER(e.context_code) IN ( 'MD_COMPLIANCE_ATTRIBUTES' )
  AND implementation_date IS NOT NULL
  -- AND organization_id = :p_morg
  AND acd_type = 'PROD'
  AND SYSDATE BETWEEN version_start_date AND NVL(version_end_date, SYSDATE + 1)