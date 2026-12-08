-- ============================================================
-- REPORT  : Shipments (order-management)
-- MODULE  : 02_order-to-cash / order-management
-- TABLES  : DOO_ORDER_PRICING_DETAILS_V, HZ_ORIG_SYSTEMS_VL, MSC_APPS_INSTANCES, WSH_DELIVERY_DETAILS
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/new 363.sql (last saved 2026-11-13)
-- FAMILY  : F139 (variant)
-- TAGS    : shipments
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
select * from (
select
                       wdd_pt.delivery_detail_id
                     , NetDopdv.PRICED_QUANTITY_UOM_CODE
                     , NetDopdv.header_currency_unit_price UNIT_PRICE
                     , (ListDopdv.header_currency_unit_price - NetDopdv.header_currency_unit_price) UNIT_DISCOUNT
                     , NetDopdv.transactional_currency_code doo_currency_code
                     , NetDopdv.header_currency_unit_price NET_PRICE
                from   wsh_delivery_details wdd_pt
                     , hz_orig_systems_vl hos
                     , msc_apps_instances mai
                     , doo_order_pricing_details_v ListDopdv
                     , doo_order_pricing_details_v NetDopdv
                where  wdd_pt.source_system_id = hos.orig_system_id
                and    hos.status = 'A'
                and    mai.instance_id = hos.orig_system_id
                and    mai.order_orch_type = 2
                and    ListDopdv.fulfill_line_id = wdd_pt.source_shipment_id
                and    ListDopdv.charge_applies_to = 'PRICE'
                and    ListDopdv.price_element_usage_code = 'LIST_PRICE'
                and    NetDopdv.fulfill_line_id = wdd_pt.source_shipment_id
                and    NetDopdv.charge_applies_to = 'PRICE'
                and    NetDopdv.price_element_usage_code = 'NET_PRICE'
                and    wdd_pt.new_source_shipment_id is null
                
                union
                
                select
                       wdd_pt.delivery_detail_id
                     , NetDopdv.PRICED_QUANTITY_UOM_CODE
                     , NetDopdv.header_currency_unit_price UNIT_PRICE
                     , (ListDopdv.header_currency_unit_price - NetDopdv.header_currency_unit_price) UNIT_DISCOUNT
                     , NetDopdv.transactional_currency_code doo_currency_code
                     , NetDopdv.header_currency_unit_price NET_PRICE
                from   wsh_delivery_details wdd_pt
                     , hz_orig_systems_vl hos
                     , msc_apps_instances mai
                     , doo_order_pricing_details_v ListDopdv
                     , doo_order_pricing_details_v NetDopdv
                where  wdd_pt.source_system_id = hos.orig_system_id
                and    hos.status = 'A'
                and    mai.instance_id = hos.orig_system_id
                and    mai.order_orch_type = 2
                and    ListDopdv.fulfill_line_id = wdd_pt.new_source_shipment_id
                and    ListDopdv.charge_applies_to = 'PRICE'
                and    ListDopdv.price_element_usage_code = 'LIST_PRICE'
                and    NetDopdv.fulfill_line_id = wdd_pt.new_source_shipment_id
                and    NetDopdv.charge_applies_to = 'PRICE'
                and    NetDopdv.price_element_usage_code = 'NET_PRICE'
                and    wdd_pt.new_source_shipment_id is not null) where delivery_detail_id= 265191