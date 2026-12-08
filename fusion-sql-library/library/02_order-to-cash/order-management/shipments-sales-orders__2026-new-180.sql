-- ============================================================
-- REPORT  : Shipments Sales Orders (order-management)
-- MODULE  : 02_order-to-cash / order-management
-- TABLES  : DOO_FULFILL_LINES_ALL, DOO_HEADERS_ALL, DOO_HEADERS_EFF_B, DOO_LINES_ALL, WSH_DELIVERY_ASSIGNMENTS, WSH_DELIVERY_DETAILS
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/new 180.sql (last saved 2026-11-13)
-- FAMILY  : none (single query)
-- TAGS    : shipments, sales-orders
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
select
        dheb.*
      from doo_headers_all dha
        , doo_lines_all dla
        , doo_fulfill_lines_all dfla
        , doo_headers_eff_b dheb
        , wsh_delivery_assignments wda
        , wsh_delivery_details wdd
      where 262612 = wda.delivery_id
      AND wda.delivery_detail_id = wdd.delivery_detail_id
      AND wdd.source_shipment_id = dfla.fulfill_line_id
      AND dfla.line_id = dla.line_id
      AND dla.header_id = dha.header_id
      AND dha.header_id = dheb.header_id
	  
	  
	  <?format-currency:SUMDOOEXTENDEDCOST;//WSHRDINV/G_DELIVERY_ID3/CURRENCY_CODE;'true'?> 
