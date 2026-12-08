-- ============================================================
-- REPORT  : Query (planning)
-- MODULE  : 04_plan-make-move / planning
-- TABLES  : MSC_CALENDARS, MSC_PLAN_DEFINITIONS
-- PARAMS  : :P_PLAN_NAME
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 458.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : query
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
with input_date as
	(
		select
			trunc(plan_start_date) plan_start_date
		 , calendar_code
		from
			msc_plan_definitions
			, MSC_CALENDARS
			
		where
			plan_id IN (:p_plan_name)
			AND calendar_name = 'TEC:TSE_CAL'
	)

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
		  , MSC_CAL_WEEK_START_DATES mcw
		  , input_date               ind
		WHERE
			TO_CHAR(d,'DY') NOT IN ('6'
								  ,'7')
			AND TRUNC(d)          = TRUNC(mcw.WEEK_START_DATE)
			AND TRUNC(d)          < TRUNC(ind.plan_start_date)+99
			AND mcw.calendar_code = ind.calendar_code
			
			
			
			
			with input_date as
	(
		select
			trunc(plan_start_date) plan_start_date
		 , calendar_code
		from
			msc_plan_definitions
			, MSC_CALENDARS
			
		where
			plan_id IN (:p_plan_name)
			AND calendar_name = 'TEC:TSE_CAL'
	)

		SELECT
			rownum                                                          id
		  , to_char (dts, 'dd-Mon-YYYY', 'nls_date_language = American')    dts
		  , NULL                                                         AS PERIOD
		FROM
			(
				SELECT
					TRUNC(plan_start_date) + rownum-1 AS dts
				FROM
					input_date
					CONNECT BY level <= 28
			)
		WHERE
			TO_CHAR(dts,'DY') NOT IN ('6'
									,'7')
