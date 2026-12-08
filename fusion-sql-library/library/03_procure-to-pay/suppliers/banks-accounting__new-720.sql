-- ============================================================
-- REPORT  : Banks Accounting (suppliers)
-- MODULE  : 03_procure-to-pay / suppliers
-- TABLES  : POZ_DF_SCORING_CRITERIA, POZ_SUPPLIERS
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 720.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : banks, accounting
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
WITH SAWITH0 AS
  (
    select
      T5552905.C284861993 as c3
    , T5552905.C383289622 as c4
    , T5552905.C323161287 as c5
    , T5552905.C346699663 as c7
    , T5552905.C202471248 as c9
    , T5552905.C387188304 as c11
    , T5552905.C119154070 as c12
    , T5552905.C430478867 as c14
    , T5552905.C507754786 as c15
    , T5552905.C105705226 as c16
    , T5552905.C15572668  as c17
    , T5552905.C185752309 as c18
    from
      (
        SELECT
          V455434985.QUESTION_NAME1           AS C284861993
        , V455434985.QUESTION_NAME            AS C383289622
        , V448314251.SEGMENT1                 AS C323161287
        , V225003140.QUESTION_TYPE            AS C346699663
        , V225003140.ACC_RESPONSE_TEXT        AS C202471248
        , V225003140.AGGREGATE_RESPONSE_FLAG  AS C387188304
        , V225003140.ACC_RESPONSE_ID          AS C119154070
        , V225003140.RESPONSE_REPOSITORY_ID1  AS C361036362
        , V225003140.RESPONSE_TYPE            AS C430478867
        , V225003140.RESPONSE_VALUE_TXT       AS C507754786
        , V225003140.RESPONSE_VALUE_DATE      AS C105705226
        , V225003140.RESPONSE_VALUE_DATETIME  AS C15572668
        , V225003140.RESPONSE_VALUE_NUM       AS C185752309
        , V327536137.CRITERION_ID             AS C229190129
        , V225003140.RESP_REPOSITORY_VALUE_ID AS PKA_RespRepositoryValueId0
        , V225003140.QUESTION_ID1             AS PKA_QuestionQuestionId0
        , V455434985.QUESTION_ID              AS PKA_QuestionId0
        , V455434985.QUESTION_ID1             AS PKA_QuestionId10
        , V448314251.VENDOR_ID557             AS PKA_VendorId0
        FROM
          (
            SELECT
              RespRepositoryValue.ACC_RESPONSE_ID
            , RespRepositoryValue.ACC_RESPONSE_TEXT
            , RespRepositoryValue.RESP_REPOSITORY_VALUE_ID
            , RespRepositoryValue.RESPONSE_VALUE_DATE
            , RespRepositoryValue.RESPONSE_VALUE_DATETIME
            , RespRepositoryValue.RESPONSE_VALUE_NUM
            , RespRepositoryValue.RESPONSE_VALUE_TXT
            , RepResponse.QUESTION_ID
            , RepResponse.RESPONSE_REPOSITORY_ID AS RESPONSE_REPOSITORY_ID1
            , RepResponse.SUPPLIER_ID
            , Question.QUESTION_ID AS QUESTION_ID1
            , Question.QUESTION_TYPE
            , Question.RESPONSE_TYPE
            , RepResponse.AGGREGATE_RESPONSE_FLAG
            FROM
              POQ_ALL_RESP_REPOS_VALUES_V RespRepositoryValue
            , POQ_RESPONSE_REPOSITORY     RepResponse
            , POQ_QUESTIONS               Question
            WHERE
              (
                RespRepositoryValue.RESPONSE_REPOSITORY_ID(+) = RepResponse.RESPONSE_REPOSITORY_ID
                AND RepResponse.QUESTION_ID                   = Question.QUESTION_ID(+)
              )
              AND
              (
                (
                  (
                    (
                      (
                        RepResponse.RESPONSE_STATUS = 'ACTIVE'
                      )
                    )
                    OR
                    (
                      (
                        RepResponse.RESPONSE_STATUS = 'ARCHIVED'
                      )
                    )
                  )
                )
              )
          )
          V225003140
        , (
            SELECT
              Question.QUESTION_ID
            , Question.QUESTION_NAME
            , QuestionStructure.BRANCH_LEVEL
            , QuestionStructure.QUESTION_ID AS QUESTION_ID2
            , QuestionStructure.ROOT_QUESTION_ID
            , ChildQuestion.QUESTION_ID   AS QUESTION_ID1
            , ChildQuestion.QUESTION_NAME AS QUESTION_NAME1
            FROM
              POQ_QUESTIONS            Question
            , POQ_QUESTION_STRUCTURE_V QuestionStructure
            , POQ_QUESTIONS            ChildQuestion
            WHERE
              Question.QUESTION_ID              = QuestionStructure.ROOT_QUESTION_ID
              AND QuestionStructure.QUESTION_ID = ChildQuestion.QUESTION_ID
          )
          V455434985
        , (
            SELECT
              Supplier.SEGMENT1
            , Supplier.VENDOR_ID AS VENDOR_ID557
            FROM
              POZ_SUPPLIERS Supplier
          )
          V448314251
        , (
            SELECT
              DataFoxScoringCriteriaPEO.CRITERION_ID
            , DataFoxScoringCriteriaPEO.VENDOR_ID
            FROM
              poz_df_scoring_criteria DataFoxScoringCriteriaPEO
          )
          V327536137
        WHERE
          (
            V225003140.QUESTION_ID      = V455434985.QUESTION_ID1
            AND V225003140.SUPPLIER_ID  = V448314251.VENDOR_ID557(+)
            AND V448314251.VENDOR_ID557 = V327536137.VENDOR_ID(+)
          )
          AND
          (
            (
              (
                V448314251.SEGMENT1 = '11492'
              )
            )
            AND
            (
              (
                V455434985.QUESTION_NAME = 'Bank Accounts'
              )
            )
            AND
            (
              (
                V455434985.QUESTION_NAME1 != 'Bank Accounts'
              )
            )
            AND
            (
              (
                (
                  V225003140.AGGREGATE_RESPONSE_FLAG = 'N'
                )
              )
              OR
              (
                (
                  V225003140.AGGREGATE_RESPONSE_FLAG IS NULL
                )
              )
            )
          )
      )
      T5552905
  )
