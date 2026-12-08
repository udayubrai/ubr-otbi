-- ============================================================
-- REPORT  : Query (general-ledger)
-- MODULE  : 01_record-to-report / general-ledger
-- TABLES  : GL_DAILY_RATES
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/new 19.sql (last saved 2026-11-13)
-- FAMILY  : none (single query)
-- TAGS    : query
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
select (
round(gdr.conversion_rate, 6)
    )                               AS exchange_rate,
	 gdr.from_currency,
	 gdr.conversion_type,
	 gdr.conversion_date
	from
	gl_daily_rates       gdr
	where 1=1
    AND gdr.to_currency  = 'USD'
	--and gdr.from_currency = 'GBP'
	--and TRUNC(gdr.conversion_date) = :p_date
	--AND gdr.conversion_type = '300000004050478'  --period_end_rate