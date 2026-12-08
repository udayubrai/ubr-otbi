-- ============================================================
-- REPORT  : Shipments Sales Orders (order-management)
-- MODULE  : 02_order-to-cash / order-management
-- TABLES  : DOO_FULFILL_LINES_ALL, DOO_HEADERS_ALL, DOO_LINES_ALL, DOO_ORDER_ADDRESSES, EGO_ITEM_EFF_B, EGP_SYSTEM_ITEMS_V, HR_LOCATIONS, HR_ORGANIZATION_UNITS, HZ_LOCATIONS, HZ_PARTIES, HZ_PARTY_SITES, INV_ORG_PARAMETERS, INV_UNITS_OF_MEASURE_VL, WSH_CARRIERS_V, WSH_DELIVERY_ASSIGNMENTS, WSH_DELIVERY_DETAILS, WSH_LOOKUPS, WSH_NEW_DELIVERIES
-- PARAMS  : :P_BOL, :P_ORDER_NUMBER
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 32.sql (last saved 2025-07-28)
-- FAMILY  : F110 (variant)
-- TAGS    : shipments, sales-orders
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
select
        *
from
        (
                with shipments as
                        (
                                select
                                        wnd.delivery_name Shipment_Number
                                        -- , wc.carrier_name || '-' || mot.meaning || '-' || sl.meaning Ship_Method
                                      , wdd.sales_order_number
                                      , wdd.SOURCE_LINE_TYPE
                                      , wdd.source_header_number Order_Number
                                      , wdd.source_shipment_id
                                      , wdd.shipped_quantity
                                        -- , wdd.currency_code
                                      , wdd.unit_price
                                        -- , wnd.initial_pickup_date
                                        -- , wnd.ultimate_dropoff_date
                                      , wdd.delivery_detail_id
                                      , wdd.source_line_number
                                      , wdd.inventory_item_id
                                        -- , wdd.item_description
                                        -- , wdd.organization_id inv_org_id
                                      , wdd.requested_quantity
                                      , wdd.cancelled_quantity
                                        -- , wdd.delivered_quantity
                                      , wdd.ASSESSABLE_VALUE
                                      , wnd.actual_ship_date shipment_date
                                      , wdd.released_status
                                      , wnd.status_code wnd_status_code
                                      , wdd.move_order_line_id
                                      , wdd.transaction_temp_id
                                      , wdd.gross_weight weight
                                      , wdd.weight_uom_code
                                      , wdd.volume
                                      , wdd.volume_uom_code
                                      , wdd.requested_quantity_uom
                                      , wdd.attribute2 actual_shipment
                                      , wdd.attribute3 bol
                                from
                                        dual
                                      , wsh_lookups sl
                                      , wsh_lookups mot
                                      , wsh_carriers_v wc
                                      , wsh_delivery_details wdd
                                      , wsh_delivery_assignments wda
                                      , wsh_new_deliveries wnd
                                where
                                        1               =1
                                and     released_status = 'C'
                                and     (
                                                wdd.attribute3 = :p_bol)
                                AND     wdd.source_line_type   = 'SALES_ORDER'
                                and     wdd.delivery_detail_id = wda.delivery_detail_id(+)
                                and     wda.delivery_id        = wnd.delivery_id(       +)
                                        -- Carrier from shipping module
                                and     wnd.carrier_id = wc.carrier_id(+)
                                        -- Mode of Transport from shipping module
                                and     wnd.mode_of_transport                      = mot.lookup_code(+)
                                and     mot.lookup_type(                        +) = 'WSH_MODE_OF_TRANSPORT'
                                        -- Service Level from shipping module
                                and     wnd.service_level                     = sl.lookup_code(+)
                                and     sl.lookup_type(                    +) = 'WSH_SERVICE_LEVELS' )--
                        --
                        --
                      , ship_smry as
                        (
                                select
                                        s.Shipment_Number
                                      , s.sales_order_number
                                      , s.source_line_number
                                      , s.source_shipment_id
                                      , s.actual_shipment
                                      , s.bol
                                      , s.unit_price
                                      , sum(s.shipped_quantity) pkgs
                                      , sum(s.shipped_quantity) ship_qty
                                      , sum(s.requested_quantity) req_qty
                                      , sum(s.cancelled_quantity) cancel_qty
                                      , s.weight_uom_code
                                      , sum(s.weight) weight
                                      , s.volume_uom_code
                                      , sum(s.volume) volume
                                        -- , sum(s.ASSESSABLE_VALUE) ass_value
                                      , s.requested_quantity_uom
                                      , s.shipment_date
                                from
                                        shipments s
                                where
                                        1=1
                                group by
                                        s.Shipment_Number
                                      , s.sales_order_number
                                      , s.source_line_number
                                      , s.source_shipment_id
                                      , s.actual_shipment
                                      , s.bol
                                      , s.weight_uom_code
                                      , s.volume_uom_code
                                      , s.unit_price
                                      , s.requested_quantity_uom
                                      , s.shipment_date )
                        -- select * from ship_smry
                        --
                        --
                      , WH_loc as
                        (
                                select
                                        iop.organization_id
                                      , iop.organization_code
                                      , hl.location_id
                                      , hl.LOCATION_CODE
                                      , hl.LOCATION_name
                                      , hl.STYLE
                                      , hl.ADDRESS_LINE_1
                                      , hl.ADDRESS_LINE_2
                                      , hl.ADDRESS_LINE_3
                                      , hl.ADDRESS_LINE_4
                                      , hl.region_1 county
                                      , hl.region_2 State
                                      , hl.postal_code
                                      , hl.country
                                      , hl.town_or_city city
                                from
                                        hr_locations hl
                                      , hr_organization_units hou
                                      , inv_org_parameters iop
                                where
                                        1                   =1
                                and     iop.organization_id = hou.organization_id
                                and     hou.location_id     = hl.location_id )
                      , custom_codes AS
                        (
                                SELECT
                                        e.inventory_item_id
                                      , e.organization_id
                                      , e.attribute_char1 source_country_code
                                      , e.attribute_char2 destination_country_code
                                      , e.attribute_char3 customs_code_type
                                      , e.attribute_char4 customs_code
                                      , e.attribute_char5 duty
                                      , e.attribute_number1 additional_tariff
                                      , e.attribute_number2 total
                                      , e.attribute_number3 VAT
                                      , e.attribute_number4 Freight
                                      , e.category_code
                                FROM
                                        EGO_ITEM_EFF_B e
                                      , inv_org_parameters iop
                                WHERE
                                        1                   =1
                                and     iop.organization_id = e.organization_id
                                and     iop.organization_id = iop.master_organization_id
                                and     UPPER(e.context_code) IN ( 'MD_CUSTOMS_INFO' )
                                AND     acd_type = 'PROD'
                                AND     SYSDATE BETWEEN version_start_date AND NVL(version_end_date, SYSDATE + 1)
                                        --	
                                        -- For commerical invoice currently below are hard coded.  Once business decides on flexibility these have to be parameterized
                                        --
                                and     e.attribute_char1 = 'China'
                                and     e.attribute_char2 ='US'
                                and     e.attribute_char3 = 'Import' )
                        --	
                        --
                        select
                                dhal.ORDER_NUMBER
                              , dhal.ORDERED_DATE
                              , dhal.CUSTOMER_PO_NUMBER
                              , inv.organization_code
                              , egpi.item_number
							  , dhal.ORDER_NUMBER||'-'||egpi.item_number H_BRK
                              , egpi.description
                                /*    , (
                                SELECT
                                HZ_FORMAT_PUB.format_address(bl_loc.location_id)
                                FROM
                                hz_locations bl_loc
                                , hz_party_sites blpty_site
                                , hz_cust_acct_sites_all blcasa
                                , hz_cust_site_uses_all blcsua
                                , doo_order_addresses bill_doa
                                WHERE
                                1                              =1
                                AND    blpty_site.location_id         = bl_loc.location_id(+)
                                AND    blcasa.party_site_id           = blpty_site.party_site_id(+)
                                AND    blcsua.cust_acct_site_id       = blcasa.cust_acct_site_id
                                AND    bill_doa.cust_acct_site_use_id = blcsua.site_use_id(+)
                                AND    dhal.header_id                 = bill_doa.header_id (+)
                                AND    bill_doa.address_use_type(+)   = 'BILL_TO'
                                AND    bill_doa.fulfill_line_id(+) IS NULL ) AS BILL_TO
                                */
                              , (
                                        SELECT
                                                HZ_FORMAT_PUB.format_address(sh_loc.location_id)
                                        FROM
                                                hz_locations sh_loc
                                              , hz_party_sites shpty_site
                                              , doo_order_addresses ship_doa
                                        WHERE
                                                1                         =1
                                        AND     ship_doa.header_id        = dhal.HEADER_ID
                                        AND     ship_doa.address_use_type = 'SHIP_TO'
                                        AND     ship_doa.fulfill_line_id IS NULL
                                        AND     ship_doa.party_id      = shpty_site.party_id
                                        AND     ship_doa.party_site_id = shpty_site.party_site_id
                                        AND     shpty_site.location_id = sh_loc.location_id ) AS SHIP_TO
                              , hzp.party_number ship2_party_no
                              , hzp.party_name consignee_name
                              , wh_loc.LOCATION_CODE exp_loc
                              , wh_loc.ADDRESS_LINE_1 exp_addr1
                              , wh_loc.ADDRESS_LINE_2 exp_addr2
                              , wh_loc.ADDRESS_LINE_3 exp_addr3
                              , wh_loc.ADDRESS_LINE_4 exp_addr4
                              , wh_loc.city exp_city
                              , wh_loc.state exp_state
                              , wh_loc.county exp_county
                              , wh_loc.postal_code exp_postal_code
                              , wh_loc.country exp_country
                              , ss.Shipment_Number
                              , ss.actual_shipment
                              , ss.shipment_date
                              , ss.bol shipper_exp_ref
                              , ss.bol bol
                              , ss.pkgs
                              , ss.ship_qty
                              , ss.req_qty
                              , ss.weight
                              , ss.volume
                              , 'CN' country_of_origin
                              , egpi.item_number marks
                              , invuom.UNIT_OF_MEASURE type_of_pkg
                              , to_char(null) product_class
                              , hscode.customs_code hs_code
                              , dfla.UNIT_SELLING_PRICE unit_value
                              , dfla.EXTENDED_AMOUNT total_value
                              , dhal.TRANSACTIONAL_CURRENCY_CODE currency
                        FROM
                                DOO_FULFILL_LINES_ALL dfla
                              , INV_ORG_PARAMETERS inv
                              , DOO_HEADERS_ALL dhal
                              , HZ_PARTIES hzp
                              , EGP_SYSTEM_ITEMS_V egpi
                              , DOO_LINES_ALL dla
                              , INV_UNITS_OF_MEASURE_VL invuom
                              , wh_loc wh_loc
                              , ship_smry ss
                              , custom_codes hscode
                        WHERE
                                1                      =1
                        AND     dfla.FULFILL_ORG_ID    = inv.ORGANIZATION_ID(+)
                        AND     dhal.submitted_flag    = 'Y'
                        AND     dfla.HEADER_ID(                      +)      = dhal.HEADER_ID
                        AND     dfla.SHIP_TO_PARTY_ID  = hzp.PARTY_ID(+)
                        AND     egpi.INVENTORY_ITEM_ID = dfla.inventory_item_id
                        AND     dla.HEADER_ID          = dhal.HEADER_ID
                        AND     dfla.LINE_ID           = dla.LINE_ID
                        AND     invuom.uom_code        = dfla.ORDERED_UOM
                        AND     egpi.ORGANIZATION_ID   = dfla.FULFILL_ORG_ID
                        and     inv.organization_id    = wh_loc.organization_id(+)
                        and     ss.sales_order_number  = dhal.order_number
                        AND     ss.source_shipment_id  = dfla.fulfill_line_id
                        and     egpi.inventory_item_id = hscode.inventory_item_id(+)
                        -- AND inv.ORGANIZATION_CODE IN ( :P_ORG_CODE )
        )
where
        1=1
and     (
                bol = :p_bol)
and     (
                order_number in (:p_order_number)
        OR coalesce(:p_order_number, NULL) IS NULL )
order by
        shipment_date
      , order_number
        --04000000000001241   -- multiple packing lists or orders  -- Dev2
        --04000000000001494     -- Single packing list or order   -- Dev2