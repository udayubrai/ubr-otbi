-- ============================================================
-- REPORT  : Shipments Sales Orders (order-management)
-- MODULE  : 02_order-to-cash / order-management
-- TABLES  : DOO_FULFILL_LINES_ALL, DOO_HEADERS_ALL, DOO_LINES_ALL, EGO_ITEM_EFF_B, EGP_SYSTEM_ITEMS, EGP_SYSTEM_ITEMS_VL, FND_TERRITORIES_TL, HR_ALL_ORGANIZATION_UNITS, HR_LOCATIONS, HR_OPERATING_UNITS, HZ_CUST_ACCT_SITES_ALL, HZ_CUST_SITE_USES_ALL, HZ_LOCATIONS, HZ_PARTIES, HZ_PARTY_SITES, RA_CUSTOMER_TRX_LINES_ALL, WSH_DELIVERY_ASSIGNMENTS, WSH_DELIVERY_DETAILS, WSH_NEW_DELIVERIES
-- PARAMS  : :P_DELIVERY_ID
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 718.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : shipments, sales-orders
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
    line_number,
    item_number,
    item_description,
    unit_selling_price    selling_price,
    delivery_id,
    ordered_qty           requested_quantity, -- + back_ord_qty 
    SUM(shipped_quantity) shipped_quantity,
    SUM(extended_amount)  extended_amount,
    item_coo,
    item_lang,
    bill_cnty_name,
    back_ord_qty
