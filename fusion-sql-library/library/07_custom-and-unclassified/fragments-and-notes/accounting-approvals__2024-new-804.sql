-- ============================================================
-- REPORT  : Accounting Approvals (fragments-and-notes)
-- MODULE  : 07_custom-and-unclassified / fragments-and-notes
-- TABLES  : 
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 804.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : accounting, approvals
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
SELECT DISTINCT
  -- gcc.CODE_COMBINATION_ID CCID
  -- ,gcc.SEGMENT1||'.'||gcc.SEGMENT2 ||'.'||gcc.SEGMENT3 ||'.'||gcc.SEGMENT4 ||'.'||gcc.SEGMENT5 ||gcc.SEGMENT6 ||'.'||gcc.SEGMENT7 ||'.'||gcc.SEGMENT8 ||'.'||gcc.SEGMENT9 Budget_ACC
  -- ,gcc.SEGMENT1||'.'||gcc.SEGMENT2 ||'.'||gcc.SEGMENT3 AS Budget_SEG
  XBA.budget_code_combination_id
  ,upper(XB.PERIOD_NAME)PERIOD_NAME
  ,XB.BUDGET_AMOUNT
  ,XB.FUNDS_AVAILABLE_AMOUNT
  ,XB.OBLIGATION_AMOUNT
  ,XB.APPROVED_OBLIGATION_AMOUNT
  -- ,(XCC_FUNDS_AVAILABLE_RPT_PKG.getBudgetManager(XCB.BUDGET_MANAGER_ID)) AS BUDGET_MANAGER
  -- ,XCB.ALLOW_OVERRIDES_FLAG                                              AS OVERRIDER_FLAG
  -- ,XCB.CUBE_ID
  -- ,XCB.CONTROL_BUDGET_ID
  -- ,XCB.NAME
  -- ,XCB.CURRENCY_CODE AS Budget_Currency
  -- ,XBAC.BALANCE_TYPE_CODE Balance_type
  -- ,XBAC.BURDEN_LINE_FLAG Project_burden
FROM
  -- GL_CODE_COMBINATIONS GCC
  XCC_BUDGET_ACCOUNTS XBA
  -- ,xcc_control_budgets XCB
  -- ,XCC_BALANCES XB
  -- ,REQ_Details RD
  -- ,XCC_BALANCE_ACTIVITIES XBAC
  -- , XCC_TR_HEADERS TransactionHeader
  -- , XCC_TR_LINES TransactionLine
WHERE
  1=1
  -- AND GCC.CODE_COMBINATION_ID IN
  -- (
  -- SELECT DISTINCT
  -- RD.CODE_COMBINATION_ID
  -- FROM
  -- REQ_Details RD) --=300000004584577
-- AND XBA.SEGMENT_VALUE1   = gcc.SEGMENT1
-- AND XBA.SEGMENT_VALUE2   = gcc.SEGMENT2
-- AND XBA.SEGMENT_VALUE3   = gcc.SEGMENT3
-- AND XB.control_budget_id = XCB.CONTROL_BUDGET_ID
-- AND XB.BUDGET_CCID       = XBA.budget_code_combination_id
  -- and (gcc.SEGMENT1||'.'||gcc.SEGMENT2 ||'.'||gcc.SEGMENT3)= 'O5F.000.279001'
-- and XBA.SEGMENT_VALUE3='279001'