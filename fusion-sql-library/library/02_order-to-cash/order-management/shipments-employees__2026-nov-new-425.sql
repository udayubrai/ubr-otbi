-- ============================================================
-- REPORT  : Shipments Employees (order-management)
-- MODULE  : 02_order-to-cash / order-management
-- TABLES  : DOO_FULFILL_LINES_ALL, DOO_ORDER_PRICING_DETAILS_V, HR_LOCATIONS_ALL_F, HZ_ORIG_SYSTEMS_VL, INV_UNITS_OF_MEASURE_VL, MSC_APPS_INSTANCES, WSH_DELIVERY_ASSIGNMENTS, WSH_DELIVERY_DETAILS, WSH_NEW_DELIVERIES
-- PARAMS  : :P_DELIVERY_ID
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 425.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : shipments, employees
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
WITH doo_prices AS
     (
            SELECT
                   wdd_pt.delivery_detail_id
                 , netdopdv.priced_quantity_uom_code
                 , netdopdv.header_currency_unit_price                                           unit_price
                 , netdopdv.HEADER_CURRENCY_EXT_AMOUNT                                           EXT_price
                 , ( NetDopdv.header_currency_unit_price - ListDopdv.header_currency_unit_price) UNIT_DISCOUNT
                 , netdopdv.transactional_currency_code                                          doo_currency_code
                 , ListDopdv.header_currency_unit_price                                          NET_PRICE
                 , ListDopdv.HEADER_CURRENCY_EXT_AMOUNT                                          NET_AMT
                   ----
            FROM   wsh_delivery_details        wdd_pt
                 , hz_orig_systems_vl          hos
                 , msc_apps_instances          mai
                 , doo_order_pricing_details_v listdopdv
                 , doo_order_pricing_details_v netdopdv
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
                 , netdopdv.HEADER_CURRENCY_EXT_AMOUNT                                           EXT_price
                 , ( NetDopdv.header_currency_unit_price - ListDopdv.header_currency_unit_price) UNIT_DISCOUNT
                 , netdopdv.transactional_currency_code                                          doo_currency_code
                 , ListDopdv.header_currency_unit_price                                          NET_PRICE
                 , ListDopdv.HEADER_CURRENCY_EXT_AMOUNT                                          NET_AMT
                   -----
            FROM   wsh_delivery_details        wdd_pt
                 , hz_orig_systems_vl          hos
                 , msc_apps_instances          mai
                 , doo_order_pricing_details_v listdopdv
                 , doo_order_pricing_details_v netdopdv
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
                 , netdopdv.HEADER_CURRENCY_EXT_AMOUNT                                           EXT_price
                 , ( ListDopdv.header_currency_unit_price - NetDopdv.header_currency_unit_price) UNIT_DISCOUNT
                 , netdopdv.transactional_currency_code                                          doo_currency_code
                 , ListDopdv.header_currency_unit_price                                          NET_PRICE
                 , ListDopdv.HEADER_CURRENCY_EXT_AMOUNT                                          NET_AMT
                   ----
            FROM   DOO_FULFILL_LINES_ALL       DFLA
                 , doo_order_pricing_details_v listdopdv
                 , doo_order_pricing_details_v netdopdv
            WHERE  listdopdv.fulfill_line_id          = DFLA.FULFILL_LINE_ID
            AND    listdopdv.charge_applies_to        = 'PRICE'
            AND    listdopdv.price_element_usage_code = 'LIST_PRICE'
            AND    netdopdv.fulfill_line_id           = DFLA.FULFILL_LINE_ID
            AND    netdopdv.charge_applies_to         = 'PRICE'
            AND    netdopdv.price_element_usage_code  = 'NET_PRICE' )
SELECT distinct
                NULL AS CS_line_number
                -- , item.item_number     AS CS_item_number
                -- , wdd.item_description AS CS_item_description
              , NULL                 AS CS_ordered_qty
              , wdd.shipped_quantity AS CS_shipped_quantity
              , WND.DELIVERY_ID
                -- , item.attribute1          AS CS_hs_code
              , loc.country              AS CS_origin
              , iuom2.unit_of_measure    AS CS_UOM
              -- , doo_prices.NET_PRICE     AS CS_DOO_List_Price
              -- , doo_prices.unit_discount AS CS_DOO_Price_Adj
              -- , doo_prices.unit_price    AS CS_DOO_EXT_Price
              -- , doo_prices.EXT_price     AS CS_DOO_EXT_AMT
              , WDD.SALES_ORDER_NUMBER
FROM            wsh_delivery_details     wdd
              , wsh_delivery_assignments wda
              , wsh_new_deliveries       wnd
              -- , egp_system_items_vl      item
              , hr_locations_all_f       loc
              , inv_units_of_measure_vl  iuom2
              -- , doo_prices               doo_prices
WHERE           1                                =1
AND             wdd.delivery_detail_id           = wda.delivery_detail_id
AND             wda.delivery_id                  = wnd.delivery_id
-- AND             doo_prices.delivery_detail_id(+) = wdd.delivery_detail_id
-- AND             item.inventory_item_id           = wdd.Inventory_item_id
-- AND             item.organization_id             = wdd.organization_id
AND             wdd.ship_from_location_id        = loc.location_id (+)
AND             wdd.requested_quantity_uom       = iuom2.uom_code
-- AND             wdd.ship_set_name is not null
AND             wnd.delivery_id = :P_DELIVERY_ID