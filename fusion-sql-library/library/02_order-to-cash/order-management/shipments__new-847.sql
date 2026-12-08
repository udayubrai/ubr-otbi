-- ============================================================
-- REPORT  : Shipments (order-management)
-- MODULE  : 02_order-to-cash / order-management
-- TABLES  : INV_MATERIAL_TXNS, WSH_DELIVERY_DETAILS
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 847.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : shipments
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
select
  LISTAGG(mmt.pick_slip_number,',') WITHIN GROUP( ORDER BY mmt.pick_slip_number) pick_slip_number
from
  wsh_delivery_details wdd
, inv_material_txns    mmt
where
  1                          =1
  AND wdd.move_order_line_id = mmt.move_order_line_id (+)