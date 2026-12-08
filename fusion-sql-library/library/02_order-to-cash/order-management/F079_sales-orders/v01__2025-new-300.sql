-- ============================================================
-- REPORT  : Sales Orders (order-management)
-- MODULE  : 02_order-to-cash / order-management
-- TABLES  : DOO_FULFILL_LINES_ALL, DOO_HEADERS_ALL, DOO_LINES_ALL
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2025/new 300@2025-01-31_213634 (last saved 2025-07-28)
-- FAMILY  : F079 (variant)
-- TAGS    : sales-orders
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
      -- SUM(Dfla.EXTENDED_AMOUNT) SO_Amount
       -- WND.DELIVERY_ID
      -- ,dha.TRANSACTIONAL_CURRENCY_CODE
      -- , sb.Schedule_B
	  -- , Dfla.EXTENDED_AMOUNT
	  DLA.*
    FROM
      doo_fulfill_lines_all DFLA
      , doo_headers_all dha
	  , doo_lines_all dla
      -- , WSH_NEW_DELIVERIES WND
      -- , WSH_DELIVERY_DETAILS WDD1
      -- , WSH_DELIVERY_ASSIGNMENTS WDA
      -- , SCHEDULE_B SB
    WHERE
      1                         =1
    -- AND WDD1.source_shipment_id = Dfla.fulfill_line_id
    -- AND WND.DELIVERY_ID         = WDA.DELIVERY_ID
    -- AND WDD1.DELIVERY_DETAIL_ID = WDA.DELIVERY_DETAIL_ID
    -- and WDD1.SPLIT_FROM_DELIVERY_DETAIL_ID is null
    and dha.header_id     =dla.header_id
    and dla.header_id     =DFLA.header_id
    and dla.line_id       =DFLA.line_id
    and dha.submitted_flag   = 'Y'
	AND dha.order_number='1000098'
    -- AND SB.INVENTORY_ITEM_ID = WDD1.INVENTORY_ITEM_ID
	-- AND WDD1.RELEASED_STATUS IN ('Y'
                           -- ,'I'
                           -- ,'S'
                           -- , 'C')-- to avoid duplicate 
						   	-- and wnd.delivery_name='10000981221'
    -- group by
      -- WND.DELIVERY_ID
      -- ,dha.TRANSACTIONAL_CURRENCY_CODE
      -- , sb.Schedule_B

    -- group by
      -- WND.DELIVERY_ID
      -- ,dha.TRANSACTIONAL_CURRENCY_CODE
      -- , sb.Schedule_B