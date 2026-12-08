-- ============================================================
-- REPORT  : Shipments Items (order-management)
-- MODULE  : 02_order-to-cash / order-management
-- TABLES  : DOO_FULFILL_LINES_ALL, DOO_HEADERS_ALL, DOO_LINES_ALL, DOO_ORDER_PRICING_DETAILS_V, EGP_SYSTEM_ITEMS, HR_ALL_ORGANIZATION_UNITS, HR_LOCATIONS, HR_OPERATING_UNITS, HZ_LOCATIONS, HZ_ORIG_SYSTEMS_VL, MSC_APPS_INSTANCES, WSH_DELIVERY_ASSIGNMENTS, WSH_DELIVERY_DETAILS, WSH_NEW_DELIVERIES
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 410.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : shipments, items
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
WITH doo_prices AS
     (
            select
                   wdd_pt.delivery_detail_id
                 , NetDopdv.PRICED_QUANTITY_UOM_CODE
                 , NetDopdv.header_currency_unit_price                                           UNIT_PRICE
                 , ( NetDopdv.header_currency_unit_price - ListDopdv.header_currency_unit_price) UNIT_DISCOUNT
                 , NetDopdv.transactional_currency_code                                          doo_currency_code
                 , ListDopdv.header_currency_unit_price                                          NET_PRICE
            from   wsh_delivery_details                                                          wdd_pt
                 , hz_orig_systems_vl                                                            hos
                 , msc_apps_instances                                                            mai
                 , doo_order_pricing_details_v                                                   ListDopdv
                 , doo_order_pricing_details_v                                                   NetDopdv
            where  wdd_pt.source_system_id            = hos.orig_system_id
            and    hos.status                         = 'A'
            and    mai.instance_id                    = hos.orig_system_id
            and    mai.order_orch_type                = 2
            and    ListDopdv.fulfill_line_id          = wdd_pt.source_shipment_id
            and    ListDopdv.charge_applies_to        = 'PRICE'
            and    ListDopdv.price_element_usage_code = 'LIST_PRICE'
            and    NetDopdv.fulfill_line_id           = wdd_pt.source_shipment_id
            and    NetDopdv.charge_applies_to         = 'PRICE'
            and    NetDopdv.price_element_usage_code  = 'NET_PRICE'
            and    wdd_pt.new_source_shipment_id is null
            
            union
            
            select
                   wdd_pt.delivery_detail_id
                 , NetDopdv.PRICED_QUANTITY_UOM_CODE
                 , NetDopdv.header_currency_unit_price                                           UNIT_PRICE
                 , ( NetDopdv.header_currency_unit_price - ListDopdv.header_currency_unit_price) UNIT_DISCOUNT
                 , NetDopdv.transactional_currency_code                                          doo_currency_code
                 , ListDopdv.header_currency_unit_price                                          NET_PRICE
            from   wsh_delivery_details                                                          wdd_pt
                 , hz_orig_systems_vl                                                            hos
                 , msc_apps_instances                                                            mai
                 , doo_order_pricing_details_v                                                   ListDopdv
                 , doo_order_pricing_details_v                                                   NetDopdv
            where  wdd_pt.source_system_id            = hos.orig_system_id
            and    hos.status                         = 'A'
            and    mai.instance_id                    = hos.orig_system_id
            and    mai.order_orch_type                = 2
            and    ListDopdv.fulfill_line_id          = wdd_pt.new_source_shipment_id
            and    ListDopdv.charge_applies_to        = 'PRICE'
            and    ListDopdv.price_element_usage_code = 'LIST_PRICE'
            and    NetDopdv.fulfill_line_id           = wdd_pt.new_source_shipment_id
            and    NetDopdv.charge_applies_to         = 'PRICE'
            and    NetDopdv.price_element_usage_code  = 'NET_PRICE'
            and    wdd_pt.new_source_shipment_id is not null)
select
       *
