-- ============================================================
-- REPORT  : Customers Sales Orders (order-management)
-- MODULE  : 02_order-to-cash / order-management
-- TABLES  : DOO_FULFILL_LINES_ALL, DOO_HEADERS_ALL, DOO_LINES_ALL, DOO_ORDER_ADDRESSES, EGO_ITEM_EFF_B, EGP_SYSTEM_ITEMS_VL, FND_VS_VALUE_SETS, FND_VS_VALUES_VL, HZ_CUST_ACCOUNTS, HZ_CUST_ACCT_SITES_ALL, HZ_CUST_SITE_USES_ALL, HZ_LOCATIONS, HZ_PARTIES, HZ_PARTY_SITES, INV_ORG_PARAMETERS
-- PARAMS  : :P_CORP_CUSTOMER, :P_INV_ORG, :P_SALES_CHANNEL, :P_SHIPPED_DATE_FROM, :P_SHIPPED_DATE_TO
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 1226.sql (last saved 2026-11-25)
-- FAMILY  : F059 (master)
-- TAGS    : customers, sales-orders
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
** 2    14/07/26        Uday                 All the calculation has been modified, validated and excel has been attach to FDD
** 2    14/07/26        Uday                 SPLIT_FROM_FLINE_ID to avoid split lines
** 3    21/10/26        <Author>             Report rolled up to ONE ROW PER ITEM (per customer / ship-to).
**                                           Output limited to the report columns
**                                           Sales Channel, Corp Customer, Customer, Item Number, Item Description,
**                                           Customer Ship To Name, Ordered Qty, Pallet Qty, Layer Qty, Case Pick Qty,
**                                           % Full Pallet, % Full Layer, % Case Pick.
**                                           Pallet / Layer / Case Pick are calculated per order first (order_level, calc)
**                                           and then summed. Percentages are recalculated from the summed units,
**                                           not averaged.
**************************************************************************
*/
/* ======================================================================
1. SHIP-TO ADDRESS (one ship-to party site per order header)
====================================================================== */
WITH shiptoaddress AS
     (
            SELECT
                   header_id
                 , party_site_id
            FROM   doo_order_addresses doa
            WHERE  doa.address_use_type = 'SHIP_TO' )
     /* ======================================================================
     2. VALUE SETS (descriptions for Region, Sales Channel, Corporate Customer)
     ====================================================================== */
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
     /* ======================================================================
     3. SHIP-TO CUSTOMER / SITE DETAILS
     Customer, site, address and the DFF values (region, sales channel,
     corporate customer) with their descriptions from the value sets.
     ====================================================================== */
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
                       , hcsu.attribute_number2 corp_customer
                       , region.value_description region_name
                       , sc.value_description sales_channel
                       , cc.value_description corp_cust_name
                       , hcsu.attribute3
                         ||' - '
                         ||region.value_description region_code_name
                       , hcsu.attribute16
                         ||' - '
                         ||sc.value_description sales_channel_code_name
                       , hcsu.attribute_number2
                         ||' - '
                         ||cc.value_description corp_cust_code_name
               FROM      hz_party_sites ship_site
               JOIN      hz_parties ship_party
               ON        ship_party.party_id = ship_site.party_id
               JOIN      hz_cust_accounts hca
               ON        ship_party.party_id = hca.party_id
               LEFT JOIN hz_locations ship_loc
               ON        ship_loc.location_id = ship_site.location_id
               JOIN      hz_cust_acct_sites_all hcas
               ON        hca.cust_account_id = hcas.cust_account_id
               AND       hcas.party_site_id = ship_site.party_site_id
               JOIN      hz_cust_site_uses_all hcsu
               ON        hcsu.cust_acct_site_id = hcas.cust_acct_site_id
               AND       hcsu.site_use_code = 'SHIP_TO'
               LEFT JOIN valueset region
               ON        nvl(hcsu.attribute3, 'NA') = region.flex_value
               AND       region.value_set_code = 'REGION'
               LEFT JOIN valueset sc
               ON        nvl(hcsu.attribute16, 'NA') = sc.flex_value
               AND       sc.value_set_code = 'SALES_CHANNEL'
               LEFT JOIN valueset cc
               ON        nvl(hcsu.attribute_number2, 0) = cc.flex_value
               AND       cc.value_set_code = 'CORPORATE_CUSTOMER' )
     /* ======================================================================
     4. ITEM PALLET CONFIGURATION
     tie      = cases per layer
     high_val = layers per pallet
     (tie * high_val = cases per full pallet)
     ====================================================================== */
   , item_eff AS
     (
            SELECT
                   organization_id
                 , inventory_item_id
                 , nvl(attribute_number1, 0) AS tie
                 , nvl(attribute_number2, 0) AS high_val
            FROM   ego_item_eff_b
            WHERE  context_code = 'PalletConfiguration' )
     /* ======================================================================
     5. BASE DATA (one row per fulfillment line)
     Order header + line + fulfill line, joined to ship-to, warehouse,
     item and pallet configuration. Unchanged from version 2.
     ====================================================================== */
   , base_data AS
     (
               SELECT
                         doh.header_id
                       , doh.source_order_number AS order_number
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
                       , item.item_number AS item_number
                       , item.description AS item_name
                       , dol.ordered_qty AS ordered_qty
                       , dol.CANCELED_QTY AS CANCELED_QTY
                       , dfl.shipped_qty AS shipped_qty
                       , dfl.actual_ship_date AS actual_ship_date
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
               ON        dol.header_id = doh.header_id
               AND       doh.submitted_flag = 'Y'
               AND       doh.SOURCE_DOCUMENT_TYPE_CODE is NULL
                         --AND       dol.actual_ship_date is not null
               JOIN      doo_fulfill_lines_all dfl
               ON        dfl.header_id = doh.header_id
               AND       dfl.line_id = dol.line_id
                         -- AND       DFL.SPLIT_FROM_FLINE_ID is NULL   -- handled in order_level below
               LEFT JOIN shiptoaddress
               ON        doh.header_id = shiptoaddress.header_id
               LEFT JOIN shipto st
               ON        shiptoaddress.party_site_id = st.party_site_id
               LEFT JOIN inv_org_parameters inv
               ON        inv.organization_id = dfl.fulfill_org_id
               LEFT JOIN egp_system_items_vl item
               ON        item.inventory_item_id = dfl.inventory_item_id
               AND       item.organization_id = dfl.fulfill_org_id
               LEFT JOIN item_eff ie
               ON        ie.inventory_item_id = dfl.inventory_item_id
               AND       ie.organization_id = dfl.inventory_organization_id
               WHERE     nvl(dfl.ordered_qty, 0) <> 0 )
     /* ======================================================================
     6. ORDER LEVEL (NEW IN VERSION 3)
     Replaces the old agg_data window sums.
     - Applies split-line exclusion and all report parameters here, so
     only the required rows are summed.
     - Sums fulfillment lines to one row per order, warehouse, item,
     ship-to, UOM and ship date (same grain as the old PARTITION BY).
     Pallet / layer / case logic must be worked out at this grain
     (in the next CTE) so the results match the previous report.
     - Only the columns needed for the report output are carried forward.
     ====================================================================== */
   , order_level AS
     (
              SELECT
                       bd.order_number
                     , bd.sales_channel_code_name
                     , bd.corp_cust_code_name
                     , bd.ship_to_customer
                     , bd.ship_to_customer_name
                     , bd.ship_to_site_number
                     , bd.warehouse
                     , bd.item_number
                     , bd.item_name
                     , bd.ORDERED_UOM
                     , bd.actual_ship_date
                     , bd.tie
                     , bd.high_val
                     , SUM(nvl(bd.ordered_qty, 0)) AS ordered_qty
                     , SUM(nvl(bd.CANCELED_QTY, 0)) AS canceled_qty
                     , SUM(nvl(bd.ordered_qty, 0))+SUM(nvl(bd.CANCELED_QTY, 0)) AS sum_of_ordered_qty
              FROM     base_data bd
              WHERE    1 = 1
                       -- Exclude split lines (version 2 requirement)
              AND      bd.SPLIT_FROM_FLINE_ID IS NULL
                       -- Report parameter: Inventory Organization
              AND      (
                         bd.organization_id IN (:p_inv_org)
                         OR COALESCE (:p_inv_org,NULL) IS NULL )
                       -- Report parameter: Corporate Customer
              AND      (
                         bd.corp_customer IN (:p_corp_customer)
                         OR COALESCE (:p_corp_customer,NULL) IS NULL )
                       -- Report parameter: Sales Channel
              AND      (
                         bd.sales_channel_code IN (:p_sales_channel)
                         OR COALESCE (:p_sales_channel,NULL) IS NULL )
                       -- Report parameter: Shipped Date range
              AND      (
                         (
                           :p_shipped_date_from IS NULL
                           AND :p_shipped_date_to IS NULL )
                         OR trunc(bd.actual_ship_date) BETWEEN nvl(:p_shipped_date_from, trunc(bd.actual_ship_date)) AND nvl(:p_shipped_date_to, trunc(bd.actual_ship_date)) )
              GROUP BY bd.order_number
                     , bd.sales_channel_code_name
                     , bd.corp_cust_code_name
                     , bd.ship_to_customer
                     , bd.ship_to_customer_name
                     , bd.ship_to_site_number
                     , bd.warehouse
                     , bd.item_number
                     , bd.item_name
                     , bd.ORDERED_UOM
                     , bd.actual_ship_date
                     , bd.tie
                     , bd.high_val )
     /* ======================================================================
     7. CALC (NEW IN VERSION 3)
     Pallet / layer / case pick calculation per order-level row.
     Definitions
     total_ordered_qty = ordered_qty + canceled_qty
     pallet_qty        = full pallets (PL UOM = quantity as ordered)
     layer_qty         = full layers left after full pallets
     case_pick_qty     = loose cases left after full pallets and layers
     The *_units columns convert each bucket back to cases so that the
     percentages can be recalculated correctly after grouping.
     ====================================================================== */
   , calc AS
     (
            SELECT
                   ol.*
                 , ol.ordered_qty + ol.canceled_qty AS total_ordered_qty
                   -- Pallet count (PL UOM already represents pallets)
                 , TRUNC(ol.ordered_qty /nullif((ol.tie * ol.high_val),0))*(ol.tie * ol.high_val) AS pallet_qty_CLP
                 , TRUNC(MOD(ol.ordered_qty, nullif(ol.tie * ol.high_val, 0))/nullif(ol.tie,0))*ol.tie AS layer_qty_CLP
                 , MOD( MOD(ol.ordered_qty, nullif(ol.tie * ol.high_val, 0)), nullif(ol.tie, 0)) case_pick_qty_CLP
                 ,
                   CASE
                   WHEN
                     ol.ORDERED_UOM = 'PL'
                   THEN
                     ol.ordered_qty + ol.canceled_qty
                   ELSE
                     trunc((ol.ordered_qty + ol.canceled_qty) / nullif(ol.tie * ol.high_val, 0))
                   END AS pallet_qty
                   -- Layer count
                 ,
                   CASE
                   WHEN
                     ol.ORDERED_UOM = 'PL'
                   THEN
                     0
                   ELSE
                     trunc(MOD(ol.ordered_qty + ol.canceled_qty, nullif(ol.tie * ol.high_val, 0)) / nullif(ol.tie, 0))
                   END AS layer_qty
                   -- Case pick count (loose cases)
                 ,
                   CASE
                   WHEN
                     ol.ORDERED_UOM = 'PL'
                   THEN
                     0
                   ELSE
                     MOD(MOD(ol.ordered_qty + ol.canceled_qty, nullif(ol.tie * ol.high_val, 0)), nullif(ol.tie, 0))
                   END AS case_pick_qty
                   -- Units behind each bucket, used to recompute the % columns after grouping
                 ,
                   CASE
                   WHEN
                     ol.ORDERED_UOM = 'PL'
                   THEN
                     ol.ordered_qty + ol.canceled_qty
                   ELSE
                     trunc((ol.ordered_qty + ol.canceled_qty) / nullif(ol.tie * ol.high_val, 0)) * (ol.tie * ol.high_val)
                   END AS full_pallet_units
                 ,
                   CASE
                   WHEN
                     ol.ORDERED_UOM = 'PL'
                   THEN
                     0
                   ELSE
                     trunc(MOD(ol.ordered_qty + ol.canceled_qty, nullif(ol.tie * ol.high_val, 0)) / nullif(ol.tie, 0)) * ol.tie
                   END AS layer_units
                 ,
                   CASE
                   WHEN
                     ol.ORDERED_UOM = 'PL'
                   THEN
                     0
                   ELSE
                     MOD(MOD(ol.ordered_qty + ol.canceled_qty, nullif(ol.tie * ol.high_val, 0)), nullif(ol.tie, 0))
                   END AS case_units
            FROM   order_level ol )
