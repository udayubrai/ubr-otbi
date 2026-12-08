-- ============================================================
-- REPORT  : Query (planning)
-- MODULE  : 04_plan-make-move / planning
-- TABLES  : MSC_CALENDARS, MSC_PLAN_DEFINITIONS
-- PARAMS  : :P_PLAN_NAME
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 435.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : query
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
WITH input_date AS
  (
    SELECT
      TRUNC(plan_start_date) plan_start_date
      , calendar_code
    FROM
      msc_plan_definitions
      , MSC_CALENDARS
    WHERE
      plan_id IN (:p_plan_name)
    AND calendar_name = 'TEC:TSE_CAL' )
  , wk_dates AS
  (
    SELECT
      /*+ MATERIALIZE */
      rownum id
      , d wk_strt_date
      , NEXT_DATE-3 wk_end_date
    FROM
      (
        SELECT
          ind.plan_start_date + rownum+27 AS d
        FROM
          input_date ind
        CONNECT BY level <= 67 )
                                                    , MSC_CAL_WEEK_START_DATES mcw
                                                    , input_date ind WHERE TO_CHAR(d,'DY') NOT IN ('6'
                                                    ,'7')
      AND TRUNC(d) = TRUNC(mcw.WEEK_START_DATE)
      AND TRUNC(d) < TRUNC(ind.plan_start_date)+99
      -- and trunc(d) > trunc(sysdate)+29
      AND mcw.calendar_code = ind.calendar_code )
  SELECT
    *
  FROM
    (
      SELECT
        rownum id
        ,to_char (dts, 'dd-Mon-YYYY', 'nls_date_language = American') dts
        , NULL AS PERIOD
      FROM
        (
          SELECT
            TRUNC(plan_start_date) + rownum-1 AS dts
          FROM
            input_date ind
          CONNECT BY level <=
          (
            SELECT
              TRUNC(wk_dates.wk_strt_date) wk_strt_date
            FROM
              wk_dates
            WHERE
              rownum=1 ) - TRUNC(ind.plan_start_date) ) WHERE TO_CHAR(dts,'DY') NOT IN ('6'
                                                                                       ,'7') ) pivot (MAX(dts)
    FOR id IN ( '1' AS Day1 , '2' AS day2 , '3' AS day3 , '4' AS day4 , '5' AS day5 , '6' AS day6 , '7' AS day7 , '8' AS day8 , '9' AS day9 , '10' AS day10 , '11' AS day11 , '12' AS day12 , '13' AS day13 , '14' AS day14 , '15' AS day15 , '16' AS day16 , '17' AS day17 , '18' AS day18 , '19' AS day19 , '20' AS day20 ))