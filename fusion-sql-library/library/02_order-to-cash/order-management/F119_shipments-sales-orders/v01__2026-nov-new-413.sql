-- ============================================================
-- REPORT  : Shipments Costing (order-management)
-- MODULE  : 02_order-to-cash / order-management
-- TABLES  : DOO_FULFILL_LINES_ALL, DOO_HEADERS_ALL, DOO_LINES_ALL, DOO_ORDER_PRICING_DETAILS_V, DOO_PRICES, EGP_SYSTEM_ITEMS, HR_ALL_ORGANIZATION_UNITS, HR_LOCATIONS, HR_OPERATING_UNITS, HZ_ORIG_SYSTEMS_VL, MSC_APPS_INSTANCES, WSH_DELIVERY_ASSIGNMENTS, WSH_DELIVERY_DETAILS, WSH_NEW_DELIVERIES
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 413.sql (last saved 2026-11-25)
-- FAMILY  : F119 (variant)
-- TAGS    : shipments, costing
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
WITH doo_prices AS
     (
            SELECT
                   wdd_pt.delivery_detail_id
                 , netdopdv.priced_quantity_uom_code
                 , netdopdv.header_currency_unit_price                                           unit_price
                 , ( NetDopdv.header_currency_unit_price - ListDopdv.header_currency_unit_price) UNIT_DISCOUNT
                 , netdopdv.transactional_currency_code                                          doo_currency_code
                 , ListDopdv.header_currency_unit_price                                          NET_PRICE
            FROM   wsh_delivery_details                                                          wdd_pt
                 , hz_orig_systems_vl                                                            hos
                 , msc_apps_instances                                                            mai
                 , doo_order_pricing_details_v                                                   listdopdv
                 , doo_order_pricing_details_v                                                   netdopdv
            WHERE  wdd_pt.source_system_id            = hos.orig_system_id
            AND    hos.status                         = 'A'
            AND    mai.instance_id                    = hos.orig_system_id
            AND    mai.order_orch_type                = 2
            AND    listdopdv.fulfill_line_id          = wdd_pt.source_shipment_id
            AND    listdopdv.charge_applies_to        = 'PRICE'
            AND    listdopdv.price_element_usage_code = 'LIST_PRICE'
            AND    netdopdv.fulfill_line_id           = wdd_pt.source_shipment_id
            AND    netdopdv.charge_applies_to         = 'PRICE'
            AND    netdopdv.price_element_usage_code  = 'NET_PRICE'
            and    wdd_pt.new_source_shipment_id is null
            
            union
            
            SELECT
                   wdd_pt.delivery_detail_id
                 , netdopdv.priced_quantity_uom_code
                 , netdopdv.header_currency_unit_price                                           unit_price
                 , ( NetDopdv.header_currency_unit_price - ListDopdv.header_currency_unit_price) UNIT_DISCOUNT
                 , netdopdv.transactional_currency_code                                          doo_currency_code
                 , ListDopdv.header_currency_unit_price                                          NET_PRICE
            FROM   wsh_delivery_details                                                          wdd_pt
                 , hz_orig_systems_vl                                                            hos
                 , msc_apps_instances                                                            mai
                 , doo_order_pricing_details_v                                                   listdopdv
                 , doo_order_pricing_details_v                                                   netdopdv
            WHERE  wdd_pt.source_system_id            = hos.orig_system_id
            AND    hos.status                         = 'A'
            AND    mai.instance_id                    = hos.orig_system_id
            AND    mai.order_orch_type                = 2
            AND    listdopdv.fulfill_line_id          = wdd_pt.new_source_shipment_id
            AND    listdopdv.charge_applies_to        = 'PRICE'
            AND    listdopdv.price_element_usage_code = 'LIST_PRICE'
            AND    netdopdv.fulfill_line_id           = wdd_pt.new_source_shipment_id
            AND    netdopdv.charge_applies_to         = 'PRICE'
            AND    netdopdv.price_element_usage_code  = 'NET_PRICE'
            and    wdd_pt.new_source_shipment_id is not null
            
            union
            
            SELECT
                   DFLA.FULFILL_LINE_ID                                                          delivery_detail_id
                 , netdopdv.priced_quantity_uom_code                                             priced_quantity_uom_code
                 , netdopdv.header_currency_unit_price                                           unit_price
                 , ( NetDopdv.header_currency_unit_price - ListDopdv.header_currency_unit_price) UNIT_DISCOUNT
                 , netdopdv.transactional_currency_code                                          doo_currency_code
                 , ListDopdv.header_currency_unit_price                                          NET_PRICE
            FROM   DOO_FULFILL_LINES_ALL                                                         DFLA
                 , doo_order_pricing_details_v                                                   listdopdv
                 , doo_order_pricing_details_v                                                   netdopdv
            WHERE  listdopdv.fulfill_line_id          = DFLA.FULFILL_LINE_ID
            AND    listdopdv.charge_applies_to        = 'PRICE'
            AND    listdopdv.price_element_usage_code = 'LIST_PRICE'
            AND    netdopdv.fulfill_line_id           = DFLA.FULFILL_LINE_ID
            AND    netdopdv.charge_applies_to         = 'PRICE'
            AND    netdopdv.price_element_usage_code  = 'NET_PRICE' )
SELECT
         line_number
       , item_number
       , item_description
       , unit_selling_price
       , delivery_id
       , SUM(shipped_quantity) shipped_quantity
       , SUM(extended_amount)  extended_amount
       , hs_code
       , origin
       , UOM
       , DOO_ITEM_COST
       , DOO_EXTENDED_COST
       , DOO_UNIT_DISCOUNT
       , DOO_NET_COST
