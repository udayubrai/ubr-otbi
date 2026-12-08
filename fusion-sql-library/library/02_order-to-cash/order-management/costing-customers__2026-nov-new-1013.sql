-- ============================================================
-- REPORT  : Costing Customers (order-management)
-- MODULE  : 02_order-to-cash / order-management
-- TABLES  : CST_COGS_TRANSACTIONS, CST_COST_DISTRIBUTION_LINES, CST_COST_DISTRIBUTIONS, DOO_EFF, DOO_FULFILL_LINES_ALL, DOO_FULFILL_LINES_EFF_B, DOO_HEADERS_ALL, EGO_ITEM_EFF_B, EGP_SYSTEM_ITEMS_VL, FND_FLEX_VALUE_SETS, FND_FLEX_VALUES, FND_FLEX_VALUES_TL, FND_FLEX_VALUES_VL, FND_ID_FLEX_SEGMENTS, GL_CODE_COMBINATIONS, GL_PERIODS, HZ_CUST_ACCOUNTS, HZ_CUST_ACCT_SITES_ALL, HZ_CUST_SITE_USES_ALL, HZ_LOCATIONS, HZ_ORGANIZATION_PROFILES, HZ_PARTIES, HZ_PARTY_SITES, HZ_PERSON_PROFILES, INV_ORGANIZATION_DEFINITIONS_V, RA_CUST_TRX_LINE_GL_DIST_ALL, RA_CUSTOMER_TRX_ALL, RA_CUSTOMER_TRX_LINES_ALL
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/Nov/new 1013.sql (last saved 2026-11-25)
-- FAMILY  : none (single query)
-- TAGS    : costing, customers
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
/*
**************************************************************************
DataModelName/ReportName:KCO Revenue Report DM/KCO Revenue Report
DataSetName: Revenue Report
Purpose:
************************************************************************
Change History:
************************************************************************
** Ver   Date           Author              Description
** --   --------       -------           -------------------------------
** 1    15/07/26       Vidyasagar         Initial version 1.0
** 2    14/08/26       Satyanarayana     Fixes based on Fucntional feedback 1.1
**************************************************************************
*/
WITH dpg AS
     (
            SELECT
                   ffv.flex_value
                 , ffvt.description
            FROM   fnd_flex_value_sets ffvs
                 , fnd_flex_values ffv
                 , fnd_flex_values_tl ffvt
            WHERE  1 = 1
            AND    ffv.flex_value_id = ffvt.flex_value_id
            AND    ffv.flex_value_set_id = ffvs.flex_value_set_id
            AND    ffvt.language = 'US'
            AND    ffvs.flex_value_set_name = 'KCO DPG'
            AND    ffv.enabled_flag = 'Y' )
   , doo_eff AS
     (
              SELECT
                       fulfill_line_id
                     , max(eff.attribute_number2) attribute_number2
              FROM     doo_fulfill_lines_eff_b eff
              WHERE    eff.context_code = 'Generic_Line'
              GROUP BY fulfill_line_id )
   , ffv AS
     (
            SELECT
                   flex_value
                 , description
            FROM   fnd_flex_values_vl ffv
                 , fnd_id_flex_segments ffs
            WHERE  ffv.flex_value_set_id = ffs.flex_value_set_id
            AND    ffs.application_column_name = 'SEGMENT5'
            AND    ffs.id_flex_code = 'GL#'
            AND    ffs.application_id = 101
            AND    ffs.id_flex_num = 9001 )
   , hop_ship AS
     (
            SELECT
                   party_id
                 , attribute2
            FROM   hz_organization_profiles
            
            UNION
            
            SELECT
                   party_id
                 , attribute2
            FROM   hz_person_profiles )
   , gp AS
     (
            SELECT
                   *
            FROM   gl_periods gp
            WHERE  1 = 1
            AND    gp.period_set_name = '4-4-5 Fiscal'
            AND    gp.adjustment_period_flag = 'N' )
   , cust AS
     (
               SELECT
                         ship_site.party_site_id
                       , ship_party.party_name ship_to_customer_name
                       , hca.account_number
                       , ship_party.party_number
                       , hcsu.site_use_id
                       , hcsu.cust_acct_site_id
                       , ship_site.party_site_name AS ship_to_site_name
                       , ship_site.party_site_number ship_to_site_number
                       , ship_loc.address1 AS ship_to_address1
                       , ship_loc.address2 AS ship_to_address2
                       , ship_loc.address3 AS ship_to_address3
                       , ship_loc.city AS ship_to_city
                       , nvl(ship_loc.state, ship_loc.province) AS ship_to_state
                       , ship_loc.postal_code AS ship_to_postal_code
                       , ship_loc.country
                       , hcsu.attribute3 AS region_name
                       , hcsu.attribute16 AS sales_channel
                       , hop_ship.attribute2 ultimate_parent
               FROM      hz_party_sites ship_site
               JOIN      hz_parties ship_party
               ON        ship_party.party_id = ship_site.party_id
               LEFT JOIN hop_ship
               ON        ship_party.party_id = hop_ship.party_id
               JOIN      hz_cust_accounts hca
               ON        ship_party.party_id = hca.party_id
               LEFT JOIN hz_locations ship_loc
               ON        ship_loc.location_id = ship_site.location_id
               JOIN      hz_cust_acct_sites_all hcas
               ON        hca.cust_account_id = hcas.cust_account_id
               AND       hcas.party_site_id = ship_site.party_site_id
               JOIN      hz_cust_site_uses_all hcsu
               ON        hcsu.cust_acct_site_id = hcas.cust_acct_site_id
               AND       hcsu.site_use_code = 'SHIP_TO' )
   , effb1 AS
     (
              SELECT
                       inventory_item_id
                     , max(attribute_char1) attribute_char1
                     , max(attribute_char4) attribute_char4
              FROM     ego_item_eff_b
              WHERE    1 = 1
              AND      context_code = 'Sales Attributes'
              GROUP BY inventory_item_id )
   , nwgt AS
     (
              SELECT
                       inventory_item_id
                     , max(attribute_number1) attribute_number1
              FROM     ego_item_eff_b
              WHERE    1 = 1
              AND      context_code = 'NetWeightDetails'
              GROUP BY inventory_item_id )
   , mot AS
     (
            SELECT
                   f.fulfill_line_id
                 , doh.order_type_code
                 , f.ship_mode_of_transport_f
                 , f.ship_class_of_service_f
                 , f.carrier_id_f
                 , hz_parties.party_name
                 , hz_parties.party_name
                   ||'-'
                   ||f.ship_mode_of_transport_f
                   ||'-'
                   ||f.ship_class_of_service_f mode_of_trasport
            FROM   doo_fulfill_lines_all f
                 , doo_headers_all doh
                 , hz_parties
            WHERE  doh.header_id = f.header_id
            AND    doh.submitted_flag = 'Y'
            AND    f.carrier_id_f = hz_parties.party_id (+) )
