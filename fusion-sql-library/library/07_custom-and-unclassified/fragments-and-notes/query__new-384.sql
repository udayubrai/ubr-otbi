-- ============================================================
-- REPORT  : Query (fragments-and-notes)
-- MODULE  : 07_custom-and-unclassified / fragments-and-notes
-- TABLES  : 
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : new 384.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : query
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
	WITH  wk_dates AS
	  (
		SELECT
		  /*+ MATERIALIZE */
		  rownum      id
		, d           wk_strt_date
		, d+6 Week_Start_Date
		-- , NEXT_DATE wk_end_date
		FROM
		  (
			SELECT
			  sysdate + rownum-30 AS d
			FROM
			  dual
			  CONNECT BY level <= 30
		  )
		WHERE
		  TO_CHAR(d,'DY') NOT IN ('6'
								,'7')
		  -- AND TRUNC(d) = TRUNC(mcw.WEEK_START_DATE)
		  -- AND TRUNC(d) < TRUNC(SYSDATE) - 30
		  -- and trunc(d) > trunc(sysdate)+29
	  )
	  select * from wk_dates
	  