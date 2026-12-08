-- ============================================================
-- REPORT  : Shipments Employees (order-management)
-- MODULE  : 02_order-to-cash / order-management
-- TABLES  : EGP_SYSTEM_ITEMS_VL, FND_TERRITORIES_VL, HZ_LOCATIONS, INV_LOT_NUMBERS, INV_ORG_PARAMETERS, WSH_DELIVERY_ASSIGNMENTS, WSH_DELIVERY_DETAILS, WSH_NEW_DELIVERIES, XLE_ENTITY_PROFILES, XLE_JURISDICTIONS_VL, XLE_REGISTRATIONS
-- PARAMS  : :P_SHIP_FROM_ORG, :P_SHIPMENT_NUM
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2025/new 172@2024-10-09_214824 (last saved 2025-07-28)
-- FAMILY  : F134 (master)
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
WITH LEGAL_ENTITY AS
  (
    SELECT
      xep.NAME
      ,xjv.registration_code_le registration_code
      , xr.registration_number
      , hl.address1
      ,hl.address2
      ,hl.address3
      ,hl.address4
      ,hl.city
      ,hl.postal_code
      ,hl.state
      ,hl.province
      ,hl.country
      ,hl.county
      ,ftv.territory_short_name
      ,ftv.description
      ,xep.legal_entity_id
    FROM
      xle_registrations xr
      , xle_jurisdictions_vl xjv
      , hz_locations hl
      , fnd_territories_vl ftv
      , xle_entity_profiles xep
    WHERE
      1 = 1
      -- AND xep.legal_entity_id = :legal_entity_id
    AND xr.source_table     = 'XLE_ENTITY_PROFILES'
    AND xr.source_id        = xep.legal_entity_id
    AND xjv.jurisdiction_id = xr.jurisdiction_id
    AND hl.location_id      = xr.location_id
    AND ftv.territory_code  = hl.country
    AND SYSDATE BETWEEN NVL (xr.effective_from, SYSDATE - 1)
    AND NVL (xr.effective_to, SYSDATE                   + 1)
    ORDER BY
      xep.NAME)
SELECT
  WND.DELIVERY_ID   AS DELIVERY_ID
  , ITM.ITEM_NUMBER AS ITEM_NUMBER
  , ITM.DESCRIPTION AS DESCRIPTION
  ,
  CASE
  when
    RELEASED_STATUS = 'S'
  then
    wdd.REQUESTED_QUANTITY
  when
    RELEASED_STATUS = 'Y'
  then
    WDD.PICKED_QUANTITY
  when
    RELEASED_STATUS = 'C'
  then
    NVL(NVL(WDD.SHIPPED_QUANTITY,WDD.PICKED_QUANTITY), wdd.REQUESTED_QUANTITY )  END           AS QTY
    ,WDD.REQUESTED_QUANTITY_UOM                                                             AS REQUESTED_QUANTITY_UOM
    ,LOT.LOT_NUMBER                                                                         AS LOT_NUMBER
    ,WND.CREATION_DATE                                                                      AS CREATION_DATE
    ,LOT.EXPIRATION_DATE                                                                    AS EXPIRATION_DATE
    ,IOP.ORGANIZATION_CODE                                                                  AS SHIP_FROM_ORG
    ,LE.NAME                                                                                AS LE_name
    , REPLACE(LE.address1,CHR(10),' ')||' | '||LE.city||' | '||LE.state||' | '||POSTAL_CODE as LE_ADDRESS
    -- ,LE.postal_code
    -- ,LE.state
    -- ,LE.province
    -- ,LE.territory_short_name
FROM
  WSH_NEW_DELIVERIES WND
  , WSH_DELIVERY_DETAILS WDD
  , WSH_DELIVERY_ASSIGNMENTS WDA
  , EGP_SYSTEM_ITEMS_VL ITM
  , INV_ORG_PARAMETERS IOP
  , INV_LOT_NUMBERS LOT
  , LEGAL_ENTITY LE
WHERE
  1                        =1
AND WND.DELIVERY_ID        = WDA.DELIVERY_ID
AND WDD.DELIVERY_DETAIL_ID = WDA.DELIVERY_DETAIL_ID
AND WDD.INVENTORY_ITEM_ID  = ITM.INVENTORY_ITEM_ID
AND WDD.ORGANIZATION_ID    = ITM.ORGANIZATION_ID
AND WND.ORGANIZATION_ID    = IOP.ORGANIZATION_ID
AND WDD.ORGANIZATION_ID    = LOT.ORGANIZATION_ID(   +)
AND WDD.INVENTORY_ITEM_ID  = LOT.INVENTORY_ITEM_ID( +)
AND WDD.LOT_NUMBER         = LOT.LOT_NUMBER(        +)
AND IOP.legal_entity_id    = LE.legal_entity_id(    +)
  -- AND LOT.LOT_NUMBER IS NOT NULL
AND WDD.RELEASED_STATUS IN ('Y'
                           ,'I'
                           ,'S'
                           ,'C')
AND (
    iop.organization_code IN (:P_SHIP_FROM_ORG )
  OR COALESCE(:P_SHIP_FROM_ORG, NULL) IS NULL )
AND (
    wnd.delivery_id IN (:P_SHIPMENT_NUM )
  OR COALESCE(:P_SHIPMENT_NUM, NULL) IS NULL )
ORDER BY
  ITM.ITEM_NUMBER
  ,LOT.EXPIRATION_DATE DESC