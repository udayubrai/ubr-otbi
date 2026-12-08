-- ============================================================
-- REPORT  : Sales Orders Customers (order-management)
-- MODULE  : 02_order-to-cash / order-management
-- TABLES  : DOO_FULFILL_LINES_ALL, DOO_HEADERS_ALL, DOO_LINES_ALL, DOO_ORDER_ADDRESSES, EGO_ITEM_EFF_B, EGP_SYSTEM_ITEMS_VL, FND_VS_VALUE_SETS, FND_VS_VALUES_VL, HZ_CUST_ACCOUNTS, HZ_CUST_ACCT_SITES_ALL, HZ_CUST_SITE_USES_ALL, HZ_LOCATIONS, HZ_PARTIES, HZ_PARTY_SITES, INV_ORG_PARAMETERS
-- PARAMS  : :P_CORP_CUSTOMER, :P_INV_ORG, :P_SALES_CHANNEL, :P_SHIPPED_DATE_FROM, :P_SHIPPED_DATE_TO
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 889.sql (last saved 2026-11-25)
-- FAMILY  : F059 (variant)
-- TAGS    : sales-orders, customers
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
WITH shiptoaddress AS
     (
            SELECT
                   doa.header_id
                 , doa.party_site_id
            FROM   doo_order_addresses doa
            WHERE  doa.address_use_type = 'SHIP_TO' )
   , valueset AS
     (
            SELECT
                   fvs.value_set_code
                 , fvs.value_set_identifier
                 , fvs.description AS value_set_description
                 , fvs.validation_type
                 , fvvb.value AS flex_value
                 , fvvb.value_id
                 , fvvb.description AS value_description
                 , fvvb.enabled_flag
                 , fvvb.start_date_active
                 , fvvb.end_date_active
            FROM   fnd_vs_value_sets fvs
                 , fnd_vs_values_vl fvvb
            WHERE  fvs.value_set_id = fvvb.value_set_id
            AND    fvs.value_set_code IN ('REGION'
                                        , 'SALES_CHANNEL'
                                        , 'CORPORATE_CUSTOMER') )
   , shipto AS
     (
            SELECT
                   ship_site.party_site_id
                 , ship_party.party_name AS ship_to_customer
                 , hca.account_number
                 , ship_party.party_number
                 , hcsu.site_use_id
                 , hcsu.cust_acct_site_id
                 , ship_site.party_site_name AS ship_to_site_name
                 , ship_site.party_site_number AS ship_to_site_number
                 , ship_loc.address1 AS ship_to_address1
                 , ship_loc.address2 AS ship_to_address2
                 , ship_loc.address3 AS ship_to_address3
                 , ship_loc.city AS ship_to_city
                 , ship_loc.state AS ship_to_state
                 , ship_loc.postal_code AS ship_to_postal_code
                 , ship_loc.country AS ship_to_country
                 , hcsu.attribute3 AS region
                 , hcsu.attribute16 AS sales_channel_code
                 , hcsu.attribute_number2 AS corp_customer
                 , region.value_description AS region_name
                 , sc.value_description AS sales_channel
                 , cc.value_description AS corp_cust_name
                 , hcsu.attribute3
                   ||' - '
                   ||region.value_description AS region_code_name
                 , hcsu.attribute16
                   ||' - '
                   ||sc.value_description AS sales_channel_code_name
                 , hcsu.attribute_number2
                   ||' - '
                   ||cc.value_description AS corp_cust_code_name
            FROM   hz_party_sites ship_site
                 , hz_parties ship_party
                 , hz_cust_accounts hca
                 , hz_locations ship_loc
                 , hz_cust_acct_sites_all hcas
                 , hz_cust_site_uses_all hcsu
                 , valueset region
                 , valueset sc
                 , valueset cc
            WHERE  ship_party.party_id = ship_site.party_id
            AND    ship_party.party_id = hca.party_id
            AND      ship_site.location_id = ship_loc.location_id (+)
            AND    hca.cust_account_id = hcas.cust_account_id
            AND    hcas.party_site_id = ship_site.party_site_id
            AND    hcsu.cust_acct_site_id = hcas.cust_acct_site_id
            AND    hcsu.site_use_code = 'SHIP_TO'
            AND    NVL(hcsu.attribute3, 'NA') = region.flex_value (+)
            AND    region.value_set_code (+) = 'REGION'
            AND    NVL(hcsu.attribute16, 'NA') = sc.flex_value (+)
            AND    sc.value_set_code (+) = 'SALES_CHANNEL'
            AND    NVL(hcsu.attribute_number2, 0) = cc.flex_value (+)
            AND    cc.value_set_code (+) = 'CORPORATE_CUSTOMER' )
   , item_eff AS
     (
            SELECT
                   organization_id
                 , inventory_item_id
                 , NVL(attribute_number1, 0) AS tie
                 , NVL(attribute_number2, 0) AS high_val
            FROM   ego_item_eff_b
            WHERE  context_code = 'PalletConfiguration' )
   , base_data AS
     (
            SELECT
                   doh.header_id
                 , doh.source_order_number AS order_number
                 , dol.line_id
                 , dol.line_number
                 , dfl.fulfill_line_number
                 , st.account_number
                 , st.party_number
                 , st.ship_to_customer
                 , st.ship_to_site_name AS ship_to_customer_name
                 , st.ship_to_site_number
                 , st.ship_to_address1
                 , st.ship_to_address2
                 , st.ship_to_address3
                 , st.ship_to_city
                 , st.ship_to_state
                 , st.ship_to_postal_code
                 , st.ship_to_country
                 , inv.organization_code AS warehouse
                 , item.item_number AS item_number
                 , item.description AS item_name
                 , dol.ordered_qty AS ordered_qty
                 , dfl.shipped_qty AS shipped_qty
                 , dol.actual_ship_date AS actual_ship_date
                 , ie.tie
                 , ie.high_val
                 , st.cust_acct_site_id
                 , st.site_use_id
                 , inv.organization_id
                 , st.region
                 , st.sales_channel_code
                 , st.corp_customer
                 , st.region_name
                 , st.sales_channel
                 , st.corp_cust_name
                 , st.region_code_name
                 , st.sales_channel_code_name
                 , st.corp_cust_code_name
            FROM   doo_headers_all doh
                 , doo_lines_all dol
                 , doo_fulfill_lines_all dfl
                 , shiptoaddress
                 , shipto st
                 , inv_org_parameters inv
                 , egp_system_items_vl item
                 , item_eff ie
            WHERE  dol.header_id = doh.header_id
            AND    doh.submitted_flag = 'Y'
            AND    dfl.header_id = doh.header_id
            AND    dfl.line_id = dol.line_id
            AND    doh.header_id = shiptoaddress.header_id (+)
            AND    shiptoaddress.party_site_id = st.party_site_id (+)
            AND    dfl.inventory_organization_id = inv.organization_id (+)
            AND    dfl.inventory_item_id = item.inventory_item_id (+)
            AND    dfl.inventory_organization_id = item.organization_id (+)
            AND    dfl.inventory_item_id = ie.inventory_item_id (+)
            AND    dfl.inventory_organization_id = ie.organization_id (+)
            AND    NVL(dfl.shipped_qty, 0) <> 0 )
   , agg_data AS
     (
            SELECT
                   bd.*
                 , SUM(NVL(bd.shipped_qty, 0)) OVER
                                                    (
                                                      PARTITION BY bd.order_number
                                                      , bd.warehouse
                                                      , bd.item_number
                                                      , bd.ship_to_site_number
                                                      , bd.actual_ship_date
                                                    )
                   AS sum_of_shipped_qty
            FROM   base_data bd )