SELECT
       rcta.trx_number transaction_number
     , rcta.trx_date
     -- , cust.ship_to_customer_name
     -- , cust.ship_to_site_name
     -- , cust.ship_to_address1
     -- , cust.ship_to_city
     -- , cust.ship_to_state
     -- , cust.ship_to_site_number
     , egp.item_number item_number
     , rctal.description description
     , rctal.sales_order reference
     , nvl(iop.organization_code, 'N/A')
       ||'-'
       ||nvl(iop.organization_name, 'N/A') warehouse
     -- , cust.ultimate_parent ultimate_parent
     , mot.mode_of_trasport mode_of_transport
     -- , cust.sales_channel sales_channel
     , gcc.segment5 product_code
     , ffv.description product_name
     , dpg.description dpg_name
     , effb1.attribute_char4 brand_name
     , rctal.extended_amount total_revenue_by_item
     , doo_eff.attribute_number2 * rctal.quantity_invoiced gross_weight_lbs
     , nwgt.attribute_number1 * rctal.quantity_invoiced gross_weight_incl_pallet
     , (
              SELECT
                     max(round(cdl.entered_currency_amount, 4))
              FROM   cst_cost_distributions cd
                   , cst_cost_distribution_lines cdl
                   , cst_cogs_transactions cct
              WHERE  cd.distribution_id = cdl.distribution_id
              AND    cd.transaction_id = cct.transaction_id
              AND    cct.shipment_fullfill_line_id = rctal.interface_line_attribute5
              AND    cdl.accounting_line_type = 'COST_OF_GOODS_SOLD'
              AND    cdl.dr_cr_sign = 'DR' ) cogs_by_item
     , mot.order_type_code order_type
     , gp.period_name period_name
FROM   ra_customer_trx_all rcta
     , ra_customer_trx_lines_all rctal
     , egp_system_items_vl egp
     , inv_organization_definitions_v iop
     , ra_cust_trx_line_gl_dist_all rctlgd
     , effb1
     -- , cust
     , ffv
     , dpg
     , doo_eff
     , gp
     , nwgt
     , gl_code_combinations gcc
     , mot
WHERE  1 = 1
AND    rcta.customer_trx_id = rctal.customer_trx_id
AND    rctal.inventory_item_id = egp.inventory_item_id (+)
AND    rctal.warehouse_id = egp.organization_id (+)
-- AND    rcta.ship_to_site_use_id = cust.site_use_id (+)
AND    rctal.warehouse_id = iop.organization_id (+)
AND    rctal.customer_trx_line_id = rctlgd.customer_trx_line_id (+)
AND    rctlgd.account_class (+) = 'REV'
       -- AND rctlgd.account_set_flag (+) = 'N'
AND    rctlgd.latest_rec_flag (+)= 'Y'
AND    rctlgd.code_combination_id = gcc.code_combination_id (+)
AND    gcc.segment5 = ffv.flex_value (+)
AND    rctal.line_type = 'LINE'
AND    rctal.interface_line_attribute5 = doo_eff.fulfill_line_id (+)
AND    rctal.inventory_item_id = effb1.inventory_item_id (+)
AND    rctal.inventory_item_id = nwgt.inventory_item_id (+)
AND    effb1.attribute_char1 = dpg.flex_value (+)
AND    trunc(rcta.trx_date) BETWEEN gp.start_date(+) AND gp.end_date(+)
AND    rctal.interface_line_attribute5 = mot.fulfill_line_id (+)
       -- parameters--
       --    AND ( coalesce(NULL, :p_shiptocity) IS NULL    OR loc_ship.city IN ( :p_shiptocity ) )
       --    AND ( coalesce(NULL, :p_shiptostate) IS NULL   OR loc_ship.state IN ( :p_shiptostate ) )
       --    AND ( coalesce(NULL, :p_dpgname) IS NULL       OR dpg.flex_value IN ( :p_dpgname ) )
       --    AND ( coalesce(NULL, :p_ordertype) IS NULL     OR doh.order_type_code IN ( :p_ordertype ) )
       --    AND ( coalesce(NULL, :p_brandname) IS NULL     OR effb2.attribute_char4 IN ( :p_brandname ) )
       --    AND ( coalesce(NULL, :p_periodname) IS NULL    OR gp.period_name IN ( :p_periodname ) )