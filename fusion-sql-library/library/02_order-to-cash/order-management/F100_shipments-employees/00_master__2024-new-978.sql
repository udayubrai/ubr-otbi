-- ============================================================
-- REPORT  : Shipments Employees (order-management)
-- MODULE  : 02_order-to-cash / order-management
-- TABLES  : EGP_SYSTEM_ITEMS_VL, INV_LOT_NUMBERS, INV_ORG_PARAMETERS, WSH_DELIVERY_ASSIGNMENTS, WSH_DELIVERY_DETAILS, WSH_NEW_DELIVERIES
-- PARAMS  : :P_ACTUAL_SHIP_DATE_FROM, :P_ACTUAL_SHIP_DATE_TO, :P_SHIP_FROM_ORG, :P_SHIPMENT_NUM_FROM, :P_SHIPMENT_NUM_TO
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 978.sql (last saved 2025-07-28)
-- FAMILY  : F100 (master)
-- TAGS    : shipments, employees
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
/*
**************************************************************************
REPORTNAME/DATAMODELNAME: PACKING LIST REPORT
DATASETNAME: MAIN
PURPOSE: PACKING LIST REPORT
************************************************************************
CHANGE HISTORY:
************************************************************************
** VER   DATE           AUTHOR              DESCRIPTION
** --   --------        ------------       -------------------------------
** 1    11/07/2024      UDAY BHASKAR           INITIAL VERSION
**************************************************************************
*/
SELECT
  WND.DELIVERY_ID                   AS SHIPMENT_NUM
  ,WND.ATTRIBUTE_DATE2              AS ETD
  ,WND.ATTRIBUTE_DATE3              AS ETA
  ,WND.ATTRIBUTE2                   AS CARRIER
  ,WND.ATTRIBUTE3                   AS TRAILER
  ,WND.SEAL_CODE                    AS SEAL
  ,WND.ATTRIBUTE4                   AS TRAILER_SIZE
  ,WND.ATTRIBUTE6                   AS BOOKING
  ,LOT.LOT_NUMBER                   AS LOT_NUMBER
  ,ITM.ITEM_NUMBER                  AS ITEM_NUMBER
  ,ITM.DESCRIPTION                  AS DESCRIPTION
  ,WDD.SHIPPED_QUANTITY             AS QTY_SHIPPED
  ,WDD.REQUESTED_QUANTITY_UOM       AS UOM
  ,'CS'                             AS UOM_CS
  ,ROUND(WDD.SHIPPED_QUANTITY/12,2) AS QTY_SHIPPED_CS
  ,NULL                             AS LPN
  ,
  CASE
  WHEN
    WDD.WEIGHT_UOM_CODE = 'KG'
  THEN
    ROUND((WDD.GROSS_WEIGHT/0.453592),2)
  ELSE
    WDD.GROSS_WEIGHT
  END AS CASE_WEIGHT
  ,
  CASE
  WHEN
    WDD.VOLUME_UOM_CODE ='CI'
  THEN
    Round((WDD.VOLUME*0.000578704),2)
  else
    WDD.VOLUME
  END                    AS CASE_VOLUME
  ,NVL(WND.ROUTING_INSTRUCTIONS, WND.SHIPPING_MARKS)                  AS COMMENTS
  ,NULL                  AS SUB_TOTAL
  ,IOP.ORGANIZATION_CODE AS SHIP_Org
  ,WND.ACTUAL_SHIP_DATE
  , ITM.PRIMARY_UOM_CODE
  , WDD.VOLUME_UOM_CODE
  , WDD.WEIGHT_UOM_CODE
  , WDD.GROSS_WEIGHT
  , WDD.VOLUME
FROM
  WSH_NEW_DELIVERIES WND
  , WSH_DELIVERY_DETAILS WDD
  , WSH_DELIVERY_ASSIGNMENTS WDA
  , INV_LOT_NUMBERS LOT
  , EGP_SYSTEM_ITEMS_VL ITM
  , INV_ORG_PARAMETERS IOP
WHERE
  1                        = 1
AND WND.DELIVERY_ID        = WDA.DELIVERY_ID
AND WDD.DELIVERY_DETAIL_ID = WDA.DELIVERY_DETAIL_ID
AND WDD.ORGANIZATION_ID    = LOT.ORGANIZATION_ID(   +)
AND WDD.INVENTORY_ITEM_ID  = LOT.INVENTORY_ITEM_ID( +)
AND WDD.LOT_NUMBER         = LOT.LOT_NUMBER(        +)
AND WDD.INVENTORY_ITEM_ID  = ITM.INVENTORY_ITEM_ID
AND WDD.ORGANIZATION_ID    = ITM.ORGANIZATION_ID
AND WND.ORGANIZATION_ID    = IOP.ORGANIZATION_ID
AND WDD.RELEASED_STATUS IN ('Y'
                           ,'I'
                           ,'S')
AND (
    IOP.ORGANIZATION_CODE IN (:P_SHIP_FROM_ORG)
  OR 'ALL'                IN ('ALL' || :P_SHIP_FROM_ORG))
AND (
    (
      TRUNC(WND.ACTUAL_SHIP_DATE) ) BETWEEN NVL(:P_ACTUAL_SHIP_DATE_FROM, TRUNC(WND.ACTUAL_SHIP_DATE))
  AND NVL(:P_ACTUAL_SHIP_DATE_TO, TRUNC(WND.ACTUAL_SHIP_DATE))
  or ACTUAL_SHIP_DATE is null )
AND (
    (
      WND.DELIVERY_ID ) BETWEEN NVL(:P_SHIPMENT_NUM_FROM,WND.DELIVERY_ID)
  AND NVL(:P_SHIPMENT_NUM_TO, WND.DELIVERY_ID) )