-- ============================================================
-- REPORT  : Accounting (inventory-costing)
-- MODULE  : 04_plan-make-move / inventory-costing
-- TABLES  : CST_ALL_COST_TRANSACTIONS_V, CST_COST_DISTRIBUTION_LINES, CST_COST_DISTRIBUTIONS, GL_CODE_COMBINATIONS
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 686.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : accounting
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
select
  -- CostDistributionLinesPEO.*
  CostDistributionLinesPEO.LEDGER_AMOUNT
, GLCC.SEGMENT1 ENTITY
, GLCC.SEGMENT2 ACCOUNT
, GLCC.SEGMENT3 COST_CENTER
, GLCC.SEGMENT5 INTERCOMPANY
, CostAllTransactionsVPEO.TXN_SOURCE_DOC_NUMBER     -- receipt_number
, CostAllTransactionsVPEO.TXN_SOURCE_REF_DOC_NUMBER -- PO_NUMBER
from
  CST_ALL_COST_TRANSACTIONS_V CostAllTransactionsVPEO
, CST_COST_DISTRIBUTIONS      CostDistributionsPEO
, CST_COST_DISTRIBUTION_LINES CostDistributionLinesPEO
, GL_CODE_COMBINATIONS        GLCC
where
  1                                                    =1
  -- and TXN_SOURCE_DOC_NUMBER                            = '27139'
  -- and TXN_SOURCE_REF_DOC_NUMBER                        = 'PUS16633'
  and CostDistributionLinesPEO.ACCOUNTING_LINE_TYPE                             = 'RECEIVING_INSPECTION'
  AND CostAllTransactionsVPEO.TRANSACTION_ID           = CostDistributionsPEO.TRANSACTION_ID(+)
  AND CostDistributionsPEO.DISTRIBUTION_ID             = CostDistributionLinesPEO.DISTRIBUTION_ID(+)
  AND CostDistributionLinesPEO.SLA_CODE_COMBINATION_ID = GLCC.CODE_COMBINATION_ID