-- ============================================================
-- REPORT  : Query (fragments-and-notes)
-- MODULE  : 07_custom-and-unclassified / fragments-and-notes
-- TABLES  : 
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2024/new 189.sql (last saved 2025-07-28)
-- FAMILY  : none (single query)
-- TAGS    : query
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
select cast(to_char('26/06/1986', 'dd/mm/yyyy') as DATE ) from dual
select cast ('1997-10-22' as date)


SELECT  CAST(
 FROM_TZ (
          CAST (to_char(to_date('26/06/1986','dd/mm/YYYY'), 'YYYY-MM-DD')  AS TIMESTAMP)
        , 'UTC'
         )
    AT TIME ZONE ('PST') AS DATE) as new_date from dual
	
	
	o_char(to_date('26/06/1986','MM/DD/YYYY'), 'YYYY-MM-DD')
 