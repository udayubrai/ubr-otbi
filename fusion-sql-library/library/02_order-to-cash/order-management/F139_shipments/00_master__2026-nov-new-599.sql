-- ============================================================
-- REPORT  : Shipments (order-management)
-- MODULE  : 02_order-to-cash / order-management
-- TABLES  : DOO_ORDER_PRICING_DETAILS_V, HZ_ORIG_SYSTEMS_VL, MSC_APPS_INSTANCES, WSH_DELIVERY_DETAILS
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 599.sql (last saved 2026-11-25)
-- FAMILY  : F139 (master)
-- TAGS    : shipments
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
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
AND    wdd_pt.delivery_detail_id=270203