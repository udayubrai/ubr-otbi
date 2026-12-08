-- ============================================================
-- REPORT  : Query (planning)
-- MODULE  : 04_plan-make-move / planning
-- TABLES  : MSC_PLAN_DEFINITIONS
-- PARAMS  : :P_PLAN_NAME
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 385.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : query
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
with input_date as
  (
    select
      trunc(plan_start_date) plan_start_date
    from
      msc_plan_definitions
    where
      plan_id IN (:p_plan_name)
  )
SELECT *
FROM
  (
    SELECT
      rownum                                                    id
    , to_char(d, 'dd-Mon-YYYY', 'nls_date_language = American') wk_strt_date
      -- , NEXT_DATE-3 wk_end_date
    FROM
      (
        SELECT
          TRUNC(plan_start_date) + rownum+27 AS d
        FROM
          input_date
          CONNECT BY level <= 70
      )
    , ZMM_SR_WEEK_START_DATES mcw
    WHERE
      TO_CHAR(d,'DY') NOT IN ('6'
                            ,'7')
      AND TRUNC(d)          = TRUNC(mcw.WEEK_START_DATE)
      AND TRUNC(d)          < TRUNC(SYSDATE)+99
      -- AND mcw.calendar_code = 11002
  )
  pivot (MAX(wk_strt_date) FOR id IN ( 1 AS W1
                                    , 2  AS W2
                                    , 3  AS W3
                                    , 4  AS W4
                                    , 5  AS W5
                                    , 6  AS W6
                                    , 7  AS W7
                                    , 8  AS W8
                                    , 9  AS W9
                                    , 10 AS W10))