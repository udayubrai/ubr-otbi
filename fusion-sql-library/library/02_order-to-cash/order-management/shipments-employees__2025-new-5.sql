-- ============================================================
-- REPORT  : Shipments Employees (order-management)
-- MODULE  : 02_order-to-cash / order-management
-- TABLES  : DOO_FULFILL_LINES_ALL, DOO_HEADERS_ALL, EGO_ITEM_EFF_B, WSH_DELIVERY_ASSIGNMENTS, WSH_DELIVERY_DETAILS, WSH_NEW_DELIVERIES
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2025/new 5@2024-11-11_170609 (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : shipments, employees
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
WITh SCHEDULE_B AS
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
SELECT
  SUM(Dfla.EXTENDED_AMOUNT) SO_Amount
  , WND.DELIVERY_ID
  ,dha.TRANSACTIONAL_CURRENCY_CODE
  , Schedule_B
  , SUM (WDD1.REQUESTED_QUANTITY) Schedule_B_QTY
FROM
  doo_fulfill_lines_all DFLA
  , doo_headers_all dha
  , WSH_NEW_DELIVERIES WND
  , WSH_DELIVERY_DETAILS WDD1
  , WSH_DELIVERY_ASSIGNMENTS WDA
  , SCHEDULE_B SCB
WHERE
  1                         =1
AND WDD1.source_shipment_id = Dfla.fulfill_line_id
AND WND.DELIVERY_ID         = WDA.DELIVERY_ID
AND WDD1.DELIVERY_DETAIL_ID = WDA.DELIVERY_DETAIL_ID
and WDD1.SPLIT_FROM_DELIVERY_DETAIL_ID is null
and DHA.header_id         = dfla.header_id
and dha.submitted_flag    = 'Y'
AND SCB.INVENTORY_ITEM_ID = dfla.inventory_item_id
  and WND.DELIVERY_ID    ='63001'
group by
  dha.TRANSACTIONAL_CURRENCY_CODE
  , Schedule_B
  , WND.DELIVERY_ID