-- ============================================================
-- REPORT  : Shipments Sales Orders (order-management)
-- MODULE  : 02_order-to-cash / order-management
-- TABLES  : DOO_FULFILL_LINES_ALL, DOO_HEADERS_ALL, DOO_LINES_ALL, EGP_SYSTEM_ITEMS, HR_OPERATING_UNITS, WSH_DELIVERY_DETAILS
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 719.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : shipments, sales-orders
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT 
                dfla.fulfill_line_id
              , wdd.delivery_detail_id
              , dla.display_line_number line_number
              , esi.item_number         item_number
              , esi.description         item_description
              ,
                -- ================================================================
                --(
                --     SELECT
                --         SUM(requested_quantity)
                --     FROM
                --         wsh_delivery_details
                --     WHERE
                --         delivery_detail_id = wdd.delivery_detail_id
                -- )                                                   ordered_qty,
                --dfla.ordered_qty,
                dla.ordered_qty
              ,
                -- ================================================================
                nvl((
                (
                       SELECT
                              SUM(shipped_quantity)
                       FROM   wsh_delivery_details
                       WHERE  delivery_detail_id = wdd.delivery_detail_id ) * dfla.unit_selling_price), dfla.extended_amount) extended_amount
              , ( dfla.ordered_qty * dfla.unit_selling_price )                                                                extended_price
              , dha.header_id
              , dfla.unit_selling_price
              , (
                       SELECT
                              SUM(shipped_quantity)
                       FROM   wsh_delivery_details
                       WHERE  delivery_detail_id = wdd.delivery_detail_id ) shipped_quantity
              , wnd.delivery_id
            
              
              ,
                (
                  CASE
                  WHEN
                    wdd.released_status IN ( 'B'
                                           , 'R' )
                  THEN
                    ( ( ( nvl(dla.ordered_qty, 0) ) - ( SUM(
                      CASE
                      WHEN
                        wdd.released_status IN('B'
                                             , 'R')
                      THEN
                        wdd.requested_quantity
                      ELSE
                        0
                      END ) OVER
                                 (
                                   PARTITION BY(
                                       CASE
                                       WHEN
                                         wdd.released_status IN('B'
                                                              , 'R')
                                       THEN
                                         esi.inventory_item_id
                                         ||dfla.source_order_number
                                       END )
                                   ORDER BY esi.inventory_item_id
                                   , dfla.source_order_number ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
                                 )
                    ) ) + wdd.requested_quantity )
                  ELSE
                    0
                  END )               back_ord_qty
FROM            doo_headers_all       dha
              , doo_lines_all         dla
              , doo_fulfill_lines_all dfla
              , egp_system_items      esi
              , hr_operating_units    hou
              ,
                -- hr_all_organization_units haou,
                -- hr_locations              lo,
                wsh_delivery_details     wdd
              -- , wsh_delivery_assignments wda
              -- , wsh_new_deliveries       wnd
WHERE           1 = 1
AND             dha.submitted_flag='Y'
AND             dha.request_cancel_date IS NULL
AND             dha.order_type_code NOT IN ( 'Sales_Return' )
AND             dla.inventory_organization_id = esi.organization_id
AND             dla.inventory_item_id         = esi.inventory_item_id
AND             dha.org_id                    = hou.organization_id
                -- AND hou.organization_id = haou.organization_id
AND             dla.object_version_number =
                (
                       SELECT
                              MAX(dla1.object_version_number)
                       FROM   doo_lines_all dla1
                       WHERE  dla1.line_id = dla.line_id )
                -- AND haou.location_id = lo.location_id
AND             dha.header_id = dla.header_id
AND             dha.header_id = dfla.header_id
AND             dla.header_id = dfla.header_id
AND             dla.line_id   = dfla.line_id
AND             (
                  dfla.fulfill_line_id    = wdd.source_shipment_id
                  OR dfla.fulfill_line_id = wdd.ship_set_name )
-- AND             wdd.delivery_detail_id  = wda.delivery_detail_id
-- AND             wda.delivery_id         = wnd.delivery_id
AND             dfla.item_sub_type_code = 'STANDARD'
                --AND dfla.item_sub_type_code <> 'INCLUDED'
AND             esi.item_number <> 'Freight'
                -- AND wnd.delivery_id = 3010