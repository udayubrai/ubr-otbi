-- ============================================================
-- REPORT  : Shipments (order-management)
-- MODULE  : 02_order-to-cash / order-management
-- TABLES  : WSH_FREIGHT_COST_TYPES, WSH_FREIGHT_COSTS
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : Nov 24/new 43.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : shipments
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
  FREIGHT_COST_NAME
from
  wsh_freight_costs wfc
  , wsh_freight_cost_types wfct
where
  wfc.freight_cost_type_id = wfct.freight_cost_type_id
and wfc.delivery_detail_id is null