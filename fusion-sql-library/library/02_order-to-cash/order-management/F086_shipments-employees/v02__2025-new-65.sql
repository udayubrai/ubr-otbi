-- ============================================================
-- REPORT  : Shipments Employees (order-management)
-- MODULE  : 02_order-to-cash / order-management
-- TABLES  : EGO_ITEM_EFF_B, EGP_SYSTEM_ITEMS_VL, FND_ATTACHED_DOCUMENTS, FND_DOCUMENTS_TL, HR_LOCATIONS, HZ_LOCATIONS, HZ_PARTY_SITES, INV_LOT_NUMBERS, INV_ORG_PARAMETERS, INV_UNITS_OF_MEASURE_B, INV_UOM_CLASSES_B, INV_UOM_CONVERSIONS, WSH_DELIVERY_ASSIGNMENTS, WSH_DELIVERY_DETAILS, WSH_NEW_DELIVERIES
-- PARAMS  : :P_ACTUAL_SHIP_DATE_FROM, :P_ACTUAL_SHIP_DATE_TO, :P_SHIP_FROM_ORG, :P_SHIPMENT_NUM_FROM, :P_SHIPMENT_NUM_TO
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2025/new 65@2024-09-12_170934 (last saved 2025-07-28)
-- FAMILY  : F086 (variant)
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
WITH WEIGHT_CON AS
  (
    SELECT
      INTRACONV.CONVERSION_RATE
      ,INTRACONV.INVENTORY_ITEM_ID
    FROM
      INV_UOM_CONVERSIONS INTRACONV
      ,INV_UNITS_OF_MEASURE_B UOM
      ,INV_UOM_CLASSES_B cls
    WHERE
      1                             =1
    AND UOM.UOM_CLASS               = INTRACONV.UOM_CLASS
    and cls.uom_class               = uom.uom_class
    AND UOM.BASE_UOM_FLAG           = 'Y'
    AND INTRACONV.INVENTORY_ITEM_ID > 0
    AND upper(cls.uom_class_code)   = 'QTY' )
  ,VOLUME_CON AS
  (
    SELECT
      INTRACONV.CONVERSION_RATE
      ,INTRACONV.INVENTORY_ITEM_ID
    FROM
      INV_UOM_CONVERSIONS INTRACONV
      ,INV_UNITS_OF_MEASURE_B UOM
      ,INV_UOM_CLASSES_B cls
    WHERE
      1                             =1
    AND UOM.UOM_CLASS               = INTRACONV.UOM_CLASS
    and cls.uom_class               = uom.uom_class
    AND UOM.BASE_UOM_FLAG           = 'Y'
    AND INTRACONV.INVENTORY_ITEM_ID > 0
    AND upper(cls.uom_class_code)   = 'VOLUME')
  ,ITEM_EFF AS
  (
    SELECT
      EFF.inventory_item_id
      , EFF.organization_id
      , EFF.ATTRIBUTE_CHAR3 AS Schedule_B
      -- , EFF.ATTRIBUTE_CHAR1 AS COUNTRY_OF_ORIGIN
      , EFF.ATTRIBUTE_CHAR2 AS HS_TARIFF
    FROM
      EGO_ITEM_EFF_B EFF
    WHERE
      UPPER(EFF.CONTEXT_CODE)='CMB_TARIFF_DETAILS'
    and EFF.ACD_TYPE         ='PROD')
  ,ITEM_EFF_DIM AS
  (
    SELECT
      EFF.inventory_item_id
      , EFF.organization_id
      , EFF.ATTRIBUTE_NUMBER1 AS Case_Quantity
      , EFF.ATTRIBUTE_NUMBER5 AS Case_Weight
      , EFF.ATTRIBUTE_NUMBER6 AS Case_Volume
      , EFF.ATTRIBUTE_CHAR2   AS Case_Weight_UOM
      , EFF.ATTRIBUTE_CHAR3   AS Case_Volume_UOM
      , EFF.CONTEXT_CODE
    FROM
      EGO_ITEM_EFF_B EFF
    WHERE
      1                        =1
    AND UPPER(EFF.CONTEXT_CODE)='CMB_CASE_DIMENSIONS'
    and EFF.ACD_TYPE           ='PROD' )
  ,ATTACHMENT as
  (
    select
      FDT.TITLE ATTACHMENT
      ,fad.PK1_VALUE
    from
      fnd_attached_documents fad
      ,fnd_documents_tl fdt
    where
      upper(fad.entity_name)='WSHNEWDELIVERIES'
    and fad.document_id     =fdt.document_id
    and fdt.LANGUAGE        ='US'
    order by
      fad.creation_date desc)