FROM     (
                         SELECT 
                                         -- dfla.fulfill_line_id
                                       -- , wdd.delivery_detail_id
                                        dla.display_line_number line_number
                                       , esi.item_number         item_number
                                       , esi.description         item_description
                                       , dla.ordered_qty
                                       , ( dfla.shipped_qty * dfla.unit_selling_price ) extended_amount
                                       , ( dfla.ordered_qty * dfla.unit_selling_price ) extended_price
                                       , dha.header_id
                                       , dfla.unit_selling_price
                                       , dfla.shipped_qty shipped_quantity
                                       , wnd.delivery_id
                                       , esi.attribute1                                                                                                                                                                                                                                            hs_code
                                       , lo.country                                                                                                                                                                                                                                                origin
                                       , wdd.REQUESTED_QUANTITY_UOM                                                                                                                                                                                                                                UOM
                                       , SUM(NVL(doo_prices.unit_price, wdd.unit_price) * WSH_WV_UTILS.CONVERT_UOM(wdd.requested_quantity_uom, NVL(doo_prices.PRICED_QUANTITY_UOM_CODE, wdd.src_requested_quantity_uom), 1, wdd.inventory_item_id))                                                DOO_ITEM_COST
                                       , SUM(NVL(doo_prices.unit_price, wdd.unit_price) * WSH_WV_UTILS.CONVERT_UOM(wdd.requested_quantity_uom, NVL(doo_prices.PRICED_QUANTITY_UOM_CODE, wdd.src_requested_quantity_uom), NVL(wdd.shipped_quantity,wdd.requested_quantity), wdd.inventory_item_id)) DOO_EXTENDED_COST
                                       , SUM(NVL(doo_prices.unit_discount, 0)           * WSH_WV_UTILS.CONVERT_UOM(wdd.requested_quantity_uom, NVL(doo_prices.PRICED_QUANTITY_UOM_CODE, wdd.src_requested_quantity_uom), 1, wdd.inventory_item_id))                                                DOO_UNIT_DISCOUNT
                                       , SUM(NVL(doo_prices.NET_PRICE, 0)               * WSH_WV_UTILS.CONVERT_UOM(wdd.requested_quantity_uom, NVL(doo_prices.PRICED_QUANTITY_UOM_CODE, wdd.src_requested_quantity_uom), 1, wdd.inventory_item_id))                                                DOO_NET_COST
                         FROM            doo_headers_all                                                                                                                                                                                                                                           dha
                                       , doo_lines_all                                                                                                                                                                                                                                             dla
                                       , doo_fulfill_lines_all                                                                                                                                                                                                                                     dfla
                                       , egp_system_items                                                                                                                                                                                                                                          esi
                                       , hr_operating_units                                                                                                                                                                                                                                        hou
                                       , hr_all_organization_units                                                                                                                                                                                                                                 haou
                                       , hr_locations                                                                                                                                                                                                                                              lo
                                       , wsh_delivery_details                                                                                                                                                                                                                                      wdd
                                       , wsh_delivery_assignments                                                                                                                                                                                                                                  wda
                                       , wsh_new_deliveries                                                                                                                                                                                                                                        wnd
                                       , doo_prices
                         WHERE           1 = 1
                         AND             dha.status_code NOT IN ( 'DOO_REFERENCE'
                                                                , 'CANCELED' )
                         AND             dha.request_cancel_date IS NULL
                         AND             dha.order_type_code NOT IN ( 'Sales_Return' )
                         AND             dla.inventory_organization_id = esi.organization_id
                         AND             dla.inventory_item_id         = esi.inventory_item_id
                         AND             dha.org_id                    = hou.organization_id
                         AND             hou.organization_id           = haou.organization_id
                         AND             dla.object_version_number     =
                                         (
                                                SELECT
                                                       MAX(dla1.object_version_number)
                                                FROM   doo_lines_all dla1
                                                WHERE  dla1.line_id = dla.line_id )
                         AND             haou.location_id = lo.location_id
                         AND             dha.header_id    = dla.header_id
                         AND             dha.header_id    = dfla.header_id
                                         --AND dha.header_id = dfla.header_id
                         AND             dla.header_id = dfla.header_id
                         AND             dla.line_id   = dfla.line_id
                         AND             (
                                           dfla.fulfill_line_id    = wdd.source_shipment_id
                                           OR dfla.fulfill_line_id = wdd.ship_set_name )
                         AND             wdd.delivery_detail_id  = wda.delivery_detail_id
                         AND             wda.delivery_id         = wnd.delivery_id
                         AND             dfla.fulfill_line_id    = doo_prices.delivery_detail_id(+)
                         AND             dfla.item_sub_type_code = 'KIT-SMC'
                                         --AND dfla.item_sub_type_code <> 'INCLUDED'
                         AND             esi.item_number <> 'Freight'
                         AND             WND.delivery_id = 356614
                         GROUP BY        
                                        dla.display_line_number
                                       , esi.item_number
                                       , esi.description
                                       , dla.ordered_qty
                                       , ( dfla.shipped_qty * dfla.unit_selling_price )
                                       , ( dfla.ordered_qty * dfla.unit_selling_price )
                                       , dha.header_id
                                       , dfla.unit_selling_price
                                       , dfla.shipped_qty
                                       , wnd.delivery_id
                                       , esi.attribute1
                                       , lo.country
                                       , wdd.REQUESTED_QUANTITY_UOM )
GROUP BY line_number
       , item_number
       , item_description
       , unit_selling_price
       , delivery_id
       , hs_code
       , origin
       , UOM
       , DOO_ITEM_COST
       , DOO_EXTENDED_COST
       , DOO_UNIT_DISCOUNT
       , DOO_NET_COST