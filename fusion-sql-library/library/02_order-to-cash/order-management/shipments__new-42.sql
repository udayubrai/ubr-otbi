-- ============================================================
-- REPORT  : Shipments (order-management)
-- MODULE  : 02_order-to-cash / order-management
-- TABLES  : FND_LOOKUP_VALUES_VL, WSH_DELIVERY_DETAILS
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 42.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : shipments
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT      DISTINCT
       meaning
     , wdd.released_status
FROM
       fnd_lookup_values_vl
     , WSH_DELIVERY_DETAILS WDD
WHERE
       lookup_type     = 'WSH_PICK_STATUS'
       AND lookup_code = wdd.released_status