SELECT
  WND.DELIVERY_ID                                      AS SHIPMENT_NUM
  ,WND.ATTRIBUTE_DATE2                                 AS ETD
  ,WND.ATTRIBUTE_DATE3                                 AS ETA
  ,WND.ATTRIBUTE2                                      AS CARRIER
  ,WND.ATTRIBUTE3                                      AS TRAILER
  ,WND.SEAL_CODE                                       AS SEAL
  ,WND.ATTRIBUTE4                                      AS TRAILER_SIZE
  ,WND.ATTRIBUTE6                                      AS BOOKING
  ,LOT.LOT_NUMBER                                      AS LOT_NUMBER
  ,LOT.PARENT_LOT_NUMBER                               AS LPN
  ,ITM.ITEM_NUMBER                                     AS ITEM_NUMBER
  ,ITM.DESCRIPTION                                     AS DESCRIPTION
  ,WDD.SHIPPED_QUANTITY                                AS QTY_SHIPPED
  ,WDD.REQUESTED_QUANTITY_UOM                          AS UOM
  ,'CS'                                                AS UOM_CS
  ,ROUND(WDD.SHIPPED_QUANTITY/EFF_DIM.Case_Quantity,2) AS QTY_SHIPPED_CS
  -- ,NULL                             AS LPN
  /*   ,
  CASE
  WHEN
  ITM.PRIMARY_UOM_CODE           ='EA'
  AND WDD.REQUESTED_QUANTITY_UOM <> 'EA'
  THEN
  (NVL(WT_CON.CONVERSION_RATE,1)*WDD.REQUESTED_QUANTITY)
  else
  WDD.REQUESTED_QUANTITY
  END CASE_WEIGHT */
  -- ,
  -- CASE
  -- WHEN
    -- ITM.PRIMARY_UOM_CODE           ='EA'
    -- AND WDD.REQUESTED_QUANTITY_UOM <> 'EA'
  -- THEN
    -- (NVL(VL_CON.CONVERSION_RATE,1)*WDD.REQUESTED_QUANTITY)
  -- else
    -- WDD.REQUESTED_QUANTITY
  -- END CASE_VOLUME
  /*   ,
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
  END                    AS CASE_VOLUME */
  ,NVL(WND.ROUTING_INSTRUCTIONS, WND.SHIPPING_MARKS) AS COMMENTS
  ,NULL                                              AS SUB_TOTAL
  ,IOP.ORGANIZATION_CODE                             AS SHIP_Org
  ,WND.ACTUAL_SHIP_DATE
  , ITM.PRIMARY_UOM_CODE
  , WDD.VOLUME_UOM_CODE
  , WDD.WEIGHT_UOM_CODE
  , WDD.GROSS_WEIGHT
  , WDD.VOLUME
  , WND.GROSS_WEIGHT TOTAL_GROSS_WEIGHT
  , WND.NET_WEIGHT TOTAL_NET_WEIGHT
  , WND.ATTRIBUTE_NUMBER1 NUMBER_OF_PALLET
  , (nvl(WND.GROSS_WEIGHT,0)-nvl(WND.NET_WEIGHT,0))                                                                                                                                                                  AS total_TARE_WEIGHT
  , ship_from_loc.address_line_1 ||Chr(9) ||ship_from_loc.address_line_2 ||Chr(9) ||ship_from_loc.town_or_city||CHR(9)||ship_from_loc.REGION_2 ||Chr(9) ||ship_from_loc.postal_code ||Chr(9) ||ship_from_loc.COUNTRY AS SHIP_FROM_address
  , (ship_loc.ADDRESS1||CHR(9) ||ship_loc.ADDRESS2||CHR(9)||ship_loc.CITY||CHR(9)||ship_loc.STATE||CHR(9)||ship_loc.POSTAL_CODE ||Chr(9) ||ship_loc.COUNTRY )                                                        AS SHIP_TO_Address
  ,EFF.Schedule_B
  ,EFF.HS_TARIFF
  ,ATT.ATTACHMENT
  -- ,NVL(VL_CON.CONVERSION_RATE,1) weight_per_case
  ,ship_from_loc.location_name SHIP_FROM_SITE_NAME
  ,(
    select
      PARTY_SITE_NAME
    from
      hz_party_sites hps
    where
      hps.location_id=ship_loc.location_id )SHIP_TO_SITE_NAME
  , WT_CON.CONVERSION_RATE
  , ITM.INVENTORY_ITEM_ID
  , EFF_DIM.Case_Quantity
  , EFF_DIM.Case_Weight weight_per_case
  , EFF_DIM.Case_Weight* (ROUND(WDD.SHIPPED_QUANTITY/EFF_DIM.Case_Quantity,2)) Case_Weight
  , EFF_DIM.Case_Weight_UOM
  , EFF_DIM.Case_Volume
FROM
  WSH_NEW_DELIVERIES WND
  , WSH_DELIVERY_DETAILS WDD
  , WSH_DELIVERY_ASSIGNMENTS WDA
  , INV_LOT_NUMBERS LOT
  , EGP_SYSTEM_ITEMS_VL ITM
  , INV_ORG_PARAMETERS IOP
  -- ,HR_LOCATIONS ship_loc
  ,hz_locations ship_loc
  ,HR_LOCATIONS ship_from_loc
  ,WEIGHT_CON WT_CON
  ,VOLUME_CON VL_CON
  ,ITEM_EFF EFF
  ,ITEM_EFF_DIM EFF_DIM
  ,ATTACHMENT ATT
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
AND wdd.ship_to_location_id=ship_loc.LOCATION_ID ( +)
  -- AND WND.ULTIMATE_DROPOFF_LOCATION_ID=ship_loc.LOCATION_ID (+)
AND WND.INITIAL_PICKUP_LOCATION_ID =ship_from_loc.LOCATION_ID ( +)
AND WDD.INVENTORY_ITEM_ID          =WT_CON.INVENTORY_ITEM_ID(   +)
AND WDD.INVENTORY_ITEM_ID          =VL_CON.INVENTORY_ITEM_ID(   +)
AND ITM.INVENTORY_ITEM_ID          = EFF.INVENTORY_ITEM_ID(     +)
AND ITM.INVENTORY_ITEM_ID          = EFF_DIM.INVENTORY_ITEM_ID( +)
AND TO_CHAR(WND.DELIVERY_ID)       =ATT.PK1_VALUE(              +)
AND WDD.RELEASED_STATUS                                         IN ('Y'
                           ,'I'
                           ,'S'
                           ,'C')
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