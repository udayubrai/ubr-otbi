-- ============================================================
-- REPORT  : Query (inventory-costing)
-- MODULE  : 04_plan-make-move / inventory-costing
-- TABLES  : CST_ALL_COST_TRANSACTIONS_V, CST_COST_DISTRIBUTION_LINES, CST_COST_DISTRIBUTIONS
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 726.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : query
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
select CostDistributionLinesPEO.DISTRIBUTION_LINE_ID
from
  CST_ALL_COST_TRANSACTIONS_V CostAllTransactionsVPEO
 , CST_COST_DISTRIBUTIONS     CostDistributionsPEO
, CST_COST_DISTRIBUTION_LINES CostDistributionLinesPEO
where 1=1
  AND CostAllTransactionsVPEO.TRANSACTION_ID            = CostDistributionsPEO.TRANSACTION_ID(+)
  AND CostDistributionsPEO.DISTRIBUTION_ID          = CostDistributionLinesPEO.DISTRIBUTION_ID(+)
  -- and CostDistributionLinesPEO.ACCOUNTING_LINE_TYPE = 'OFFSET'
  -- and CostAllTransactionsVPEO.inventory_item_id     = 100000002037751