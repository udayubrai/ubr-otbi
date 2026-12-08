-- ============================================================
-- REPORT  : Shipments Sales Orders (order-management)
-- MODULE  : 02_order-to-cash / order-management
-- TABLES  : DOO_FULFILL_LINES_ALL, DOO_FULFILL_LINES_EFF_B, DOO_HEADERS_ALL, DOO_LINES_ALL, DOO_ORDER_ADDRESSES, EGO_ITEM_EFF_B, EGP_SYSTEM_ITEMS_V, HR_LOCATIONS, HR_ORGANIZATION_UNITS, HZ_LOCATIONS, HZ_PARTIES, HZ_PARTY_SITES, INV_ORG_PARAMETERS, INV_UNITS_OF_MEASURE_VL, WSH_CARRIERS_V, WSH_DELIVERY_ASSIGNMENTS, WSH_DELIVERY_DETAILS, WSH_LOOKUPS, WSH_NEW_DELIVERIES
-- PARAMS  : :P_BOL, :P_ORDER_NUMBER
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 52.sql (last saved 2025-07-28)
-- FAMILY  : F068 (variant)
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
                      , SHIP_TO as
                        (
                                SELECT
                                        HZ_FORMAT_PUB.format_address(hl.location_id) SHIP_TO
                                      , hl.location_id
                                      , hl.ORIG_SYSTEM_REFERENCE
                                      , hl.address1
                                      , hl.address2
                                      , hl.address3
                                      , hl.address4
                                      , hl.City
                                      , nvl(hl.province,hl.state) state_or_province
                                      , hl.postal_code
                                      , hl.county
                                      , hl.country
                                      , hl.status_flag
                                      , ship_doa.header_id header_id
                                FROM
                                        hz_locations hl
                                      , hz_party_sites shpty_site
                                      , doo_order_addresses ship_doa
                                WHERE
                                        1 =1
                                        --          AND    ship_doa.header_id        = dhal.HEADER_ID
                                AND     ship_doa.address_use_type = 'SHIP_TO'
                                AND     ship_doa.fulfill_line_id IS NULL
                                AND     ship_doa.party_id      = shpty_site.party_id
                                AND     ship_doa.party_site_id = shpty_site.party_site_id
                                AND     shpty_site.location_id = hl.location_id )
                      , custom_codes AS
                        (
                                select
                                        *
                                from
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
                                                      , e.attribute_char6 product_class
                                                      , e.category_code
                                                      , row_number() over
                                                                          (
                                                                                  partition by e.organization_id
                                                                                        , e.inventory_item_id
                                                                                  order by e.creation_date
                                                                          )
                                                        rno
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
                                                and     e.attribute_char2        like 'US%'
                                                and     upper(e.attribute_char3) = upper('Harmonized Tariff Schedule') )
                                where
                                        1   =1
                                and     rno = 1 -- HTS code is same and dependent on item and destination country irrespective of source country. Pick first record
                        )
                      , MD_full_fill_PASS_THRU as
                        (
                                SELECT
                                        dfleb.attribute_char1 CENTURY_SO
                                      , dfleb.attribute_char2 PDC_CODE
                                      , dfleb.ATTRIBUTE_NUMBER1 DISCOUNT_AMOUNT
                                      , dfleb.fulfill_line_id
                                FROM
                                        doo_fulfill_lines_eff_b dfleb
                                WHERE
                                        1=1
                                AND     dfleb.context_code in('PASS_THRU')
                                --,
                        )
                        --	
                        --
                        select
                                dhal.ORDER_NUMBER
                              , dhal.ORDERED_DATE
                              , dhal.CUSTOMER_PO_NUMBER
                              , inv.organization_code
                              , egpi.item_number
                              , REPLACE(replace(egpi.description, CHR(10), ''), CHR(13), '') item_desc
                              , REPLACE(replace(egpi.description, CHR(10), ''), CHR(13), '')
                                ||      chr(10)
                                ||      'Prod Class: '
                                ||      hscode.product_class description
                                -- , REPLACE(replace(egpi.description, CHR(10), ''), CHR(13), '') || chr(10) ||  chr(10) || 'Prod Classification: ' || ora_hash(egpi.item_number) || chr(32) || sys_guid()  description
                              , dhal.ORDER_NUMBER
                                ||      '-'
                                ||      egpi.item_number H_BRK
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
                              , hscode.product_class product_class
                              , hscode.customs_code hs_code
                              , dfla.UNIT_SELLING_PRICE unit_value
                              , dfla.EXTENDED_AMOUNT total_value
                              , dhal.TRANSACTIONAL_CURRENCY_CODE currency
                              , shiploc.address1 ship2_addr1
                              , shiploc.address2 ship2_addr2
                              , shiploc.address3 ship2_addr3
                              , shiploc.address4 ship2_addr4
                              , shiploc.City ship2_city
                              , shiploc.state_or_province ship2_state
                              , shiploc.postal_code ship2_postal_code
                              , shiploc.county ship2_county
                              , shiploc.country ship2_country
                              , shiploc.SHIP_TO SHIP_TO
                              , mffpt.CENTURY_SO century_SO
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
                              , SHIP_TO shiploc
                              , MD_full_fill_PASS_THRU mffpt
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
                        and     dhal.header_id         = shiploc.header_id(       +)
                        and     dfla.fulfill_line_id   = mffpt.fulfill_line_id(   +)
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