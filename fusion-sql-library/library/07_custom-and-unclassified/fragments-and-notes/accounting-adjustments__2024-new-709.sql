-- ============================================================
-- REPORT  : Accounting Adjustments (fragments-and-notes)
-- MODULE  : 07_custom-and-unclassified / fragments-and-notes
-- TABLES  : FND_KF_STR_INSTANCES_VL
-- PARAMS  : :P_CURRENCY, :P_SEGMENT1, :P_SEGMENT2, :P_SEGMENT3, :P_SEGMENT4, :P_SEGMENT5, :P_SEGMENT6, :P_SEGMENT7, :P_SEGMENT8, :P_SEGMENT9
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 709.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : accounting, adjustments
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
WITH SAWITH0 AS
  (
    select
      /*+ inline */
      T2466573.C512686943      as c9
      , T2466573.C340063633    as c10
      , T2466573.C88648953     as c11
      , T2466573.C103211470    as c12
      , T2466573.C108328340    as c13
      , T2466573.C526928093    as c14
      , T2466573.C377721838    as c15
      , T2466573.C123884263    as c16
      , T2466573.C296060184    as c17
      , T2466573.C59863386     as c18
      , T2466573.CURRENCY_CODE as c19
      , T2466573.PKA_PeriodName0 as c20
	   
    from
      (
        SELECT
          V185162792.NAME                       AS C512686943
          , V259235703.CONCAT_VALUES            AS C340063633
          , V510197649.BUDGET_AMOUNT            AS C88648953
          , V510197649.FUNDS_AVAILABLE_AMOUNT   AS C103211470
          , V510197649.OBLIGATION_AMOUNT        AS C108328340
          , V510197649.ACTUAL_AMOUNT            AS C526928093
          , V510197649.COMMITMENT_AMOUNT        AS C377721838
          , V510197649.UNRELEASED_BUDGET_AMOUNT AS C123884263
          , V510197649.BAL_INIT_BUDGET          AS C296060184
          , V510197649.BUDGET_ADJUSTMENT_AMOUNT AS C59863386
          , V510197649.CONTROL_BUDGET_ID        AS PKA_ControlBudgetId0
          , V510197649.BUDGET_CCID              AS PKA_BudgetCcid0
          , V510197649.PERIOD_NAME              AS PKA_PeriodName0
          , V185162792.STRUCTURE_INSTANCE_ID    AS PKA_FlexStructInstancStructur0
          , V259235703.s_g_0                    AS PKA_s_g_00
          , V510197649.CURRENCY_CODE
        FROM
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
              , ControlBudget.CURRENCY_CODE
            FROM
              XCC_BALANCES_V Balance
              , XCC_CONTROL_BUDGETS ControlBudget
            WHERE
              Balance.CONTROL_BUDGET_ID = ControlBudget.CONTROL_BUDGET_ID ) V510197649
          , (
            SELECT
              BudgetAccount.BUDGET_CODE_COMBINATION_ID
              , FlexStructInstanc.NAME
              , FlexStructInstanc.STRUCTURE_INSTANCE_ID
            FROM
              XCC_BUDGET_ACCOUNTS BudgetAccount
              , FND_KF_STR_INSTANCES_VL FlexStructInstanc
            WHERE
              BudgetAccount.BUDGET_CHART_OF_ACCOUNTS_ID = FlexStructInstanc.STRUCTURE_INSTANCE_NUMBER
            AND (
                10052) = FlexStructInstanc.APPLICATION_ID
            AND (
                'XCC') = FlexStructInstanc.KEY_FLEXFIELD_CODE) V185162792
          , (
            SELECT
              /*+ qb_name(BudgetPKFFBIVO) */
              BIFlexfieldEO.BUDGET_CODE_COMBINATION_ID    AS s_g_0
                         , BIFlexfieldEO.BUDGET_CHART_OF_ACCOUNTS_ID AS s_g_1
                         , (decode(BIFlexfieldEO.BUDGET_CHART_OF_ACCOUNTS_ID
                         ,5002,BIFlexfieldEO.SEGMENT_VALUE1
                  ,5001  ,BIFlexfieldEO.SEGMENT_VALUE1||'-'||BIFlexfieldEO.SEGMENT_VALUE2
                    ,8001,BIFlexfieldEO.SEGMENT_VALUE1||'-'||BIFlexfieldEO.SEGMENT_VALUE2||'-'||BIFlexfieldEO.SEGMENT_VALUE3||'-'||BIFlexfieldEO.SEGMENT_VALUE4||'-'||BIFlexfieldEO.SEGMENT_VALUE5||'-'||BIFlexfieldEO.SEGMENT_VALUE6||'-'||BIFlexfieldEO.SEGMENT_VALUE7||'-'||BIFlexfieldEO.SEGMENT_VALUE8||'-'||BIFlexfieldEO.SEGMENT_VALUE9
                      ,null)) AS CONCAT_VALUES
              , BIFlexfieldEO.SEGMENT_VALUE1
              ,BIFlexfieldEO.SEGMENT_VALUE2
              ,BIFlexfieldEO.SEGMENT_VALUE3
              ,BIFlexfieldEO.SEGMENT_VALUE4
              ,BIFlexfieldEO.SEGMENT_VALUE5
              ,BIFlexfieldEO.SEGMENT_VALUE6
              ,BIFlexfieldEO.SEGMENT_VALUE7
              ,BIFlexfieldEO.SEGMENT_VALUE8
              ,BIFlexfieldEO.SEGMENT_VALUE9
            FROM
              XCC_BUDGET_ACCOUNTS BIFlexfieldEO) V259235703
        WHERE
          (
            V510197649.BUDGET_CCID                   = V185162792.BUDGET_CODE_COMBINATION_ID
          AND V510197649.BUDGET_CCID                 = V259235703.s_g_0(+)
          AND V510197649.BUDGET_CHART_OF_ACCOUNTS_ID = V259235703.s_g_1(+))
        AND (
            (
              (
                V185162792.NAME = 'SFC KSA Budget' ) ) )) T2466573)
  , SAWITH1 AS
  (
    select
      /*+ inline */
      sum(D1.c11)   as c1
      , sum(D1.c12) as c2
      , sum(D1.c13) as c3
      , sum(D1.c14) as c4
      , sum(D1.c15) as c5
      , sum(D1.c16) as c6
      , sum(D1.c17) as c7
      , sum(D1.c18) as c8
      , D1.c9       as c9
      , D1.c10      as c10
      , D1.c19      as c11
	  , D1.C20
    from
      SAWITH0 D1
    group by
      D1.c9
      , D1.c10
      , D1.c19
	   , D1.C20)