FROM
    (
        SELECT DISTINCT
            dfla.fulfill_line_id,
            wdd.delivery_detail_id,
            dla.display_line_number                        line_number,
            esi.item_number                                item_number,
            esi.description                                item_description,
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
            dla.ordered_qty,
            -- ================================================================
            nvl(((
                SELECT
                    SUM(shipped_quantity)
                FROM
                    wsh_delivery_details
                WHERE
                    delivery_detail_id = wdd.delivery_detail_id
            ) * dfla.unit_selling_price),
                dfla.extended_amount)                      extended_amount,
            ( dfla.ordered_qty * dfla.unit_selling_price ) extended_price,
            dha.header_id,
            dfla.unit_selling_price,
            (
                SELECT
                    SUM(shipped_quantity)
                FROM
                    wsh_delivery_details
                WHERE
                    delivery_detail_id = wdd.delivery_detail_id
            )                                              shipped_quantity,
            wnd.delivery_id,
            (
                SELECT
                    attribute_char8
                FROM
                    ego_item_eff_b
                WHERE
                        inventory_item_id = esi.inventory_item_id
                    AND ROWNUM = 1
            )                                              AS item_coo,
            (
                SELECT
                    attribute_char9
                FROM
                    ego_item_eff_b
                WHERE
                        inventory_item_id = esi.inventory_item_id
                    AND ROWNUM = 1
            )                                              AS item_lang,
            (
                SELECT DISTINCT
                    (
                        SELECT
                            territory_short_name
                        FROM
                            fnd_territories_tl
                        WHERE
                                territory_code = hzl.country
                            AND language = 'US'
                    )
                FROM
                    hz_cust_site_uses_all  hcsu,
                    doo_fulfill_lines_all  dfl,
                    hz_cust_acct_sites_all hcas,
                    hz_party_sites         hps,
                    hz_parties             hp,
                    hz_locations           hzl
                WHERE
                        hcsu.site_use_code = 'BILL_TO'
                    AND hcsu.site_use_id = dfl.bill_to_site_use_id
                    AND hcsu.cust_acct_site_id = hcas.cust_acct_site_id
                    AND hcas.party_site_id = hps.party_site_id
                    AND hps.party_id = hp.party_id
                    AND hps.location_id = hzl.location_id
                    AND dfl.source_order_number = wdd.sales_order_number
                    AND ROWNUM = 1
            )                                              bill_cnty_name,
            /*nvl((
                SELECT
                    requested_quantity
                FROM
                    wsh_delivery_details
                WHERE
                    released_status IN('B', 'R')
                    AND source_shipment_id = wdd.source_shipment_id
                    AND ROWNUM = 1
            ), 0)                                          back_ord_qty*/
            (
                CASE
                    WHEN wdd.released_status IN ( 'B', 'R' ) THEN
                        ( ( ( nvl(dla.ordered_qty, 0) ) - ( SUM(
                            CASE
                                WHEN wdd.released_status IN('B', 'R') THEN
                                    wdd.requested_quantity
                                ELSE 0
                            END
                        )
                                                              OVER(PARTITION BY(
                            CASE
                                WHEN wdd.released_status IN('B', 'R') THEN
                                    esi.inventory_item_id || dfla.source_order_number
                            END
                        )
                                                                   ORDER BY
                                                                       esi.inventory_item_id, dfla.source_order_number
                            ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
                                                              ) ) ) + wdd.requested_quantity )
                    ELSE
                        0 
                END
            )                                              
            back_ord_qty
        FROM
            doo_headers_all           dha,
            doo_lines_all             dla,
            doo_fulfill_lines_all     dfla,
            egp_system_items          esi,
            hr_operating_units        hou,
            hr_all_organization_units haou,
            hr_locations              lo,
            wsh_delivery_details      wdd,
            wsh_delivery_assignments  wda,
            wsh_new_deliveries        wnd
        WHERE
                1 = 1
            AND dha.status_code NOT IN ( 'DOO_REFERENCE', 'CANCELED' )
            AND dha.request_cancel_date IS NULL
            AND dha.order_type_code NOT IN ( 'Sales_Return' )
            AND dla.inventory_organization_id = esi.organization_id
            AND dla.inventory_item_id = esi.inventory_item_id
            AND dha.org_id = hou.organization_id
            AND hou.organization_id = haou.organization_id
            AND dla.object_version_number = (
                SELECT
                    MAX(dla1.object_version_number)
                FROM
                    doo_lines_all dla1
                WHERE
                    dla1.line_id = dla.line_id
            )
            AND haou.location_id = lo.location_id
            AND dha.header_id = dla.header_id
            AND dha.header_id = dfla.header_id
            AND dla.header_id = dfla.header_id
            AND dla.line_id = dfla.line_id
            AND ( dfla.fulfill_line_id = wdd.source_shipment_id
                  OR dfla.fulfill_line_id = wdd.ship_set_name )
            AND wdd.delivery_detail_id = wda.delivery_detail_id
            AND wda.delivery_id = wnd.delivery_id
            AND dfla.item_sub_type_code = 'STANDARD'
            --AND dfla.item_sub_type_code <> 'INCLUDED'
            AND esi.item_number <> 'Freight'
            -- AND wnd.delivery_id = 3010
        UNION
        SELECT DISTINCT
            dfla.fulfill_line_id,
            0                                                                     delivery_detail_id,
            dla.display_line_number                                               line_number,
            esi.item_number                                                       item_number,
            esi.description                                                       item_description,
            -- ================================================================
            --dfla.ordered_qty,
            dla.ordered_qty,
            -- ================================================================
            --( dfla.shipped_qty * dfla.unit_selling_price ) extended_amount,
            ( nvl(dfla.shipped_qty, dfla.ordered_qty) * dfla.unit_selling_price ) extended_amount,-- Added on 10-Dec-2025 By Ameenulla Khan as per #INC-7969
            ( dfla.ordered_qty * dfla.unit_selling_price )                        extended_price,
            dha.header_id,
            dfla.unit_selling_price,
            nvl(dfla.shipped_qty, 0)                                              shipped_quantity,
            TO_NUMBER(:p_delivery_id)                                             delivery_id,
            (
                SELECT
                    attribute_char8
                FROM
                    ego_item_eff_b
                WHERE
                        inventory_item_id = esi.inventory_item_id
                    AND ROWNUM = 1
            )                                                                     AS item_coo,
            (
                SELECT
                    attribute_char9
                FROM
                    ego_item_eff_b
                WHERE
                        inventory_item_id = esi.inventory_item_id
                    AND ROWNUM = 1
            )                                                                     AS item_lang,
            (
                SELECT DISTINCT
                    (
                        SELECT
                            territory_short_name
                        FROM
                            fnd_territories_tl
                        WHERE
                                territory_code = hzl.country
                            AND language = 'US'
                    )
                FROM
                    hz_cust_site_uses_all  hcsu,
                    doo_fulfill_lines_all  dfl,
                    hz_cust_acct_sites_all hcas,
                    hz_party_sites         hps,
                    hz_parties             hp,
                    hz_locations           hzl
                WHERE
                        hcsu.site_use_code = 'BILL_TO'
                    AND hcsu.site_use_id = dfl.bill_to_site_use_id
                    AND hcsu.cust_acct_site_id = hcas.cust_acct_site_id
                    AND hcas.party_site_id = hps.party_site_id
                    AND hps.party_id = hp.party_id
                    AND hps.location_id = hzl.location_id
                    AND dfl.source_order_number = dha.order_number
                    --AND dfl.source_order_number = wdd.sales_order_number
                    AND ROWNUM = 1
            )                                                                     bill_cnty_name,
            --nvl((
            --    SELECT
            --        requested_quantity
            --    FROM
            --        wsh_delivery_details
            --    WHERE
            --        released_status IN('B', 'R')
            --        AND source_shipment_id = wdd.source_shipment_id
            --        AND ROWNUM = 1
            --), 0) 
            0                                                                     back_ord_qty
        FROM
            doo_headers_all           dha,
            doo_lines_all             dla,
            doo_fulfill_lines_all     dfla,
            egp_system_items          esi,
            hr_operating_units        hou,
            hr_all_organization_units haou,
            hr_locations              lo
            --wsh_delivery_details      wdd,
            --wsh_delivery_assignments  wda,
            --wsh_new_deliveries        wnd
        WHERE
                1 = 1
            AND dha.status_code NOT IN ( 'DOO_REFERENCE', 'CANCELED' )
            AND dha.request_cancel_date IS NULL
            AND dha.order_type_code NOT IN ( 'Sales_Return' )
            AND dla.inventory_organization_id = esi.organization_id
            AND dla.inventory_item_id = esi.inventory_item_id
            AND dha.org_id = hou.organization_id
            AND hou.organization_id = haou.organization_id
            AND dla.object_version_number = (
                SELECT
                    MAX(dla1.object_version_number)
                FROM
                    doo_lines_all dla1
                WHERE
                    dla1.line_id = dla.line_id
            )
            AND haou.location_id = lo.location_id
            AND dha.header_id = dla.header_id
            AND dha.header_id = dfla.header_id
            --AND dha.header_id = dfla.header_id
            AND dla.header_id = dfla.header_id
            AND dla.line_id = dfla.line_id
            --AND dfla.fulfill_line_id = wdd.source_shipment_id
            --AND wdd.delivery_detail_id = wda.delivery_detail_id
            --AND wda.delivery_id = wnd.delivery_id
            AND dfla.item_sub_type_code <> 'INCLUDED'
            AND esi.item_number <> 'Freight'
            AND dfla.fulfill_line_id IN (
                SELECT DISTINCT
                    b.interface_line_attribute5
                FROM
                    ra_customer_trx_lines_all a, ra_customer_trx_lines_all b, egp_system_items_vl       eitem
                WHERE
                        a.customer_trx_id = b.customer_trx_id
                    AND eitem.inventory_item_id = b.inventory_item_id
                    AND eitem.item_number <> 'Freight'
                    --AND a.interface_line_attribute7 = :p_delivery_id
                    AND nvl(a.attribute1, a.interface_line_attribute7) = :p_delivery_id -- Added by Ameenulla Khan on 28-Mar-2025 as per PGL-1497
                    AND eitem.item_number LIKE 'AC%'
            )
            --AND wnd.delivery_id = 176147
            --and dha.order_number='503274'
        ORDER BY
            2
    )
