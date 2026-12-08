-- ============================================================
-- REPORT  : Flexfields (items)
-- MODULE  : 04_plan-make-move / items
-- TABLES  : EGO_ITEM_EFF_B
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 854.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : flexfields
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
select
  *
from
  (
    SELECT
      e.inventory_item_id
      , e.organization_id
      , e.ATTRIBUTE_NUMBER1 UNITS_PER_CARTON
      , e.category_code
      ,e.context_code
      , ROW_NUMBER () OVER
                           (
                             PARTITION by e.inventory_item_id
                             order by e.creation_date
                           )
      rownumber
    FROM
      EGO_ITEM_EFF_B e
      -- , base_uom
    WHERE
      1 =1
    AND UPPER(e.context_code) IN UPPER('Transfer Order Load Management')
    AND implementation_date IS NOT NULL
    AND acd_type           = 'PROD'
    )
where
  rownumber=1