select
  -- D1.c1    as c1
  D1.c2    as Chart_of_Accounts
  , D1.c3  as Concatenated_segments
  , D1.c4  as Budget_Adjustments
  , D1.c5  as Initial_Budget
  , D1.c6  as Total_Budget
  , D1.c7  as Unreleased_Budget
  , D1.c8  as Commitments
  , D1.c9  as Expenditures
  , D1.c10 as Obligation
  , D1.c11 as Funds_Available_Amount
  , D1.c12 as Funds_Available_percentage
  , D1.c13 as CURRENCY_CODE
  , D1.c20 as PERIOD_NAME
  , Segment1
  , Segment2
  , Segment3
  , Segment4
  , Segment5
  , Segment6
  , Segment7
  , Segment8
  , Segment9
from
  (
    select
      0                                    as c1
      , D1.c9                              as c2
      , D1.c10                             as c3
      , D1.c8                              as c4
      , D1.c7                              as c5
      , D1.c1                              as c6
      , D1.c6                              as c7
      , D1.c5                              as c8
      , D1.c4                              as c9
      , D1.c3                              as c10
      , D1.c2                              as c11
      , D1.c11                             as c13
      , D1.c20
      , regexp_substr(D1.c10,'[^.-]+',1,1) as Segment1
      , regexp_substr(D1.c10,'[^.-]+',1,2) as Segment2
      , regexp_substr(D1.c10,'[^.-]+',1,3) as Segment3
      , regexp_substr(D1.c10,'[^.-]+',1,4) as Segment4
      , regexp_substr(D1.c10,'[^.-]+',1,5) as Segment5
      , regexp_substr(D1.c10,'[^.-]+',1,6) as Segment6
      , regexp_substr(D1.c10,'[^.-]+',1,7) as Segment7
      , regexp_substr(D1.c10,'[^.-]+',1,8) as Segment8
      , regexp_substr(D1.c10,'[^.-]+',1,9) as Segment9
      ,
      case
      when
        D1.c1 not in (0)
        and not D1.c1 is null
      then
        D1.c2 * 100 / nullif( D1.c1, 0)
      else
        NULL
      end as c12
    from
      SAWITH1 D1
    order by
      c2
      , c3 ) D1
where
  1=1
AND (
    (
      Segment1 ) IN (:P_Segment1)
  OR COALESCE (:P_Segment1,NULL) IS NULL )
AND (
    (
      Segment2 ) IN (:P_Segment2)
  OR COALESCE (:P_Segment2,NULL) IS NULL )
AND (
    (
      Segment3 ) IN (:P_Segment3)
  OR COALESCE (:P_Segment3,NULL) IS NULL )
AND (
    (
      Segment4 ) IN (:P_Segment4)
  OR COALESCE (:P_Segment4,NULL) IS NULL )
AND (
    (
      Segment5 ) IN (:P_Segment5)
  OR COALESCE (:P_Segment5,NULL) IS NULL )
AND (
    (
      Segment6 ) IN (:P_Segment6)
  OR COALESCE (:P_Segment6,NULL) IS NULL )
AND (
    (
      Segment7 ) IN (:P_Segment7)
  OR COALESCE (:P_Segment7,NULL) IS NULL )
AND (
    (
      Segment8 ) IN (:P_Segment8)
  OR COALESCE (:P_Segment8,NULL) IS NULL )
AND (
    (
      Segment9 ) IN (:P_Segment9)
  OR COALESCE (:P_Segment9,NULL) IS NULL )
AND (
    (
      D1.c13 ) IN (:P_Currency)
  OR COALESCE (:P_Currency,NULL) IS NULL )