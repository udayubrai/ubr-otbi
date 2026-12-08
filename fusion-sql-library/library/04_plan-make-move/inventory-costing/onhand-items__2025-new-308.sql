-- ============================================================
-- REPORT  : Onhand Items (inventory-costing)
-- MODULE  : 04_plan-make-move / inventory-costing
-- TABLES  : EGP_COMPONENTS_B, EGP_STRUCTURES_B, EGP_SYSTEM_ITEMS, INV_MATERIAL_TXNS_TEMP, INV_ONHAND_QUANTITIES_DETAIL, INV_ORG_PARAMETERS, INV_RESERVATIONS, INV_SECONDARY_INVENTORIES
-- PARAMS  : :P_ENTERED_QTY, :P_ITEM_NUMBER, :P_ORG
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2025/new 308@2025-02-07_130552 (last saved 2025-07-28)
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
SELECT DISTINCT
  parent_item
  ,child_item                  AS COMPONENT_ITEM
  ,qty                         AS BOM_QTY
  ,QTY_REQUIRED                AS QTY_REQUIRED
  ,nvl(ON_HAND,0)              AS ON_HAND
  ,AVAIL_TO_RESERVE            AS AVAIL_TO_RESERVE
  ,AVAIL_TO_TXT                AS AVAIL_TO_TXT
  ,(QTY_REQUIRED -AVAIL_TO_TXT)AS SHORT_FALL
  -- ,(QTY_REQUIRED    -AVAIL_TO_RESERVE)AS SHORT_FALL
  -- ,(AVAIL_TO_RESERVE*qty)             AS CAN_BUILD
  ,(AVAIL_TO_TXT/qty) AS CAN_BUILD
  -- ,(AVAIL_TO_TXT*qty)             AS CAN_BUILD
  ,Inventory_Organization_Code AS Inventory_Organization_Code
  ,child_DESCRIPTION           AS child_DESCRIPTION
FROM
  (
    SELECT
      ESIB1.item_number                                                                                                  AS parent_item
      , ESIB2.item_number                                                                                                AS child_item
      , ESIB2.DESCRIPTION                                                                                                AS child_DESCRIPTION
      , EGCP.COMPONENT_QUANTITY                                                                                          AS qty
      , org.ORGANIZATION_CODE                                                                                            AS Inventory_Organization_Code
      ,ESIB2.inventory_item_id                                                                                            AS ESIB2_inventory_item_id
      ,ESIB2.organization_id                                                                                              AS ESIB2_organization_id
      ,ESIB1.inventory_item_id                                                                                            AS ESIB1_inventory_item_id
      ,ESIB1.organization_id                                                                                              AS ESIB1_organization_id
      ,QTY.Base_Quantity                                                                                                  AS ON_HAND
      ,NVL(total_avail.PTR_QTY,0)  - (NVL(res_avail.TR_QTY_B,0)+ NVL(PT.transaction_quantity,0)+ NVL(sub_avail.TR_QTY_C,0)) AS AVAIL_TO_RESERVE
      , NVL(total_avail.PTR_QTY,0) - NVL(res_avail.TR_QTY_B,0) - NVL(PT.transaction_quantity,0)                            AS AVAIL_TO_TXT
      ,((:P_ENTERED_QTY)           * EGCP.COMPONENT_QUANTITY)                                                             AS QTY_REQUIRED
    FROM
      EGP_COMPONENTS_B EGCP
      , EGP_STRUCTURES_B EGSB
      , EGP_SYSTEM_ITEMS ESIB1
      , EGP_SYSTEM_ITEMS ESIB2
      , inv_org_parameters org
      ,ON_HAND_QTY QTY
      , total_avail
      , res_avail
      , sub_avail
      , Pending_Transaction PT
    WHERE
      EGSB.PK1_VALUE          = ESIB1.inventory_item_id
    AND EGSB.PK2_VALUE        = ESIB1.organization_id
    AND EGSB.PK2_VALUE        = org.organization_id
    AND EGCP.PK1_VALUE        = ESIB2.inventory_item_id
    AND EGCP.bill_sequence_id = EGSB.COMMON_BILL_SEQUENCE_ID
    AND ESIB1.organization_id = ESIB2.organization_id
      -- AND EGSB.PK2_Value        = ESIB2.organization_id
      -- AND EGCP.obj_name           = 'EGO_ITEM'
    AND ESIB2.INVENTORY_ITEM_ID                =QTY.inventory_item_id(         +)
    AND ESIB2.ORGANIZATION_ID                  =QTY.organization_id(           +)
    AND QTY.ORGANIZATION_ID                    = total_avail.organization_id(  +)
    AND QTY.inventory_item_id                  = total_avail.inventory_item_id(+)
    AND QTY.ORGANIZATION_ID                    = res_avail.organization_id(    +)
    AND QTY.inventory_item_id                  = res_avail.inventory_item_id(  +)
    AND QTY.ORGANIZATION_ID                    = sub_avail.organization_id(    +)
    AND QTY.inventory_item_id                  = sub_avail.inventory_item_id(  +)
    AND QTY.ORGANIZATION_ID                    = PT.organization_id(           +)
    AND QTY.inventory_item_id                  = PT.inventory_item_id(         +)
    AND trunc(nvl(EGCP.DISABLE_DATE, sysdate)) >= trunc(sysdate)
    --AND ESIB1.item_number       ='FG100944'
    --AND org.ORGANIZATION_CODE   ='USMFG002'
  )
WHERE
  1=1
  -- AND parent_item      ='FG100944'
  -- AND Inventory_Organization_Code  ='USMFG002'
AND (
    Inventory_Organization_Code IN (:P_ORG)
  OR Coalesce(:P_ORG, NULL) IS NULL )
AND (
    parent_item IN (:P_item_number )
  OR coalesce(:P_item_number, NULL) IS NULL )
order by
  child_item