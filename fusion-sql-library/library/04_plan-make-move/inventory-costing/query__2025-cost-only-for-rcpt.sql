-- ============================================================
-- REPORT  : Query (inventory-costing)
-- MODULE  : 04_plan-make-move / inventory-costing
-- TABLES  : CST_COST_BOOKS_B, CST_COST_ELEMENTS_B, CST_COST_ORGS_V, CST_TRANSACTIONS, CST_VAL_UNITS_B, CST_VARIANCE_COSTS
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2025/Cost only for RCPT.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : query
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT
  cscv.total_std_cost
  , cscv.uom_code
  , cco.cost_org_name cost_organization
  , ccb.cost_book_code cost_book
  , cvu.val_unit_code valuation_unit
FROM
  cst_variance_costs cvc
  , cst_transactions ct
  , cst_cost_orgs_v cco
  , cst_val_units_b cvu
  , cst_cost_books_b ccb
  , cst_cost_elements_b ceb
WHERE
  1                       =1
AND ceb.cost_element_id   = cvc.cost_element_id
AND ceb.cost_element_type = 'MATERIAL'
AND cvc.transaction_id    = ct.transaction_id
AND ct.cost_org_id        = cco.cost_org_id
AND ct.val_unit_id        = cvu.val_unit_id
AND ct.cost_book_id       = ccb.cost_book_id