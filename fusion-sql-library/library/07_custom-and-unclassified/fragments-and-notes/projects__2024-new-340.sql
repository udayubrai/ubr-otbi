-- ============================================================
-- REPORT  : Projects (fragments-and-notes)
-- MODULE  : 07_custom-and-unclassified / fragments-and-notes
-- TABLES  : 
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 340.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : projects
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
-- 300000014358226
SELECT -- + qb_name(BalanceActivityPVO)
      BalanceActivity.BALANCE_LINE_ORDER
        , BalanceActivity.BUDGET_CCID AS BUDGET_CCID_474
        , BalanceActivity.CONTROL_BUDGET_ID
        , BalanceActivity.CONTROL_LEVEL_CODE
        , BalanceActivity.HEADER_NUM
        , BalanceActivity.LINE_NUM
        , TransactionHeader.HEADER_NUM AS HEADER_NUM1
        , TransactionHeader.SOURCE_HEADER_ID_1
        , TransactionHeader.TRANSACTION_TYPE_CODE
        , TransactionLine.HEADER_NUM AS HEADER_NUM2
        , TransactionLine.LINE_NUM   AS LINE_NUM1
        , TransactionLine.SOURCE_LINE_ID_1
        , TransactionLine.SOURCE_LINE_ID_2 AS SOURCE_LINE_ID_2_528
        , TransactionLine.SOURCE_LINE_ID_3
        , TransactionLine.SOURCE_TRANSACTION_TYPE_CODE
        , ControlBudget.PROJECT_ID AS PROJECT_ID_20
        , (to_number(decode(ltrim(translate(TransactionHeader.source_header_id_1, '0123456789', '          '))
        ,NULL,TransactionHeader.source_header_id_1
          , '-999'))) AS SOURCE_HEADER_ID_1_210
        , (to_number(decode(ltrim(translate(TransactionLine.SOURCE_LINE_ID_1, '0123456789', '          '))
        ,NULL,TransactionLine.SOURCE_LINE_ID_1
          , '-999'))) AS SOURCE_LINE_ID_1_210
        , (to_number(decode(TransactionLine.source_line_id_2
        ,' ',-999
          ,decode(ltrim(translate(TransactionLine.source_line_id_2,'0123456789', '          '))
              , NULL,TransactionLine.source_line_id_2
                ,'-999')))) AS SOURCE_LINE_ID_2_210
        , (to_number(decode(TransactionLine.source_line_id_3
        ,' ',-999
          ,decode(ltrim(translate(TransactionLine.source_line_id_3,'0123456789', '          '))
              ,NULL,TransactionLine.source_line_id_3
                ,'-999')))) AS SOURCE_LINE_ID_3_210
      , ControlBudget.BUDGET_CHART_OF_ACCOUNTS_ID
      , ControlBudget.NAME Control_budget
      , BalanceActivity.ENTERED_AMOUNT                                              AS ENTERED_AMOUNT
      , TransactionLine.CONVERSION_DATE                                             AS Budget_CONVERSION_DATE
      , TransactionLine.CONVERSION_TYPE_CODE                                        AS budget_CONVERSION_TYPE_CODE
      , TransactionLine.ENTERED_CURRENCY                                            AS ledger_CURRENCY
      , TransactionLine.BUDGET_DATE                                                 AS BUDGET_DATE
      , to_char(TransactionLine.BUDGET_DATE,'MON-YY', 'NLS_DATE_LANGUAGE =ENGLISH') AS BUDGET_Period
      ,BalanceActivity.BALANCE_TYPE_CODE Balance_type
      , BalanceActivity.BURDEN_LINE_FLAG Project_burden
      -- ,BudgetAccount.SEGMENT_VALUE1||'.'||BudgetAccount.SEGMENT_VALUE2||'.'||BudgetAccount.SEGMENT_VALUE3||'.'||BudgetAccount.SEGMENT_VALUE4||'.'||BudgetAccount.SEGMENT_VALUE5  budget_account
      , (XCC_FUNDS_AVAILABLE_RPT_PKG.getBudgetManager(ControlBudget.BUDGET_MANAGER_ID)) AS BUDGET_MANAGER
      -- ,null as available_amount
      -- ,null as Future_amount
      -- ,null as overrider
    FROM
      XCC_BALANCE_ACTIVITIES BalanceActivity
      , XCC_TR_HEADERS TransactionHeader
      , XCC_TR_LINES TransactionLine
      , XCC_CONTROL_BUDGETS ControlBudget
      -- ,XCC_BUDGET_ACCOUNTS BudgetAccount
    WHERE
      BalanceActivity.HEADER_NUM          = TransactionHeader.HEADER_NUM
    AND BalanceActivity.HEADER_NUM        = TransactionLine.HEADER_NUM
    AND BalanceActivity.LINE_NUM          = TransactionLine.LINE_NUM
    AND BalanceActivity.CONTROL_BUDGET_ID = ControlBudget.CONTROL_BUDGET_ID
      -- AND TransactionHeader.transaction_number ='PO-USCE-100011'
    AND UPPER(TransactionLine.DRAFT_FLAG) = UPPER('N')
    AND (
        UPPER(TransactionLine.RESULT_CODE)  = UPPER('PASSED')
      OR UPPER(TransactionLine.RESULT_CODE) = UPPER('WARNING'))
    -- AND BalanceActivity.BUDGET_CCID            = BudgetAccount.BUDGET_CODE_COMBINATION_ID(  +)
    -- AND ControlBudget.BUDGET_CHART_OF_ACCOUNTS_ID = BudgetAccount.BUDGET_CHART_OF_ACCOUNTS_ID( +)
 