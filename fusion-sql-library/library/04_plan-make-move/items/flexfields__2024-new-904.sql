-- ============================================================
-- REPORT  : Flexfields (items)
-- MODULE  : 04_plan-make-move / items
-- TABLES  : EGO_ITEM_EFF_B
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 904.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : flexfields
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
E.*
FROM
  EGO_ITEM_EFF_B e
WHERE
  1                       =1
AND UPPER(e.context_code) = ('TRANSFER ORDER LOAD MANAGEMENT')
AND implementation_date IS NOT NULL
  -- AND organization_id               = :p_morg
AND acd_type = 'PROD'
AND SYSDATE BETWEEN version_start_date AND NVL(version_end_date, SYSDATE + 1)
AND ATTRIBUTE_CHAR1 is not null
AND ATTRIBUTE_CHAR6 is not null
