-- ============================================================
-- REPORT  : Onhand Items (inventory-costing)
-- MODULE  : 04_plan-make-move / inventory-costing
-- TABLES  : EGP_SYSTEM_ITEMS_V, INV_ITEM_LOCATIONS, INV_LOT_NUMBERS, INV_MATERIAL_STATUSES_TL, INV_ONHAND_QUANTITIES_DETAIL, INV_ORG_PARAMETERS
-- PARAMS  : :P_DEST_ORG_CODE, :P_INTERFACE_BATCH_NUMBER, :P_ITEM_NUMBER, :P_LOCATOR, :P_NEED_BY_DATE, :P_ORGANIZATION_CODE, :P_SUBINVENTORY_CODE
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2025/new 284@2025-01-27_194108 (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : onhand, items
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
  :P_INTERFACE_BATCH_NUMBER   AS INTERFACE_BATCH_NUMBER
,:P_DEST_ORG_CODE AS DESTINATION_ORGANIZATION_CODE
  ,LINE_NUMBER
  ,SUPPLY_OPERATION
  ,TRANSFER_ORDER_HEADER_NUMBER
  ,TRANSFER_ORDER_LINE_NUMBER
  ,SUPPLY_TYPE
  ,ITEM_NUMBER
  ,onhand_qty
  ,UOM_CODE
  ,ITEM_REVISION
  ,DESTINATION_TYPE_CODE
 -- ,DESTINATION_ORGANIZATION_CODE
  ,SOURCE_ORGANIZATION
  ,DESTINATION_LOCATION_CODE
  ,DESTINATION_SUBINVENTORY_CODE
  ,SOURCE_SUBINVENTORY_CODE
  ,:P_NEED_BY_DATE AS NEED_BY_DATE
  ,LOT_NUMBER
  ,item_Locator
  ,MATERIAL_STATUS
  ,NVL((onhand_qty*WEIGHT),0) AS WEIGHT
FROM
  (
    select
      -- ,:P_INTERFACE_BATCH_NUMBER                                             AS INTERFACE_BATCH_NUMBER
   ROWNUM                                                               AS LINE_NUMBER
      ,'CREATE'                                                              AS SUPPLY_OPERATION
      ,NULL                                                                  AS TRANSFER_ORDER_HEADER_NUMBER
      ,NULL                                                                  AS TRANSFER_ORDER_LINE_NUMBER
      ,'TRANSFER'                                                            AS SUPPLY_TYPE
      ,esiv.ITEM_NUMBER                                                      AS ITEM_NUMBER
      ,NVL(sum(NVL(IOQ.TRANSACTION_QUANTITY, 0)) ,0)                         as onhand_qty
      ,IOQ.TRANSACTION_UOM_CODE                                              as UOM_CODE
      ,NULL                                                                  AS ITEM_REVISION
      ,'INVENTORY'                                                           AS DESTINATION_TYPE_CODE
      ,NULL                                                                  AS DESTINATION_ORGANIZATION_CODE
      ,IOP.ORGANIZATION_CODE                                                 AS SOURCE_ORGANIZATION
      ,NULL                                                                  AS DESTINATION_LOCATION_CODE
      ,NULL                                                                  AS DESTINATION_SUBINVENTORY_CODE
      ,IOQ.subinventory_code                                                 AS SOURCE_SUBINVENTORY_CODE
      -- ,:P_NEED_BY_DATE                                                       AS NEED_BY_DATE
      ,IOQ.LOT_NUMBER                                                        AS LOT_NUMBER
      ,IIL.SEGMENT1||'.'||IIL.SEGMENT2||'.'||IIL.SEGMENT3||'.'||IIL.SEGMENT4 AS item_Locator
      ,IMT.STATUS_CODE                                                       AS MATERIAL_STATUS
      ,NVL(ESIV.UNIT_WEIGHT ,0)                                              AS WEIGHT
    FROM
      EGP_SYSTEM_ITEMS_V ESIV
      , INV_ORG_PARAMETERS IOP
      ,INV_ONHAND_QUANTITIES_DETAIL IOQ
      ,INV_LOT_NUMBERS LOT
      ,INV_ITEM_LOCATIONS IIL
      ,INV_MATERIAL_STATUSES_TL IMT
    where
      1                                                       =1
    AND IOQ.ORGANIZATION_ID                                   = IOP.ORGANIZATION_ID
    AND ESIV.INVENTORY_ITEM_ID                                =IOQ.INVENTORY_ITEM_ID
    AND ESIV.ORGANIZATION_ID                                  =IOQ.ORGANIZATION_ID
    AND LOT.INVENTORY_ITEM_ID                                 =IOQ.INVENTORY_ITEM_ID
    AND LOT.ORGANIZATION_ID                                   =IOQ.ORGANIZATION_ID
    AND IOQ.LOT_NUMBER                                        = LOT.LOT_NUMBER
    AND IOQ.LOCATOR_ID                                        =IIL.INVENTORY_LOCATION_ID(                     +)
    AND IOQ.organization_id                                   =IIL.organization_id (                          +)
    AND IMT.LANGUAGE (                                                         +) = 'US'
    AND LOT.STATUS_ID                                         = IMT.STATUS_ID( +)
    AND (
        ESIV.ITEM_Number IN ( :P_item_number)
      OR COALESCE(:P_item_number, NULL) IS NULL )
    AND (
        IOP.ORGANIZATION_CODE IN ( :P_ORGANIZATION_CODE)
      OR COALESCE(:P_ORGANIZATION_CODE, NULL) IS NULL )
    AND (
        IOQ.subinventory_code IN ( :P_subinventory_code)
      OR COALESCE(:P_subinventory_code, NULL) IS NULL )
      -- and esiv.ITEM_NUMBER       ='FG100105-CRP0'
    group BY
      ROWNUM
      ,esiv.ITEM_NUMBER
      ,IOQ.TRANSACTION_UOM_CODE
      ,IOP.ORGANIZATION_CODE
      ,IOQ.subinventory_code
      ,IOQ.LOT_NUMBER
      ,IIL.SEGMENT1||'.'||IIL.SEGMENT2||'.'||IIL.SEGMENT3||'.'||IIL.SEGMENT4
      ,IMT.STATUS_CODE
      ,ESIV.UNIT_WEIGHT )
	  where
	  1=1
	      AND (
        item_Locator IN ( :P_Locator)
      OR COALESCE(:P_Locator, NULL) IS NULL )
	  
order by
LINE_NUMBER
  ,ITEM_NUMBER