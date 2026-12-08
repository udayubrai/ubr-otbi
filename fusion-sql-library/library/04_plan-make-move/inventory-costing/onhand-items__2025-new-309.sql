-- ============================================================
-- REPORT  : Onhand Items (inventory-costing)
-- MODULE  : 04_plan-make-move / inventory-costing
-- TABLES  : EGP_SYSTEM_ITEMS, INV_MATERIAL_TXNS_TEMP, INV_ONHAND_QUANTITIES_DETAIL, INV_RESERVATIONS, INV_SECONDARY_INVENTORIES
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2025/new 309@2025-02-07_130703 (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : onhand, items
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
WITH  total_avail AS
  (
    SELECT
      inventory_item_id
      , organization_id
      , SUM(transaction_quantity)         AS TR_QTY
      , SUM(primary_transaction_quantity) AS PTR_QTY
    FROM
      INV_ONHAND_QUANTITIES_DETAIL
    GROUP BY
      inventory_item_id
      , organization_id--
  )
  , res_avail AS
  (
    SELECT
      inventory_item_id
      , organization_id
      , SUM(RESERVATION_QUANTITY) AS TR_QTY_B
    FROM
      INV_RESERVATIONS
    GROUP BY
      inventory_item_id
      , organization_id ---
  )
  , sub_avail AS
  (
    SELECT
      inventory_item_id
      , organization_id
      , SUM(transaction_quantity) AS TR_QTY_C
    FROM
      INV_ONHAND_QUANTITIES_DETAIL
    WHERE
      subinventory_code IN
      (
        SELECT
          SECONDARY_INVENTORY_NAME
        FROM
          INV_SECONDARY_INVENTORIES
        WHERE
          reservable_type = '2' )
    GROUP BY
      inventory_item_id
      , organization_id ---
  )
  ,ON_HAND_QTY AS
  (
    SELECT
      SUM(NVL(IOQ.PRIMARY_TRANSACTION_QUANTITY, 0)) Base_Quantity
      -- SUM(NVL(IOQ.TRANSACTION_QUANTITY, 0)) Base_Quantity
      ,IOQ.INVENTORY_ITEM_ID
      ,IOQ.ORGANIZATION_ID
    FROM
      INV_ONHAND_QUANTITIES_DETAIL IOQ
    WHERE
      1 =1
    GROUP BY
      IOQ.INVENTORY_ITEM_ID
      ,IOQ.ORGANIZATION_ID---
  )
  ,Pending_Transaction As
  (
    SELECT
      SUM (transaction_quantity) transaction_quantity
      ,inventory_item_id
      ,organization_id
    FROM
      inv_material_txns_temp itrx
    WHERE
      1=1
    GROUP BY
      inventory_item_id
      ,organization_id)
SELECT
  QTY.Base_Quantity                                                                                                   AS ON_HAND
  ,NVL(total_avail.PTR_QTY,0)  - (NVL(res_avail.TR_QTY_B,0)+ NVL(PT.transaction_quantity,0)+NVL(sub_avail.TR_QTY_C,0)) AS AVAIL_TO_RESERVE
  , NVL(total_avail.PTR_QTY,0) - NVL(res_avail.TR_QTY_B,0)- NVL(PT.transaction_quantity,0)                             AS AVAIL_TO_TXT
  , NVL(total_avail.PTR_QTY,0)
  , NVL(res_avail.TR_QTY_B,0)
  , NVL(sub_avail.TR_QTY_C,0)
  , NVL(PT.transaction_quantity,0)
FROM
  EGP_SYSTEM_ITEMS ESIB2
  ,ON_HAND_QTY QTY
  , total_avail
  , res_avail
  , sub_avail
  , Pending_Transaction PT
WHERE
  1                         = 1
AND ESIB2.Item_number       = 'CP110319'--'FG103489'
AND ESIB2.INVENTORY_ITEM_ID = QTY.inventory_item_id(        +)
AND ESIB2.ORGANIZATION_ID   = QTY.organization_id(          +)
AND QTY.ORGANIZATION_ID     = total_avail.organization_id(  +)
AND QTY.inventory_item_id   = total_avail.inventory_item_id(+)
AND QTY.ORGANIZATION_ID     = res_avail.organization_id(    +)
AND QTY.inventory_item_id   = res_avail.inventory_item_id(  +)
AND QTY.ORGANIZATION_ID     = sub_avail.organization_id(    +)
AND QTY.inventory_item_id   = sub_avail.inventory_item_id(  +)
AND QTY.ORGANIZATION_ID     = PT.organization_id(           +)
AND QTY.inventory_item_id   = PT.inventory_item_id(         +)