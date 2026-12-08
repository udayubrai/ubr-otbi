-- ============================================================
-- REPORT  : Sales Orders (order-management)
-- MODULE  : 02_order-to-cash / order-management
-- TABLES  : DOO_HEADERS_ALL, DOO_ORDER_ADDRESSES, HZ_LOCATIONS, HZ_PARTY_SITES
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 374.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : sales-orders
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
 select 
 from
   doo_headers_all     dha
 , doo_order_addresses dshadd
 , hz_party_sites      shpty_site
 , hz_locations        sh_loc
 where
   1                                =1
   AND dha.header_id                = dshadd.header_id(+)
   AND dshadd.address_use_type (+)  = 'SHIP_TO'
   AND dshadd.fulfill_line_id is null
   AND dshadd.party_site_id         = shpty_site.party_site_id (+)
   AND shpty_site.location_id       = sh_loc.location_id (+) 