-- ============================================================
-- REPORT  : Shipments Employees (order-management)
-- MODULE  : 02_order-to-cash / order-management
-- TABLES  : DOO_FULFILL_LINES_ALL, DOO_HEADERS_ALL, WSH_DELIVERY_ASSIGNMENTS, WSH_DELIVERY_DETAILS, WSH_NEW_DELIVERIES
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2025/new 301@2025-01-31_221633 (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : shipments, employees
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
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
      -- and dha.order_number    ='2000121'
    group by
      WND.DELIVERY_ID
      ,dha.TRANSACTIONAL_CURRENCY_CODE