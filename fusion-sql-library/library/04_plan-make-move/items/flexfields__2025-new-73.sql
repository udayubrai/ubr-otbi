-- ============================================================
-- REPORT  : Flexfields (items)
-- MODULE  : 04_plan-make-move / items
-- TABLES  : EGO_ITEM_EFF_B
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2025/new 73@2024-09-17_144153 (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : flexfields
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
*
    FROM
      EGO_ITEM_EFF_B EFF
    WHERE 1=1
     AND  UPPER(EFF.CONTEXT_CODE)='CMB_PRODUCT_IDENTIFIERS'
    and EFF.ACD_TYPE         ='PROD'
	and ATTRIBUTE_CHAR1='11509049032'