, SAWITH1 AS
  (
    select
      D1.c3 as c3
    , D1.c4 as c4
    , D1.c5 as c5
    , case
        when D1.c7 = 'INPUT_BOX'
          then
          case
            when D1.c14 in ('MULTIPLE_LINE_TEXT'
                          , 'SINGLE_LINE_TEXT'
                          , 'URL')
              then D1.c15
            when D1.c14 = 'DATE'
              then cast(D1.c16 as CHARACTER ( 1000 ) )
            when D1.c14 = 'DATE_AND_TIME'
              then cast(D1.c17 as CHARACTER ( 1000 ) )
            when D1.c14 = 'NUMBER'
              then cast(D1.c18 as CHARACTER ( 1000 ) )
          end
        when D1.c7 in ('MCMS'
                     , 'MCSS')
          then
          case
            when D1.c9 = 'UNSPECIFIED_AGENCY'
              then D1.c9
              else D1.c9
          end
      end   as c6
    , D1.c7 as c7
    , case
        when D1.c14 in ('MULTIPLE_LINE_TEXT'
                      , 'SINGLE_LINE_TEXT'
                      , 'URL')
          then D1.c15
        when D1.c14 = 'DATE'
          then cast(D1.c16 as CHARACTER ( 1000 ) )
        when D1.c14 = 'DATE_AND_TIME'
          then cast(D1.c17 as CHARACTER ( 1000 ) )
        when D1.c14 = 'NUMBER'
          then cast(D1.c18 as CHARACTER ( 1000 ) )
      end    as c8
    , D1.c9  as c9
    , D1.c11 as c11
    , D1.c12 as c12
    from
      SAWITH0 D1
  )
, SAWITH2 AS
  (
    select
      T5552906.C389230568 as c1
    , T5552906.C164164071 as c2
    from
      (
        SELECT
          V72673585.MEANING             AS C389230568
        , V72673585.LOOKUP_CODE         AS C164164071
        , V72673585.LANGUAGE            AS C343259318
        , V72673585.LOOKUP_TYPE         AS C417433804
        , V72673585.VIEW_APPLICATION_ID AS C456636657
        , V72673585.SET_ID              AS C497682495
        FROM
          FND_LOOKUP_VALUES_TL V72673585
        WHERE
          (
            (
              (
                V72673585.LOOKUP_TYPE = 'ORA_POQ_SUPPLIER_BC_AGENCY'
              )
            )
            AND
            (
              (
                V72673585.VIEW_APPLICATION_ID = 0
              )
            )
            AND
            (
              (
                V72673585.SET_ID = 0
              )
            )
            AND
            (
              (
                V72673585.LANGUAGE = 'US'
              )
            )
          )
      )
      T5552906
  )
, SAWITH3 AS
  (
    select
      D1.c7  as c2
    , D1.c8  as c3
    , D1.c9  as c4
    , D2.c1  as c5
    , D1.c11 as c6
    , D1.c12 as c7
    , D1.c3  as c8
    , D1.c4  as c9
    , D1.c5  as c10
    , D1.c6  as c11
    from
      SAWITH1 D1
      left outer join
        SAWITH2 D2
        On
          D1.c9 = D2.c2
  )
, SAWITH4 AS
  (
    select
      case
        when D901.c6  = 'Y'
          and D901.c7 = -99
          then 'Multiple'
          else
          case
            when D901.c2 = 'INPUT_BOX'
              then D901.c3
            when D901.c2 in ('MCMS'
                           , 'MCSS')
              then
              case
                when D901.c4 = 'UNSPECIFIED_AGENCY'
                  then nvl(D901.c5 , D901.c4)
                  else D901.c4
              end
          end
      end      as c2
    , D901.c8  as c3
    , D901.c9  as c4
    , D901.c10 as c5
    , D901.c11 as c6
    from
      SAWITH3 D901
  )
select
  -- D1.c1 as c1
-- , D1.c2 as c2
 D1.c3 as Child_question
 -- D1.c4 as Parent_question
, D1.c5 as Supplier
, D1.c6 as Response_value
from
  (
    select distinct
      0     as c1
    , D1.c2 as c2
    , D1.c3 as c3
    , D1.c4 as c4
    , D1.c5 as c5
    , D1.c6 as c6
    from
      SAWITH4 D1
    order by
      c5
    , c4
    , c3
    , c2
    , c6
  )
  D1
where
  rownum <= 75001