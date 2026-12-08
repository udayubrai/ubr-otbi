-- ============================================================
-- REPORT  : Shipments Employees (order-management)
-- MODULE  : 02_order-to-cash / order-management
-- TABLES  : EGO_ITEM_EFF_B, EGP_SYSTEM_ITEMS_VL, FND_ATTACHED_DOCUMENTS, FND_DOCUMENTS_TL, HR_LOCATIONS, HZ_LOCATIONS, HZ_PARTY_SITES, INV_LOT_NUMBERS, INV_ORG_PARAMETERS, INV_UNITS_OF_MEASURE_B, INV_UOM_CLASSES_B, INV_UOM_CONVERSIONS, WSH_DELIVERY_ASSIGNMENTS, WSH_DELIVERY_DETAILS, WSH_NEW_DELIVERIES
-- PARAMS  : :P_ACTUAL_SHIP_DATE_FROM, :P_ACTUAL_SHIP_DATE_TO, :P_SHIP_FROM_ORG, :P_SHIPMENT_NUM_FROM, :P_SHIPMENT_NUM_TO
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2025/new 82@2024-09-18_165925 (last saved 2025-07-28)
-- FAMILY  : F086 (master)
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
      , EFF.ATTRIBUTE_CHAR2   AS Case_Weight_UOM
      , EFF.ATTRIBUTE_CHAR3   AS Case_Volume_UOM
      , EFF.CONTEXT_CODE
      ,ROUND(
        CASE
        WHEN
          eff.attribute_char2='KG'
        THEN
          eff.attribute_number5*2.2046
        WHEN
          eff.attribute_char2='GR'
        THEN
          eff.attribute_number5*0.00220
        WHEN
          eff.attribute_char2='OZ'
        THEN
          eff.attribute_number5*0.0625
        ELSE
          eff.attribute_number5
        END,2) AS Case_Weight
      ,ROUND(
        CASE
        WHEN
          eff.attribute_char3='CI'
        THEN
          eff.ATTRIBUTE_NUMBER6*0.0005787
        WHEN
          eff.attribute_char3='CBM'
        THEN
          eff.ATTRIBUTE_NUMBER6*35.3147
        WHEN
          eff.attribute_char3='GL'
        THEN
          eff.ATTRIBUTE_NUMBER6*0.133681
        WHEN
          eff.attribute_char3='LT'
        THEN
          eff.ATTRIBUTE_NUMBER6*0.0353
        WHEN
          eff.attribute_char3='ML'
        THEN
          eff.ATTRIBUTE_NUMBER6*3.5314
        ELSE
          eff.ATTRIBUTE_NUMBER6
        END,2) AS Case_Volume
      -- ,eff.attribute_number5
      -- ,eff.ATTRIBUTE_NUMBER6
      -- ,round(inv_convert.inv_um_convert_no_precision(eff.inventory_item_id, eff.attribute_number5, eff.attribute_char2, 'LB', --target uom code
      -- null, null),2) AS Case_Weight
      -- , round(inv_convert.inv_um_convert_no_precision(eff.inventory_item_id, eff.ATTRIBUTE_NUMBER6, eff.attribute_char3, 'CF', --target uom code
      -- null, null),2) AS Case_Volume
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
  ,NVL(WND.ROUTING_INSTRUCTIONS, WND.SHIPPING_MARKS)   AS COMMENTS
  ,NULL                                                AS SUB_TOTAL
  ,IOP.ORGANIZATION_CODE                               AS SHIP_Org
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
  ,
  CASE
  WHEN
    wnd.SOURCE_LINE_TYPE='TRANSFER_ORDER'
  then
    (ship_to_loc.address_line_1 ||Chr(9) ||ship_to_loc.address_line_2 ||Chr(9) ||ship_to_loc.town_or_city||CHR(9)||ship_to_loc.REGION_2 ||Chr(9) ||ship_to_loc.postal_code ||Chr(9) ||ship_to_loc.COUNTRY)
  ELSE
    (ship_loc.ADDRESS1||CHR(9) ||ship_loc.ADDRESS2||CHR(9)||ship_loc.CITY||CHR(9)||ship_loc.STATE||CHR(9)||ship_loc.POSTAL_CODE ||Chr(9) ||ship_loc.COUNTRY )
  END AS SHIP_TO_Address
  ,EFF.Schedule_B
  ,EFF.HS_TARIFF
  ,ATT.ATTACHMENT
  -- ,NVL(VL_CON.CONVERSION_RATE,1) weight_per_case
  ,ship_from_loc.location_name SHIP_FROM_SITE_NAME
  ,
  CASE
  WHEN
    wnd.SOURCE_LINE_TYPE='TRANSFER_ORDER'
  then
    ship_to_loc.location_name
  else
    (
      select
        PARTY_SITE_NAME
      from
        hz_party_sites hps
      where
        hps.location_id=ship_loc.location_id ) END SHIP_TO_SITE_NAME
    , WT_CON.CONVERSION_RATE
    , ITM.INVENTORY_ITEM_ID
    , EFF_DIM.Case_Quantity
    , EFF_DIM.Case_Weight weight_per_case
    , EFF_DIM.Case_Weight* (ROUND(WDD.SHIPPED_QUANTITY/EFF_DIM.Case_Quantity,2)) Case_Weight
    , EFF_DIM.Case_Weight_UOM
    , EFF_DIM.Case_Volume
FROM
  wsh_new_deliveries wnd
  , wsh_delivery_details wdd
  , wsh_delivery_assignments wda
  , inv_lot_numbers lot
  , egp_system_items_vl itm
  , inv_org_parameters iop
  , hz_locations ship_loc
  , hr_locations ship_from_loc
  , hr_locations ship_to_loc
  , weight_con wt_con
  , volume_con vl_con
  , item_eff eff
  , item_eff_dim eff_dim
  , attachment att
WHERE
  1                                = 1
AND wnd.delivery_id                = wda.delivery_id
AND wdd.delivery_detail_id         = wda.delivery_detail_id
AND wdd.organization_id            = lot.organization_id(   +)
AND wdd.inventory_item_id          = lot.inventory_item_id( +)
AND wdd.lot_number                 = lot.lot_number(        +)
AND wdd.inventory_item_id          = itm.inventory_item_id
AND wdd.organization_id            = itm.organization_id
AND wnd.organization_id            = iop.organization_id
AND wdd.ship_to_location_id        = ship_loc.location_id (      +)
AND wdd.ship_to_location_id        = ship_to_loc.location_id (   +)
AND wnd.initial_pickup_location_id = ship_from_loc.location_id ( +)
AND wdd.inventory_item_id          = wt_con.inventory_item_id(   +)
AND wdd.inventory_item_id          = vl_con.inventory_item_id(   +)
AND itm.inventory_item_id          = eff.inventory_item_id(      +)
AND itm.inventory_item_id          = eff_dim.inventory_item_id(  +)
AND to_char(wnd.delivery_id)       = att.pk1_value(              +)
AND WDD.RELEASED_STATUS                                          IN ('Y'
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