from   (
                SELECT
                         line_number
                       , item_number
                       , item_description
                       , unit_selling_price selling_price
                       , delivery_id
                       , ordered_qty           requested_quantity
                       , SUM(shipped_quantity) shipped_quantity
                       , SUM(extended_amount)  extended_amount
                       , hs_code
                       , origin
                       , UOM
                FROM     (
                                         SELECT DISTINCT
                                                         dfla.fulfill_line_id
                                                       , wdd.delivery_detail_id
                                                       , dla.display_line_number line_number
                                                       , esi.item_number         item_number
                                                       , esi.description         item_description
                                                       , dla.ordered_qty
                                                       , nvl((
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
                                                       , esi.attribute1                                                                                                                                                                                                                                            hs_code
                                                       , lo.country                                                                                                                                                                                                                                                origin
                                                       , wdd.REQUESTED_QUANTITY_UOM                                                                                                                                                                                                                                UOM
                                                       -- , SUM(NVL(doo_prices.unit_price, wdd.unit_price) * WSH_WV_UTILS.CONVERT_UOM(wdd.requested_quantity_uom, NVL(doo_prices.PRICED_QUANTITY_UOM_CODE, wdd.src_requested_quantity_uom), 1, wdd.inventory_item_id))                                                DOO_ITEM_COST
                                                       -- , SUM(NVL(doo_prices.unit_price, wdd.unit_price) * WSH_WV_UTILS.CONVERT_UOM(wdd.requested_quantity_uom, NVL(doo_prices.PRICED_QUANTITY_UOM_CODE, wdd.src_requested_quantity_uom), NVL(wdd.shipped_quantity,wdd.requested_quantity), wdd.inventory_item_id)) DOO_EXTENDED_COST
                                                       -- , SUM(NVL(doo_prices.unit_discount, 0)           * WSH_WV_UTILS.CONVERT_UOM(wdd.requested_quantity_uom, NVL(doo_prices.PRICED_QUANTITY_UOM_CODE, wdd.src_requested_quantity_uom), 1, wdd.inventory_item_id))                                                DOO_UNIT_DISCOUNT
                                                       -- , SUM(NVL(doo_prices.NET_PRICE, 0)               * WSH_WV_UTILS.CONVERT_UOM(wdd.requested_quantity_uom, NVL(doo_prices.PRICED_QUANTITY_UOM_CODE, wdd.src_requested_quantity_uom), 1, wdd.inventory_item_id))                                                DOO_NET_COST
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
                                                       , hz_locations                                                                                                                                                                                                                                              loc
                                         WHERE           1 = 1
                                         AND             dha.status_code NOT IN ( 'DOO_REFERENCE'
                                                                                , 'CANCELED' )
                                         AND             dha.request_cancel_date IS NULL
                                         AND             dha.order_type_code NOT       LIKE ( '%RTN%' )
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
                                         AND             dla.header_id    = dfla.header_id
                                         AND             dla.line_id      = dfla.line_id
                                         AND             (
                                                           dfla.fulfill_line_id    = wdd.source_shipment_id
                                                           OR dfla.fulfill_line_id = wdd.ship_set_name )
                                         AND             wdd.delivery_detail_id  = wda.delivery_detail_id
                                         AND             wda.delivery_id         = wnd.delivery_id
                                         AND             dfla.item_sub_type_code = 'STANDARD'
                                         AND             wdd.delivery_detail_id  = doo_prices.delivery_detail_id(+)
                                                         --AND dfla.item_sub_type_code <> 'INCLUDED'
                                         AND             esi.item_number <> 'Freight'
                                         -- AND wnd.delivery_id = 3010
                                         
                                        /*  UNION
                                         
                                         SELECT DISTINCT
                                                         dfla.fulfill_line_id
                                                       , 0                       delivery_detail_id
                                                       , dla.display_line_number line_number
                                                       , esi.item_number         item_number
                                                       , esi.description         item_description
                                                       , dla.ordered_qty
                                                       , ( dfla.shipped_qty * dfla.unit_selling_price ) extended_amount
                                                       , ( dfla.ordered_qty * dfla.unit_selling_price ) extended_price
                                                       , dha.header_id
                                                       , dfla.unit_selling_price
                                                       , nvl(dfla.shipped_qty, 0)  shipped_quantity
                                                       , to_number(:p_delivery_id) delivery_id
                                                       , esi.attribute1            hs_code
                                                       , lo.country                origin
                                                       , dfla.ORDERED_UOM          UOM
													   , 0 AS DOO_ITEM_COST
													   , 0 AS DOO_EXTENDED_COST
													   , 0 AS DOO_UNIT_DISCOUNT
													   , 0 AS DOO_NET_COST
													   
                                         FROM            doo_headers_all           dha
                                                       , doo_lines_all             dla
                                                       , doo_fulfill_lines_all     dfla
                                                       , egp_system_items          esi
                                                       , hr_operating_units        hou
                                                       , hr_all_organization_units haou
                                                       , hr_locations              lo
                                                         --wsh_delivery_details      wdd,
                                                         --wsh_delivery_assignments  wda,
                                                         --wsh_new_deliveries        wnd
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
                                                         --AND dfla.fulfill_line_id = wdd.source_shipment_id
                                                         --AND wdd.delivery_detail_id = wda.delivery_detail_id
                                                         --AND wda.delivery_id = wnd.delivery_id
                                         AND             dfla.item_sub_type_code <> 'INCLUDED'
                                         AND             esi.item_number         <> 'Freight'
                                         AND             dfla.fulfill_line_id IN
                                                         (
                                                                         SELECT DISTINCT
                                                                                         b.interface_line_attribute5
                                                                         FROM            ra_customer_trx_lines_all a
                                                                                       , ra_customer_trx_lines_all b
                                                                                       , egp_system_items_vl       eitem
                                                                         WHERE           a.customer_trx_id           = b.customer_trx_id
                                                                         AND             eitem.inventory_item_id     = b.inventory_item_id
                                                                         AND             eitem.item_number           <> 'Freight'
                                                                         AND             a.interface_line_attribute7 = :p_delivery_id
                                                                         -- AND             eitem.item_number           LIKE 'AC%'
                                                         )
                                                         --AND wnd.delivery_id = 176147
                                                         --and dha.order_number='503274' */
                         )
                GROUP BY line_number
                       , item_number
                       , item_description
                       , ordered_qty
                       , unit_selling_price
                       , delivery_id
                       , hs_code
                       , origin
                       , UOM
                
                UNION
                --  Kit Items Query
                SELECT
                         line_number
                       , item_number
                       , item_description
                       , unit_selling_price selling_price
                       , delivery_id
                       , req_quantity          requested_quantity
                       , SUM(shipped_quantity) shipped_quantity
                       , SUM(extended_amount)  extended_amount
                       , hs_code
                       , origin
                       , UOM
                FROM     (
                                  SELECT
                                           line_number
                                         , item_number
                                         , item_description
                                         , unit_selling_price
                                         , delivery_id
                                         , ordered_qty --+ back_ord_qty
                                           req_quantity
                                         , shipped_quantity
                                         , extended_amount
                                         , hs_code
                                         , origin
                                         , UOM
                                  FROM     (
                                                           SELECT DISTINCT
                                                                           dfla.fulfill_line_id
                                                                         , wdd.delivery_detail_id
                                                                         , dla.display_line_number line_number
                                                                         , esi.item_number         item_number
                                                                         , esi.description         item_description
                                                                         , dla.ordered_qty
                                                                         , ( dfla.shipped_qty * dfla.unit_selling_price ) extended_amount
                                                                         , ( dfla.ordered_qty * dfla.unit_selling_price ) extended_price
                                                                         , dha.header_id
                                                                         , dfla.unit_selling_price
                                                                         , dfla.shipped_qty shipped_quantity
                                                                         , wnd.delivery_id
                                                                         , esi.attribute1             hs_code
                                                                         , lo.country                 origin
                                                                         , wdd.REQUESTED_QUANTITY_UOM UOM
                                                           FROM            doo_headers_all            dha
                                                                         , doo_lines_all              dla
                                                                         , doo_fulfill_lines_all      dfla
                                                                         , egp_system_items           esi
                                                                         , hr_operating_units         hou
                                                                         , hr_all_organization_units  haou
                                                                         , hr_locations               lo
                                                                         , wsh_delivery_details       wdd
                                                                         , wsh_delivery_assignments   wda
                                                                         , wsh_new_deliveries         wnd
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
                                                           AND             dfla.item_sub_type_code = 'KIT-SMC'
                                                                           --AND dfla.item_sub_type_code <> 'INCLUDED'
                                                           AND             esi.item_number <> 'Freight'
                                                           --AND wnd.delivery_id = 145346
                                           )
                                  GROUP BY line_number
                                         , item_number
                                         , item_description
                                         , unit_selling_price
                                         , delivery_id
                                         , ordered_qty
                                         , --+ back_ord_qty,
                                           shipped_quantity
                                         , extended_amount
                                         , hs_code
                                         , origin
                                         , UOM )
                         -- WHERE delivery_id= 356614
                GROUP BY line_number
                       , item_number
                       , item_description
                       , unit_selling_price
                       , delivery_id
                       , req_quantity
                       , hs_code
                       , origin
                       , UOM )
WHERE  delivery_id= 356614