SELECT
         ad.order_number
       , ad.line_number
       , ad.fulfill_line_number
       , ad.account_number
       , ad.party_number
       , ad.ship_to_customer
       , ad.ship_to_customer_name
       , ad.ship_to_site_number
       , ad.ship_to_address1
       , ad.ship_to_address2
       , ad.ship_to_address3
       , ad.ship_to_city
       , ad.ship_to_state
       , ad.ship_to_postal_code
       , ad.ship_to_country
       , ad.warehouse
       , ad.item_number
       , ad.item_name
       , ad.ordered_qty
       , ad.shipped_qty
       , ad.actual_ship_date
       , ad.tie
       , ad.high_val
       , ad.sum_of_shipped_qty
       , ad.region
       , ad.sales_channel_code
       , ad.corp_customer
       , ad.region_name
       , ad.sales_channel
       , ad.corp_cust_name
       , ad.region_code_name
       , ad.sales_channel_code_name
       , ad.corp_cust_code_name
       , TRUNC(ad.sum_of_shipped_qty / NULLIF((ad.tie * ad.high_val), 0)) * (ad.tie * ad.high_val) AS pallet_qty
       , TRUNC(MOD(TRUNC(ad.sum_of_shipped_qty / NULLIF((ad.tie * ad.high_val), 0)) * (ad.tie * ad.high_val), NULLIF(ad.tie, 0))) * ad.tie AS layer_qty
       , MOD(MOD(TRUNC(ad.sum_of_shipped_qty / NULLIF((ad.tie * ad.high_val), 0)) * (ad.tie * ad.high_val), NULLIF(ad.tie, 0)), NULLIF(ad.tie, 0)) AS case_pick_qty
       , ROUND((TRUNC(ad.sum_of_shipped_qty / NULLIF((ad.tie * ad.high_val), 0)) * (ad.tie * ad.high_val)) / NULLIF(ad.sum_of_shipped_qty, 0) * 100, 2) AS pct_full_pallets
       , ROUND((TRUNC(MOD(TRUNC(ad.sum_of_shipped_qty / NULLIF((ad.tie * ad.high_val), 0)) * (ad.tie * ad.high_val), NULLIF(ad.tie, 0))) * ad.tie) / NULLIF(ad.sum_of_shipped_qty, 0) * 100, 2) AS pct_full_layers
       , ROUND((MOD(MOD(TRUNC(ad.sum_of_shipped_qty / NULLIF((ad.tie * ad.high_val), 0)) * (ad.tie * ad.high_val), NULLIF(ad.tie, 0)), NULLIF(ad.tie, 0))) / NULLIF(ad.sum_of_shipped_qty, 0) * 100, 2) AS pct_case_pick
FROM     agg_data ad
WHERE    1 = 1
AND      (
           organization_id IN (:p_inv_org)
           OR COALESCE(:p_inv_org, NULL) IS NULL )
AND      (
           :p_corp_customer IS NULL
           OR ad.corp_customer IN (:p_corp_customer) )
AND      (
           :p_sales_channel IS NULL
           OR ad.sales_channel_code IN (:p_sales_channel) )
AND      (
           (
             :p_shipped_date_from IS NULL
             AND :p_shipped_date_to IS NULL )
           OR TRUNC(ad.actual_ship_date) BETWEEN NVL(:p_shipped_date_from, TRUNC(ad.actual_ship_date)) AND NVL(:p_shipped_date_to, TRUNC(ad.actual_ship_date)) )
ORDER BY ad.order_number
       , ad.line_number
       , ad.fulfill_line_number;