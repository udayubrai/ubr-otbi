-- ============================================================
-- REPORT  : Shipments Employees (order-management)
-- MODULE  : 02_order-to-cash / order-management
-- TABLES  : DOO_FULFILL_LINE_DETAILS, DOO_FULFILL_LINES_ALL, DOO_HEADERS_ALL, DOO_LINES_ALL, DOO_ORDER_PRICING_DETAILS_V, DOO_PRICES, EGP_SYSTEM_ITEMS, EGP_SYSTEM_ITEMS_VL, HR_ALL_ORGANIZATION_UNITS, HR_LOCATIONS, HR_LOCATIONS_ALL_F, HR_OPERATING_UNITS, HZ_ORIG_SYSTEMS_VL, INV_UNITS_OF_MEASURE_VL, MSC_APPS_INSTANCES, WSH_DELIVERY_ASSIGNMENTS, WSH_DELIVERY_DETAILS, WSH_NEW_DELIVERIES
-- PARAMS  : :P_DELIVERY_ID
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 429.sql (last saved 2026-11-25)
-- FAMILY  : F137 (variant)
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
   , WND_Shipment AS
     (
                     SELECT distinct
                                     WND.DELIVERY_ID
                                   , wdd.ship_set_name
                     FROM            wsh_delivery_details     wdd
                                   , wsh_delivery_assignments wda
                                   , wsh_new_deliveries       wnd
                     WHERE           1                      =1
                     AND             wdd.delivery_detail_id = wda.delivery_detail_id
                     AND             wda.delivery_id        = wnd.delivery_id
                     AND             wnd.delivery_id        = :P_DELIVERY_ID )
select
       *
from   (
              SELECT
                     NULL                     AS CS_line_number
                   , item.item_number         AS CS_item_number
                   , wdd.item_description     AS CS_item_description
                   , NULL                     AS CS_ordered_qty
                   , wdd.shipped_quantity     AS CS_shipped_quantity
                   , to_char(WND.DELIVERY_ID)          AS CS_DELIVERY_ID
                   , item.attribute1          AS CS_hs_code
                   , loc.country              AS CS_origin
                   , iuom2.unit_of_measure    AS CS_UOM
                   , doo_prices.NET_PRICE     AS CS_DOO_List_Price
                   , doo_prices.unit_discount AS CS_DOO_Price_Adj
                   , doo_prices.unit_price    AS CS_DOO_EXT_Price
                   , doo_prices.EXT_price     AS CS_DOO_EXT_AMT
                   -- , WDD.SALES_ORDER_NUMBER
              FROM   wsh_delivery_details     wdd
                   , wsh_delivery_assignments wda
                   , wsh_new_deliveries       wnd
                   , egp_system_items_vl      item
                   , hr_locations_all_f       loc
                   , inv_units_of_measure_vl  iuom2
                   , doo_prices               doo_prices
              WHERE  1                                =2
              AND    wdd.delivery_detail_id           = wda.delivery_detail_id
              AND    wda.delivery_id                  = wnd.delivery_id
              AND    doo_prices.delivery_detail_id(+) = wdd.delivery_detail_id
              AND    item.inventory_item_id           = wdd.Inventory_item_id
              AND    item.organization_id             = wdd.organization_id
              AND    wdd.ship_from_location_id        = loc.location_id (+)
              AND    wdd.requested_quantity_uom       = iuom2.uom_code
              AND    wdd.ship_set_name is null
              
              UNION ALL
              
              SELECT distinct
                              dla.display_line_number  CS_line_number
                            , esi.item_number          CS_item_number
                            , esi.description          CS_item_description
                            , dfla.ordered_qty         CS_ordered_qty
                            , dfla.shipped_qty         CS_shipped_quantity
                            , :P_DELIVERY_ID           DELIVERY_ID
                            , esi.attribute1           CS_hs_code
                            , lo.country               CS_origin
                            , dfla.ORDERED_UOM         CS_UOM
                            , doo_prices.NET_PRICE     CS_DOO_List_Price
                            , doo_prices.unit_discount CS_DOO_Price_Adj
                            , doo_prices.unit_price    CS_DOO_EXT_Price
                            , doo_prices.EXT_price     CS_DOO_EXT_AMT
                            -- , dha.order_number
                              -- , dfla.fulfill_line_id
              FROM            doo_headers_all           dha
                            , doo_lines_all             dla
                            , doo_fulfill_lines_all     dfla
                            , egp_system_items          esi
                            , hr_operating_units        hou
                            , hr_all_organization_units haou
                            , hr_locations              lo
                              -- , WND_Shipment              WS
                            , doo_prices doo_prices
                              ---
              WHERE           1                 = 1
              AND             dha.submitted_flag='Y'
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
              AND             dla.line_id      = dfla.line_id
                              -- AND             Nvl(dfla.fulfillment_split_ref_id, dfla.fulfill_line_id) = WS.ship_set_name
                              -- AND             dfla.fulfill_line_id    = WS.ship_set_name
              AND             dfla.fulfill_line_id    = doo_prices.delivery_detail_id(+)
              AND             dfla.item_sub_type_code = 'KIT-SMC'
              AND             dfla.item_sub_type_code <> 'INCLUDED'
              AND             esi.item_number         <> 'Freight'
              and             EXISTS
                              (
                                     select
                                            1
                                     from   doo_fulfill_line_details dfld1
                                          , doo_fulfill_lines_all    dfla1
                                          , doo_headers_all          dha1
                                     where  1                                =1
                                     AND    dfld1.TASK_TYPE                  = 'Shipment'
                                     AND    dfld1.delivery_name              = :P_DELIVERY_ID
                                     AND    dfld1.fulfill_line_id            = dfla1.fulfill_line_id
                                     AND    dha1.header_id                   = dfla1.header_id
                                     AND    dfla1.ROOT_PARENT_FULFILL_LINE_ID= dfla.fulfill_line_id)
 )