/* ======================================================================
8. FINAL OUTPUT - ONE ROW PER ITEM
Only the report columns are selected, and the GROUP BY uses exactly
those same descriptive columns, so each item appears once per
Sales Channel / Corp Customer / Customer / Ship To Name.
- Quantities and pallet / layer / case counts are summed.
- Percentages are recalculated as summed units / summed total qty.
Do not average the percentages from the order-level rows.
====================================================================== */
SELECT
         c.sales_channel_code_name AS sales_channel_code_name -- Sales Channel
       , c.corp_cust_code_name AS corp_cust_code_name -- Corp Customer
       , c.ship_to_customer AS ship_to_customer -- Customer
       , c.item_number AS item_number -- Item Number
       , c.item_name AS item_name -- Item Description
       , c.ship_to_customer_name AS ship_to_customer_name -- Customer Ship To Name
       , SUM(c.total_ordered_qty) AS ordered_qty -- Ordered Qty
       , SUM(c.pallet_qty) AS pallet_qty -- Pallet Qty
       , SUM(c.layer_qty) AS layer_qty -- Layer Qty
       , SUM(c.case_pick_qty) AS case_pick_qty -- Case Pick Qty
       , round(SUM(c.full_pallet_units) / nullif(SUM(c.total_ordered_qty), 0) * 100, 2) AS pct_full_pallets -- % Full Pallet
       , round(SUM(c.layer_units) / nullif(SUM(c.total_ordered_qty), 0) * 100, 2) AS pct_full_layers -- % Full Layer
       , round(SUM(c.case_units) / nullif(SUM(c.total_ordered_qty), 0) * 100, 2) AS pct_case_pick -- % Case Pick
	   , SUM(case_pick_qty_CLP) AS case_pick_qty_CLP
	   , SUM(layer_qty_CLP) AS layer_qty_CLP
	   , SUM(pallet_qty_CLP) AS pallet_qty_CLP
FROM     calc c
GROUP BY c.sales_channel_code_name
       , c.corp_cust_code_name
       , c.ship_to_customer
       , c.item_number
       , c.item_name
       , c.ship_to_customer_name
ORDER BY c.sales_channel_code_name
		, c.ship_to_customer_name
        , c.corp_cust_code_name
        , c.item_number
       