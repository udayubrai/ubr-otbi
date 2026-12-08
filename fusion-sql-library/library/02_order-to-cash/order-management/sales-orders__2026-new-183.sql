-- ============================================================
-- REPORT  : Sales Orders (order-management)
-- MODULE  : 02_order-to-cash / order-management
-- TABLES  : DOO_HEADERS_ALL, FUN_ALL_BUSINESS_UNITS_V, HR_LOCATIONS_ALL
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/new 183.sql (last saved 2026-11-13)
-- FAMILY  : none (single query)
-- TAGS    : sales-orders
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
  doh.order_number

  , doh.ORG_ID
  , buv.BU_NAME
  , loc.LOCATION_NAME
  , loc.ADDRESS_LINE_1
  , loc.ADDRESS_LINE_2
  , loc.TOWN_OR_CITY
  -- , loc.STATE 
  , loc.COUNTRY
FROM DOO_HEADERS_ALL         doh
  , FUN_ALL_BUSINESS_UNITS_V buv
  , HR_LOCATIONS_ALL         loc
WHERE doh.ORG_ID      = buv.BU_ID(      +)
AND buv.LOCATION_ID  = loc.LOCATION_ID(+)
AND doh.order_number = '508'