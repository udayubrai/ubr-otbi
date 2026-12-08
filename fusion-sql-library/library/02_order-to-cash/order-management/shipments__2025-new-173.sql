-- ============================================================
-- REPORT  : Shipments (order-management)
-- MODULE  : 02_order-to-cash / order-management
-- TABLES  : FND_LOOKUP_VALUES_VL, WSH_DELIVERY_DETAILS
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2025/new 173@2024-10-09_214927 (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : shipments
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
select
  fl.meaning
  , FL.lookup_code
FROM
  WSH_DELIVERY_DETAILS os
  , fnd_lookup_values_vl FL
where
  1                   =1
AND FL.lookup_type = 'WSH_PICK_STATUS'
AND FL.lookup_code = OS.released_status