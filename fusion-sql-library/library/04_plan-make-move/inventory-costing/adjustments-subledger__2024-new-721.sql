-- ============================================================
-- REPORT  : Adjustments Subledger (inventory-costing)
-- MODULE  : 04_plan-make-move / inventory-costing
-- TABLES  : CST_LAYER_COSTS, CST_TRANSACTION_COSTS, CST_XLA_COST_ELEMENTS_V
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 721.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : adjustments, subledger
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
  ctc.transaction_cost_id         AS transaction_cost_id
  , ctc.cost_id                   AS cost_id
  , ctc.source_table              AS source_table
  , ctc.cost_element_id           AS cost_element_id
  , ctc.expense_pool_id           AS expense_pool_id
  , ctc.absorption_type           AS absorption_type
  , ctc.adjustment_transaction_id AS adjustment_transaction_id
  , ctc.user_adjustment_id        AS user_adjustment_id
  , ctc.overhead_id               AS overhead_id
  , ct.transaction_id             AS transaction_id
  , ct.cost_org_id                AS cost_org_id
  , ct.cost_book_id               AS cost_book_id
  , ct.val_structure_id           AS val_structure_id
  , ct.structure_instance_number  AS structure_instance_number
  , ct.val_unit_id                AS val_unit_id
  , ct.val_unit_combination_id    AS val_unit_combination_id
  , ct.inventory_item_id          AS inventory_item_id
  , ct.inventory_org_id           AS inv_org_id
FROM
  cst_layer_costs clc
JOIN
  cst_transaction_costs ctc
ON
  clc.transaction_cost_id = ctc.transaction_cost_id
JOIN
  CST_XLA_COST_ELEMENTS_V ce
ON
  ctc.cost_element_id = ce.cost_element_id