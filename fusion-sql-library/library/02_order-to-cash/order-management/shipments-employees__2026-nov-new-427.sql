-- ============================================================
-- REPORT  : Shipments Employees (order-management)
-- MODULE  : 02_order-to-cash / order-management
-- TABLES  : DOO_FULFILL_LINES_ALL, DOO_HEADERS_ALL, DOO_LINES_ALL, DOO_ORDER_PRICING_DETAILS_V, EGP_SYSTEM_ITEMS, FUN_ALL_BUSINESS_UNITS_V, HR_ALL_ORGANIZATION_UNITS, HR_LOCATIONS, HR_OPERATING_UNITS, HZ_ORIG_SYSTEMS_VL, MSC_APPS_INSTANCES, WSH_DELIVERY_ASSIGNMENTS, WSH_DELIVERY_DETAILS, WSH_NEW_DELIVERIES
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 427.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : shipments, employees
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
with doo_prices AS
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
   , SHIPMENT AS
     (
            SELECT
                   DeliveryLinePEO.DELIVERY_DETAIL_ID
                 , DeliveryLinePEO.REQUESTED_QUANTITY
                 , DeliveryLinePEO.SHIP_SET_NAME
                 , DeliveryLinePEO.SOURCE_SHIPMENT_ID
                 , DeliveryPEO.DELIVERY_ID
                 , DeliveryPEO.DELIVERY_NAME
                 , FulfillLinePEO.FULFILL_LINE_ID
            FROM   WSH_DELIVERY_DETAILS     DeliveryLinePEO
                 , WSH_DELIVERY_ASSIGNMENTS DeliveryLineAssignmentPEO
                 , WSH_NEW_DELIVERIES       DeliveryPEO
                 , DOO_FULFILL_LINES_ALL    FulfillLinePEO
            WHERE  DeliveryLinePEO.DELIVERY_DETAIL_ID    = DeliveryLineAssignmentPEO.DELIVERY_DETAIL_ID
            AND    DeliveryLineAssignmentPEO.DELIVERY_ID = DeliveryPEO.DELIVERY_ID(       +)
            AND    DeliveryLinePEO.SOURCE_SHIPMENT_ID    = FulfillLinePEO.FULFILL_LINE_ID(+) )
   , Sale AS
     (
                     SELECT DISTINCT
                                     FulfillLine.FULFILL_LINE_ID
                                   , Header.HEADER_ID
                                   , Header.ORDER_NUMBER       ORDER_NUMBER
                                   , esi.item_number           item_number
                                   , esi.description           item_description
                                   , esi.attribute1            CS_hs_code
                                   , lo.country                CS_origin
                                   , FulfillLine.ORDERED_UOM   CS_UOM
								   , FulfillLine1.UNIT_LIST_PRICE CS_DOO_List_Price
								   , FulfillLine1.EXTENDED_AMOUNT CS_DOO_EXT_AMT
								   
                                   -- , doo_prices.NET_PRICE      AS CS_DOO_List_Price
                                   -- , doo_prices.unit_discount  AS CS_DOO_Price_Adj
                                   -- , doo_prices.unit_price     AS CS_DOO_EXT_Price
                                   -- , doo_prices.EXT_price      AS CS_DOO_EXT_AMT
                     FROM            DOO_FULFILL_LINES_ALL     FulfillLine
                                   , DOO_FULFILL_LINES_ALL     FulfillLine1
                                   , DOO_LINES_ALL             Line
                                   , DOO_LINES_ALL             Line1
                                   , DOO_HEADERS_ALL           Header
                                   , egp_system_items          esi
                                   , FUN_ALL_BUSINESS_UNITS_V  BU
                                   , hr_operating_units        hou
                                   , hr_all_organization_units haou
                                   , hr_locations              lo
                                   -- , doo_prices
                     WHERE           FulfillLine.LINE_ID             = Line.LINE_ID
                     AND             FulfillLine1.LINE_ID            = Line1.LINE_ID
                     -- AND             FulfillLine1.fulfill_line_id    = doo_prices.delivery_detail_id(+)
                     AND             Line.HEADER_ID                  = Header.HEADER_ID
                     AND             Line1.HEADER_ID                 = Header.HEADER_ID
                     AND             Line1.inventory_organization_id = esi.organization_id
                     AND             Line1.inventory_item_id         = esi.inventory_item_id
                     AND             LINE1.ITEM_SUB_TYPE_CODE        ='KIT-SMC'
                     AND             FulfillLine.ORG_ID              = BU.BU_ID
                     AND             Header.org_id                   = hou.organization_id
                     AND             hou.organization_id             = haou.organization_id
                     AND             haou.location_id                = lo.location_id
                     AND             HEADER.SUBMITTED_FLAG           ='Y' )
SELECT distinct
                SH.REQUESTED_QUANTITY
              , SH.DELIVERY_NAME
              , SA.ORDER_NUMBER
              , SA.item_number
              , SA.item_description
              , SA.CS_origin
              , SA.CS_UOM
              , SA.CS_DOO_List_Price
              -- , SA.CS_DOO_Price_Adj
              -- , SA.CS_DOO_EXT_Price
              , SA.CS_DOO_EXT_AMT
FROM            SHIPMENT SH
              , SALE     SA
WHERE           SH.SOURCE_SHIPMENT_ID = SA.FULFILL_LINE_ID(+)
                -- AND             SA.ORDER_NUMBER       ='100548'
AND             SH.DELIVERY_NAME ='361618'

 	