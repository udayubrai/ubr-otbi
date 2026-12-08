-- ============================================================
-- REPORT  : Shipments Employees (order-management)
-- MODULE  : 02_order-to-cash / order-management
-- TABLES  : EGP_SYSTEM_ITEMS_VL, INV_LOT_NUMBERS, INV_ORG_PARAMETERS, WSH_DELIVERY_ASSIGNMENTS, WSH_DELIVERY_DETAILS, WSH_NEW_DELIVERIES
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 950.sql (last saved 2025-07-28)
-- FAMILY  : F100 (variant)
-- TAGS    : shipments, employees
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
/*
**************************************************************************
REPORTNAME/DATAMODELNAME: PRODUCT LIST REPORT
DATASETNAME: MAIN
PURPOSE: PRODUCT LIST REPORT
************************************************************************
CHANGE HISTORY:
************************************************************************
** VER   DATE           AUTHOR              DESCRIPTION
** --   --------        ------------       -------------------------------
** 1    11/07/2024      UDAY BHASKAR           INITIAL VERSION
**************************************************************************
*/
SELECT
  WND.DELIVERY_ID                                 AS DELIVERY_ID
  , ITM.ITEM_NUMBER                               AS ITEM_NUMBER
  , ITM.DESCRIPTION                               AS DESCRIPTION
  , NVL(WDD.PICKED_QUANTITY,WDD.SHIPPED_QUANTITY) AS QTY
  , WDD.REQUESTED_QUANTITY_UOM                    AS REQUESTED_QUANTITY_UOM
  , LOT.LOT_NUMBER                                AS LOT_NUMBER
  , WND.CREATION_DATE                             AS CREATION_DATE
  , LOT.EXPIRATION_DATE                           AS EXPIRATION_DATE
  , IOP.ORGANIZATION_CODE                         AS SHIP_FROM_ORG
  , WDD.RELEASED_STATUS
FROM
  WSH_NEW_DELIVERIES WND
  , WSH_DELIVERY_DETAILS WDD
  , WSH_DELIVERY_ASSIGNMENTS WDA
  , EGP_SYSTEM_ITEMS_VL ITM
  , INV_ORG_PARAMETERS IOP
  ,INV_LOT_NUMBERS LOT
WHERE
  1                        =1
  AND WND.DELIVERY_ID=1001
AND WND.DELIVERY_ID        = WDA.DELIVERY_ID
AND WDD.DELIVERY_DETAIL_ID = WDA.DELIVERY_DETAIL_ID
AND WDD.INVENTORY_ITEM_ID  = ITM.INVENTORY_ITEM_ID
AND WDD.ORGANIZATION_ID    = ITM.ORGANIZATION_ID
AND WND.ORGANIZATION_ID    = IOP.ORGANIZATION_ID
AND WDD.ORGANIZATION_ID    = LOT.ORGANIZATION_ID(   +)
AND WDD.INVENTORY_ITEM_ID  = LOT.INVENTORY_ITEM_ID( +)
AND WDD.LOT_NUMBER         = LOT.LOT_NUMBER(        +)
-- AND WDD.RELEASED_STATUS                             IN ('Y','I','S')
-- AND (
    -- IOP.ORGANIZATION_CODE IN (:P_SHIP_FROM_ORG)
  -- OR 'ALL'                IN ('ALL' || :P_SHIP_FROM_ORG))
-- AND (
    -- WND.DELIVERY_ID IN (:P_SHIPMENT_NUM)
  -- OR 'ALL'          IN ('ALL' || :P_SHIPMENT_NUM))