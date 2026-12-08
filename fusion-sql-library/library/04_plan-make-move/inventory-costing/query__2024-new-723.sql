-- ============================================================
-- REPORT  : Query (inventory-costing)
-- MODULE  : 04_plan-make-move / inventory-costing
-- TABLES  : CST_COST_BOOKS_VL, CST_COST_ELEMENTS_VL, CST_COST_ORGS_V, CST_LAYER_COSTS, CST_TRANSACTION_COSTS, CST_TRANSACTIONS
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 723.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : query
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT distinct 
  CLC1.TRANSACTION_ID
 , CCEV1.COST_ELEMENT_CODE
 , CT1.TXN_SOURCE_DOC_NUMBER
FROM
  CST_LAYER_COSTS CLC1
  ,CST_COST_ELEMENTS_VL CCEV1
  ,cst_transaction_costs CTc
  ,cst_transactions CT1
  ,CST_COST_BOOKS_vl CCBV1
  ,CST_COST_ORGS_V CCOV1
WHERE
  1 =1
  -- AND CLC.LAYER_COST_ID= CLC1.LAYER_COST_ID
AND CCEV1.COST_ELEMENT_CODE     = 'Mark-up'
AND CLC1.TRANSACTION_ID         = CT1.TRANSACTION_ID
AND CTC.TRANSACTION_ID         = CT1.TRANSACTION_ID
AND CLC1.COST_ELEMENT_ID        = CCEV1.COST_ELEMENT_ID
AND CLC1.COST_TRANSACTION_TYPE  <> 'ISSUE'
AND CT1.TXN_SOURCE_REF_DOC_TYPE = 'TO'
AND UPPER(CCOV1.COST_ORG_NAME)  = 'SN US OPS COST ORG'
AND UPPER(CCBV1.COST_BOOK_CODE) = 'SN US OPS COST BOOK'
AND CLC1.COST_BOOK_ID           = CCBV1.COST_BOOK_ID
AND CLC1.COST_ORG_ID            = CCOV1.COST_ORG_ID
AND  CT1.TXN_SOURCE_DOC_NUMBER in ('1008', '3004', '1015')