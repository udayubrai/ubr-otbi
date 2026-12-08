-- ============================================================
-- REPORT  : Shipments Employees (order-management)
-- MODULE  : 02_order-to-cash / order-management
-- TABLES  : DOO_FULFILL_LINES_ALL, DOO_HEADERS_ALL, EGO_ITEM_EFF_B, EGP_SYSTEM_ITEMS_VL, INV_ORG_PARAMETERS, WSH_DELIVERY_ASSIGNMENTS, WSH_DELIVERY_DETAILS, WSH_FREIGHT_COST_TYPES, WSH_FREIGHT_COSTS, WSH_NEW_DELIVERIES
-- PARAMS  : :P_SHIP_FROM_ORG, :P_SHIPMENT_NUM_FROM, :P_SHIPMENT_NUM_TO
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2025/new 13@2024-11-12_164743 (last saved 2025-07-28)
-- FAMILY  : F094 (variant)
-- TAGS    : shipments, employees
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
WITH WEIGHTS as
  (
    SELECT
      e.inventory_item_id
      , e.organization_id
      , e.attribute_char2   as WEIGHT_UOM
      , e.attribute_NUMBER4 as NET_WEIGHT
      , e.category_code
      , e.LAST_UPDATE_DATE
    FROM
      EGO_ITEM_EFF_B e
    where
      UPPER(e.context_code) IN ('CMB_UNIT_DIMENSIONS' ))
  ,PALLET_WEIGHT AS
  (
    SELECT
      e.inventory_item_id
      , e.organization_id
      , e.attribute_NUMBER5 Pallet_weight
      , e.category_code
      , e.LAST_UPDATE_DATE
    FROM
      EGO_ITEM_EFF_B e
    where
      UPPER(e.context_code) IN ('CMB_PALLET_DIMENSIONS'))
  ,SCHEDULE_B AS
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
  , SO_Value AS
  (
    SELECT
      SUM(Dfla.EXTENDED_AMOUNT) SO_Amount
      , WND.DELIVERY_ID
      ,dha.TRANSACTIONAL_CURRENCY_CODE
      , sb.Schedule_B
    FROM
      doo_fulfill_lines_all DFLA
      , doo_headers_all dha
      , WSH_NEW_DELIVERIES WND
      , WSH_DELIVERY_DETAILS WDD1
      , WSH_DELIVERY_ASSIGNMENTS WDA
      , SCHEDULE_B SB
    WHERE
      1                         =1
    AND WDD1.source_shipment_id = Dfla.fulfill_line_id
    AND WND.DELIVERY_ID         = WDA.DELIVERY_ID
    AND WDD1.DELIVERY_DETAIL_ID = WDA.DELIVERY_DETAIL_ID
    and WDD1.SPLIT_FROM_DELIVERY_DETAIL_ID is null
    and DHA.header_id        = dfla.header_id
    and dha.submitted_flag   = 'Y'
    AND SB.INVENTORY_ITEM_ID = WDD1.INVENTORY_ITEM_ID
    group by
      WND.DELIVERY_ID
      ,dha.TRANSACTIONAL_CURRENCY_CODE
      , sb.Schedule_B)
SELECT DISTINCT
  WND.DELIVERY_ID DEL_ID
  -- ,ITM.ITEM_NUMBER
  -- ,IOP.ORGANIZATION_CODE
  ,SUM(WT.NET_WEIGHT) OVER
                           (
                             Partition by sb.Schedule_B
                           )
  NET_WT
  ,WT.WEIGHT_UOM WT_UOM
  -- ,PW.Pallet_weight
  ,sb.Schedule_B SCH_B
  ,sum((PW.Pallet_weight+WT.NET_WEIGHT)) over
                                              (
                                                Partition by sb.Schedule_B
                                              )
  GR_WT
  -- ,SUM(SV.SO_Amount) OVER (Partition by sb.Schedule_B) SO_Amt
  ,(SV.SO_Amount+
  (
    SELECT
      UNIT_AMOUNT
    FROM
      wsh_freight_costs wfc
      , wsh_freight_cost_types wfct
    where
      wfc.freight_cost_type_id = wfct.freight_cost_type_id
    and wfc.delivery_detail_id is null
    AND FREIGHT_COST_TYPE_CODE= 'FREIGHT'
    AND WND.DELIVERY_ID       =wfc.delivery_id)) SO_AmT
FROM
  wsh_new_deliveries wnd
  , wsh_delivery_details wdd
  , wsh_delivery_assignments wda
  , egp_system_items_vl itm
  , inv_org_parameters iop
  , WEIGHTS WT
  , PALLET_WEIGHT PW
  , SCHEDULE_B SB
  , so_value sv
WHERE
  1                        =1
AND WND.DELIVERY_ID        = WDA.DELIVERY_ID
AND WDD.DELIVERY_DETAIL_ID = WDA.DELIVERY_DETAIL_ID
AND WDD.INVENTORY_ITEM_ID  = ITM.INVENTORY_ITEM_ID
AND WDD.ORGANIZATION_ID    = ITM.ORGANIZATION_ID
AND WND.ORGANIZATION_ID    = IOP.ORGANIZATION_ID
AND ITM.INVENTORY_ITEM_ID  = WT.INVENTORY_ITEM_ID(+)
AND ITM.INVENTORY_ITEM_ID  = PW.INVENTORY_ITEM_ID(+)
AND ITM.INVENTORY_ITEM_ID  = SB.INVENTORY_ITEM_ID(+)
AND WND.DELIVERY_ID        =SV.DELIVERY_ID(       +)
AND SV.Schedule_B = SB.Schedule_B
AND WDD.RELEASED_STATUS                           IN ('Y'
                           ,'I'
                           ,'S'
                           , 'C')
AND (
    (
      WND.DELIVERY_ID ) BETWEEN NVL(:P_SHIPMENT_NUM_FROM,wnd.DELIVERY_ID)
  AND NVL(:P_SHIPMENT_NUM_TO,wnd.DELIVERY_ID) )
AND (
    IOP.ORGANIZATION_CODE IN (:P_SHIP_FROM_ORG)
  OR 'ALL'                IN ('ALL' || :P_SHIP_FROM_ORG))
  -- AND WND.DELIVERY_ID='63001'