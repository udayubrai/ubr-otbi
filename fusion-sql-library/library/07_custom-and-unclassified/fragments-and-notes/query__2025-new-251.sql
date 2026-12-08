-- ============================================================
-- REPORT  : Query (fragments-and-notes)
-- MODULE  : 07_custom-and-unclassified / fragments-and-notes
-- TABLES  : 
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2025/new 251@2025-01-07_130708 (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : query
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
Select
  D1-D
  , TO_CHAR(d,'DY') D_day
  , TO_CHAR(d1,'DY') D1_Day
FROM
  (
    SELECT
      sysdate       AS d
      , Sysdate+ 10 As D1
      
    FROM
      DUAL )
	  
	  
	  
	  
	  SELECT  COUNT (*) AS num_weekdays
		FROM	dual
		WHERE   TO_CHAR ( sysdate + LEVEL
				, 'DY'
				, 'NLS_DATE_LANGUAGE=ENGLISH'
				) NOT IN ('SAT', 'SUN') 
		CONNECT BY LEVEL <= (sysdate+7) - (sysdate-7)