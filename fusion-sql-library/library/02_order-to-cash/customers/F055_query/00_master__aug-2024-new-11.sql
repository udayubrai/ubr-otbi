-- ============================================================
-- REPORT  : Query (customers)
-- MODULE  : 02_order-to-cash / customers
-- TABLES  : FND_TERRITORIES_VL, HZ_LOCATIONS, XLE_ENTITY_PROFILES, XLE_JURISDICTIONS_VL, XLE_REGISTRATIONS
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : Aug 2024/new 11.sql (last saved 2025-07-28)
-- FAMILY  : F055 (master)
-- TAGS    : query
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
  xep.NAME
  , -- Legal Entity Name
  xjv.registration_code_le registration_code
  , xr.registration_number
  , hl.address1
  ,hl.address2
  ,hl.address3
  ,hl.address4
  ,hl.city
  ,hl.postal_code
  ,hl.state
  ,hl.province
  ,hl.country
  ,hl.county
  ,ftv.territory_short_name
  ,ftv.description
FROM
  xle_registrations xr
  , xle_jurisdictions_vl xjv
  , hz_locations hl
  , fnd_territories_vl ftv
  , xle_entity_profiles xep
WHERE
  1 = 1
  -- AND xep.legal_entity_id = :legal_entity_id
AND xr.source_table     = 'XLE_ENTITY_PROFILES'
AND xr.source_id        = xep.legal_entity_id
AND xjv.jurisdiction_id = xr.jurisdiction_id
AND hl.location_id      = xr.location_id
AND ftv.territory_code  = hl.country
AND SYSDATE BETWEEN NVL (xr.effective_from, SYSDATE - 1)
AND NVL (xr.effective_to, SYSDATE                   + 1)
AND xep.NAME= 'Combe Incorporated'