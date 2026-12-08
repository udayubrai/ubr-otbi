-- ============================================================
-- REPORT  : Query (inventory-costing)
-- MODULE  : 04_plan-make-move / inventory-costing
-- TABLES  : CST_INV_TRANSACTIONS, INV_MATERIAL_TXNS
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 640.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : query
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
Material_trx as (SELECT
  IMT.TRANSACTION_QUANTITY Quantity
  ,IMT.SUBINVENTORY_CODE Sub_Inventory
  ,cit.cst_inv_transaction_id
FROM
  cst_inv_transactions cit
  , inv_material_txns imt
WHERE
  cit.external_system_ref_id      = imt.transaction_id
AND cit.EXTERNAL_SYSTEM_REFERENCE = 'FUSION'
AND ct.cst_inv_transaction_id     = cit.cst_inv_transaction_id
)