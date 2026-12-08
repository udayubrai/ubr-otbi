-- ============================================================
-- REPORT  : Shipments Employees (order-management)
-- MODULE  : 02_order-to-cash / order-management
-- TABLES  : DOO_FULFILL_LINES_ALL, DOO_HEADERS_ALL, EGO_ITEM_EFF_B, EGP_SYSTEM_ITEMS_VL, FND_ATTACHED_DOCUMENTS, FND_DOCUMENTS_TL, HR_LOCATIONS, HZ_LOCATIONS, HZ_PARTY_SITES, INV_ORG_PARAMETERS, INV_UNITS_OF_MEASURE_B, INV_UOM_CLASSES_B, INV_UOM_CONVERSIONS, WSH_DELIVERY_ASSIGNMENTS, WSH_DELIVERY_DETAILS, WSH_FREIGHT_COST_TYPES, WSH_FREIGHT_COSTS, WSH_NEW_DELIVERIES
-- PARAMS  : :P_SHIP_FROM_ORG, :P_SHIPMENT_NUM_FROM, :P_SHIPMENT_NUM_TO
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2025/new 84@2024-09-18_173346 (last saved 2025-07-28)
-- FAMILY  : F095 (master)
-- TAGS    : shipments, employees
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
/*
**************************************************************************
REPORTNAME/DATAMODELNAME: Bill of Lading REPORT
DATASETNAME: MAIN
PURPOSE: Bill of Lading REPORT
************************************************************************
CHANGE HISTORY:
************************************************************************
** VER   DATE           AUTHOR              DESCRIPTION
** --   --------        ------------       -------------------------------
** 1    28/07/2024      UDAY BHASKAR           INITIAL VERSION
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
      1                           =1
    AND UOM.UOM_CLASS             = INTRACONV.UOM_CLASS
    and cls.uom_class             = uom.uom_class
    AND UOM.BASE_UOM_FLAG         = 'Y'
    AND upper(cls.uom_class_code) = 'QTY' )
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
      1                           =1
    AND UOM.UOM_CLASS             = INTRACONV.UOM_CLASS
    and cls.uom_class             = uom.uom_class
    AND UOM.BASE_UOM_FLAG         = 'Y'
    AND upper(cls.uom_class_code) = 'VOLUME')
  , SCHEDULE_B AS
  (
    SELECT
      e.inventory_item_id
      , e.organization_id
      , e.attribute_char3 Schedule_B
      , e.category_code
      , e.LAST_UPDATE_DATE
    FROM
      EGO_ITEM_EFF_B e
    where
      UPPER(e.context_code) IN ( 'CMB_TARIFF_DETAILS' ) )
  , Comments AS
  (
    select
      FAD.PK1_VALUE
      , FDt.TITLE
      , FDt.DM_VERSION_NUMBER
    from
      fnd_attached_documents FAD
      , fnd_documents_tl FDt
    where
      ENTITY_NAME       ='WshNewDeliveries'
    and CATEGORY_NAME   ='MISC'
    AND fad.document_id = FDt.document_id
    AND FDt.language    = 'US' )
  , SO_Value AS
  (
    SELECT
      SUM(Dfla.EXTENDED_AMOUNT) SO_Amount
      , WND.DELIVERY_ID
      -- , WND.DELIVERY_ID
      -- , Dfla.fulfill_line_id
      -- wdd.*
    FROM
      doo_fulfill_lines_all DFLA
      , doo_headers_all dha
      , WSH_NEW_DELIVERIES WND
      , WSH_DELIVERY_DETAILS WDD1
      , WSH_DELIVERY_ASSIGNMENTS WDA
    WHERE
      1                         =1
    AND WDD1.source_shipment_id = Dfla.fulfill_line_id
    AND WND.DELIVERY_ID         = WDA.DELIVERY_ID
    AND WDD1.DELIVERY_DETAIL_ID = WDA.DELIVERY_DETAIL_ID
    and WDD1.SPLIT_FROM_DELIVERY_DETAIL_ID is null
    and DHA.header_id      = dfla.header_id
    and dha.submitted_flag = 'Y'
      -- and WND.DELIVERY_ID    ='98001'
    group by
      WND.DELIVERY_ID)
SELECT
  SHIPMENT_NUM
  ,ETD
  ,ETA
  ,CARRIER
  ,TRAILER
  ,BILL_OF_LADING_NUMBER
  ,SEAL
  ,TRAILER_SIZE
  ,BOOKING
  ,FREIGHT_TERMS_CODE
  ,ITEM_NUMBER
  ,DESCRIPTION
  ,SCHEDULE_B
  ,AMOUNT
  ,UOM
  ,TOTAL_GROSS_WEIGHT
  ,TOTAL_NET_WEIGHT
  ,PALLETS
  -- ,COMMENTS
  ,PRIMARY_UOM_CODE
  ,UNIT_WEIGHT
  ,WEIGHT_UOM_CODE
  ,ITN_NUMBER
  ,TARE_WEIGHT
  ,CASE_WEIGHT
  ,CASE_VOLUME
  ,SHIP_FROM_address
  ,SHIP_TO_Address
  ,(SUM(CASE_WEIGHT)OVER
                         (
                           PARTITION BY SHIPMENT_NUM
                         )
  )+TARE_WEIGHT GROSS_CS_WT_TOTAL
  ,(SUM(CASE_VOLUME)OVER
                         (
                           PARTITION BY SHIPMENT_NUM
                         )
  )+TARE_WEIGHT GROSS_CS_VL_TOTAL
  , DM_VERSION_NUMBER
  , SHIP_FROM_SITE_NAME
  , SHIP_TO_SITE_NAME
  , SO_Amt+ FREIGHT_Cost SO_Amount
FROM
  (
    SELECT
      WND.DELIVERY_ID             AS SHIPMENT_NUM
      ,WND.ATTRIBUTE_DATE2        AS ETD
      ,WND.ATTRIBUTE_DATE3        AS ETA
      ,WND.ATTRIBUTE2             AS CARRIER
      ,WND.ATTRIBUTE3             AS TRAILER
      ,WND.BILL_OF_LADING_NUMBER  AS BILL_OF_LADING_NUMBER
      ,WND.SEAL_CODE              AS SEAL
      ,WND.ATTRIBUTE4             AS TRAILER_SIZE
      ,WND.ATTRIBUTE6             AS BOOKING
      ,WND.FREIGHT_TERMS_CODE     AS FREIGHT_TERMS_CODE
      ,ITM.ITEM_NUMBER            AS ITEM_NUMBER
      ,ITM.DESCRIPTION            AS DESCRIPTION
      ,SB.Schedule_B              AS SCHEDULE_B
      ,WDD.REQUESTED_QUANTITY     AS AMOUNT
      ,WDD.REQUESTED_QUANTITY_UOM AS UOM
      , WND.GROSS_WEIGHT          AS TOTAL_GROSS_WEIGHT
      , WND.NET_WEIGHT            AS TOTAL_NET_WEIGHT
      , WND.ATTRIBUTE_NUMBER1     AS PALLETS
      -- ,NVL(WND.ROUTING_INSTRUCTIONS, WND.SHIPPING_MARKS) AS COMMENTS
      , cmt.DM_VERSION_NUMBER
      ,ITM.PRIMARY_UOM_CODE                            AS PRIMARY_UOM_CODE
      ,WDD.UNIT_WEIGHT                                 AS UNIT_WEIGHT
      ,WDD.WEIGHT_UOM_CODE                             AS WEIGHT_UOM_CODE
      ,WND.ATTRIBUTE5                                  AS ITN_NUMBER
      ,(nvl(WND.GROSS_WEIGHT,0)-nvl(WND.NET_WEIGHT,0)) AS TARE_WEIGHT
      ,
      CASE
      WHEN
        ITM.PRIMARY_UOM_CODE           ='EA'
        AND WDD.REQUESTED_QUANTITY_UOM <> 'EA'
      THEN
        (NVL(WT_CON.CONVERSION_RATE,1)*WDD.REQUESTED_QUANTITY)
      else
        WDD.REQUESTED_QUANTITY
      END CASE_WEIGHT
      ,
      CASE
      WHEN
        ITM.PRIMARY_UOM_CODE           ='EA'
        AND WDD.REQUESTED_QUANTITY_UOM <> 'EA'
      THEN
        (NVL(VL_CON.CONVERSION_RATE,1)*WDD.REQUESTED_QUANTITY)
      else
        WDD.REQUESTED_QUANTITY
      END CASE_VOLUME
      ,WSH_BILL_OF_LADING_RPT.cf_carrier_nameformula(wnd.carrier_id, wnd.organization_id, wnd.delivery_id) SHIPPING_METHOD
      , ship_from_loc.address_line_1 ||Chr(9) ||ship_from_loc.address_line_2 ||Chr(9) ||ship_from_loc.town_or_city||CHR(9)||ship_from_loc.REGION_2 ||Chr(9) ||ship_from_loc.postal_code ||Chr(9) ||ship_from_loc.COUNTRY AS SHIP_FROM_address
      ,
      CASE
      WHEN
        wnd.SOURCE_LINE_TYPE='TRANSFER_ORDER'
      then
        (ship_to_loc.address_line_1 ||Chr(9) ||ship_to_loc.address_line_2 ||Chr(9) ||ship_to_loc.town_or_city||CHR(9)||ship_to_loc.REGION_2 ||Chr(9) ||ship_to_loc.postal_code ||Chr(9) ||ship_to_loc.COUNTRY)
      ELSE
        (ship_loc.ADDRESS1||CHR(9) ||ship_loc.ADDRESS2||CHR(9)||ship_loc.CITY||CHR(9)||ship_loc.STATE||CHR(9)||ship_loc.POSTAL_CODE ||Chr(9) ||ship_loc.COUNTRY ) END  AS SHIP_TO_Address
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
              hps.location_id=ship_loc.location_id )
        END SHIP_TO_SITE_NAME
        , SV.SO_Amount SO_Amt
        , (
          SELECT
            UNIT_AMOUNT
          FROM
            wsh_freight_costs wfc
            , wsh_freight_cost_types wfct
          where
            wfc.freight_cost_type_id = wfct.freight_cost_type_id
          and wfc.delivery_detail_id is null
          AND FREIGHT_COST_TYPE_CODE= 'FREIGHT'
          AND WND.DELIVERY_ID       =wfc.delivery_id) FREIGHT_Cost
    FROM
      wsh_new_deliveries wnd
      , wsh_delivery_details wdd
      , wsh_delivery_assignments wda
      , egp_system_items_vl itm
      , inv_org_parameters iop
      , hz_locations ship_loc
      , hr_locations ship_from_loc
      , hr_locations ship_to_loc
      , weight_con wt_con
      , volume_con vl_con
      , schedule_b sb
      , comments cmt
      , so_value sv
    WHERE
      1                                = 1
    AND WND.DELIVERY_ID                = WDA.DELIVERY_ID
    AND WDD.DELIVERY_DETAIL_ID         = WDA.DELIVERY_DETAIL_ID
    AND WDD.INVENTORY_ITEM_ID          = ITM.INVENTORY_ITEM_ID
    AND ITM.INVENTORY_ITEM_ID          = SB.INVENTORY_ITEM_ID
    AND WDD.ORGANIZATION_ID            = ITM.ORGANIZATION_ID
    AND WND.ORGANIZATION_ID            = IOP.ORGANIZATION_ID
    AND wdd.ship_to_location_id        = ship_loc.LOCATION_ID (     +)
	AND wdd.ship_to_location_id        = ship_to_loc.location_id (   +)
    AND WND.INITIAL_PICKUP_LOCATION_ID =ship_from_loc.LOCATION_ID (+)
    AND WDD.INVENTORY_ITEM_ID          =WT_CON.INVENTORY_ITEM_ID(  +)
    AND WDD.INVENTORY_ITEM_ID          =VL_CON.INVENTORY_ITEM_ID(  +)
    AND WDD.RELEASED_STATUS                                        IN ('Y'
                               ,'I'
                               ,'S', 'C')
    AND WND.DELIVERY_ID = cmt.PK1_VALUE( +)
    AND WND.DELIVERY_ID =SV.DELIVERY_ID( +)
    AND (
        IOP.ORGANIZATION_CODE IN (:P_SHIP_FROM_ORG)
      OR 'ALL'                IN ('ALL' || :P_SHIP_FROM_ORG))
      -- AND (
      -- (
      -- TRUNC(WND.ACTUAL_SHIP_DATE) ) BETWEEN NVL(:P_ACTUAL_SHIP_DATE_FROM, TRUNC(WND.ACTUAL_SHIP_DATE))
      -- AND NVL(:P_ACTUAL_SHIP_DATE_TO, TRUNC(WND.ACTUAL_SHIP_DATE))
      -- or ACTUAL_SHIP_DATE is null )
    AND (
        (
          WND.DELIVERY_ID ) BETWEEN NVL(:P_SHIPMENT_NUM_FROM,WND.DELIVERY_ID)
      AND NVL(:P_SHIPMENT_NUM_TO, WND.DELIVERY_ID) ) )