-- ============================================================
-- REPORT  : Flexfields (items)
-- MODULE  : 04_plan-make-move / items
-- TABLES  : EGO_ITEM_EFF_B
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2025/new 6@2024-11-12_085907 (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : flexfields
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
WITH PALLET_WEIGHT AS
  (
    SELECT
      e.inventory_item_id
      , e.organization_id
      , e.attribute_NUMBER5 Pallet_weight
      , e.category_code
      , e.LAST_UPDATE_DATE
    FROM
      EGO_ITEM_EFF_B e
    where
      UPPER(e.context_code) IN ('CMB_PALLET_DIMENSIONS')) ----------
  ,SCHE_B AS
  (
    SELECT
      e.inventory_item_id
      , e.organization_id
      , e.ATTRIBUTE_CHAR3 Schedule_B
      , e.category_code
      , e.LAST_UPDATE_DATE
    FROM
      EGO_ITEM_EFF_B e
    where
      UPPER(e.context_code) IN ( 'CMB_TARIFF_DETAILS' ) ) ------
  , WEIGHTS as
  (
    SELECT
      sum (WT.NET_WEIGHT)
      ,SB.Schedule_B
      , WT.WEIGHT_UOM
    FROM
      (
        SELECT
          e.inventory_item_id
          , e.organization_id
          , e.attribute_char2   as WEIGHT_UOM
          , e.attribute_NUMBER4 as NET_WEIGHT
          , e.category_code
          , e.LAST_UPDATE_DATE
        FROM
          EGO_ITEM_EFF_B e
        where
          UPPER(e.context_code) IN ('CMB_UNIT_DIMENSIONS' ) ) WT
      , SCHE_B SB
    where
      1                     =1
    AND SB.inventory_item_id= wt.inventory_item_id
    GROUP BY
      SB.Schedule_B
      , WT.WEIGHT_UOM)
SELECT
  *
from
  SCHE_B
where
  Schedule_B in ('3004909245'
                ,'3305900000')