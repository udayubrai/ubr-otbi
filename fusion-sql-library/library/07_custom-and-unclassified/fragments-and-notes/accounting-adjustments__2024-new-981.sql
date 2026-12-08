-- ============================================================
-- REPORT  : Accounting Adjustments (fragments-and-notes)
-- MODULE  : 07_custom-and-unclassified / fragments-and-notes
-- TABLES  : FND_KF_STR_INSTANCES_VL
-- PARAMS  : :P_CONTROL_BUDGET, :P_CURRENCY, :P_LEDGER, :P_PERIOD, :P_SEGMENT1, :P_SEGMENT2, :P_SEGMENT3, :P_SEGMENT4, :P_SEGMENT5, :P_SEGMENT6, :P_SEGMENT7, :P_SEGMENT8, :P_SEGMENT9
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 981.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : accounting, adjustments
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
WITH BUDGET_DETAILS AS
  (
    SELECT
      Balance.ACTUAL_AMOUNT
      , Balance.BUDGET_AMOUNT
      , Balance.BUDGET_CCID
      , Balance.COMMITMENT_AMOUNT
      , Balance.CONTROL_BUDGET_ID
      , Balance.FUNDS_AVAILABLE_AMOUNT
      , Balance.OBLIGATION_AMOUNT
      , Balance.PERIOD_NAME
      , Balance.BUDGET_ADJUSTMENT_AMOUNT
      , Balance.UNRELEASED_BUDGET_AMOUNT
      , (NVL(Balance.BUDGET_AMOUNT,0)-NVL(Balance.BUDGET_ADJUSTMENT_AMOUNT,0)) AS BAL_INIT_BUDGET
      , ControlBudget.BUDGET_CHART_OF_ACCOUNTS_ID
      , CURRENCY_CODE
      ,ControlBudget.NAME
      ,ControlBudget.ledger_id
    FROM
      XCC_BALANCES_V Balance
      , XCC_CONTROL_BUDGETS ControlBudget
    WHERE
      Balance.CONTROL_BUDGET_ID = ControlBudget.CONTROL_BUDGET_ID )
  ,CHART_OF_ACCOUNT AS
  (
    SELECT
      BudgetAccount.BUDGET_CODE_COMBINATION_ID
      , FlexStructInstanc.NAME
      , FlexStructInstanc.STRUCTURE_INSTANCE_ID
      , (FND_FLEX_XML_PUBLISHER_APIS.PROCESS_KFF_COMBINATION_1('FLEXFIELD','XCC','XCC',BudgetAccount.BUDGET_CHART_OF_ACCOUNTS_ID,NULL,BudgetAccount.BUDGET_CODE_COMBINATION_ID,'ALL','Y','FULL_DESCRIPTION')) AS DESCRIPTION
    FROM
      XCC_BUDGET_ACCOUNTS BudgetAccount
      , FND_KF_STR_INSTANCES_VL FlexStructInstanc
    WHERE
      BudgetAccount.BUDGET_CHART_OF_ACCOUNTS_ID = FlexStructInstanc.STRUCTURE_INSTANCE_NUMBER
    AND (
        10052) = FlexStructInstanc.APPLICATION_ID
    AND (
        'XCC') = FlexStructInstanc.KEY_FLEXFIELD_CODE)
  ,GL_CODE_COMBINATION AS
  (
    SELECT
      /*+ qb_name(BudgetPKFFBIVO) */
      BIFlexfieldEO.BUDGET_CODE_COMBINATION_ID                                                                                                                                                                                                                                                                               AS s_g_0
      , BIFlexfieldEO.BUDGET_CHART_OF_ACCOUNTS_ID                                                                                                                                                                                                                                                                            AS s_g_1
      , BIFlexfieldEO.SEGMENT_VALUE1||'-'||BIFlexfieldEO.SEGMENT_VALUE2||'-'||BIFlexfieldEO.SEGMENT_VALUE3||'-'||BIFlexfieldEO.SEGMENT_VALUE4||'-'||BIFlexfieldEO.SEGMENT_VALUE5||'-'||BIFlexfieldEO.SEGMENT_VALUE6||'-'||BIFlexfieldEO.SEGMENT_VALUE7||'-'||BIFlexfieldEO.SEGMENT_VALUE8||'-'||BIFlexfieldEO.SEGMENT_VALUE9 AS CONCAT_VALUES
      ,BIFlexfieldEO.SEGMENT_VALUE1
      ,BIFlexfieldEO.SEGMENT_VALUE2
      ,BIFlexfieldEO.SEGMENT_VALUE3
      ,BIFlexfieldEO.SEGMENT_VALUE4
      ,BIFlexfieldEO.SEGMENT_VALUE5
      ,BIFlexfieldEO.SEGMENT_VALUE6
      ,BIFlexfieldEO.SEGMENT_VALUE7
      ,BIFlexfieldEO.SEGMENT_VALUE8
      ,BIFlexfieldEO.SEGMENT_VALUE9
    FROM
      XCC_BUDGET_ACCOUNTS BIFlexfieldEO)