GROUP BY
    line_number,
    item_number,
    item_description,
    ordered_qty,
    unit_selling_price,
    delivery_id,
    item_coo,
    item_lang,
    bill_cnty_name,
    back_ord_qty
UNION
--  Kit Items Query
SELECT
    line_number,
    item_number,
    item_description,
    unit_selling_price    selling_price,
    delivery_id,
    req_quantity          requested_quantity,
    SUM(shipped_quantity) shipped_quantity,
    SUM(extended_amount)  extended_amount,
    item_coo,
    item_lang,
    bill_cnty_name,
    back_ord_qty
FROM
    (
        SELECT
            line_number,
            item_number,
            item_description,
            unit_selling_price,
            delivery_id,
            ordered_qty --+ back_ord_qty 
             req_quantity,
            shipped_quantity,
            extended_amount,
            item_coo,
            item_lang,
            bill_cnty_name,
            back_ord_qty
        FROM
            (
                SELECT DISTINCT
                    dfla.fulfill_line_id,
                    wdd.delivery_detail_id,
                    dla.display_line_number                            line_number,
                    esi.item_number                                    item_number,
                    esi.description                                    item_description,
                    -- ================================================================
                    --dfla.ordered_qty,
                    dla.ordered_qty,
                    -- ================================================================
                    --nvl(((
                    --    SELECT
                    --        SUM(shipped_quantity)
                    --    FROM
                    --        wsh_delivery_details
                    --    WHERE
                    --        delivery_detail_id = wdd.delivery_detail_id
                    --) * dfla.unit_selling_price), dfla.extended_amount) 
                    -- =================================================================
                    -- Added as per #INC-8493 on 03-Mar-2026
                    --( dfla.shipped_qty * dfla.unit_selling_price ) extended_amount,
                    --dfla.shipped_qty                               shipped_quantity,
                    ( wdd.shipped_quantity * dfla.unit_selling_price ) extended_amount,
                    wdd.shipped_quantity                               shipped_quantity,
                    -- =================================================================
                    ( dfla.ordered_qty * dfla.unit_selling_price )     extended_price,
                    dha.header_id,
                    dfla.unit_selling_price,
                    --(
                    --    SELECT
                    --        SUM(shipped_quantity)
                    --    FROM
                    --        wsh_delivery_details
                    --   WHERE
                    --        delivery_detail_id = wdd.delivery_detail_id
                    --)                                                   
                    wnd.delivery_id,
                    (
                        SELECT
                            attribute_char8
                        FROM
                            ego_item_eff_b
                        WHERE
                                inventory_item_id = esi.inventory_item_id
                            AND ROWNUM = 1
                    )                                                  AS item_coo,
                    (
                        SELECT
                            attribute_char9
                        FROM
                            ego_item_eff_b
                        WHERE
                                inventory_item_id = esi.inventory_item_id
                            AND ROWNUM = 1
                    )                                                  AS item_lang,
                    (
                        SELECT DISTINCT
                            (
                                SELECT
                                    territory_short_name
                                FROM
                                    fnd_territories_tl
                                WHERE
                                        territory_code = hzl.country
                                    AND language = 'US'
                            )
                        FROM
                            hz_cust_site_uses_all  hcsu,
                            doo_fulfill_lines_all  dfl,
                            hz_cust_acct_sites_all hcas,
                            hz_party_sites         hps,
                            hz_parties             hp,
                            hz_locations           hzl
                        WHERE
                                hcsu.site_use_code = 'BILL_TO'
                            AND hcsu.site_use_id = dfl.bill_to_site_use_id
                            AND hcsu.cust_acct_site_id = hcas.cust_acct_site_id
                            AND hcas.party_site_id = hps.party_site_id
                            AND hps.party_id = hp.party_id
                            AND hps.location_id = hzl.location_id
                            AND dfl.source_order_number = wdd.sales_order_number
                            AND ROWNUM = 1
                    )                                                  bill_cnty_name,
                    nvl((
                        SELECT
                            requested_quantity
                        FROM
                            wsh_delivery_details
                        WHERE
                            released_status IN('B', 'R')
                            AND source_shipment_id = wdd.source_shipment_id
                            AND ROWNUM = 1
                    ), 0)                                              back_ord_qty
                FROM
                    doo_headers_all           dha,
                    doo_lines_all             dla,
                    doo_fulfill_lines_all     dfla,
                    egp_system_items          esi,
                    hr_operating_units        hou,
                    hr_all_organization_units haou,
                    hr_locations              lo,
                    wsh_delivery_details      wdd,
                    wsh_delivery_assignments  wda,
                    wsh_new_deliveries        wnd
                WHERE
                        1 = 1
                    AND dha.status_code NOT IN ( 'DOO_REFERENCE', 'CANCELED' )
                    AND dha.request_cancel_date IS NULL
                    AND dha.order_type_code NOT IN ( 'Sales_Return' )
                    AND dla.inventory_organization_id = esi.organization_id
                    AND dla.inventory_item_id = esi.inventory_item_id
                    AND dha.org_id = hou.organization_id
                    AND hou.organization_id = haou.organization_id
                    AND dla.object_version_number = (
                        SELECT
                            MAX(dla1.object_version_number)
                        FROM
                            doo_lines_all dla1
                        WHERE
                            dla1.line_id = dla.line_id
                    )
                    AND haou.location_id = lo.location_id
                    AND dha.header_id = dla.header_id
                    AND dha.header_id = dfla.header_id
                    --AND dha.header_id = dfla.header_id
                    AND dla.header_id = dfla.header_id
                    AND dla.line_id = dfla.line_id
                    AND ( dfla.fulfill_line_id = wdd.source_shipment_id
                          OR dfla.fulfill_line_id = wdd.ship_set_name )
                    AND wdd.delivery_detail_id = wda.delivery_detail_id
                    AND wda.delivery_id = wnd.delivery_id
					--AND dfla.item_sub_type_code = 'KIT-SMC'
                    AND dfla.item_sub_type_code LIKE 'KIT%' -- Added on 11-Dec-2025 By Ameenulla Khan as per #INC-7969
                    --AND dfla.item_sub_type_code <> 'INCLUDED'
                    AND esi.item_number <> 'Freight'
                    --AND wnd.delivery_id = 145346
                ORDER BY
                    2
            )
        GROUP BY
            line_number,
            item_number,
            item_description,
            unit_selling_price,
            delivery_id,
            ordered_qty, --+ back_ord_qty,
            shipped_quantity,
            extended_amount,
            item_coo,
            item_lang,
            bill_cnty_name,
            back_ord_qty
    )
GROUP BY
    line_number,
    item_number,
    item_description,
    unit_selling_price,
    delivery_id,
    req_quantity,
    item_coo,
    item_lang,
    bill_cnty_name,
    back_ord_qty
ORDER BY
    2