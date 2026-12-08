-- ============================================================
-- REPORT  : Query (items)
-- MODULE  : 04_plan-make-move / items
-- TABLES  : EGP_COMPONENTS_B, EGP_ITEM_REVISIONS_B, EGP_STRUCTURES_B, EGP_SYSTEM_ITEMS_VL
-- PARAMS  : :ITEM_NUMBER
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 792.sql (last saved 2025-07-28)
-- FAMILY  : F389 (variant)
-- TAGS    : query
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
select
  item_number
from
  (
    select
      ESI3.INVENTORY_ITEM_ID
    , ESI3.item_number
    , ROW_NUMBER()over(PARTITION by eirb1.INVENTORY_ITEM_ID order by
                       eirb1.creation_date DESC)as rownumber
    , EIRB1.REVISION
    FROM
      EGP_SYSTEM_ITEMS_VL  ESI3
    , EGP_ITEM_REVISIONS_B EIRB1
    , EGP_COMPONENTS_B     ECB
    , EGP_STRUCTURES_B     ESB
    WHERE
      ESI3.ORGANIZATION_CODE                = 'ITM'
      and EIRB1.INVENTORY_ITEM_ID           = ESI3.INVENTORY_ITEM_ID
      AND EIRB1.ORGANIZATION_ID             = ESI3.ORGANIZATION_ID
      AND ESB.ALTERNATE_BOM_DESIGNATOR      = 'Primary'
      AND ECB.BILL_SEQUENCE_ID              = ESB.SOURCE_BILL_SEQUENCE_ID
      AND ECB.IMPLEMENTATION_DATE IS NOT NULL
      and ESI3.INVENTORY_ITEM_ID            = ESB.PK1_Value
      AND ESI3.ORGANIZATION_ID              = ESB.PK2_Value
      AND
      (
        ESI3.ITEM_NUMBER||
        '('             ||
          EIRB1.REVISION||
        ')'
      )
      in (:Item_number)
  )
  -- where
  -- rownumber=1