----Main Query-----	
SELECT
  COA.NAME         AS CHART_OF_ACCOUNTS
  ,COA.DESCRIPTION AS DESCRIPTION
  ,GL.CONCAT_VALUES
  ,BD.BUDGET_AMOUNT
  ,BD.FUNDS_AVAILABLE_AMOUNT
  ,BD.OBLIGATION_AMOUNT
  ,BD.ACTUAL_AMOUNT
  ,BD.COMMITMENT_AMOUNT
  ,BD.UNRELEASED_BUDGET_AMOUNT
  ,BD.BAL_INIT_BUDGET
  ,BD.BUDGET_ADJUSTMENT_AMOUNT
  ,BD.CURRENCY_CODE
  ,BD.PERIOD_NAME
  ,BD.CONTROL_BUDGET
  ,GL.SEGMENT_VALUE1
  ,GL.SEGMENT_VALUE2
  ,GL.SEGMENT_VALUE3
  ,GL.SEGMENT_VALUE4
  ,GL.SEGMENT_VALUE5
  ,GL.SEGMENT_VALUE6
  ,GL.SEGMENT_VALUE7
  ,GL.SEGMENT_VALUE8
  ,GL.SEGMENT_VALUE9
  ,
  CASE
  WHEN
    BD.BUDGET_AMOUNT !=0
    AND BD.BUDGET_AMOUNT IS NOT NULL
  THEN
    BD.FUNDS_AVAILABLE_AMOUNT *100/NVL(BD.BUDGET_AMOUNT,0)
  ELSE
    NULL
  END AS FUNDS_AVAILABLE_PERCENTAGE
FROM
  (
    SELECT
      SUM(BD.BUDGET_AMOUNT)            AS BUDGET_AMOUNT
      ,SUM(BD.FUNDS_AVAILABLE_AMOUNT)  AS FUNDS_AVAILABLE_AMOUNT
      ,SUM(BD.OBLIGATION_AMOUNT)       AS OBLIGATION_AMOUNT
      ,SUM(BD.ACTUAL_AMOUNT)           AS ACTUAL_AMOUNT
      ,SUM(BD.COMMITMENT_AMOUNT)       AS COMMITMENT_AMOUNT
      ,SUM(BD.UNRELEASED_BUDGET_AMOUNT)AS UNRELEASED_BUDGET_AMOUNT
      ,SUM(BD.BAL_INIT_BUDGET)         AS BAL_INIT_BUDGET
      ,SUM(BD.BUDGET_ADJUSTMENT_AMOUNT)AS BUDGET_ADJUSTMENT_AMOUNT
      ,BD.CURRENCY_CODE                AS CURRENCY_CODE
      ,BD.PERIOD_NAME                  AS PERIOD_NAME
      ,BD.NAME                         AS CONTROL_BUDGET
      ,BD.BUDGET_CCID
      ,BD.BUDGET_CHART_OF_ACCOUNTS_ID
      ,BD.ledger_id
    FROM
      BUDGET_DETAILS BD
    WHERE
      1 =1
    GROUP BY
      BD.CURRENCY_CODE
      ,BD.PERIOD_NAME
      ,BD.NAME
      ,BD.BUDGET_CCID
      ,BD.BUDGET_CCID
      ,BD.BUDGET_CHART_OF_ACCOUNTS_ID
      ,BD.ledger_id) BD
      ,CHART_OF_ACCOUNT COA
      ,GL_CODE_COMBINATION GL
WHERE
  1                                =1
AND BD.BUDGET_CCID                 = COA.BUDGET_CODE_COMBINATION_ID
AND BD.BUDGET_CCID                 = GL.s_g_0(+)
AND BD.BUDGET_CHART_OF_ACCOUNTS_ID = GL.s_g_1(+)
  -- AND COA.NAME                       = 'SFC KSA Budget'
AND BD.LEDGER_ID = :p_Ledger
AND (
    (
      GL.SEGMENT_VALUE1 ) IN (:P_Segment1)
  OR COALESCE (:P_Segment1,NULL) IS NULL )
AND (
    (
      GL.SEGMENT_VALUE2 ) IN (:P_Segment2)
  OR COALESCE (:P_Segment2,NULL) IS NULL )
AND (
    (
      GL.SEGMENT_VALUE3 ) IN (:P_Segment3)
  OR COALESCE (:P_Segment3,NULL) IS NULL )
AND (
    (
      GL.SEGMENT_VALUE4 ) IN (:P_Segment4)
  OR COALESCE (:P_Segment4,NULL) IS NULL )
AND (
    (
      GL.SEGMENT_VALUE5 ) IN (:P_Segment5)
  OR COALESCE (:P_Segment5,NULL) IS NULL )
AND (
    (
      GL.SEGMENT_VALUE6 ) IN (:P_Segment6)
  OR COALESCE (:P_Segment6,NULL) IS NULL )
AND (
    (
      GL.SEGMENT_VALUE7 ) IN (:P_Segment7)
  OR COALESCE (:P_Segment7,NULL) IS NULL )
AND (
    (
      GL.SEGMENT_VALUE8 ) IN (:P_Segment8)
  OR COALESCE (:P_Segment8,NULL) IS NULL )
AND (
    (
      GL.SEGMENT_VALUE9 ) IN (:P_Segment9)
  OR COALESCE (:P_Segment9,NULL) IS NULL )
AND (
    (
      BD.CURRENCY_CODE ) IN (:P_Currency)
  OR COALESCE (:P_Currency,NULL) IS NULL )
AND (
    (
      BD.PERIOD_NAME ) IN (:P_Period)
  OR COALESCE (:P_Period,NULL) IS NULL )
AND (
    (
      BD.CONTROL_BUDGET) IN (:P_Control_Budget)
  OR COALESCE (:P_Control_Budget,NULL) IS NULL )