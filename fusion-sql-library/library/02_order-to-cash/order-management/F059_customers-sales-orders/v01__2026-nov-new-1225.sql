-- ============================================================
-- REPORT  : Sales Orders Customers (order-management)
-- MODULE  : 02_order-to-cash / order-management
-- TABLES  : DOO_FULFILL_LINES_ALL, DOO_HEADERS_ALL, DOO_LINES_ALL, DOO_ORDER_ADDRESSES, EGO_ITEM_EFF_B, EGP_SYSTEM_ITEMS_VL, FND_VS_VALUE_SETS, FND_VS_VALUES_VL, HZ_CUST_ACCOUNTS, HZ_CUST_ACCT_SITES_ALL, HZ_CUST_SITE_USES_ALL, HZ_LOCATIONS, HZ_PARTIES, HZ_PARTY_SITES, INV_ORG_PARAMETERS
-- PARAMS  : :P_CORP_CUSTOMER, :P_INV_ORG, :P_SALES_CHANNEL, :P_SHIPPED_DATE_FROM, :P_SHIPPED_DATE_TO
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 1225.sql (last saved 2026-11-25)
-- FAMILY  : F059 (variant)
-- TAGS    : sales-orders, customers
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
/*
**************************************************************************
ReportName/DataModelName:Customer Order Efficiency – Order Profile Report /Customer Order Efficiency – Order Profile DM
DataSetName: DM
Purpose: Customer Order Efficiency – Order Profile Report
************************************************************************
Change History:
************************************************************************
** Ver   Date           Author              Description
** --   --------       -------           -------------------------------
** 1    25/06/26        Satyanarayana        Initial Version 1.0
** 2	14/07/26		Uday				 All the calculation has beeen modified, validated and excel has been attach to FDD
** 2	14/07/26		Uday				 SPLIT_FROM_FLINE_ID to avoid split lines
**************************************************************************
*/
WITH shiptoaddress AS
     (
            SELECT
                   header_id
                 , party_site_id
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
            JOIN   fnd_vs_values_vl fvvb
            ON     fvs.value_set_id = fvvb.value_set_id
            AND    fvs.value_set_code IN ( 'REGION'
                                         , 'SALES_CHANNEL'
                                         , 'CORPORATE_CUSTOMER' ) )
   , shipto AS
     (
               SELECT
                         ship_site.party_site_id
                       , ship_party.party_name AS ship_to_customer
                       , hca.account_number
                       , ship_party.party_number
                       , hcsu.site_use_id
                       , hcsu.cust_acct_site_id
                       , ship_site.party_site_name   AS ship_to_site_name
                       , ship_site.party_site_number AS ship_to_site_number
                       , ship_loc.address1           AS ship_to_address1
                       , ship_loc.address2           AS ship_to_address2
                       , ship_loc.address3           AS ship_to_address3
                       , ship_loc.city               AS ship_to_city
                       , ship_loc.state              AS ship_to_state
                       , ship_loc.postal_code        AS ship_to_postal_code
                       , ship_loc.country            AS ship_to_country
                       , hcsu.attribute3             AS region
                       , hcsu.attribute16            AS sales_channel_code
                       , hcsu.attribute_number2      corp_customer
                       , region.value_description    region_name
                       , sc.value_description        sales_channel
                       , cc.value_description        corp_cust_name
                       , hcsu.attribute3
                         ||' - '
                         ||region.value_description region_code_name
                       , hcsu.attribute16
                         ||' - '
                         ||sc.value_description sales_channel_code_name
                       , hcsu.attribute_number2
                         ||' - '
                         ||cc.value_description corp_cust_code_name
               FROM      hz_party_sites         ship_site
               JOIN      hz_parties ship_party
               ON        ship_party.party_id = ship_site.party_id
               JOIN      hz_cust_accounts hca
               ON        ship_party.party_id = hca.party_id
               LEFT JOIN hz_locations ship_loc
               ON        ship_loc.location_id = ship_site.location_id
               JOIN      hz_cust_acct_sites_all hcas
               ON        hca.cust_account_id = hcas.cust_account_id
               AND       hcas.party_site_id  = ship_site.party_site_id
               JOIN      hz_cust_site_uses_all hcsu
               ON        hcsu.cust_acct_site_id = hcas.cust_acct_site_id
               AND       hcsu.site_use_code     = 'SHIP_TO'
               LEFT JOIN valueset region
               ON        nvl(hcsu.attribute3, 'NA') = region.flex_value
               AND       region.value_set_code      = 'REGION'
               LEFT JOIN valueset sc
               ON        nvl(hcsu.attribute16, 'NA') = sc.flex_value
               AND       sc.value_set_code           = 'SALES_CHANNEL'
               LEFT JOIN valueset cc
               ON        nvl(hcsu.attribute_number2, 0) = cc.flex_value
               AND       cc.value_set_code              = 'CORPORATE_CUSTOMER' )
   , item_eff AS
     (
            SELECT
                   organization_id
                 , inventory_item_id
                 , nvl(attribute_number1, 0) AS tie
                 , nvl(attribute_number2, 0) AS high_val
            FROM   ego_item_eff_b
            WHERE  context_code = 'PalletConfiguration' )
   , base_data AS
     (
               SELECT
                         doh.header_id
                       , doh.source_order_number       AS order_number
                       , doh.SOURCE_DOCUMENT_TYPE_CODE AS DOC_Type
                       , dol.line_id
                       , dol.line_number
                       , dfl.fulfill_line_number
                       , DFL.SPLIT_FROM_FLINE_ID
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
                       , item.item_number      AS item_number
                       , item.description      AS item_name
                       , dol.ordered_qty       AS ordered_qty
                       , dol.CANCELED_QTY      AS CANCELED_QTY
                       , dfl.shipped_qty       AS shipped_qty
                       , dfl.actual_ship_date  AS actual_ship_date
                       , dfl.ORDERED_UOM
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
               FROM      doo_headers_all doh
               JOIN      doo_lines_all dol
               ON        dol.header_id      = doh.header_id
               AND       doh.submitted_flag = 'Y'
               AND       doh.SOURCE_DOCUMENT_TYPE_CODE is NULL
                         --AND       dol.actual_ship_date is not null
               JOIN      doo_fulfill_lines_all dfl
               ON        dfl.header_id = doh.header_id
               AND       dfl.line_id   = dol.line_id
                         -- AND       DFL.SPLIT_FROM_FLINE_ID is NULL
               LEFT JOIN shiptoaddress
               ON        doh.header_id = shiptoaddress.header_id
               LEFT JOIN shipto st
               ON        shiptoaddress.party_site_id = st.party_site_id
               LEFT JOIN inv_org_parameters inv
               ON        inv.organization_id = dfl.fulfill_org_id
               LEFT JOIN egp_system_items_vl item
               ON        item.inventory_item_id = dfl.inventory_item_id
               AND       item.organization_id   = dfl.fulfill_org_id
               LEFT JOIN item_eff ie
               ON        ie.inventory_item_id    = dfl.inventory_item_id
               AND       ie.organization_id      = dfl.inventory_organization_id
               WHERE     nvl(dfl.ordered_qty, 0) <> 0 )
   , agg_data AS
     (
            SELECT
                   bd.*
                 , SUM(nvl(bd.ordered_qty, 0)) OVER
                                                    (
                                                      PARTITION BY bd.order_number
                                                      , bd.warehouse
                                                      , bd.item_number
                                                      , bd.ship_to_site_number
                                                      , bd.actual_ship_date
                                                    )
                   AS sum_of_ordered_qty
                 , SUM(nvl(bd.CANCELED_QTY, 0)) OVER
                                                     (
                                                       PARTITION BY bd.order_number
                                                       , bd.warehouse
                                                       , bd.item_number
                                                       , bd.ship_to_site_number
                                                       , bd.actual_ship_date
                                                     )
                   AS sum_of_CANCELED_QTY
                 , SUM(nvl(bd.ordered_qty, 0)) OVER
                                                    (
                                                      PARTITION BY bd.order_number
                                                      , bd.warehouse
                                                      , bd.item_number
                                                      , bd.ship_to_site_number
                                                      , bd.actual_ship_date
                                                    )
                   + SUM(nvl(bd.CANCELED_QTY, 0)) OVER
                                                       (
                                                         PARTITION BY bd.order_number
                                                         , bd.warehouse
                                                         , bd.item_number
                                                         , bd.ship_to_site_number
                                                         , bd.actual_ship_date
                                                       )
                             total_ordered_qty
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
       , ad.CANCELED_QTY
       , ad.actual_ship_date
       , ad.tie
       , ad.high_val
       , ad.sum_of_ordered_qty
       , ad.total_ordered_qty
       , AD.DOC_Type
       , region
       , sales_channel_code
       , corp_customer
       , region_name
       , sales_channel
       , corp_cust_name
       , region_code_name
       , sales_channel_code_name
       , corp_cust_code_name
       , ad.organization_id
       , (ad.tie * ad.high_val) high_tie
         , trunc(ad.sum_of_ordered_qty /nullif((ad.tie * ad.high_val),0))*(ad.tie * ad.high_val) AS pallet_qty_CLP
       ,
         Case
         when
           ad.ORDERED_UOM = 'PL'
         THEN
           ad.total_ordered_qty
         ELSE
           trunc((ad.total_ordered_qty) /(nullif((ad.tie * ad.high_val),0)))
         END AS pallet_qty
         ------
         , trunc(MOD(ad.sum_of_ordered_qty, nullif(ad.tie * ad.high_val, 0))/nullif(ad.tie,0))*ad.tie AS layer_qty_CLP
       ,
         Case
         when
           ad.ORDERED_UOM = 'PL'
         THEN
           0
         else
           trunc(MOD((ad.total_ordered_qty), nullif(ad.tie * ad.high_val, 0))/nullif(ad.tie,0))
         end AS layer_qty
		 ------
		, MOD( MOD(ad.sum_of_ordered_qty, nullif(ad.tie * ad.high_val, 0)), nullif(ad.tie, 0)) case_pick_qty_CLP
         ----
       ,
         Case
         when
           ad.ORDERED_UOM = 'PL'
         THEN
           0
         else
           MOD( MOD((ad.total_ordered_qty), nullif(ad.tie * ad.high_val, 0)), nullif(ad.tie, 0))
         end AS case_pick_qty
         --------
       ,
         Case
         when
           ad.ORDERED_UOM = 'PL'
         THEN
           100
         else
           round((trunc(ad.total_ordered_qty / nullif((ad.tie * ad.high_val), 0)) *(ad.tie * ad.high_val)) / nullif(ad.total_ordered_qty, 0 ) * 100, 2)
         END AS pct_full_pallets
         -----
       ,
         Case
         when
           ad.ORDERED_UOM = 'PL'
         THEN
           0
         else
           round(trunc(MOD(ad.total_ordered_qty, nullif(ad.tie * ad.high_val, 0))/nullif(ad.tie,0))*ad.tie/ nullif(ad.total_ordered_qty, 0) * 100, 2)
         end AS pct_full_layers
         -------
       ,
         Case
         when
           ad.ORDERED_UOM = 'PL'
         THEN
           0
         else
           round(MOD( MOD(ad.total_ordered_qty, nullif(ad.tie * ad.high_val, 0)), nullif(ad.tie, 0)) / nullif(ad.total_ordered_qty, 0) * 100, 2)
         end AS pct_case_pick
         -------
FROM     agg_data ad
WHERE    1 = 1
AND      ad.SPLIT_FROM_FLINE_ID is null
         --AND ad.item_number is null
AND      (
           ad.organization_id IN (:p_inv_org)
           OR COALESCE (:p_inv_org,NULL) IS NULL )
AND      (
           ad.corp_customer IN (:p_corp_customer)
           OR COALESCE (:p_corp_customer,NULL) IS NULL )
AND      (
           ad.sales_channel_code IN (:p_sales_channel)
           OR COALESCE (:p_sales_channel,NULL) IS NULL )
AND      (
           (
             :p_shipped_date_from IS NULL
             AND :p_shipped_date_to IS NULL )
           OR trunc(ad.actual_ship_date) BETWEEN nvl(:p_shipped_date_from, trunc(ad.actual_ship_date)) AND nvl(:p_shipped_date_to, trunc(ad.actual_ship_date)) )
         -- AND      ad.order_number='3775921'
ORDER BY ad.sales_channel
       , ad.corp_cust_name
	   , ad.order_number
       , ad.item_number
       , ad.ship_to_customer_name