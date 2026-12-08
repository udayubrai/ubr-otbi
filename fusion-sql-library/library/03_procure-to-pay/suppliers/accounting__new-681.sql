-- ============================================================
-- REPORT  : Accounting (suppliers)
-- MODULE  : 03_procure-to-pay / suppliers
-- TABLES  : POZ_SUPPLIERS
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 681.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : accounting
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
with supplier as
  (
    SELECT
      Supplier.SEGMENT1
    , Supplier.VENDOR_ID AS VENDOR_ID557
    FROM
      POZ_SUPPLIERS           Supplier
    , POQ_RESPONSE_REPOSITORY RepResponse
    WHERE
      RepResponse.supplier_id= Supplier.vendor_id
  )
, parent_question as
  (
    select
      Question.QUESTION_NAME
    , Question.RESPONSE_TYPE
    , Question.QUESTION_TYPE
    , RepResponse.supplier_id
    , question.question_id
    , represponse.RESPONSE_REPOSITORY_ID AS RESPONSE_REPOSITORY_ID1
    , RepResponse.RESPONSE_STATUS
    , RepResponse.AGGREGATE_RESPONSE_FLAG
    from
      POQ_QUESTIONS           Question
    , POQ_RESPONSE_REPOSITORY RepResponse
      -- ,POQ_QUESTION_STRUCTURE_V QuestionStructure
    WHERE
      question.question_id       = RepResponse.question_id
      AND Question.QUESTION_NAME = 'Major Specialty'
      AND
      (
        RepResponse.RESPONSE_STATUS    = 'ACTIVE'
        OR RepResponse.RESPONSE_STATUS = 'ARCHIVED'
      )
  )
, child_question as
  (
    select
      ChildQuestion.QUESTION_NAME AS QUESTION_NAME1
    , QuestionStructure.ROOT_QUESTION_ID
    , represponse.RESPONSE_REPOSITORY_ID AS RESPONSE_REPOSITORY_ID1
    , RepResponse.RESPONSE_STATUS
    , RepResponse.AGGREGATE_RESPONSE_FLAG
    from
      POQ_QUESTIONS            ChildQuestion
    , POQ_QUESTION_STRUCTURE_V QuestionStructure
    , POQ_RESPONSE_REPOSITORY  RepResponse
    where
      1                                 =1
      AND QuestionStructure.QUESTION_ID = ChildQuestion.QUESTION_ID
      AND childquestion.question_id     = RepResponse.question_id
      AND childquestion.QUESTION_NAME   ='Media'
      AND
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
, response as
  (
    SELECT
      RespRepositoryValue.ACC_RESPONSE_TEXT
    , RespRepositoryValue.RESPONSE_REPOSITORY_ID
    from
      POQ_ALL_RESP_REPOS_VALUES_V RespRepositoryValue
  )
select  distinct
  supplier.segment1
, parent_question.QUESTION_NAME
, child_question.QUESTION_NAME1
, parent_question.RESPONSE_TYPE
  -- , child_question.RESPONSE_REPOSITORY_ID1
, child_question.RESPONSE_STATUS
, child_question.AGGREGATE_RESPONSE_FLAG
, response.ACC_RESPONSE_TEXT
, QUESTION_TYPE
from
  parent_question
, supplier
, child_question
, response
WHERE
  supplier.vendor_id557                      =parent_question.supplier_id
  and child_question.ROOT_QUESTION_ID        =parent_question.question_id
  AND child_question.RESPONSE_REPOSITORY_ID1=response.RESPONSE_REPOSITORY_ID
  and Supplier.SEGMENT1                      ='11492'