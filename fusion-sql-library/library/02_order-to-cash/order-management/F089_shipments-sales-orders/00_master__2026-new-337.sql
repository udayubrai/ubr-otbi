-- ============================================================
-- REPORT  : Shipments Sales Orders (order-management)
-- MODULE  : 02_order-to-cash / order-management
-- TABLES  : DOO_FULFILL_LINES_ALL, DOO_HEADERS_ALL, EGO_ITEM_EFF_B, EGP_SYSTEM_ITEMS_VL, FND_ATTACHED_DOCUMENTS, FND_DOCUMENTS, FND_DOCUMENTS_TL, HR_LOCATIONS, HZ_LOCATIONS, HZ_PARTY_SITES, INV_ORG_PARAMETERS, WSH_DELIVERY_ASSIGNMENTS, WSH_DELIVERY_DETAILS, WSH_FREIGHT_COST_TYPES, WSH_FREIGHT_COSTS, WSH_NEW_DELIVERIES
-- PARAMS  : :P_SHIP_FROM_ORG, :P_SHIPMENT_NUM_FROM, :P_SHIPMENT_NUM_TO
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/new 337.sql (last saved 2026-11-13)
-- FAMILY  : F089 (master)
-- TAGS    : shipments, sales-orders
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
** 1    28/07/2024      Shivani K           INITIAL VERSION
** 1    31/01/2024      Shivani K           Delivery ID to Delivery Name
** 1    18/02/2024      Shivani K           Convert Req_qty to Case and UOM is always case
**************************************************************************
*/
WITH ITEM_EFF_DIM AS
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
    FROM
      EGO_ITEM_EFF_B EFF
    WHERE
      1                        =1
    AND UPPER(EFF.CONTEXT_CODE)='CMB_CASE_DIMENSIONS'
    and EFF.ACD_TYPE           ='PROD' )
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
  -- , Comments AS
  -- (
  -- select
  -- FAD.PK1_VALUE
  -- , FDt.TITLE
  -- , FDt.DM_VERSION_NUMBER
  -- from
  -- fnd_attached_documents FAD
  -- , fnd_documents_tl FDt
  -- where
  -- ENTITY_NAME       ='WshNewDeliveries'
  -- and CATEGORY_NAME   ='MISC'
  -- AND fad.document_id = FDt.document_id
  -- AND FDt.language    = 'US' )
  ,Comments AS
  (
    select
      -- LISTAGG(fdt.FILE_NAME , '
      -- ') WITHIN GROUP ( ORDER BY dha1.header_id ) Notes
      dha1.order_number
      ,FDt.DM_VERSION_NUMBER
      ,FDt.DESCRIPTION Notes
    from
      fnd_documents_tl fdt
      , FND_ATTACHED_DOCUMENTS fad
      , fnd_documents d
      ,doo_headers_all dha1
    where
      1                          = 1
    and fad.PK1_VALUE            = dha1.header_id
    and upper(fad.CATEGORY_NAME) = 'BILL OF LADING NOTES'
    and fdt.document_id          = fad.document_id
    and fdt.document_id          = d.document_id
    and fad.ENTITY_NAME          = 'DOO_HEADERS_ALL'
      -- and dha1.order_number = '10476'
    and fdt.LANGUAGE       = 'US'
    and dha1.submitted_flag = 'Y'
	and Rownum=1
    -- GROUP BY
    -- dha1.order_number
  )
  , SO_Value AS
  (
    SELECT
      SUM(Dfla.EXTENDED_AMOUNT) SO_Amount
      , WND.DELIVERY_ID
      ,dha.TRANSACTIONAL_CURRENCY_CODE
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
    -- and WDD1.SPLIT_FROM_DELIVERY_DETAIL_ID is null
    and DHA.header_id      = dfla.header_id
    and dha.submitted_flag = 'Y'
    AND WDD1.RELEASED_STATUS IN ('Y'
                                ,'I'
                                ,'S'
                                , 'C')
      -- and WND.DELIVERY_ID    ='34005'
    group by
      WND.DELIVERY_ID
      ,dha.TRANSACTIONAL_CURRENCY_CODE)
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
  ,(SUM(nvl(CASE_WEIGHT,0))OVER
                                (
                                  PARTITION BY SHIPMENT_NUM
                                )
  )+TARE_WEIGHT GROSS_CS_WT_TOTAL
  ,(SUM(nvl(CASE_VOLUME,0))OVER
                                (
                                  PARTITION BY SHIPMENT_NUM
                                )
  )+TARE_WEIGHT GROSS_CS_VL_TOTAL
  , DM_VERSION_NUMBER
  ,Notes
  , SHIP_FROM_SITE_NAME
  , SHIP_TO_SITE_NAME
  , SO_Amt+ nvl(FREIGHT_Cost,0) SO_Amount
  ,Currency_code
FROM
  (
    SELECT
      -- WND.DELIVERY_ID             AS SHIPMENT_NUM
      WND.DELIVERY_NAME           AS SHIPMENT_NUM
      ,WND.ATTRIBUTE_DATE2        AS ETD
      ,WND.ATTRIBUTE_DATE3        AS ETA
      ,WND.ATTRIBUTE2             AS CARRIER
      ,WND.ATTRIBUTE3             AS TRAILER
      ,WND.BILL_OF_LADING_NUMBER  AS BILL_OF_LADING_NUMBER
      ,WND.SEAL_CODE              AS SEAL
      ,WND.ATTRIBUTE4             AS TRAILER_SIZE
      ,WND.ATTRIBUTE6             AS BOOKING
      ,wdd.FREIGHT_TERMS_CODE     AS FREIGHT_TERMS_CODE
      ,ITM.ITEM_NUMBER            AS ITEM_NUMBER
      ,ITM.DESCRIPTION            AS DESCRIPTION
      ,SB.Schedule_B              AS SCHEDULE_B
      ,Round((WDD.REQUESTED_QUANTITY/EFF_DIM.Case_Quantity),2)     AS AMOUNT --added on 20250218_To convertqty into case(UAT)
      ,'CS' AS UOM --added on 20250218_always_Case(UAT)
      -- ,WDD.REQUESTED_QUANTITY_UOM AS UOM
      , WND.GROSS_WEIGHT          AS TOTAL_GROSS_WEIGHT
      , WND.NET_WEIGHT            AS TOTAL_NET_WEIGHT
      , WND.ATTRIBUTE_NUMBER1     AS PALLETS
      -- ,NVL(WND.ROUTING_INSTRUCTIONS, WND.SHIPPING_MARKS) AS COMMENTS
      , cmt.DM_VERSION_NUMBER
      , cmt.Notes
      ,ITM.PRIMARY_UOM_CODE                            AS PRIMARY_UOM_CODE
      ,WDD.UNIT_WEIGHT                                 AS UNIT_WEIGHT
      ,WDD.WEIGHT_UOM_CODE                             AS WEIGHT_UOM_CODE
      ,WND.ATTRIBUTE5                                  AS ITN_NUMBER
      ,(nvl(WND.GROSS_WEIGHT,0)-nvl(WND.NET_WEIGHT,0)) AS TARE_WEIGHT
      , EFF_DIM.Case_Weight    *Round((WDD.REQUESTED_QUANTITY/EFF_DIM.Case_Quantity),2)  as Case_Weight
      -- , EFF_DIM.Case_Weight    *WDD.REQUESTED_QUANTITY as Case_Weight
      , EFF_DIM.Case_Volume    *Round((WDD.REQUESTED_QUANTITY/EFF_DIM.Case_Quantity),2)  as Case_Volume
      ,WSH_BILL_OF_LADING_RPT.cf_carrier_nameformula(wnd.carrier_id, wnd.organization_id, wnd.delivery_id) SHIPPING_METHOD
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
      ,sv.TRANSACTIONAL_CURRENCY_CODE Currency_code
      , WDD.INVENTORY_ITEM_ID
    FROM
      wsh_new_deliveries wnd
      , wsh_delivery_details wdd
      , wsh_delivery_assignments wda
      , egp_system_items_vl itm
      , inv_org_parameters iop
      , hz_locations ship_loc
      , hr_locations ship_from_loc
      , hr_locations ship_to_loc
      -- , weight_con wt_con
      -- , volume_con vl_con
      , schedule_b sb
      , comments cmt
      , so_value sv
      ,ITEM_EFF_DIM EFF_DIM
    WHERE
      1                                = 1
    AND WND.DELIVERY_ID                = WDA.DELIVERY_ID
    AND WDD.DELIVERY_DETAIL_ID         = WDA.DELIVERY_DETAIL_ID
    AND WDD.INVENTORY_ITEM_ID          = ITM.INVENTORY_ITEM_ID
    AND ITM.INVENTORY_ITEM_ID          = SB.INVENTORY_ITEM_ID(+)
    AND WDD.ORGANIZATION_ID            = ITM.ORGANIZATION_ID
    AND WND.ORGANIZATION_ID            = IOP.ORGANIZATION_ID
    AND wdd.ship_to_location_id        = ship_loc.LOCATION_ID (     +)
    AND wdd.ship_to_location_id        = ship_to_loc.location_id (  +)
    AND WND.INITIAL_PICKUP_LOCATION_ID =ship_from_loc.LOCATION_ID ( +)
    AND ITM.INVENTORY_ITEM_ID          = EFF_DIM.INVENTORY_ITEM_ID( +)
      -- AND WDD.INVENTORY_ITEM_ID          =WT_CON.INVENTORY_ITEM_ID(  +)
      -- AND WDD.INVENTORY_ITEM_ID          =VL_CON.INVENTORY_ITEM_ID(  +)
    AND WDD.RELEASED_STATUS IN ('Y'
                               ,'I'
                               ,'S'
                               , 'C')
    AND wdd.SOURCE_HEADER_NUMBER = cmt.order_number( +)
      -- AND WND.DELIVERY_ID = cmt.PK1_VALUE( +)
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
          WND.DELIVERY_NAME ) BETWEEN NVL(:P_SHIPMENT_NUM_FROM,WND.DELIVERY_NAME)
      AND NVL(:P_SHIPMENT_NUM_TO, WND.DELIVERY_NAME) ) )