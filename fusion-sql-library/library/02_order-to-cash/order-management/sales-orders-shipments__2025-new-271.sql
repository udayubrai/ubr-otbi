-- ============================================================
-- REPORT  : Sales Orders Shipments (order-management)
-- MODULE  : 02_order-to-cash / order-management
-- TABLES  : DOO_FULFILL_LINES_ALL, DOO_HEADERS_ALL, EGP_CATEGORIES_TL, EGP_CATEGORY_SETS_TL, EGP_ITEM_CAT_ASSIGNMENTS, EGP_SYSTEM_ITEMS_B, FND_TERRITORIES_VL, HR_ORGANIZATION_UNITS_F_TL, HZ_CUST_ACCOUNTS, HZ_CUST_ACCT_SITES_ALL, HZ_CUST_SITE_USES_ALL, HZ_LOCATIONS, HZ_PARTIES, HZ_PARTY_SITES, OKC_K_HEADERS_ALL_B, OKC_K_LINES_B, WSH_DELIVERY_DETAILS
-- PARAMS  : :P_CUSTOMER_CATEGORY, :P_END_DATE, :P_ITEM_NUMBER, :P_ORDER_NUMBER, :P_START_DATE
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2025/new 271@2025-01-23_210337 (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : sales-orders, shipments
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
  shipment_month
  , currency_code
  , item_number
  , customer_number
  , customer_name
  , order_number
  , country_name
  , sales_channel_code
  , unit_selling_price
  ,
  --shipped_qty,
  shipped_qty_mt
  , price_in_mt
  , (price_in_mt  * shipped_qty_mt) sales_value
  , ((price_in_mt * shipped_qty_mt)/shipped_qty_mt/20*3.75) CF_price
  , freight_charges_sa
  , (((price_in_mt * shipped_qty_mt)/shipped_qty_mt/20*3.75) - ((freight_charges_sa * 3.75) / 20)) ex_work_price
  , gross_premium
  ,
  --(gross_premium - (freight_charges * 20)/3.75) net_premium,
  (freight_charges_sa * 3.75) / 20 freight_charges
  , (gross_premium    - freight_charges_sa) net_premium
  , ny_estimated
  , (shipped_qty_mt * (gross_premium - freight_charges_sa)) net_prem_value
  , sector
  , (ny_estimated       * shipped_qty_mt) ny_value
  , (freight_charges_sa * shipped_qty_mt * 3.75) freight_value
  , (price_in_mt        - gross_premium) london_level
  , ((((price_in_mt     * shipped_qty_mt)/shipped_qty_mt/20*3.75) - freight_charges_sa)* shipped_qty_mt * 20) ex_work_sales
  , item_catalog
  , region
  , ((price_in_mt - gross_premium) * shipped_qty_mt) london_value
  , ((price_in_mt - (NY_estimated* 22.0462))) gross_prem_over_ny
  , ((price_in_mt - (NY_estimated * 22.0462)* shipped_qty_mt)) gross_prem_value_over_ny
  , country_code
  ,
  /*party_site_id,
  location_id,
  id,
  org_id,
  business_unit_name,
  bill_to_site_use_id,*/
  inventory_item_id
  , shipped_qty
FROM
  (
    SELECT
      shipment_month
      , currency_code
      , item_number
      , customer_number
      , customer_name
      , order_number
      , country_name
      , sum(shipped_qty_mt)     as shipped_qty_mt
      , (SUM(price_in_mt)/3.75) as price_in_mt
      , sales_channel_code
      , unit_selling_price
      , item_catalog
      , SUM(freight_charges_sa) freight_charges_sa
      , SUM(gross_premium) gross_premium
      , SUM(NY_estimated) NY_estimated
      , region
      , sector
      , country_code
      , inventory_item_id
      , business_unit_name
	  , shipped_qty
    FROM
      (
        SELECT 
          TO_CHAR(dfl.actual_ship_date,'MON-YY','NLS_DATE_LANGUAGE =ENGLISH') as shipment_month
          , esib.item_number
          , hp.party_number customer_number
          , hp.party_name customer_name
          , dfl.source_order_number order_number
          , hl.country country_code
          , (
            SELECT DISTINCT
              nls_territory
            FROM
              fnd_territories_vl
            WHERE
              territory_code = hl.country) country_name
          , (
            SELECT DISTINCT
              sales_channel_code
            FROM
              doo_headers_all
            WHERE
              agreement_header_id = okh.id) sales_channel_code
          , dfl.unit_selling_price
          , wdd.shipped_quantity shipped_qty
          , okh.currency_code
          ,
          CASE
          WHEN
            dfl.ordered_uom = 'MT'
          THEN
            wdd.shipped_quantity
          ELSE
            ROUND((inv_convert.inv_um_convert_no_precision(esib.inventory_item_id, wdd.shipped_quantity, 'MT', dfl.ORDERED_UOM , NULL, NULL) ),4)
          END AS shipped_qty_mt
          ,
          CASE
          WHEN
            dfl.ordered_uom = 'MT'
          THEN
            dfl.unit_selling_price
          ELSE
            ROUND((inv_convert.inv_um_convert_no_precision(esib.inventory_item_id, dfl.unit_selling_price, 'MT', dfl.ORDERED_UOM , NULL, NULL) ),4)
          END AS price_in_mt
          , (
            SELECT DISTINCT
              ect.category_name
            FROM
              egp_categories_tl ect
              , egp_item_cat_assignments eict
            WHERE
              eict.inventory_item_id = esib.inventory_item_id
              --AND eict.organization_id = ct.inventory_org_id
            AND ect.category_id      = eict.category_id
            AND eict.category_set_id =
              (
                SELECT DISTINCT
                  category_set_id
                FROM
                  egp_category_sets_tl
                WHERE
                  UPPER(category_set_name) = 'BRAND'))item_catalog
          , NVL(okh.attribute3,0) freight_charges_sa
          , NVL(okh.attribute4,0) gross_premium
          , NVL(okh.attribute1,0) NY_estimated
          , (
            SELECT
              attribute1
            FROM
              hz_cust_site_uses_all
            WHERE
              site_use_id = dfl.bill_to_site_use_id) region
          , (
            SELECT
              hcsa.attribute1
            FROM
              hz_cust_acct_sites_all hcsa
              , hz_cust_site_uses_all hcsu
            WHERE
              hcsu.cust_acct_site_id = hcsa.cust_acct_site_id
            AND hcsu.site_use_id     = dfl.bill_to_site_use_id) sector
          ,
          --hca.attribute2 sector,
          hps.party_site_id
          , hps.location_id
          , okh.id
          , dfl.org_id
          , (
            SELECT
              name
            FROM
              hr_organization_units_f_tl
            WHERE
              organization_id = dfl.org_id
            AND language      = 'US') business_unit_name
          , dfl.bill_to_site_use_id
          , esib.inventory_item_id
        FROM
          okc_k_headers_all_b okh
          , okc_k_lines_b okl
          , doo_fulfill_lines_all dfl
          , egp_system_items_b esib
          , hz_cust_accounts hca
          , hz_parties hp
          , hz_party_sites hps
          , hz_locations hl
          , wsh_delivery_details wdd
        WHERE
          okh.id                          = okl.chr_id
        AND dfl.agreement_header_id       = okl.chr_id
        AND dfl.agreement_line_id         = okl.id
        AND dfl.fulfill_line_id           = wdd.source_shipment_id
        AND dfl.inventory_item_id         = esib.inventory_item_id
        AND dfl.inventory_organization_id = esib.organization_id
        AND hca.party_id                  = dfl.ship_to_party_id
        AND hp.party_id                   = hca.party_id
        AND hp.party_id                   = hps.party_id
        AND hps.party_site_id             = dfl.ship_to_party_site_id
        AND hps.location_id               = hl.location_id
        AND NVL(wdd.shipped_quantity,0)   <> 0
        AND (
            (
              dfl.source_order_number) IN (:P_ORDER_NUMBER)
          OR COALESCE(:P_ORDER_NUMBER, NULL) IS NULL )
        AND (
            (
              esib.item_number) IN (:P_ITEM_NUMBER)
          OR COALESCE(:P_ITEM_NUMBER, NULL) IS NULL )
        AND (
            (
              hca.customer_class_code) IN (:P_CUSTOMER_CATEGORY)
          OR COALESCE(:P_CUSTOMER_CATEGORY, NULL) IS NULL )
        AND TRUNC(dfl.actual_ship_date) BETWEEN :P_START_DATE AND :P_END_DATE
        --AND dfl.agreement_header_id = 300000035617135
      )
    WHERE
      business_unit_name = 'USCA'
    GROUP BY
      shipment_month
      , currency_code
      , item_number
      , customer_number
      , customer_name
      , order_number
      , country_name
      , sales_channel_code
      , unit_selling_price
      , item_catalog
      , region
      , sector
      , country_code
      , inventory_item_id
      , business_unit_name
	  , shipped_qty)