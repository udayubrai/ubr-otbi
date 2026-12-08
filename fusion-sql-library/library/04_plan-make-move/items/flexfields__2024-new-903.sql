-- ============================================================
-- REPORT  : Flexfields (items)
-- MODULE  : 04_plan-make-move / items
-- TABLES  : EGO_ITEM_EFF_B
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 903.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : flexfields
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
  -- e.ATTRIBUTE_NUMBER7 Cartons_per_Pallet
  count( e.ATTRIBUTE_NUMBER1)
  , e.ATTRIBUTE_NUMBER1
  , e.inventory_item_id
  -- , e.organization_id
FROM
  EGO_ITEM_EFF_B e
WHERE
  1                       =1
AND UPPER(e.context_code) = ('LOAD MANAGEMENT')
AND implementation_date IS NOT NULL
  -- AND organization_id               = :p_morg
AND acd_type = 'PROD'
AND SYSDATE BETWEEN version_start_date AND NVL(version_end_date, SYSDATE + 1)
and e.ATTRIBUTE_NUMBER7 is not null
-- and e.inventory_item_id=100000006960627
group by
  e.inventory_item_id
  , e.ATTRIBUTE_NUMBER1
having
  count( e.ATTRIBUTE_NUMBER1)>1
  order by e.inventory_item_id